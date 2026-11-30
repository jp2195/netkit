#!/usr/bin/env bash
# The Go version is written in one place: go.mod's `toolchain goX.Y.Z` line.
# Everything that builds Go reads it from there, so a Go bump (Renovate's
# included) is a one-line change that nothing else can drift from:
#
#   - workflows: actions/setup-go with `go-version-file: go.mod`, which
#     installs exactly the toolchain line's version.
#
# This script fails if that stops being true: a hard-coded `go-version:`
# in a workflow, or a setup-go step without go-version-file: go.mod.
# netkit ships no images, so unlike Vantage's copy it checks no Dockerfiles.
#
# Text only, no network. Usage: scripts/check-go-versions.sh (exit 1 = drift)
set -euo pipefail

cd "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"

bad=0
fail() { printf '  FAIL  %s\n' "$1"; bad=1; }
pass() { printf '  ok    %s\n' "$1"; }

tc=$(awk '$1 == "toolchain" { print $2 }' go.mod)
if [ -z "$tc" ]; then
  fail "go.mod has no toolchain line; the workflows read the Go version from it"
else
  pass "go.mod toolchain $tc"
fi

# Workflows: every setup-go step reads go.mod, none hard-codes a version.
for wf in .github/workflows/*.yml .github/workflows/*.yaml; do
  [ -f "$wf" ] || continue
  while IFS=: read -r line _; do
    fail "$wf:$line hard-codes go-version; use go-version-file: go.mod"
  done < <(grep -nE '^[[:space:]]*go-version:' "$wf" || true)
  uses=$(grep -cE 'uses:[[:space:]]*actions/setup-go@' "$wf" || true)
  [ "$uses" = 0 ] && continue
  reads=$(grep -cE '^[[:space:]]*go-version-file:[[:space:]]*["'\'']?go\.mod["'\'']?[[:space:]]*$' "$wf" || true)
  if [ "$reads" -lt "$uses" ]; then
    fail "$wf: $uses setup-go step(s), only $reads with go-version-file: go.mod"
  else
    pass "$wf: $uses setup-go step(s) read go.mod"
  fi
done

if [ "$bad" != 0 ]; then
  cat >&2 <<'EOF'

The Go version must come only from go.mod's toolchain line.
- Workflows: actions/setup-go with `go-version-file: go.mod`, no `go-version:`.
EOF
  exit 1
fi
echo "The Go version comes only from go.mod ($tc)."
