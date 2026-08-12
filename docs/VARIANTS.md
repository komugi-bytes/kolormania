# Product variants

Color Fun, Fruit Fun, Shape Fun, Candy Fun, Animal Fun, Gem Fun, and Space Fun
share one game engine. Their physics, collision, shop, audio, persistence, and
core tests are shared. The variant selects native branding, localized tutorial
copy, identity rendering, and explicitly configured feature modules.

## Shared engagement progression

Every flavor now ships the same child-friendly long-term progression framework,
with separately authored themed content:

- A 50-level XP journey; every completed run grants XP, so a failed attempt can
  still advance the player.
- Ten journey rewards and twelve collection discoveries per flavor (70 rewards
  and 84 discoveries across the seven products).
- Three date-keyed daily missions, one ISO-week-keyed challenge, and three
  bronze/silver/gold achievements per flavor.
- Separate best scores for Classic, 60-second Sprint, Precision, Zen, and One
  Life modes. The extra modes unlock at journey levels 3, 6, 9, and 12.
- A local personal-ghost target based on the player's best prior run.
- A post-run XP/discovery summary and a Progress hub showing the next reward,
  collection album, live missions, achievements, and journey milestones.

All engagement data is persisted as one versioned atomic snapshot. Mission
progress resets naturally through date/week keys; there is no punitive streak,
energy timer, random paid reward, or forced advertisement.

Variant behavior is configured in `lib/app/game_variant.dart`. Renderers call
the shared `IdentityPainter`, which dispatches to the selected identity set;
new variants should expose feature choices through `GameVariantConfig` rather
than scattered flavor checks in game components.

Each `GameVariantConfig` also owns its four-color palette, altitude background,
ambient motif, pickup-burst and trail geometry, collectible, audio directory,
and localized skin theme. Collision continues to compare stable identity
indexes `0..3`, while feature flags can opt a variant into the modules below;
shop prices remain shared.

## Menu presentation

Every flavor uses the same responsive `MenuOverlay` interaction hierarchy, but
selects a dedicated `MenuPresentation`: hero composition, surface geometry, and
accent color. The seven vector hero scenes are neon portal, orchard basket,
blueprint prism, sugar wheel, forest totem, crystal crown, and orbital mission.
The menu also previews the flavor's mechanic through a localized tagline and
shows today's real deterministic objective inside the daily mission card.

Menu animations stop at a representative pose when reduced motion is enabled.
Content uses a single adaptive hierarchy: a phone-sized column on compact
screens and a two-column hero/action composition on wide windows. Short screens
remain scrollable. Expanded layouts use the extra canvas for each flavor's
authored ambient scene and progression context while the 400x800 gameplay lane
and its difficulty remain identical on every device.

## Color Fun feature module

Color Fun enables `perfectComboEnabled`. Collecting the star in an obstacle's
approach gap and then clearing that obstacle extends a perfect chain. The score
multiplier increases every three perfect clears and caps at ×5; a non-perfect
clear resets the chain. The HUD and game-over panel expose the multiplier and
run statistics.

Color Fun also provides a deterministic daily course seeded from the local
calendar date, two authored three-obstacle rhythm sequences layered over the
shared difficulty director, and an optional persistent color-symbol
accessibility setting. Other variants retain the standard one-point-per-clear
scoring curve.

## Fruit Fun feature module

Fruit Fun enables `harvestBasketEnabled`. Gap collectibles cycle through the
four playable fruit identities instead of using one generic golden fruit. A
basket records each distinct fruit; collecting strawberry, blueberry, lemon,
and grapes completes it, clears the basket, and awards a four-point harvest
bonus. Duplicate fruit still counts as collected currency but does not fill a
missing basket slot.

Its deterministic daily course sets a fruit-harvest target, and its HUD and
game-over panel show basket progress, collected fruit, completed baskets, and
bonus points. Fruit Fun also layers fruit-wheel and swinging-branch sequences
over the shared difficulty curve without changing collision rules.

## Shape Fun feature module

Shape Fun enables `precisionPassEnabled`. A clear is precise when the ball
crosses the obstacle's center near the apex of its jump (absolute vertical
speed at or below 120 play-space pixels per second). This makes precision a tap
timing skill while leaving the existing collision and safe-pass rules intact.
A precise clear earns one bonus point; three consecutive precise clears
complete a blueprint and award two additional points. An ordinary clear resets
the current blueprint progress but still awards its normal point.

The Shape Fun HUD visualizes the three-part blueprint, while the game-over
panel reports precise passes, completed blueprints, and best precision chain.
Its deterministic daily course sets a precision-pass target. Geometry-study
and moving-symmetry sequences are layered over the shared difficulty director.

## Candy Fun feature module

Candy Fun enables `sugarRushEnabled`. Its collectibles cycle through the four
candy identities (lollipop, donut, gummy, and wrapped candy). Four pickups fill
the Sugar Rush meter and activate ×2 scoring for the next three obstacle
clears. Pickups gathered while a rush is active still award currency but do not
pre-charge the next rush, keeping a readable charge/rush rhythm.

The HUD displays the four-part charge meter and remaining boosted clears. The
game-over panel reports rush activations, boosted clears, and bonus points. Its
deterministic daily course sets a boosted-clear target, while swirl and wrapper
sequences add Candy Fun landmarks to the shared difficulty curve.

## Animal Fun feature module

Animal Fun enables `packShieldEnabled`. Three paw pickups charge a Pack Shield.
When ready, it surrounds the player and absorbs one obstacle collision, removes
the colliding obstacle, and awards a two-point rescue bonus. Falling below the
camera remains lethal, and paws collected while protected do not pre-charge a
second shield.

The HUD displays paw charge and the ready state; the game-over panel reports
shields earned, rescues, and rescue bonus points. Its deterministic daily course
sets a shield-earning target. Guard and pounce formations add Animal Fun
landmarks without changing the shared collision geometry.

## Gem Fun feature module

Gem Fun enables `crystalForgeEnabled`. Its diamond pickups cycle through the
four gem cuts. Collecting a diamond and then safely clearing its obstacle
polishes that gem and extends the forge chain. Four uninterrupted polished
clears forge a crystal crown and award a four-point bonus; clearing an obstacle
without its diamond breaks the current chain.

The HUD displays the four-cut forge chain, while the game-over panel reports
polished gems, forged crowns, and bonus points. Its deterministic daily course
sets a crown-forging target. Facet and refraction formations add recognisable
Gem Fun sequences over the shared difficulty curve.

## Space Fun feature module

Space Fun enables `orbitCadenceEnabled`. The opening tap launches the craft.
After launch, tapping while the player is descending records a gravity assist
and extends the orbit cadence. Three consecutive gravity assists complete an
orbit and award a three-point mission bonus. Tapping early while still rising
performs the normal jump safely but resets the current cadence.

The HUD displays the three-stage orbit cadence, while the game-over panel
reports gravity assists, completed orbits, and bonus points. Its deterministic
daily mission sets an orbit target. Launch-window and orbital-slingshot
formations add Space Fun landmarks without changing the shared jump physics.

| Flavor | Background | Particles | Collectible | Audio pack |
| --- | --- | --- | --- | --- |
| Color Fun | Neon | Sparks | Star | `audio/colorfun/` |
| Fruit Fun | Orchard | Droplets | Golden fruit | `audio/fruitfun/` |
| Shape Fun | Geometric grid | Polygons | Golden shape | `audio/shapefun/` |
| Candy Fun | Candyland | Sugar | Wrapped candy | `audio/candyfun/` |
| Animal Fun | Forest | Paw prints | Golden paw | `audio/animalfun/` |
| Gem Fun | Crystal cave | Shards | Diamond | `audio/gemfun/` |
| Space Fun | Star field | Comets | Energy star | `audio/spacefun/` |

Regenerate the deterministic master audio and all seven derived packs with:

```powershell
python tool/generate_audio.py
```

## The manage command

`tool/manage.dart` is the front door for running, building and installing any
variant. It is a `CommandRunner` from `package:args` — the nearest thing Dart has
to Django's `manage.py`, since the `flutter` CLI itself cannot be extended.

```powershell
dart run tool/manage.dart --help
dart run tool/manage.dart variants          # ids, display names, entrypoints
dart run tool/manage.dart devices           # ids and target platforms

dart run tool/manage.dart run spacefun -d windows -m debug
dart run tool/manage.dart build fruitfun -p apk -m release
dart run tool/manage.dart install gemfun -d R83WA14B89F -m profile
dart run tool/manage.dart stage candyfun    # Windows branding only, no build
```

`-m` is `debug`, `profile` or `release`; `run` defaults to debug (hot reload only
exists there) and `build`/`install` default to release. `-p` covers `apk`,
`appbundle`, `windows`, `web`, `ios`, `ipa`.

It exists because two details are easy to get wrong in ways that do not fail
loudly:

- **`--flavor` is Android/iOS only.** `flutter build windows` rejects it, so the
  flag has to be chosen from the *target* rather than the variant. The tool
  resolves the concrete device first — which is why `-d` is required when more
  than one is attached — and adds the flag only where it is legal.
- **A Windows build bakes in whichever variant was staged last.** `run`, `build`
  and `install` stage it for you before building, so a Windows build can no
  longer come out wearing another game's icon and name.

`install` builds the APK explicitly and then installs *that file*, rather than
letting `flutter install` build it. `flutter install` takes no `-t`, so it would
silently build the default entrypoint and install Color Fun under another
variant's flavor. It is Android-only and says so, pointing at the MSIX tooling
for Windows.

Windows commands shell out to `tool/windows_branding.py` for staging rather than
reimplementing it, so the two cannot drift apart. That means **Python is required
for Windows targets** (Android and web need only the Dart toolchain).

## Android release builds

Generate localization sources after editing an ARB file:

```powershell
flutter gen-l10n
```

Build Color Fun:

```powershell
flutter build apk --release --flavor colorfun -t lib/main_colorfun.dart
```

Build Fruit Fun:

```powershell
flutter build apk --release --flavor fruitfun -t lib/main_fruitfun.dart
```

Build Shape Fun:

```powershell
flutter build apk --release --flavor shapefun -t lib/main_shapefun.dart
```

Build Candy Fun:

```powershell
flutter build apk --release --flavor candyfun -t lib/main_candyfun.dart
```

Build Animal Fun, Gem Fun, and Space Fun:

```powershell
flutter build apk --release --flavor animalfun -t lib/main_animalfun.dart
flutter build apk --release --flavor gemfun -t lib/main_gemfun.dart
flutter build apk --release --flavor spacefun -t lib/main_spacefun.dart
```

Outputs:

- `build/app/outputs/flutter-apk/app-colorfun-release.apk`
- `build/app/outputs/flutter-apk/app-fruitfun-release.apk`
- `build/app/outputs/flutter-apk/app-shapefun-release.apk`
- `build/app/outputs/flutter-apk/app-candyfun-release.apk`
- `build/app/outputs/flutter-apk/app-animalfun-release.apk`
- `build/app/outputs/flutter-apk/app-gemfun-release.apk`
- `build/app/outputs/flutter-apk/app-spacefun-release.apk`

The packages are distinct, so both can be installed at once:

- Color Fun: `com.komugybytes.mobile.colorfun.colorfun`
- Fruit Fun: `com.komugybytes.mobile.fruitfun`
- Shape Fun: `com.komugybytes.mobile.shapefun`
- Candy Fun: `com.komugybytes.mobile.candyfun`
- Animal Fun: `com.komugybytes.mobile.animalfun`
- Gem Fun: `com.komugybytes.mobile.gemfun`
- Space Fun: `com.komugybytes.mobile.spacefun`

## Branding regeneration

Color Fun branding is configured in `pubspec.yaml`. Fruit Fun uses:

```powershell
dart run flutter_launcher_icons -f flutter_launcher_icons-fruitfun.yaml
dart run flutter_launcher_icons -f flutter_launcher_icons-shapefun.yaml
dart run flutter_launcher_icons -f flutter_launcher_icons-candyfun.yaml
dart run flutter_launcher_icons -f flutter_launcher_icons-animalfun.yaml
dart run flutter_launcher_icons -f flutter_launcher_icons-gemfun.yaml
dart run flutter_launcher_icons -f flutter_launcher_icons-spacefun.yaml
```

The launcher generator writes shared Android resources, so flavor branding is
kept in each `android/app/src/<flavor>/res` source set. After regenerating a
master asset, copy its generated density resources into the matching source set
and keep the shared manifest on `@mipmap/ic_launcher`. Each flavor manifest
overlay selects its own launcher resource.

**The `-f` flag above is a lie, and it matters.** Whenever any
`flutter_launcher_icons-*.yaml` sits in the project root, the generator enters
flavor mode and processes *every* one of them in alphabetical order, ignoring
`-f` entirely. Each command in that block therefore does the same thing as all
the others. On Android that is survivable because of the source-set copy above.
On Windows it is not.

## Windows branding

Windows carries exactly one of each branding artifact per build, because all
seven variants compile from the same `windows/` runner directory into the same
`colorfun.exe`:

- **Icon** — `windows/runner/Runner.rc` names `resources/app_icon.ico`
  literally. Combined with flavor mode above, the last flavor alphabetically
  (spacefun) silently wins, so every Windows build would wear Space Fun's icon.
- **Window title** — `window.Create(...)` in `windows/runner/main.cpp` takes a
  compile-time wide string. Flutter cannot rename a Win32 window afterwards;
  `MaterialApp.onGenerateTitle` does not reach it. Left alone, all seven
  variants read "colorfun" in the title bar and in Alt-Tab.
- **Exe metadata** — `FileDescription`, `InternalName` and `ProductName` in the
  version resource, which is what Explorer's Properties dialog and Task
  Manager's Description column show.

The last two both come from `windows/runner/app_title.h`, a generated header
holding one wide `APP_TITLE` for `main.cpp` and one narrow `APP_PRODUCT_NAME`
for `Runner.rc`. It is included by a `.rc` file, so it must stay
preprocessor-only — no types, no includes, nothing `rc.exe` cannot parse.
`OriginalFilename` deliberately stays `colorfun.exe`, because that genuinely is
the filename, and `CompanyName`/`LegalCopyright` are publisher-level rather than
per-variant.

`tool/windows_branding.py` stages both together:

```powershell
# After changing any assets/branding/*_icon.png master:
python tool/windows_branding.py generate

# Before building or running a specific variant on Windows:
python tool/windows_branding.py select spacefun
flutter build windows --release -t lib/main_spacefun.dart
```

`generate` runs the icon generator once per variant with the other flavor files
temporarily moved aside, parking each result as
`windows/runner/resources/app_icon_<variant>.ico`, then stages Color Fun as the
committed default. It restores every file it moves even if the generator fails
partway.

`select` copies that variant's `.ico` into `app_icon.ico` and writes
`windows/runner/app_title.h`, which both `main.cpp` and `Runner.rc` include.
Titles are read from `GameVariantConfig.displayName` in
`lib/app/game_variant.dart` rather than duplicated in the script — a second copy
of the seven names is a second thing to forget, and the failure mode is a
shipped window titled after the wrong game. Both commands are idempotent.

**Skipping `select` does not fail the build** — it produces a working exe
wearing the previous variant's icon and name, which is exactly the kind of wrong
that ships. Treat it as part of the build command, not a separate chore.

## Windows MSIX packages

`msix_config` in `pubspec.yaml` holds the shared settings; the per-variant
differences are passed as CLI arguments by `tool/windows_msix.py`, because the
`msix` package reads that block from `pubspec.yaml` only and has no `--config`
flag. Every CLI option wins over the pubspec value, so the two layers compose.

```powershell
python tool/windows_msix.py spacefun   # one variant
python tool/windows_msix.py all        # all seven
```

Each run stages the branding, builds the Windows release with that variant's
entrypoint, and wraps the result — **in that order, and the order is the point.**
An MSIX is a wrapper around whatever is currently in
`build/windows/x64/runner/Release`, so packaging without staging and rebuilding
first yields a perfectly valid package of the *previous* variant. Output lands in
`build/windows/msix/<variant>.msix`, and the tool restores the committed default
branding when it finishes.

Close the game before packaging. Windows holds an exclusive lock on a running
exe, and since all seven build to the same `colorfun.exe`, playing any one of
them blocks packaging all of them. The tool checks for this and says so, rather
than letting the linker fail with `LNK1104`.

`msix_version` is deliberately not set: it is derived from `version:` in
`pubspec.yaml` with the fourth part forced to `0`, which is what the Store
requires. Bump `version:` and every package follows.

### Signing with your own certificate

Signing material lives in `certs/`, which `.gitignore` excludes entirely — the
`.pfx` holds a private key and `password.txt` holds its password, and committing
either would let anyone sign packages as this publisher.

`tool/windows_msix.py` picks the password up from the `MSIX_CERT_PASSWORD`
environment variable first, so CI never needs the file, and falls back to
`certs/password.txt`. If neither the certificate nor a password is found it warns
and falls back to the msix package's bundled test certificate, so packaging still
works on a fresh clone.

To recreate the certificate on another machine (three years' validity):

```powershell
New-Item -ItemType Directory -Force -Path certs | Out-Null
$cert = New-SelfSignedCertificate -Type CodeSigningCert -Subject "CN=Komugy Bytes" `
  -CertStoreLocation "Cert:\CurrentUser\My" -KeyUsage DigitalSignature `
  -FriendlyName "Colorfun MSIX sideload signing" `
  -NotAfter (Get-Date).AddYears(3) `
  -TextExtension @("2.5.29.37={text}1.3.6.1.5.5.7.3.3")
$plain = "choose-a-strong-password"
$pw = ConvertTo-SecureString -String $plain -Force -AsPlainText
Export-PfxCertificate -Cert $cert -FilePath certs\colorfun_signing.pfx -Password $pw
Export-Certificate -Cert $cert -FilePath certs\colorfun_signing.cer -Type CERT
$plain | Set-Content certs\password.txt -Encoding ascii -NoNewline
```

Use `-Encoding ascii`, not `utf8`. PowerShell writes a BOM for `utf8`, and a BOM
read back as a plain UTF-8 file becomes an invisible leading character in the
password — signtool then reports *"The specified PFX password is not correct"*,
which sends you looking at the password instead of the file encoding. The tool
reads with `utf-8-sig` so it survives either way.

The subject must match `PUBLISHER` in `tool/windows_msix.py` **exactly**. Windows
compares the manifest's `Publisher` against the signature, and a mismatch is a
refused install rather than a warning.

**Trusting the certificate is a separate, elevated step**, and packages will not
install until it is done. Run this once per machine, in an *administrator*
PowerShell:

```powershell
Import-Certificate -FilePath certs\colorfun_signing.cer `
  -CertStoreLocation Cert:\LocalMachine\TrustedPeople
```

`TrustedPeople` rather than `Root`: it trusts this one certificate for installing
apps, instead of promoting it to a certificate authority that can vouch for
anything. Only the `.cer` (public half) is needed — never distribute the `.pfx`.

Then:

```powershell
Add-AppxPackage -Path build\windows\msix\spacefun.msix
```

### What these packages are not

A self-signed certificate is fine for internal testing and sideloading onto
machines you control, because trust is established by importing the `.cer` on
each of them. It is **not** a distributable artifact: anyone who has not imported
that certificate gets `0x800B0109` on install. The tool passes
`--install-certificate false` throughout, because trusting a certificate writes
to a machine trust store and needs elevation — an operator decision, not a side
effect of packaging.

Two things must still be replaced for public distribution, and neither can be
guessed from the repo:

| Value | Now | Needs to be |
| --- | --- | --- |
| `identity_name` | `com.komugybytes.<variant>` | The Package/Identity/Name reserved per app in Partner Center — not reverse-DNS |
| `PUBLISHER` | `CN=Komugy Bytes` (self-signed) | `CN=<publisher id>` from Partner Center, or a CA-issued code-signing certificate's exact subject |

For **Store** submission, pass `--store`: the Store signs the package, so signing
here is skipped, but the identity must already match the reservation.

```powershell
python tool/windows_msix.py spacefun --store
```

For **sideloading with a real certificate**, set `certificate_path`,
`certificate_password` and the matching `publisher` in `msix_config`. Keep the
certificate and its password out of the repo.

## Adding another flavor

1. Add the enum value and `GameVariantConfig` entry.
2. Add an identity painter and dispatch it from `IdentityPainter`.
3. Add localized tutorial and credit strings to all five ARB files.
4. Add a dedicated Dart entry point and Android product flavor.
5. Add a manifest/resource overlay plus icon and splash masters.
6. Add bootstrap coverage to `test/variant_test.dart`, then analyze, test, and
   build the release APK.
