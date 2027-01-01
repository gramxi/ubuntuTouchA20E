#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
manifest="$root/sources.json"
sources_dir="${SOURCES_DIR:-$root/.sources}"

fetch_source() {
  local name="$1"
  local repository branch commit destination
  repository="$(jq -r ".$name.repository" "$manifest")"
  branch="$(jq -r ".$name.branch" "$manifest")"
  commit="$(jq -r ".$name.commit" "$manifest")"
  destination="$sources_dir/$name"

  if [ ! -d "$destination/.git" ]; then
    rm -rf "$destination"
    git init -q "$destination"
    git -C "$destination" remote add origin "$repository"
  fi

  if ! git -C "$destination" cat-file -e "$commit^{commit}" 2>/dev/null; then
    git -C "$destination" fetch --depth 1 origin "$commit" || git -C "$destination" fetch --depth 1 origin "$branch"
  fi
  git -C "$destination" checkout --detach "$commit"
}

mkdir -p "$sources_dir"
fetch_source kernel
fetch_source device_tree
fetch_source toolchain
fetch_source system_core
fetch_source vendor_lineage
