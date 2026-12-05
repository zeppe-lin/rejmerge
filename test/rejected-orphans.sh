#!/bin/sh
# A rejected object without an installed counterpart may be the only copy.
set -eu
rejmerge=$1
base=$(mktemp -d)
trap 'rm -rf "$base"' EXIT
trap 'exit 1' HUP INT TERM
root="$base/root with spaces"
rejected="$root/var/lib/pkg/rejected/etc"
mkdir -p "$rejected" "$root/etc"
printf '%s\n' 'local configuration' > "$rejected/old config"
ln -s /absent-target "$rejected/obsolete-link"

check_preservation() {
	output=$(sh "$rejmerge" -c /dev/null -r "$root" "$@")
	printf '%s\n' "$output" | grep -F "Preserving $rejected/old config" >/dev/null
	printf '%s\n' "$output" | grep -F "Preserving $rejected/obsolete-link" >/dev/null
	[ "$(cat "$rejected/old config")" = 'local configuration' ]
	[ "$(readlink "$rejected/obsolete-link")" = /absent-target ]
}

check_preservation -n
if [ "$(id -u)" = 0 ]; then
	check_preservation
fi

# A dangling installed symlink must reach ordinary comparison instead of
# being classified as an absent counterpart. Dry-run avoids interaction.
ln -s /another-absent-target "$root/etc/obsolete-link"
output=$(PAGER=cat sh "$rejmerge" -c /dev/null -r "$root" -n)
if printf '%s\n' "$output" | grep -F "Preserving $rejected/obsolete-link" >/dev/null; then
	echo 'dangling installed link classified as absent' >&2
	exit 1
fi
[ "$(readlink "$rejected/obsolete-link")" = /absent-target ]
echo 'PASS: orphan rejected objects preserved'
