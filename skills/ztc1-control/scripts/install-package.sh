#!/bin/sh
# SPDX-License-Identifier: MIT
set -eu

usage() {
	cat <<'EOF'
Usage: install-package.sh user@router ./luci-app-ztc1control_*.ipk
       install-package.sh user@router ./luci-app-ztc1control-*.apk

The file format must match the target system (ipk for opkg, apk for apk).
SSH keys/agent are expected; this script never stores passwords.
EOF
}

[ "$#" -eq 2 ] || {
	usage >&2
	exit 1
}

host="$1"
pkg="$2"

[ -f "$pkg" ] || {
	echo "package not found: $pkg" >&2
	exit 1
}

base=$(basename "$pkg")
ext=${base##*.}

case "$base" in
	*[!A-Za-z0-9._-]*)
		echo "unsafe package filename: $base" >&2
		exit 1
		;;
esac

case "$ext" in
	ipk|apk)
		;;
	*)
		echo "package must be .ipk or .apk: $base" >&2
		exit 1
		;;
esac

remote="/tmp/$base"

scp "$pkg" "$host:$remote"

ssh "$host" "set -e
	if [ ! -f '$remote' ]; then
		echo 'upload failed: $remote' >&2
		exit 1
	fi

	if [ '$ext' = 'apk' ]; then
		command -v apk >/dev/null 2>&1 || {
			echo 'this system has no apk; use an ipk package' >&2
			exit 1
		}
		apk add --allow-untrusted '$remote'
	else
		command -v opkg >/dev/null 2>&1 || {
			echo 'this system has no opkg; use an apk package' >&2
			exit 1
		}
		opkg install '$remote'
	fi

	/etc/init.d/ztc1control enable 2>/dev/null || true
	/etc/init.d/ztc1control restart
	sleep 1
	/etc/init.d/ztc1control status 2>&1 || true
	rm -f '$remote'
"

echo "Installed $base on $host"
echo "API is disabled by default; enable it in Control -> zTC1 -> Settings."
