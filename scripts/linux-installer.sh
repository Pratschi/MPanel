#!/usr/bin/env bash

set -euo pipefail

die() {
    printf 'Error: %s\n' "$*" >&2
    exit 1
}

[[ "$(uname -s)" == "Linux" ]] || die "This installer supports Linux only."
case "$(uname -m)" in
    x86_64|amd64) ;;
    *) die "MPanel releases are currently available for x86_64 only." ;;
esac

[[ "${EUID:-$(id -u)}" -eq 0 ]] || die "Run this installer as root, for example with sudo."
command -v curl >/dev/null 2>&1 || die "curl is required."

if ! command -v php >/dev/null 2>&1; then
    if command -v apt-get >/dev/null 2>&1; then
        apt-get update
        apt-get install -y php-cli
    else
        die "PHP CLI is required. Install it with your distribution's package manager and rerun this installer."
    fi
fi

release_json="$(curl --fail --location --silent --show-error --retry 3 \
    https://api.github.com/repos/Pratschi/MPanel/releases/latest)"
tag="$(sed -nE '/"tag_name":[[:space:]]*"/{s/^[[:space:]]*"tag_name":[[:space:]]*"([^"]+)".*/\1/p;q;}' <<< "$release_json")"
[[ "$tag" =~ ^v?([0-9][A-Za-z0-9.+:~-]*)$ ]] || die "Could not determine a valid latest release tag."
version="${tag#v}"

temporary_dir="$(mktemp -d)"
trap 'rm -rf -- "$temporary_dir"' EXIT

binary="$temporary_dir/mpanel"
download_url="https://github.com/Pratschi/MPanel/releases/download/${tag}/mpanel-${version}-linux-x86_64"
curl --fail --location --silent --show-error --retry 3 \
    "$download_url" --output "$binary"

version_output="$("$binary" --version)"
[[ "$version_output" == "MPanel v${version}" ]] \
    || die "Downloaded binary version does not match release tag ${tag}."

install -D -m 0755 "$binary" /usr/local/bin/mpanel
printf 'Installed MPanel %s at /usr/local/bin/mpanel\n' "$version"
