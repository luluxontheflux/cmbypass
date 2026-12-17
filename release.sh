#!/usr/bin/env bash
# Build the module and prepare the APK for a GitHub release.
# Usage: ./release.sh
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

VERSION="$(sed -nE 's/.*android:versionName="([^"]+)".*/\1/p' AndroidManifest.xml | head -1)"
[ -n "$VERSION" ] || { echo "!! version introuvable dans AndroidManifest.xml" >&2; exit 1; }

echo "==> Build CMBypass v$VERSION"
./build.sh

echo "==> OK: dist/cmbypass.apk ($(du -h dist/cmbypass.apk | cut -f1))"
echo
echo "Prochaine étape :"
echo "  git tag v$VERSION && git push origin v$VERSION"
echo "  (le workflow GitHub Actions publie l'APK automatiquement)"
