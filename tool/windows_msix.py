#!/usr/bin/env python3
"""Per-variant MSIX packaging.

The `msix` package reads its `msix_config` block from pubspec.yaml and has no
`--config` flag, so seven variants cannot each own a config file the way they own
a `flutter_launcher_icons-*.yaml`. What it does have is a CLI surface where every
option wins over the pubspec value (`_args[...] ?? yaml[...]`), so this script
keeps the shared settings in pubspec.yaml and passes only the per-variant
differences as arguments.

Ordering is the whole point. An MSIX is a wrapper around whatever is sitting in
`build/windows/x64/runner/Release`, and that directory carries the icon and
window title staged by tool/windows_branding.py. Packaging without staging and
rebuilding first produces a perfectly valid MSIX of the *previous* variant. So
each `package` run does all three steps in order, and `--no-build` exists only
for re-wrapping a build you just made deliberately.

  package <variant>     Stage branding, build Windows release, wrap as MSIX.
  package all           Every variant, in order.

Signing: with no certificate configured, the msix package signs with its own
bundled test certificate and derives the publisher from that certificate's
subject. That produces an installable sideload package on a machine that trusts
the test certificate, which is what makes this verifiable today. It is *not* a
distributable artifact -- see docs/VARIANTS.md for the Store and real-certificate
paths, both of which need values only the account holder has.
"""

from __future__ import annotations

import argparse
import os
import subprocess
import sys
from pathlib import Path

import windows_branding as branding

ROOT = branding.ROOT
OUTPUT_DIR = ROOT / "build" / "windows" / "msix"

#: Signing material, deliberately outside version control (see .gitignore). The
#: .pfx carries a private key; committing it would let anyone sign packages as
#: this publisher.
CERT_DIR = ROOT / "certs"
CERT_PATH = CERT_DIR / "colorfun_signing.pfx"
PASSWORD_FILE = CERT_DIR / "password.txt"
PASSWORD_ENV = "MSIX_CERT_PASSWORD"

#: Must match the certificate's subject *exactly* or the package will not
#: install: Windows compares the manifest's Publisher against the signature.
PUBLISHER = "CN=Komugy Bytes"


def certificate_password() -> str | None:
    """Environment first so CI never needs the file on disk."""
    from_env = os.environ.get(PASSWORD_ENV)
    if from_env:
        return from_env
    if PASSWORD_FILE.is_file():
        # utf-8-sig, not utf-8: PowerShell's `-Encoding utf8` writes a BOM, and
        # `.strip()` does not remove it. Reading it as a plain utf-8 file yields
        # a password with an invisible leading ﻿, and signtool rejects it
        # with "The specified PFX password is not correct" -- which sends you
        # looking at the password rather than at the file encoding.
        return PASSWORD_FILE.read_text(encoding="utf-8-sig").strip()
    return None


def signing_arguments() -> list[str]:
    """Certificate flags, or nothing if no certificate is configured.

    Falling back to the msix package's bundled test certificate is intentional
    -- packaging still works on a fresh clone -- but the resulting package fails
    to install with 0x800B0109 unless that certificate is trusted, so say so
    loudly rather than let it be discovered at install time.
    """
    password = certificate_password()
    if not CERT_PATH.is_file() or not password:
        missing = "certificate" if not CERT_PATH.is_file() else "password"
        print(
            f"  !  no signing {missing} found -- falling back to the bundled\n"
            f"     test certificate. The package will build, but installing it\n"
            f"     fails with 0x800B0109 unless that certificate is trusted.\n"
            f"     See docs/VARIANTS.md to create your own."
        )
        return []
    return [
        "--certificate-path",
        str(CERT_PATH.relative_to(ROOT)).replace("\\", "/"),
        "--certificate-password",
        password,
        "--publisher",
        PUBLISHER,
    ]

#: MSIX package identity per variant.
#:
#: Independent of the Android applicationId -- Windows has its own namespace --
#: and deliberately uniform, unlike the Android ids where Color Fun carries a
#: doubled `...colorfun.colorfun`. For Store submission every one of these must
#: be replaced by the Package/Identity/Name reserved in Partner Center, which
#: does not look like reverse-DNS at all.
IDENTITY_PREFIX = "com.komugybytes"


def identity_name(variant: str) -> str:
    return f"{IDENTITY_PREFIX}.{variant}"


def entrypoint(variant: str) -> Path:
    """Color Fun is the default entrypoint; the rest have their own."""
    named = ROOT / "lib" / f"main_{variant}.dart"
    return named if named.is_file() else ROOT / "lib" / "main.dart"


def logo(variant: str) -> Path:
    """Branding master. Color Fun's is the unprefixed one."""
    named = ROOT / "assets" / "branding" / f"{variant}_icon.png"
    return named if named.is_file() else ROOT / "assets" / "branding" / "app_icon.png"


def built_exe() -> Path:
    return ROOT / "build" / "windows" / "x64" / "runner" / "Release" / "colorfun.exe"


def assert_exe_not_running() -> None:
    """Fail early and legibly if a previous build is still running.

    Windows holds an exclusive lock on a running exe, so the link step dies with
    `LNK1104: cannot open file ... colorfun.exe` -- which reads like a corrupt
    build rather than "you left the game open". Every variant builds to this same
    path, so playing any of them blocks packaging all of them.
    """
    exe = built_exe()
    if not exe.is_file():
        return
    try:
        # Opening for append needs write access but changes nothing.
        with exe.open("ab"):
            pass
    except PermissionError:
        raise RuntimeError(
            f"{exe.name} is running and holds a lock on {exe}.\n"
            "Close the game window (or stop it) and run this again."
        ) from None


def run(command: list[str], step: str) -> None:
    print(f"  -> {step}")
    result = subprocess.run(
        command,
        cwd=ROOT,
        capture_output=True,
        text=True,
        # Same reason as windows_branding: these tools emit non-cp1252 glyphs,
        # and a decode error on the reader thread would mask the real failure.
        encoding="utf-8",
        errors="replace",
        shell=sys.platform == "win32",
    )
    if result.returncode != 0:
        raise RuntimeError(
            f"{step} failed ({result.returncode})\n"
            f"--- stdout ---\n{result.stdout}\n--- stderr ---\n{result.stderr}"
        )


def package(variant: str, *, store: bool, build: bool) -> None:
    names = branding.display_names()
    if variant not in names:
        raise RuntimeError(
            f"'{variant}' has no GameVariantConfig. "
            f"Known: {', '.join(sorted(names))}"
        )
    display = names[variant]
    print(f"\n{display} ({variant})")

    if build:
        assert_exe_not_running()
        # Staging first is not optional: the exe about to be wrapped carries a
        # compiled-in icon and window title.
        if branding.select(variant) != 0:
            raise RuntimeError(f"could not stage branding for '{variant}'")
        run(
            [
                "flutter",
                "build",
                "windows",
                "--release",
                "-t",
                str(entrypoint(variant).relative_to(ROOT)).replace("\\", "/"),
            ],
            "flutter build windows --release",
        )

    arguments = [
        "dart",
        "run",
        "msix:create",
        # We already built, with the correct entrypoint and staged branding.
        "--build-windows",
        "false",
        "--display-name",
        display,
        "--identity-name",
        identity_name(variant),
        "--logo-path",
        str(logo(variant).relative_to(ROOT)).replace("\\", "/"),
        "--output-path",
        str(OUTPUT_DIR.relative_to(ROOT)).replace("\\", "/"),
        "--output-name",
        variant,
        # Without this the tool stops on an interactive "install the test
        # certificate?" prompt, which has no answer in a script. Declining is
        # also the right default on its own terms: trusting a certificate writes
        # to the machine's root store and needs elevation, so it is the
        # operator's call to make deliberately, not a side effect of packaging.
        "--install-certificate",
        "false",
    ]
    if store:
        # Store packages are signed by the Store, so signing here would only get
        # in the way -- and the identity must already match Partner Center.
        arguments.append("--store")
        label = "msix:create (store, unsigned)"
    else:
        signing = signing_arguments()
        arguments += signing
        label = "msix:create " + (
            f"(signed {PUBLISHER})" if signing else "(bundled test certificate)"
        )

    run(arguments, label)
    print(f"  OK  {(OUTPUT_DIR / (variant + '.msix')).relative_to(ROOT)}")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument(
        "variant",
        help="variant id, or 'all' for every variant",
    )
    parser.add_argument(
        "--store",
        action="store_true",
        help="build an unsigned Store package instead of a test-signed sideload one",
    )
    parser.add_argument(
        "--no-build",
        action="store_true",
        help="wrap the existing build without staging or rebuilding (rarely correct)",
    )
    args = parser.parse_args()

    variants = (
        branding.variant_names() if args.variant == "all" else [args.variant]
    )
    try:
        for variant in variants:
            package(variant, store=args.store, build=not args.no_build)
    except RuntimeError as error:
        print(f"\nerror: {error}")
        return 1

    print(f"\nPackages in {OUTPUT_DIR.relative_to(ROOT)}")
    # Leave the tree on the committed default rather than on whichever variant
    # happened to be packaged last.
    branding.select(branding.DEFAULT_VARIANT)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
