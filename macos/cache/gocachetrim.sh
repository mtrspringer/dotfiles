#!/bin/sh
# Trim the Go build cache to 5 days and 20 GiB.
# Go's own trim already deletes entries unused for 5 days and has no size cap.
set -eu

logdir="${HOME}/Library/Logs/dotfiles"
mkdir -p "$logdir"
exec >>"${logdir}/gocachetrim.log" 2>&1

echo "=== $(date -u +%Y-%m-%dT%H:%M:%SZ) ==="

if [ -x /opt/homebrew/bin/go ]; then
  GO=/opt/homebrew/bin/go
elif [ -x /usr/local/bin/go ]; then
  GO=/usr/local/bin/go
else
  echo "go not found" >&2
  exit 1
fi

root="${DOTFILES_HOME:-${HOME}/.dotfiles}"
exec "$GO" -C "${root}/tools" tool gocachetrim -max-age 5d -max-size 20G
