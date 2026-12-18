<p align="center">
  <img src="valanza.svg" alt="Valanza logo">
</p>

# Valanza

A weight tracking and analysis tool built the UNIX way: small, composable programs working together through pipes.

⚠️ This work is experimental and far from complete: it's intended for my personal fun and pleasure!

## Why

I didn't like the idea of having both data and logic in one spreadsheet. I want to write programs in the right language for the right task, not cram everything into huge formulas in a single cellspace.

This might evolve into a UNIX-style calc alternative how-to.

## Requirements

- bash
- R
- awk
- gnuplot 5+
- rc (optional)

## Usage

In `weight.txt`, enter one weight in kilograms per date.

```text
2026-01-01 81.2
2026-01-03 81.6
```

```bash
./valanza.sh weight.txt       # full history
./valanza.sh weight.txt 30    # last 30 days
```

`valanza.rc` takes the same arguments.

## How it works

1. **interpolate_lin.R** fills missing days by linear interpolation.
2. **mov_avg.awk** computes an 11-day moving average.
3. **lp1.awk** applies a first-order low-pass filter.
4. **gnuplot** plots the measurements and all three curves.

`tee` copies the daily weights to both filters, which run in parallel via
process substitution. `paste` reads from three named pipes (`data`, `avg` and
`lp1`) and joins the results by row.

```text
weight.txt ──┬── interpolate_lin.R ── tee ─┬─────────────── data ─┐
             │                             ├─ mov_avg.awk ── avg ─┼── paste
             │                             └─ lp1.awk ────── lp1 ─┘     │
             │                                                          ▼
             └─────────────────────────────▶ gnuplot ◀───── all ───── tail
```

Both filters use the full history before `tail` selects the requested days.
Gnuplot draws the curves from the temporary file `all` (in RAM when possible)
and reads the measured points directly from `weight.txt`.

![Measured weights, linear interpolation and both filters](screenshot.png)

## License

MIT License

Copyright (c) 2026 Paolo Marrone

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
