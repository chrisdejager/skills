#!/usr/bin/env bash
# Releases main to every project: checks the skills, shows what is new, moves the stable branch to main and
# updates the skills installed on this machine. Stops before changing anything when main is not ready.

set -euo pipefail
cd "$(dirname "$0")"

stop() { echo "release: $*" >&2; exit 1; }

[ "$(git branch --show-current)" = main ] || stop "not on main"
[ -z "$(git status --porcelain)" ] || stop "there are uncommitted changes"
git fetch --quiet origin
[ "$(git rev-parse HEAD)" = "$(git rev-parse origin/main)" ] || stop "main differs from GitHub: pull or push first"
[ "$(git rev-parse HEAD)" != "$(git rev-parse origin/stable)" ] || { echo "release: stable is already at main"; exit 0; }
./check.sh || stop "the check failed"

echo "New in this release:"
git log --first-parent --format='  %h %s' origin/stable..main
git push --quiet origin main:stable
./install.sh
echo "release: stable is now at $(git rev-parse --short HEAD)"
