#!/usr/bin/env bash
# Pins the Dockerfile to 9Router's newest stable version.
#
# 9Router publishes an image for every `vX.Y.Z` git tag but creates a GitHub
# Release only now and then, so this follows tags, not releases. Pre-release
# tags (`vX.Y.Z-rc.1`) are skipped, and the pin never moves backwards. The
# update workflow runs this once a day.
#
# Prints a markdown summary of the change; prints nothing if nothing changed.
set -euo pipefail

DOCKERFILE="$(dirname "$0")/../Dockerfile"
REPO=decolua/9router
IMAGE=decolua/9router

old="$(sed -n 's/^ARG NINEROUTER_VERSION=//p' "$DOCKERFILE")"
auth=()
[ -n "${GH_TOKEN:-}" ] && auth=(-H "Authorization: Bearer $GH_TOKEN")
new="$(curl -fsSL ${auth[@]+"${auth[@]}"} "https://api.github.com/repos/$REPO/tags?per_page=100" \
  | sed -n 's/^    "name": "v\([0-9]*\.[0-9]*\.[0-9]*\)",$/\1/p' | sort -V | tail -n1)"

[[ "$new" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "Could not read the latest tag of $REPO" >&2; exit 1; }
[ "$old" = "$new" ] && exit 0
[ "$(printf '%s\n%s\n' "$old" "$new" | sort -V | tail -n1)" = "$new" ] || exit 0
docker manifest inspect "$IMAGE:$new" >/dev/null || { echo "The image $IMAGE:$new does not exist yet" >&2; exit 1; }

sed -i.bak "s/^ARG NINEROUTER_VERSION=.*/ARG NINEROUTER_VERSION=$new/" "$DOCKERFILE" && rm -f "$DOCKERFILE.bak"
printf -- '- 9Router: `%s` → `%s` ([changes](https://github.com/%s/compare/v%s...v%s))\n' "$old" "$new" "$REPO" "$old" "$new"
