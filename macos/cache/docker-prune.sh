#!/bin/sh
# Remove unused Docker images, stopped containers, networks, and build cache
# created more than 5 days ago. Volumes are left in place.
set -eu

logdir="${HOME}/Library/Logs/dotfiles"
mkdir -p "$logdir"
exec >>"${logdir}/docker-prune.log" 2>&1

echo "=== $(date -u +%Y-%m-%dT%H:%M:%SZ) ==="

if [ -x /usr/local/bin/docker ]; then
  DOCKER=/usr/local/bin/docker
elif [ -x /opt/homebrew/bin/docker ]; then
  DOCKER=/opt/homebrew/bin/docker
elif [ -x "${HOME}/.docker/bin/docker" ]; then
  DOCKER="${HOME}/.docker/bin/docker"
else
  echo "docker not found" >&2
  exit 1
fi

if ! "$DOCKER" info >/dev/null 2>&1; then
  echo "docker daemon is not running; skipping"
  exit 0
fi

# -f: launchd has no terminal to answer the confirmation prompt.
# --volumes is omitted so local test data in volumes is kept.
exec "$DOCKER" system prune -af --filter until=120h
