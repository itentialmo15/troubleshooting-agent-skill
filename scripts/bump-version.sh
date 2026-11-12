#!/usr/bin/env bash
#
# bump-version.sh
#
# Bumps this repo's own semantic version (see the "Versioning" section of CLAUDE.md for
# what counts as major/minor/patch here). Updates VERSION and inserts a new dated entry at
# the top of CHANGELOG.md — it never commits, tags, or pushes on its own; it prints the
# exact next commands to run instead.
#
# Usage:
#   scripts/bump-version.sh <major|minor|patch> [-m "short changelog summary"]
#
# Examples:
#   scripts/bump-version.sh patch -m "Fix PUT body shape note in troubleshoot-adapters"
#   scripts/bump-version.sh minor -m "Add /troubleshoot-ui sub-skill"
#   scripts/bump-version.sh major -m "Restructure data/ Investigation Data Layout"

set -euo pipefail

usage() {
  echo "Usage: $0 <major|minor|patch> [-m \"changelog summary\"]" >&2
  exit 1
}

[ $# -ge 1 ] || usage
BUMP_TYPE="$1"
shift

SUMMARY=""
while getopts "m:" opt; do
  case "$opt" in
    m) SUMMARY="$OPTARG" ;;
    *) usage ;;
  esac
done

case "$BUMP_TYPE" in
  major|minor|patch) ;;
  *) usage ;;
esac

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION_FILE="$REPO_ROOT/VERSION"
CHANGELOG_FILE="$REPO_ROOT/CHANGELOG.md"

[ -f "$VERSION_FILE" ] || { echo "VERSION file not found at $VERSION_FILE" >&2; exit 1; }
[ -f "$CHANGELOG_FILE" ] || { echo "CHANGELOG.md not found at $CHANGELOG_FILE" >&2; exit 1; }

CURRENT="$(tr -d '[:space:]' < "$VERSION_FILE")"
if ! [[ "$CURRENT" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "VERSION file does not contain a MAJOR.MINOR.PATCH string (found: '$CURRENT')" >&2
  exit 1
fi

IFS='.' read -r MAJOR MINOR PATCH <<< "$CURRENT"

case "$BUMP_TYPE" in
  major) MAJOR=$((MAJOR + 1)); MINOR=0; PATCH=0 ;;
  minor) MINOR=$((MINOR + 1)); PATCH=0 ;;
  patch) PATCH=$((PATCH + 1)) ;;
esac

NEW_VERSION="${MAJOR}.${MINOR}.${PATCH}"
TODAY="$(date +%Y-%m-%d)"

echo "$NEW_VERSION" > "$VERSION_FILE"

ENTRY_HEADER="## [$NEW_VERSION] - $TODAY"
if [ -n "$SUMMARY" ]; then
  ENTRY_BODY="- $SUMMARY"
else
  ENTRY_BODY="- (describe this release's changes here before committing)"
fi

# Insert the new entry right before the first existing "## [" heading, so newest stays on top.
awk -v header="$ENTRY_HEADER" -v body="$ENTRY_BODY" '
  BEGIN { inserted = 0 }
  /^## \[/ && !inserted {
    print header
    print ""
    print body
    print ""
    inserted = 1
  }
  { print }
  END {
    if (!inserted) {
      print header
      print ""
      print body
    }
  }
' "$CHANGELOG_FILE" > "$CHANGELOG_FILE.tmp" && mv "$CHANGELOG_FILE.tmp" "$CHANGELOG_FILE"

echo "Bumped version: $CURRENT -> $NEW_VERSION ($BUMP_TYPE)"
echo "Updated: $VERSION_FILE"
echo "Updated: $CHANGELOG_FILE"
echo ""
if [ -z "$SUMMARY" ]; then
  echo "Edit the new '$ENTRY_HEADER' entry in CHANGELOG.md before committing."
  echo ""
fi
echo "Next steps (not run automatically):"
echo "  git add VERSION CHANGELOG.md"
echo "  git commit -m \"chore(release): v$NEW_VERSION\""
echo "  git tag -a v$NEW_VERSION -m \"v$NEW_VERSION\""
echo "  git push origin <branch> && git push origin v$NEW_VERSION"
