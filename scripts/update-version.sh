
#!/usr/bin/env bash
set -euo pipefail

MODE="${1:?Usage: update-version.sh increment|release|hotfix}"

VERSION_FILE="version.json"

get_version() {
  jq -er '.version' "$VERSION_FILE"
}

validate_version() {
  if [[ ! "$1" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    echo "::error::Invalid version format: $1"
    exit 1
  fi
}

CURRENT_VERSION=$(get_version)
validate_version "$CURRENT_VERSION"

IFS='.' read -r A B C D <<< "$CURRENT_VERSION"

case "$MODE" in
  increment)
    D=$((10#$D + 1))
    ;;

  release)
    B=$((10#$B + 1))
    C=0
    D=0
    ;;

  hotfix)
    C=$((10#$C + 1))
    D=0
    ;;

  *)
    echo "::error::Unknown operation: $MODE"
    exit 1
    ;;
esac

NEW_VERSION="$A.$B.$C.$D"

jq --arg version "$NEW_VERSION" \
  '.version = $version' \
  "$VERSION_FILE" > version.tmp

mv version.tmp "$VERSION_FILE"

echo "Version updated: $CURRENT_VERSION -> $NEW_VERSION"
