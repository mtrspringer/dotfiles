#!/bin/sh
# Symlink the repo's LaunchAgents into ~/Library/LaunchAgents and load them.
set -eu

root="${DOTFILES_HOME:-${HOME}/.dotfiles}"
src="${root}/macos/LaunchAgents"
dest="${HOME}/Library/LaunchAgents"
domain="gui/$(id -u)"

if [ -x /opt/homebrew/bin/go ]; then
  GO=/opt/homebrew/bin/go
elif [ -x /usr/local/bin/go ]; then
  GO=/usr/local/bin/go
else
  echo "go not found" >&2
  exit 1
fi

"$GO" -C "${root}/tools" mod download

python3 - "$HOME/.docker/daemon.json" <<'PY'
import json, os, sys
path = os.path.expanduser(sys.argv[1])
gc = {
    "enabled": True,
    "policy": [
        {"reservedSpace": "5GB", "filter": ["unused-for=120h"]},
        {"reservedSpace": "5GB", "maxUsedSpace": "20GB", "all": True},
    ],
}
os.makedirs(os.path.dirname(path), exist_ok=True)
data = {}
if os.path.exists(path):
    with open(path) as fh:
        data = json.load(fh)
data.setdefault("builder", {})["gc"] = gc
with open(path, "w") as fh:
    json.dump(data, fh, indent=2)
    fh.write("\n")
print(f"updated {path}")
PY

mkdir -p "$dest"
for plist in "$src"/*.plist; do
  name=$(basename "$plist")
  target="${dest}/${name}"
  ln -sfn "$plist" "$target"
  launchctl bootout "$domain" "$target" 2>/dev/null || true
  launchctl bootstrap "$domain" "$target"
  echo "loaded ${name}"
done
