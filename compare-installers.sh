#!/usr/bin/env sh
set -eu

clean_all() {
  rm -rf node_modules packages/*/node_modules aube-lock.yaml bun.lock pnpm-lock.yaml pnpm-workspace.yaml
}

write_pnpm_workspace() {
  cat >pnpm-workspace.yaml <<'EOF'
packages:
  - packages/*
EOF
}

run_aube() {
  if command -v aube >/dev/null 2>&1; then
    aube "$@"
  else
    mise exec -- aube "$@"
  fi
}

run_bun() {
  if command -v bun >/dev/null 2>&1; then
    bun "$@"
  else
    mise exec -- bun "$@"
  fi
}

run_pnpm() {
  if command -v pnpm >/dev/null 2>&1; then
    pnpm "$@"
  else
    mise exec -- pnpm "$@"
  fi
}

inspect() {
  set +e
  node packages/z-app/inspect-links.cjs
  status=$?
  set -e
  echo "inspect exit: $status"
}

echo "== aube =="
clean_all
run_aube install
inspect

echo
echo "== bun =="
clean_all
run_bun install
inspect

echo
echo "== pnpm =="
clean_all
write_pnpm_workspace
run_pnpm install --config.package-manager-strict=false
inspect
