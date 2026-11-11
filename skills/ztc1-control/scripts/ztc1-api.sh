#!/bin/sh
# SPDX-License-Identifier: MIT
set -eu

usage() {
	cat <<'EOF'
Usage:
  ZTC1_HOST=192.168.1.1 ZTC1_KEY=<api-key> ztc1-api.sh <command> [args]

Commands:
  info
  devices
  device <mac>
  scan
  plug <mac> <0-5> <on|off>
  locks <mac> <child 0|1> <led 0|1>
  rename <mac> <name> [plug1..plug6]
  countdown <mac> <0-5> <seconds> [action 1=on 0=off]
  timer <mac> <0-5> <0-4> <hour> <minute> <repeat 0-127> <action 0|1> <enable 0|1>
  countdowns
  cancel <id>
  raw <METHOD> <path> [json]

Environment:
  ZTC1_HOST  router address (required)
  ZTC1_KEY   API key (required)
  ZTC1_PORT  API port (default 8091)

Examples:
  ztc1-api.sh devices
  ztc1-api.sh plug d0bae463b44a 0 on
  ztc1-api.sh rename d0bae463b44a "客厅排插" "电视" "路由"
EOF
}

die() {
	echo "error: $*" >&2
	exit 1
}

[ -n "${ZTC1_HOST:-}" ] || die "set ZTC1_HOST"
key="${ZTC1_KEY:-}"
[ -n "$key" ] || die "set ZTC1_KEY"
port="${ZTC1_PORT:-8091}"
base="http://${ZTC1_HOST}:${port}/api"

json_escape() {
	printf '%s' "$1" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g'
}

is_mac() {
	printf '%s' "$1" | grep -Eq '^[0-9a-fA-F]{12}$'
}

is_int() {
	printf '%s' "$1" | grep -Eq '^[0-9]+$'
}

api() {
	method="$1"
	path="$2"
	data="${3:-}"

	if [ -n "$data" ]; then
		out=$(curl -sS -X "$method" \
			-H "Authorization: Bearer $key" \
			-H 'Content-Type: application/json' \
			--data "$data" "$base$path")
	else
		out=$(curl -sS -X "$method" \
			-H "Authorization: Bearer $key" \
			"$base$path")
	fi

	printf '%s\n' "$out"

	case "$out" in
		*'"ok": false'*|*'"ok":false'*)
			exit 1
			;;
	esac
}

cmd="${1:-}"

case "$cmd" in
	info)
		api GET /info
		;;
	devices)
		api GET /devices
		;;
	device)
		[ "$#" -ge 2 ] || die "device <mac>"
		is_mac "$2" || die "invalid mac: $2"
		api GET "/devices/$2"
		;;
	scan)
		api POST /scan
		;;
	plug)
		[ "$#" -ge 4 ] || die "plug <mac> <0-5> <on|off>"
		is_mac "$2" || die "invalid mac: $2"
		is_int "$3" || die "plug must be 0-5"
		[ "$3" -ge 0 ] && [ "$3" -le 5 ] || die "plug must be 0-5"

		case "$4" in
			on|1) on=1 ;;
			off|0) on=0 ;;
			*) die "state must be on or off" ;;
		esac

		api POST "/devices/$2/control" "{\"plug_$3\":{\"on\":$on}}"
		;;
	locks)
		[ "$#" -ge 4 ] || die "locks <mac> <child 0|1> <led 0|1>"
		is_mac "$2" || die "invalid mac: $2"

		case "$3" in 0|1) ;; *) die "child must be 0 or 1" ;; esac
		case "$4" in 0|1) ;; *) die "led must be 0 or 1" ;; esac

		api POST "/devices/$2/control" "{\"child_lock\":$3,\"led_lock\":$4}"
		;;
	rename)
		[ "$#" -ge 3 ] || die "rename <mac> <name> [plug1..plug6]"
		is_mac "$2" || die "invalid mac: $2"

		name=$(json_escape "$3")
		plugs=""
		n=0

		for p in "${4-}" "${5-}" "${6-}" "${7-}" "${8-}" "${9-}"; do
			[ "$n" -gt 0 ] && plugs="$plugs,"
			plugs="$plugs\"$(json_escape "$p")\""
			n=$((n + 1))
		done

		api POST "/devices/$2/rename" "{\"name\":\"$name\",\"plugs\":[$plugs]}"
		;;
	countdown)
		[ "$#" -ge 4 ] || die "countdown <mac> <0-5> <seconds> [action]"
		is_mac "$2" || die "invalid mac: $2"
		is_int "$3" && [ "$3" -le 5 ] || die "plug must be 0-5"
		is_int "$4" || die "seconds must be a number"

		action="${5:-0}"
		case "$action" in 0|1) ;; *) die "action must be 0 or 1" ;; esac

		api POST "/devices/$2/countdown" \
			"{\"plug\":$3,\"seconds\":$4,\"action\":$action}"
		;;
	timer)
		[ "$#" -ge 9 ] || die "timer <mac> <plug> <task> <hour> <minute> <repeat> <action> <enable>"
		is_mac "$2" || die "invalid mac: $2"
		is_int "$3" && [ "$3" -le 5 ] || die "plug must be 0-5"
		is_int "$4" && [ "$4" -le 4 ] || die "task must be 0-4"
		is_int "$5" && [ "$5" -le 23 ] || die "hour must be 0-23"
		is_int "$6" && [ "$6" -le 59 ] || die "minute must be 0-59"
		is_int "$7" && [ "$7" -le 127 ] || die "repeat must be 0-127"
		case "$8" in 0|1) ;; *) die "action must be 0 or 1" ;; esac
		case "$9" in 0|1) ;; *) die "enable must be 0 or 1" ;; esac

		api POST "/devices/$2/timer" \
			"{\"plug\":$3,\"task\":$4,\"hour\":$5,\"minute\":$6,\"repeat\":$7,\"action\":$8,\"enable\":$9}"
		;;
	countdowns)
		api GET /countdowns
		;;
	cancel)
		[ "$#" -ge 2 ] || die "cancel <id>"
		case "$2" in
			*[!A-Za-z0-9._-]*) die "invalid countdown id: $2" ;;
		esac
		api DELETE "/countdowns/$2"
		;;
	raw)
		[ "$#" -ge 3 ] || die "raw <METHOD> <path> [json]"
		api "$2" "$3" "${4-}"
		;;
	-h|--help|help|"")
		usage
		;;
	*)
		usage >&2
		exit 1
		;;
esac
