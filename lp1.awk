#!/usr/bin/awk -f

BEGIN {
	col = col ? col : 1
}

{
	y = NR == 1 ? $col : 0.9 * y + 0.1 * $col

	print y
}
