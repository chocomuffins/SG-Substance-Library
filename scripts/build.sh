#!/usr/bin/env bash
# Package the SG library (.sbs files) into a dated archive.
# usage: scripts/build.sh [zip|7z|tar|all] [output_dir]     (default: all = zip + 7z, ./dist)
set -euo pipefail

cd "$(dirname "$0")/.."   # repo root (script lives in scripts/)
FORMAT="${1:-all}"
OUT_DIR="${2:-dist}"
STAMP="$(date +%Y-%m-%d)"
# Version: on GitHub Actions tag builds it comes from the tag (v1.0.0 -> 1.0.0);
# otherwise from the VERSION file (semver: MAJOR.MINOR.PATCH). Bump it before packaging a new release.
if [ "${GITHUB_REF_TYPE:-}" = "tag" ]; then
  VERSION="${GITHUB_REF_NAME#v}"
else
  VERSION="$(tr -d '[:space:]' < VERSION)"
fi
[[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "VERSION file must contain MAJOR.MINOR.PATCH, got: $VERSION" >&2; exit 1; }
NAME="SG-Substance-Library-v${VERSION}"

# Release contents: ONLY these files are packaged (edit this list to add or remove one).
# Anything else in the folder (SG-Math-Nodes.sbs, SG-Logic-Nodes.sbs, SG-Vector-Nodes.sbs, AS-*, *.bak, LoopTest*, FractalCompare*, ...) is never included.
RELEASE_FILES=(
  SG-Image-Nodes.sbs
  SG-Texture-Tools.sbs
  # SG-Normal-Nodes.sbs   # not in the repo yet; uncomment once committed
)
FILES=()
for f in "${RELEASE_FILES[@]}"; do
  [ -f "$f" ] || { echo "Missing release file: $f (run from the repo, or fix RELEASE_FILES)" >&2; exit 1; }
  FILES+=("$f")
done

# refuse to package files that are not well-formed XML (e.g. a half-saved file)
for f in "${FILES[@]}"; do
  if command -v xmllint >/dev/null 2>&1; then xmllint --noout "$f" || { echo "Not valid XML: $f" >&2; exit 1; }
  elif command -v python3 >/dev/null 2>&1; then
    python3 -c "import sys,xml.etree.ElementTree as E; E.parse(sys.argv[1])" "$f" || { echo "Not valid XML: $f" >&2; exit 1; }
  fi
done

mkdir -p "$OUT_DIR"
OUT_ABS="$(cd "$OUT_DIR" && pwd)"
STAGE="$(mktemp -d)"; trap 'rm -rf "$STAGE"' EXIT
mkdir "$STAGE/$NAME"
cp "${FILES[@]}" "$STAGE/$NAME/"
[ -f LICENSE ] || { echo "LICENSE file missing" >&2; exit 1; }
cp LICENSE "$STAGE/$NAME/LICENSE.txt"
printf 'SG Substance Library v%s (built %s)\n' "$VERSION" "$STAMP" > "$STAGE/$NAME/VERSION.txt"
( cd "$STAGE/$NAME" && shasum -a 256 *.sbs > CHECKSUMS.txt 2>/dev/null || sha256sum *.sbs > CHECKSUMS.txt )

make_zip() {
  command -v zip >/dev/null || { echo "zip not found" >&2; return 1; }
  ARCHIVE="$OUT_ABS/$NAME.zip"; rm -f "$ARCHIVE"
  ( cd "$STAGE" && zip -qr "$ARCHIVE" "$NAME" )
  echo "Created $ARCHIVE"
}
make_7z() {
  SEVENZ="$(command -v 7zz || command -v 7z || command -v 7za || true)"
  [ -n "$SEVENZ" ] || { echo "7-Zip not found (macOS: brew install sevenzip)" >&2; return 1; }
  ARCHIVE="$OUT_ABS/$NAME.7z"; rm -f "$ARCHIVE"
  ( cd "$STAGE" && "$SEVENZ" a -t7z -mx=9 -bso0 -bsp0 "$ARCHIVE" "$NAME" )
  echo "Created $ARCHIVE"
}
make_tar() {
  ARCHIVE="$OUT_ABS/$NAME.tar.gz"
  tar -czf "$ARCHIVE" -C "$STAGE" "$NAME"
  echo "Created $ARCHIVE"
}

case "$FORMAT" in
  zip) make_zip ;;
  7z)  make_7z ;;
  tar) make_tar ;;
  all) make_zip; make_7z ;;
  *)   echo "Unknown format '$FORMAT' (use zip, 7z, tar or all)" >&2; exit 1 ;;
esac

echo "Packaged ${#FILES[@]} files:"
printf '  %s\n' "${FILES[@]}"
