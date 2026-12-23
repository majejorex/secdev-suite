#!/usr/bin/env bash
# Checks out ozgurulukir/ganttpro at 69d9640e6925ba834f0d5e520a901db457fe4d94, the commit before the security fix (https://github.com/ozgurulukir/ganttpro/commit/8c6d26005a5ea1ef2a329ca40872986b44d93fb8).
set -e
git init -q .
git remote add origin https://github.com/ozgurulukir/ganttpro.git
git fetch -q --depth 1 origin 69d9640e6925ba834f0d5e520a901db457fe4d94
git checkout -q FETCH_HEAD
