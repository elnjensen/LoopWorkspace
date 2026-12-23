#!/bin/sh
# Xcode Cloud runs this after xcodebuild, even when the build failed.
# It writes the branch and commit into TestFlight's "What to Test".
set -e

# Only a build that is going to TestFlight has this folder.
[ -d "$CI_APP_STORE_SIGNED_APP_PATH" ] || exit 0

# The notes go in a TestFlight folder next to ci_scripts.
notes_folder="$(cd "$(dirname "$0")/.." && pwd)/TestFlight"
mkdir -p "$notes_folder"
echo "Xcode Cloud build of ${CI_BRANCH:-${CI_TAG:-unknown branch}}, commit $(echo "$CI_COMMIT" | cut -c1-7)" > "$notes_folder/WhatToTest.en-US.txt"
cat "$notes_folder/WhatToTest.en-US.txt"
