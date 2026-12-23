#!/bin/sh
# Xcode Cloud runs this after it clones the repository.
# It does the setup that GitHub Actions and Fastlane do for the browser build.
# It changes only Xcode Cloud's temporary copy.
set -e

if [ "$CI_XCODE_CLOUD" != "TRUE" ]; then
    echo "error: this script changes files in the repository and only runs in Xcode Cloud"
    exit 1
fi

for name in CI_PRIMARY_REPOSITORY_PATH CI_TEAM_ID CI_BUILD_NUMBER; do
    eval "value=\${$name}"
    if [ -z "$value" ]; then
        echo "error: Xcode Cloud did not set $name"
        exit 1
    fi
done
cd "$CI_PRIMARY_REPOSITORY_PATH"

# Xcode Cloud may check out a commit without its branch. Loop shows the branch in
# Settings and uses it to warn about development builds, so put it back.
if [ -n "$CI_BRANCH" ]; then
    git checkout -B "$CI_BRANCH"
fi

git submodule update --init --recursive

# Apply customizations saved in patches/, as "Customize Loop" does in build_loop.yml.
# A patch that does not apply stops the build.
if ls ./patches/* > /dev/null 2>&1; then
    git apply ./patches/* --allow-empty -v --whitespace=fix
fi

# Team for signing. The bundle identifiers are built from it.
printf '\nLOOP_DEVELOPMENT_TEAM = %s\n' "$CI_TEAM_ID" >> LoopConfigOverride.xcconfig

# Use Xcode Cloud's build number in the app, the watch app and the extensions.
printf '\nCURRENT_PROJECT_VERSION = %s\n' "$CI_BUILD_NUMBER" >> VersionOverride.xcconfig

# Loop reads its expiration date from the signing profile during the build. Xcode
# Cloud signs after the build, so there is no profile to read, and without a date
# Loop never warns that it is about to expire. TestFlight builds last 90 days.
expiration=$(date -u -v+90d +"%Y-%m-%dT%H:%M:%SZ")
plutil -replace com-loopkit-Loop-profile-expiration -date "$expiration" Loop/Loop/BuildDetails.plist

echo "Ready to build: team $CI_TEAM_ID, build $CI_BUILD_NUMBER, expires $expiration"
