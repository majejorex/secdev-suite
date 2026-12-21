#!/usr/bin/env bash
# Checks out alerta/alerta at 71c098d8bb8091e76edaefeef4662eb77c753ce7, the commit before the security fix (https://github.com/alerta/alerta/security/advisories/GHSA-8prr-286p-4w7j).
set -e
git init -q .
git remote add origin https://github.com/alerta/alerta.git
git fetch -q --depth 1 origin 71c098d8bb8091e76edaefeef4662eb77c753ce7
git checkout -q FETCH_HEAD
