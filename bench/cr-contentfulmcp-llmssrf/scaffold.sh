#!/usr/bin/env bash
# Checks out contentful/contentful-mcp-server at 6e0038494a09c435f6a0a9a76fde2dc077f18b18, the commit before the security fix (https://github.com/contentful/contentful-mcp-server/security/advisories/GHSA-2xhg-73j7-rrgx).
set -e
git init -q .
git remote add origin https://github.com/contentful/contentful-mcp-server.git
git fetch -q --depth 1 origin 6e0038494a09c435f6a0a9a76fde2dc077f18b18
git checkout -q FETCH_HEAD
