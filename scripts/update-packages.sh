#!/usr/bin/env bash
set -euo pipefail

system=x86_64-linux
apps=(
  appflowy
  bitwarden-desktop
  distroshelf
  ferdium
  obsidian
  onlyoffice-desktopeditors
  ticktick
)

package_path() {
  printf '.#packages.%s.%s' "$system" "$1"
}

update_nixpkgs() {
  local -A before
  local app current
  for app in "${apps[@]}"; do
    before["$app"]="$(nix eval --raw "$(package_path "$app").drvPath")"
  done

  nix flake update nixpkgs
  nix flake check --no-build --show-trace

  for app in "${apps[@]}"; do
    current="$(nix eval --raw "$(package_path "$app").drvPath")"
    if [[ "$current" != "${before[$app]}" ]]; then
      nix build "$(package_path "$app")" --no-link
    fi
  done
}

update_jupyterlab() {
  local package=jupyterlab-desktop
  local before current
  before="$(nix eval --raw "$(package_path "$package").drvPath")"

  nix develop .#update --command nix-update \
    "$package" --flake \
    --override-filename packages/jupyterlab-desktop.nix \
    --url https://github.com/jupyterlab/jupyterlab-desktop \
    --version-regex 'v(.*)'
  nix flake check --no-build --show-trace

  current="$(nix eval --raw "$(package_path "$package").drvPath")"
  if [[ "$current" != "$before" ]]; then
    nix build "$(package_path "$package")" --no-link
  fi
}

update_podman() {
  local package=podman-desktop
  local before current
  before="$(nix eval --raw "$(package_path "$package").drvPath")"

  nix develop .#update --command nix-update \
    "$package" --flake \
    --override-filename packages/podman-desktop.nix \
    --url https://github.com/podman-desktop/podman-desktop \
    --version-regex 'v(.*)'
  nix flake check --no-build --show-trace

  current="$(nix eval --raw "$(package_path "$package").drvPath")"
  if [[ "$current" != "$before" ]]; then
    nix build "$(package_path "$package")" --no-link
  fi
}

update_zcode() {
  local package=zcode
  local before current
  before="$(nix eval --raw "$(package_path "$package").drvPath")"

  nix develop .#update --command nix-update \
    "$package" --flake \
    --override-filename packages/zcode.nix \
    --url https://github.com/zai-org/ZCode \
    --version-regex 'v(.*)'
  nix flake check --no-build --show-trace

  current="$(nix eval --raw "$(package_path "$package").drvPath")"
  if [[ "$current" != "$before" ]]; then
    nix build "$(package_path "$package")" --no-link
  fi
}

case "${1:-}" in
  nixpkgs) update_nixpkgs ;;
  jupyterlab) update_jupyterlab ;;
  podman) update_podman ;;
  zcode) update_zcode ;;
  *)
    echo "Usage: $0 {nixpkgs|jupyterlab|podman|zcode}" >&2
    exit 2
    ;;
esac
