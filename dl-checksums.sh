#!/usr/bin/env sh
set -eu
MIRROR=https://github.com/kubeshark/kubeshark/releases/download

DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT

dl()
{
    local ver="$1"
    local os="$2"
    local arch="$3"
    local platform="${os}_${arch}"
    # https://github.com/kubeshark/kubeshark/releases/download/v52.3.68/kubeshark_darwin_amd64.sha256
    local url="${MIRROR}/v${ver}/kubeshark_${platform}.sha256"
    local lsum="${DIR}/kubeshark_${ver}_${platform}.sha256"
    local sum
    curl -fsSL --proto '=https' --tlsv1.2 -o "$lsum" "$url"
    # the .sha256 file holds "<hash>  <filename>"
    sum=$(awk 'NR == 1 {print $1}' "$lsum")
    if ! printf '%s' "$sum" | grep -Eqx '[0-9a-f]{64}'; then
        echo "ERROR: no valid sha256 at ${url} (got '${sum}')" >&2
        exit 1
    fi
    printf "    # %s\n" "$url"
    printf "    %s: sha256:%s\n" "$platform" "$sum"
}

dl_ver()
{
    local ver="$1"
    printf "  '%s':\n" "$ver"
    dl "$ver" darwin amd64
    dl "$ver" darwin arm64
    dl "$ver" linux amd64
    dl "$ver" linux arm64
}

for v in "${@:-53.6.0}"; do
    dl_ver "$v"
done
