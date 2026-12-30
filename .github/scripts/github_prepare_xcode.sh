#!/bin/bash -eux

# coreutils is not installed yet, so there is no `timeout`.
limit() { perl -e 'alarm shift; exec @ARGV' "$@"; }

BASE_XCODE_PATH=/Applications/Xcode_26.5.app
TARGET_XCODE_PATH=/Applications/Xcode_26.app

REAL_XCODE_PATH="$(readlink -f "$BASE_XCODE_PATH")"

# Cleanup any other Xcode versions
sudo mv "$REAL_XCODE_PATH" /Applications/tmp_Xcode_26.app
sudo rm -rf /Applications/Xcode*
sudo mv /Applications/tmp_Xcode_26.app "$TARGET_XCODE_PATH"

# Switch to target Xcode and clean simulators
sudo xcode-select --switch "$TARGET_XCODE_PATH"
# This only frees disk space, and can hang on Intel runners.
limit 120 sudo xcrun simctl delete all || echo "simctl did not finish, continuing"

# Make sure metal toolchain is installed
limit 600 xcodebuild -downloadComponent MetalToolchain \
  || limit 600 xcodebuild -downloadComponent MetalToolchain
