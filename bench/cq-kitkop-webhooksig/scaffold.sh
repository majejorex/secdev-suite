#!/usr/bin/env bash
# Checks out hadimughny7/kitkop-web-app at 5e4b12789a8a34a5d4be0d9082ef445c5cb2574a, the commit before the security fix (https://github.com/hadimughny7/kitkop-web-app/commit/ef75ae696929855c2dd1194eea6adb791d5a7531).
set -e
git init -q .
git remote add origin https://github.com/hadimughny7/kitkop-web-app.git
git fetch -q --depth 1 origin 5e4b12789a8a34a5d4be0d9082ef445c5cb2574a
git checkout -q FETCH_HEAD
