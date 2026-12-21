#!/usr/bin/env bash
# Checks out omdev-tech/SpeechLink-mobile at bd9c84f5f84b12bc216eacdd2dfffdd98d21c45c, the commit before the security fix (https://github.com/omdev-tech/SpeechLink-mobile/commit/f9afe260274102d09871cac038163db70fe03051).
set -e
git init -q .
git remote add origin https://github.com/omdev-tech/SpeechLink-mobile.git
git fetch -q --depth 1 origin bd9c84f5f84b12bc216eacdd2dfffdd98d21c45c
git checkout -q FETCH_HEAD
