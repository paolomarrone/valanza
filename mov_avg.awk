#!/usr/bin/awk -f

BEGIN {
	col = col ? col : 1
	win = win ? win : 7
}

{
	slot         = NR % win
	sum         -= window[slot]
	window[slot] = $col
	sum         += $col

	print sum / (NR < win ? NR : win)
}
