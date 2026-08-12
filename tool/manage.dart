// Project task runner: run, build and install any variant, on any device, in
// any build mode.
//
// The `flutter` CLI cannot be extended with subcommands, so this is the nearest
// thing to Django's manage.py -- a CommandRunner from package:args, which gives
// the same shape (a command per task, its own flags, generated --help).
//
//   dart run tool/manage.dart --help
//   dart run tool/manage.dart run spacefun -d windows -m debug
//   dart run tool/manage.dart build fruitfun -p apk -m release
//   dart run tool/manage.dart install gemfun -d R83WA14B89F
//
// It exists because the raw commands are long, and two of the details are easy
// to get wrong in ways that do not fail loudly:
//
//   * `--flavor` is an Android/iOS concept. `flutter build windows` rejects it
//     outright, so the flag has to be decided from the *target*, not the
//     variant.
//   * A Windows build bakes in the icon and window title of whichever variant
//     was last staged. Building without staging produces a working app wearing
//     another game's identity, which is the kind of wrong that ships.

import 'dart:convert';
import 'dart:io';

import 'package:args/args.dart';
import 'package:args/command_runner.dart';

final Directory root = Directory.current;

// ---------------------------------------------------------------------------
// Variants
// ---------------------------------------------------------------------------

class Variant {
  const Variant(this.id, this.displayName);

  final String id;
  final String displayName;

  /// Every variant has its own entrypoint; Color Fun's is also the default one.
  String get entrypoint {
    final named = File('lib/main_$id.dart');
    return named.existsSync() ? 'lib/main_$id.dart' : 'lib/main.dart';
  }

  /// Android product flavor. Matches the id by construction.
  String get flavor => id;
}

/// Reads the variants out of `lib/app/game_variant.dart`.
///
/// Parsed rather than duplicated here. A second list of seven ids and names is
/// a second thing to forget to update, and the failure mode is building a
/// variant that no longer exists or labelling one with the wrong name.
final RegExp _configPattern = RegExp(
  r"GameVariant\.\w+\s*=>\s*const GameVariantConfig\(\s*"
  r"id:\s*'([^']+)',\s*displayName:\s*'([^']+)'",
  multiLine: true,
);

List<Variant> loadVariants() {
  final source = File('lib/app/game_variant.dart');
  if (!source.existsSync()) {
    throw UsageException(
      'lib/app/game_variant.dart not found.',
      'Run this from the repository root.',
    );
  }
  final matches = _configPattern.allMatches(source.readAsStringSync());
  if (matches.isEmpty) {
    throw UsageException(
      'No GameVariantConfig entries found in lib/app/game_variant.dart.',
      'Has GameVariantConfig changed shape? Fix the pattern in this tool '
          'rather than hard-coding the variant list.',
    );
  }
  return [
    for (final match in matches) Variant(match.group(1)!, match.group(2)!),
  ];
}

Variant resolveVariant(String id) {
  final variants = loadVariants();
  for (final variant in variants) {
    if (variant.id == id) return variant;
  }
  throw UsageException(
    'Unknown variant "$id".',
    'Known variants: ${variants.map((v) => v.id).join(', ')}',
  );
}

// ---------------------------------------------------------------------------
// Devices and targets
// ---------------------------------------------------------------------------

class Device {
  const Device(this.id, this.name, this.targetPlatform);

  final String id;
  final String name;
  final String targetPlatform;

  /// `android-arm64` -> `android`, `windows-x64` -> `windows`.
  String get platform => targetPlatform.split('-').first;
}

Future<List<Device>> listDevices() async {
  final result = await Process.run('flutter', [
    'devices',
    '--machine',
  ], runInShell: true);
  if (result.exitCode != 0) {
    throw UsageException('`flutter devices` failed.', '${result.stderr}');
  }
  final raw = result.stdout as String;
  // The tool sometimes prints notices before the JSON payload.
  final start = raw.indexOf('[');
  if (start < 0) return const [];
  final decoded = jsonDecode(raw.substring(start)) as List<dynamic>;
  return [
    for (final entry in decoded.cast<Map<String, dynamic>>())
      Device(
        entry['id'] as String,
        entry['name'] as String,
        (entry['targetPlatform'] as String?) ?? 'unknown',
      ),
  ];
}

/// Picks the device to act on.
///
/// The platform decides whether `--flavor` is legal and whether Windows
/// branding has to be staged, so it must be known *before* the build starts --
/// which is why this resolves a concrete device rather than letting the flutter
/// tool choose one later.
Future<Device> resolveDevice(String? requested) async {
  final devices = await listDevices();
  if (devices.isEmpty) {
    throw UsageException(
      'No devices available.',
      'Connect a device or start an emulator, then try again.',
    );
  }
  if (requested != null) {
    for (final device in devices) {
      if (device.id == requested) return device;
    }
    throw UsageException(
      'No connected device with id "$requested".',
      _deviceList(devices),
    );
  }
  if (devices.length == 1) return devices.single;
  throw UsageException(
    'More than one device is connected, so -d is required.',
    _deviceList(devices),
  );
}

String _deviceList(List<Device> devices) {
  final lines = devices
      .map((d) => '  ${d.id.padRight(16)} ${d.targetPlatform.padRight(16)} ${d.name}')
      .join('\n');
  return 'Available devices:\n$lines';
}

/// Platforms whose build systems understand `--flavor`. Passing it anywhere
/// else is a hard error from the flutter tool, not a warning.
const Set<String> _flavorPlatforms = {'android', 'ios', 'darwin', 'macos'};

// ---------------------------------------------------------------------------
// Shared helpers
// ---------------------------------------------------------------------------

const List<String> buildModes = ['debug', 'profile', 'release'];

/// Runs a command with its output attached to this terminal.
///
/// `flutter run` is interactive and long-lived, and build output is worth
/// watching, so nothing here is captured.
Future<int> stream(String executable, List<String> arguments) async {
  stdout.writeln('\$ $executable ${arguments.join(' ')}');
  final process = await Process.start(
    executable,
    arguments,
    runInShell: true,
    mode: ProcessStartMode.inheritStdio,
  );
  return process.exitCode;
}

/// Windows bakes the icon and window title into the exe at compile time, so the
/// right variant has to be staged before the build starts.
///
/// Delegates to the existing Python tool rather than reimplementing it: the
/// staging logic and this tool would otherwise have to be kept in step by hand,
/// and a drift between them is a silently mis-branded build.
Future<int> stageWindowsBranding(Variant variant) async {
  stdout.writeln('Staging Windows branding for ${variant.displayName}...');
  final result = await Process.run('python', [
    'tool/windows_branding.py',
    'select',
    variant.id,
  ], runInShell: true);
  stdout.write(result.stdout);
  if (result.exitCode != 0) {
    stderr
      ..writeln(result.stderr)
      ..writeln(
        'Could not stage Windows branding. The build would carry whichever '
        'variant was staged last, so it has been stopped.',
      );
  }
  return result.exitCode;
}

/// A running Windows build holds an exclusive lock on its own exe, and every
/// variant builds to the same path -- so playing any of them blocks building
/// all of them. The linker's LNK1104 does not say that.
void assertWindowsExeFree() {
  final exe = File('build/windows/x64/runner/Release/colorfun.exe');
  if (!exe.existsSync()) return;
  try {
    exe.openSync(mode: FileMode.append).closeSync();
  } on FileSystemException {
    throw UsageException(
      '${exe.path} is running and holds a lock on itself.',
      'Close the game window and try again.',
    );
  }
}

void addModeOption(ArgParser parser, String defaultsTo) {
  parser.addOption(
    'mode',
    abbr: 'm',
    allowed: buildModes,
    defaultsTo: defaultsTo,
    help: 'Build mode.',
  );
}

// ---------------------------------------------------------------------------
// Commands
// ---------------------------------------------------------------------------

class VariantsCommand extends Command<int> {
  @override
  String get name => 'variants';

  @override
  String get description => 'List the variants and their entrypoints.';

  @override
  Future<int> run() async {
    for (final variant in loadVariants()) {
      stdout.writeln(
        '${variant.id.padRight(11)} ${variant.displayName.padRight(12)} '
        '${variant.entrypoint}',
      );
    }
    return 0;
  }
}

class DevicesCommand extends Command<int> {
  @override
  String get name => 'devices';

  @override
  String get description => 'List attached devices and their platforms.';

  @override
  Future<int> run() async {
    final devices = await listDevices();
    if (devices.isEmpty) {
      stdout.writeln('No devices available.');
      return 1;
    }
    stdout.writeln(_deviceList(devices));
    return 0;
  }
}

class RunCommand extends Command<int> {
  RunCommand() {
    argParser.addOption('device', abbr: 'd', help: 'Device id to run on.');
    // Debug by default: `run` is the iterate-on-it command, and hot reload only
    // exists in debug.
    addModeOption(argParser, 'debug');
  }

  @override
  String get name => 'run';

  @override
  String get description => 'Run a variant on a device.';

  @override
  String get invocation => 'manage run <variant> [-d device] [-m mode]';

  @override
  Future<int> run() async {
    final variant = resolveVariant(_soleArgument(argResults!, 'run'));
    final device = await resolveDevice(argResults!['device'] as String?);
    final mode = argResults!['mode'] as String;

    if (device.platform == 'windows') {
      assertWindowsExeFree();
      final staged = await stageWindowsBranding(variant);
      if (staged != 0) return staged;
    }

    return stream('flutter', [
      'run',
      '--$mode',
      '-d',
      device.id,
      '-t',
      variant.entrypoint,
      if (_flavorPlatforms.contains(device.platform)) ...[
        '--flavor',
        variant.flavor,
      ],
    ]);
  }
}

class BuildCommand extends Command<int> {
  BuildCommand() {
    argParser.addOption(
      'platform',
      abbr: 'p',
      allowed: ['apk', 'appbundle', 'windows', 'web', 'ios', 'ipa'],
      defaultsTo: 'apk',
      help: 'What to build.',
    );
    // Release by default: `build` produces artifacts, and a debug artifact is
    // almost never what someone asking for a build wants.
    addModeOption(argParser, 'release');
  }

  @override
  String get name => 'build';

  @override
  String get description => 'Build a variant for a platform.';

  @override
  String get invocation => 'manage build <variant> [-p platform] [-m mode]';

  @override
  Future<int> run() async {
    final variant = resolveVariant(_soleArgument(argResults!, 'build'));
    final platform = argResults!['platform'] as String;
    final mode = argResults!['mode'] as String;

    if (platform == 'windows') {
      assertWindowsExeFree();
      final staged = await stageWindowsBranding(variant);
      if (staged != 0) return staged;
    }

    final wantsFlavor = _flavorPlatforms.contains(_platformFamily(platform));
    return stream('flutter', [
      'build',
      platform,
      '--$mode',
      '-t',
      variant.entrypoint,
      if (wantsFlavor) ...['--flavor', variant.flavor],
    ]);
  }

  String _platformFamily(String platform) => switch (platform) {
    'apk' || 'appbundle' => 'android',
    'ios' || 'ipa' => 'ios',
    _ => platform,
  };
}

class InstallCommand extends Command<int> {
  InstallCommand() {
    argParser.addOption('device', abbr: 'd', help: 'Device id to install to.');
    addModeOption(argParser, 'release');
    argParser.addFlag(
      'no-build',
      negatable: false,
      help: 'Install the existing artifact instead of rebuilding it.',
    );
  }

  @override
  String get name => 'install';

  @override
  String get description => 'Build a variant and install it on a device.';

  @override
  String get invocation => 'manage install <variant> [-d device] [-m mode]';

  @override
  Future<int> run() async {
    final variant = resolveVariant(_soleArgument(argResults!, 'install'));
    final device = await resolveDevice(argResults!['device'] as String?);
    final mode = argResults!['mode'] as String;

    if (device.platform != 'android') {
      throw UsageException(
        'install only supports Android devices; ${device.id} is '
        '${device.targetPlatform}.',
        device.platform == 'windows'
            ? 'For Windows, package an installer instead:\n'
                  '  python tool/windows_msix.py ${variant.id}'
            : 'Use `manage run ${variant.id} -d ${device.id}` instead.',
      );
    }

    // Built explicitly rather than letting `flutter install` do it, because
    // `flutter install` takes no -t and would silently build the default
    // entrypoint -- installing Color Fun under another variant's flavor.
    if (!(argResults!['no-build'] as bool)) {
      final built = await stream('flutter', [
        'build',
        'apk',
        '--$mode',
        '-t',
        variant.entrypoint,
        '--flavor',
        variant.flavor,
      ]);
      if (built != 0) return built;
    }

    final apk = 'build/app/outputs/flutter-apk/app-${variant.flavor}-$mode.apk';
    if (!File(apk).existsSync()) {
      throw UsageException(
        'Expected APK not found at $apk.',
        'Build it first: manage install ${variant.id} -m $mode',
      );
    }

    return stream('flutter', [
      'install',
      '-d',
      device.id,
      '--use-application-binary',
      apk,
    ]);
  }
}

class StageCommand extends Command<int> {
  @override
  String get name => 'stage';

  @override
  String get description =>
      'Stage a variant\'s Windows icon and window title without building.';

  @override
  String get invocation => 'manage stage <variant>';

  @override
  Future<int> run() async =>
      stageWindowsBranding(resolveVariant(_soleArgument(argResults!, 'stage')));
}

String _soleArgument(ArgResults results, String command) {
  final rest = results.rest;
  if (rest.length != 1) {
    throw UsageException(
      rest.isEmpty
          ? 'Which variant? Pass one, e.g. `manage $command spacefun`.'
          : 'Expected exactly one variant, got: ${rest.join(', ')}',
      'Run `manage variants` to list them.',
    );
  }
  return rest.single;
}

// ---------------------------------------------------------------------------

Future<void> main(List<String> arguments) async {
  final runner =
      CommandRunner<int>('manage', 'Colorfun project tasks.')
        ..addCommand(VariantsCommand())
        ..addCommand(DevicesCommand())
        ..addCommand(RunCommand())
        ..addCommand(BuildCommand())
        ..addCommand(InstallCommand())
        ..addCommand(StageCommand());

  try {
    exitCode = await runner.run(arguments) ?? 0;
  } on UsageException catch (error) {
    stderr.writeln(error);
    exitCode = 64; // EX_USAGE
  }
}
