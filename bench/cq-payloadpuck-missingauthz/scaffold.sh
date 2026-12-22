#!/usr/bin/env bash
# Checks out delmaredigital/payload-puck at 7abe44499cf11c4d007e686a4c8cc7ed35cbf0e4, the commit before the security fix (https://github.com/delmaredigital/payload-puck/security/advisories/GHSA-65w6-pf7x-5g85).
set -e
git init -q .
git remote add origin https://github.com/delmaredigital/payload-puck.git
git fetch -q --depth 1 origin 7abe44499cf11c4d007e686a4c8cc7ed35cbf0e4
git checkout -q FETCH_HEAD
