# Only the -c invocation supplies measured weights on stdin.
if (ARGC) datafile = ARG1
set timefmt "%Y-%m-%d"
stats datafile using (timecolumn(1)) nooutput
day = 24 * 60 * 60
if (STATS_records < 8)  set xtics day
if (STATS_records == 1) set xrange [STATS_min-day/2:STATS_max+day/2]
if (STATS_records > 1)  set style data lines

set xdata time
set format x "%d %b\n%Y"
set ylabel "Weight (kg)"
set key outside top center horizontal
set offsets graph 0.02, graph 0.02, graph 0.03, graph 0.03
set grid ytics
set border 3
set tics nomirror

raw = ARGC ? "/dev/stdin" : datafile
visible(t) = t >= STATS_min ? t : 1/0

plot datafile using 1:2                        with lines dt 2          lc rgb "#8995a4" title "Interpolated",   \
     for [i=1:ARGC] \
     raw      using (visible(timecolumn(1))):2 with points pt 7 ps 0.55 lc rgb "#495667" title "Measured",       \
     datafile using 1:(column($#-1))           lw 2                     lc rgb "#1678b5" title "11-day average", \
     datafile using 1:(column($#))             lw 2                     lc rgb "#d55e00" title "Low-pass filter"
