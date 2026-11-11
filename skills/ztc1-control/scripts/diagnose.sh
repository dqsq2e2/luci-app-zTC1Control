#!/bin/sh
# SPDX-License-Identifier: MIT
set -eu

host="${1:-}"
[ -n "$host" ] || {
	echo "usage: diagnose.sh user@router" >&2
	exit 1
}

ssh "$host" 'sh -s' <<'EOF'
echo "== system =="
. /etc/openwrt_release 2>/dev/null || true
echo "${DISTRIB_ID:-?} ${DISTRIB_RELEASE:-?} (${DISTRIB_ARCH:-?})"

echo "== package =="
if command -v apk >/dev/null 2>&1; then
	apk info -v 2>/dev/null | grep '^luci-app-ztc1control' || echo "not installed"
elif command -v opkg >/dev/null 2>&1; then
	opkg list-installed 2>/dev/null | grep '^luci-app-ztc1control' || echo "not installed"
else
	echo "no opkg/apk"
fi

echo "== config =="
uci show ztc1control 2>/dev/null | grep -E 'enabled|api_enabled|api_port|listen_port|command_port|scan_interval' || true

echo "== api key =="
k=$(uci get ztc1control.main.api_key 2>/dev/null || true)
echo "length=${#k}"

echo "== service =="
/etc/init.d/ztc1control status 2>&1 || true

echo "== listeners =="
if command -v netstat >/dev/null 2>&1; then
	netstat -ltn 2>/dev/null | grep -E ':(80|8090|8091|10181)[[:space:]]' || echo "none"
else
	ss -ltn 2>/dev/null | grep -E ':(80|8090|8091|10181)[[:space:]]' || echo "none"
fi

echo "== processes =="
ps w 2>/dev/null | grep -E 'ztc1d|uhttpd' | grep -v grep || true

echo "== log =="
logread 2>/dev/null | grep -iE 'ztc1|uhttpd' | tail -20 || true

echo "== reminder =="
echo "8091 is a JSON API: use /api/info with Authorization: Bearer <key>."
echo "The API is disabled by default; enable it in Control -> zTC1 -> Settings."
EOF
