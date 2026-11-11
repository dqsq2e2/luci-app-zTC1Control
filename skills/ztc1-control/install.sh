#!/bin/sh
# SPDX-License-Identifier: MIT
set -eu

usage() {
	cat <<'EOF'
Usage: install.sh [--claude|--project|--target DIR]

  (no option)      install to ~/.agents/skills/ztc1-control
  --claude         install to ~/.claude/skills/ztc1-control
  --project        install to ./.agents/skills/ztc1-control
  --target DIR     custom DIR, must end with /ztc1-control
EOF
}

target="$HOME/.agents/skills/ztc1-control"

case "${1:-}" in
	"")
		;;
	--claude)
		target="$HOME/.claude/skills/ztc1-control"
		;;
	--project)
		target="$(pwd)/.agents/skills/ztc1-control"
		;;
	--target)
		[ "$#" -ge 2 ] || {
			usage
			exit 1
		}
		target="$2"
		;;
	-h|--help)
		usage
		exit 0
		;;
	*)
		usage >&2
		exit 1
		;;
esac

case "$target" in
	""|"/")
		echo "invalid target: $target" >&2
		exit 1
		;;
	*..*)
		echo "target must not contain ..: $target" >&2
		exit 1
		;;
	*/ztc1-control)
		;;
	*)
		echo "target must end with /ztc1-control: $target" >&2
		exit 1
		;;
esac

src=$(CDPATH= cd "$(dirname "$0")" && pwd)

if [ "$src" = "$target" ]; then
	echo "Already installed at $target"
	exit 0
fi

mkdir -p "$(dirname "$target")"
rm -rf "$target"
cp -R "$src" "$target"

echo "Installed ztc1-control skill to: $target"
echo "Reload your agent so it picks up the new skill."
