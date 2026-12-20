#!/usr/bin/env bash
# Builds the release archive of one target: darkest-vita-savefile-<platform>.tar.gz (.zip for Windows), flat (no
# directory), with the executable (mode 0755), README.md and LICENSE. The same bytes for the same commit: owners, order
# and times are fixed. Next to it, its SBOM, <archive>.spdx.json (SPDX 2.3 JSON, by Syft, from the list of crates
# cargo-auditable embeds in the binary; it has a timestamp, so it differs from run to run).
#
#   scripts/archive.sh <target> <binary> <output dir>
set -euo pipefail

if [[ $# -ne 3 ]]; then
  echo "usage: $0 <target> <binary> <output dir>" >&2
  exit 2
fi
target=$1 binary=$2 out=$3
case "${target}" in
  x86_64-unknown-linux-musl) platform=x86_64-linux-musl ext=tar.gz exe= ;;
  x86_64-pc-windows-msvc) platform=x86_64-windows-msvc ext=zip exe=.exe ;;
  x86_64-apple-darwin | aarch64-apple-darwin) platform=${target} ext=tar.gz exe= ;;
  *) echo "unknown target: ${target}" >&2 && exit 2 ;;
esac

binary=$(realpath "${binary}")
mkdir -p "${out}"
out=$(realpath "${out}")
cd "$(dirname "$0")/.."
name="darkest-vita-savefile-${platform}"
dir="target/archive/${name}"
rm -rf "${dir}"
mkdir -p "${dir}"
install -m 0755 "${binary}" "${dir}/darkest-vita-savefile${exe}"
install -m 0644 README.md LICENSE "${dir}/"
mtime=$(git log -1 --format=%ct 2>/dev/null || echo 0)
files=()
mapfile -t files < <(cd "${dir}" && ls)
archive="${out}/${name}.${ext}"
rm -f "${archive}"
if [[ ${ext} == zip ]]; then
  touch -d "@${mtime}" "${dir}"/*
  (cd "${dir}" && TZ=UTC zip -q -X "${archive}" "${files[@]}")
else
  tar --owner=0 --group=0 --numeric-owner --sort=name --mtime="@${mtime}" -C "${dir}" -cf - "${files[@]}" \
    | gzip -9n >"${archive}"
fi
sbom="${archive}.spdx.json"
SYFT_CHECK_FOR_APP_UPDATE=false syft scan -q "${archive}" -o "spdx-json=${sbom}"
jq -e 'any(.packages[]; .name == "darkest-vita-savefile") and any(.packages[]; .name == "clap")' "${sbom}" >/dev/null \
  || { echo "${sbom} doesn't list the crates of the binary" >&2; exit 1; }
echo "${archive}"
