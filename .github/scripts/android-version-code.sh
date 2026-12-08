#!/usr/bin/env bash
# Prints the Android versionCode for a build: whole minutes since
# 2026-01-01T00:00Z.
#
# Release builds (release-please.yml) and test builds (android-release-apk.yml)
# install over each other on the same phone, and Android refuses to install a
# lower versionCode over a higher one. Each workflow's own run counter moves
# independently, so a later release could carry a lower code than an earlier
# test build and fail to install. A clock shared by both keeps every later
# build installable over every earlier one. It stays far below Android's
# 2,100,000,000 cap and above the run counters used before (at most 68).
set -euo pipefail

epoch=1767225600
echo $(( ($(date -u +%s) - epoch) / 60 ))
