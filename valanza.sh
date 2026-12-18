#!/bin/bash
set -euo pipefail

if (( $# < 1 || $# > 2 )) || [[ $# == 2 && ! $2 =~ ^[1-9][0-9]*$ ]]; then
	echo "Usage: $0 DATA_FILE [DAYS]" >&2
	exit 1
fi

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
DAYS=${2:-+1}

if [[ -w /dev/shm ]]; then
	tmp=/dev/shm
else
	tmp=/tmp
fi

dir=$(mktemp -d "$tmp/valanza.XXXXXXXX")
trap 'rm -r -- "$dir"' EXIT
mkfifo "$dir"/{data,avg,lp1}

"$SCRIPT_DIR/interpolate_lin.R" < "$1" \
	| tee \
		>("$SCRIPT_DIR/mov_avg.awk" -v col=2 -v win=11 > "$dir/avg") \
		>("$SCRIPT_DIR/lp1.awk"     -v col=2           > "$dir/lp1") \
		> "$dir/data" &

paste -d ' ' \
	<(cat "$dir/data") \
	<(cat "$dir/avg")  \
	<(cat "$dir/lp1")  \
	| tail -n "$DAYS" > "$dir/all"

gnuplot -persist -c "$SCRIPT_DIR/plot.gp" "$dir/all" < "$1"
