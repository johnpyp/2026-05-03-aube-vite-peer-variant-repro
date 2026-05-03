#!/usr/bin/env sh
set -eu

run_aube() {
  if command -v aube >/dev/null 2>&1; then
    aube "$@"
  else
    mise exec -- aube "$@"
  fi
}

run_aube purge --lockfile
rm -f bun.lock pnpm-lock.yaml pnpm-workspace.yaml
run_aube install
run_aube -F z-app run inspect
