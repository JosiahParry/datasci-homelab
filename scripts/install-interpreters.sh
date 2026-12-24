#!/usr/bin/env bash
set -euo pipefail

# Wrapped in main() so a truncated download runs nothing.
main() {
  if [ "$(id -u)" -eq 0 ]; then
    echo "Run as your normal user, not with sudo." >&2
    exit 1
  fi

  echo "==> rig"
  curl -LsSf https://rig.r-lib.org/install.sh | sh

  echo "==> uv"
  curl -LsSf https://astral.sh/uv/install.sh | sh

  echo "==> juliaup"
  curl -fsSL https://install.julialang.org | sh -s -- --yes

  echo "==> ricochet"
  local version arch deb tmp
  version=$(curl -fsSL https://ricochet.rs/releases.json |
    grep -o '"latest": *"[^"]*"' | grep -o 'v[0-9.]*')
  version=${version#v}
  arch=$(dpkg --print-architecture)
  deb="ricochet-server_${version}-1_${arch}.deb"
  tmp=$(mktemp -d)
  chmod 755 "$tmp" # lets apt's _apt user read the .deb
  curl -fL -o "$tmp/$deb" \
    "https://dl.ricochet.rs/ricochet-server/${version}/${deb}"
  sudo apt-get install -y "$tmp/$deb"
  rm -rf "$tmp"

  echo "🎉 Done ✔️ To refresh your PATH run: exec bash -l"
}

main "$@"
