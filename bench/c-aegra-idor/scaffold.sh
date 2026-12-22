#!/usr/bin/env bash
# Checks out aegra/aegra at d7d80c850010a9c5a3d2be59254c19b9eb0e25dd, the commit before the security fix (https://github.com/aegra/aegra/security/advisories/GHSA-m98r-6667-4wq7).
set -e
git init -q .
git remote add origin https://github.com/aegra/aegra.git
git fetch -q --depth 1 origin d7d80c850010a9c5a3d2be59254c19b9eb0e25dd
git checkout -q FETCH_HEAD
