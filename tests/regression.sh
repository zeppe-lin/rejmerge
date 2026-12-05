#!/bin/sh
# Exercise the configured script against a disposable root, as any user.
set -eu
rejmerge=$1
sharedstatedir=$2
version=$3
scenario=$4
base=$(mktemp -d)
trap 'rm -rf "$base"' EXIT
trap 'exit 1' HUP INT TERM
root="$base/root with spaces"
rejected="$root$sharedstatedir/pkg/rejected"
mkdir -p "$root/etc" "$rejected/etc"
export PAGER=cat
export LC_ALL=POSIX

run() {
	sh "$rejmerge" -c /dev/null -r "$root" "$@"
}

contains() {
	printf '%s\n' "$output" | grep -F -- "$1" >/dev/null || {
		printf 'Missing output: %s\n%s\n' "$1" "$output" >&2
		exit 1
	}
}

case $scenario in
version)
	[ "$(sh "$rejmerge" -v)" = "$version" ]
	output=$(sh "$rejmerge" -h)
	contains 'Usage: rejmerge'
	;;
diff)
	# Report real ownership and modes, without assuming the account's name.
	installed="$root/etc/example.conf"
	incoming="$rejected/etc/example.conf"
	printf '%s\n' '# Comment' 'x=1' > "$installed"
	printf '%s\n' '# Comment' 'x=2' > "$incoming"
	chmod 644 "$installed"
	chmod 600 "$incoming"
	output=$(run -n)
	contains "Access permissions $installed"
	contains "$(stat -c '%A  %U %G  %n' "$installed")"
	contains "$(stat -c '%A  %U %G  %n' "$incoming")"
	contains '-x=1'
	contains '+x=2'
	[ "$(cat "$installed")" = "$(printf '%s\n' '# Comment' 'x=1')" ]
	[ "$(cat "$incoming")" = "$(printf '%s\n' '# Comment' 'x=2')" ]
	[ "$(stat -c %a "$installed")" = 644 ]
	[ "$(stat -c %a "$incoming")" = 600 ]
	;;
dry-run)
	# Identical regular files and empty directories are not removed in a dry run.
	printf '%s\n' identical > "$root/etc/same"
	cp -p "$root/etc/same" "$rejected/etc/same"
	mkdir -p "$rejected/empty/nested"
	output=$(run -n)
	[ -f "$rejected/etc/same" ]
	[ -d "$rejected/empty/nested" ]
	[ "$(cat "$root/etc/same")" = identical ]
	if [ "$(id -u)" = 0 ]; then
		# The corresponding ordinary operation still performs cleanup.
		run >/dev/null
		[ ! -e "$rejected/etc/same" ]
		[ ! -e "$rejected/empty" ]
		[ -d "$rejected" ]
	fi
	;;
orphans)
	# An obsolete rejected object may be the only copy.
	printf '%s\n' 'local configuration' > "$rejected/etc/old config"
	ln -s /absent-target "$rejected/etc/obsolete-link"
	output=$(run -n)
	contains "Preserving $rejected/etc/old config"
	contains "Preserving $rejected/etc/obsolete-link"
	[ "$(cat "$rejected/etc/old config")" = 'local configuration' ]
	[ "$(readlink "$rejected/etc/obsolete-link")" = /absent-target ]
	if [ "$(id -u)" = 0 ]; then
		output=$(run)
		contains "Preserving $rejected/etc/old config"
		[ "$(cat "$rejected/etc/old config")" = 'local configuration' ]
		[ "$(readlink "$rejected/etc/obsolete-link")" = /absent-target ]
	fi
	;;
symlinks)
	# Dangling links are objects, not absent counterparts. Links to
	# regular files must not be compared as regular file contents.
	ln -s /absent-one "$root/etc/dangling"
	ln -s /absent-two "$rejected/etc/dangling"
	printf '%s\n' identical > "$root/etc/target"
	ln -s "$root/etc/target" "$root/etc/link"
	ln -s "$root/etc/target" "$rejected/etc/link"
	output=$(run -n)
	contains "=======> $root/etc/dangling"
	contains "=======> $root/etc/link"
	if printf '%s\n' "$output" | grep -F 'Preserving ' >/dev/null; then
		echo 'installed symlink classified as absent' >&2
		exit 1
	fi
	[ "$(readlink "$rejected/etc/dangling")" = /absent-two ]
	[ "$(readlink "$rejected/etc/link")" = "$root/etc/target" ]
	;;
empty)
	output=$(run -n)
	contains 'Nothing to merge'
	[ -d "$rejected/etc" ]
	;;
*)
	echo "unknown scenario: $scenario" >&2
	exit 2
	;;
esac
