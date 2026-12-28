#!/usr/bin/env bash
# Fetch KazeSU and NoMount. KazeSU is pinned: patches/kazesu/*.patch only applies to this commit.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
KAZESU_COMMIT=6b9209f5d76b38c5f91ac28fa151c9736ec0da09
# No --depth: KazeSU counts commits for its version code.
[ -e KazeSU/.git ] || git clone https://github.com/KazeSU/KazeSU KazeSU
git -C KazeSU fetch -q origin
git -C KazeSU checkout -q -f "$KAZESU_COMMIT"
git -C KazeSU clean -qfdx
for p in patches/kazesu/*.patch; do git -C KazeSU apply --whitespace=nowarn "../$p"; done

# NoMount, pinned so builds stay reproducible.
NOMOUNT_COMMIT=cd1cc931bafe07aafa42a5836fcaef0175a9d05a
[ -e NoMount/.git ] || git clone https://github.com/maxsteeel/nomount NoMount
git -C NoMount fetch -q origin
git -C NoMount checkout -q -f "$NOMOUNT_COMMIT"
test -d NoMount/kernel/src
