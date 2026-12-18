#!/usr/bin/env Rscript

args  <- commandArgs(trailingOnly = TRUE)
input <- if (length(args)) args[1] else file("stdin")
data  <- read.table(input, header = FALSE, quote = "", comment.char = "")

dates <- as.Date(data[[1]], format = "%Y-%m-%d")
if (anyNA(dates) || any(as.character(dates) != data[[1]]) || anyDuplicated(dates))
	stop("Expected unique dates in YYYY-MM-DD format")
if (ncol(data) < 2)
	stop("Missing weight column")

days   <- seq(min(dates), max(dates), by = "day")
values <- lapply(data[-1], function(x) {
	if (!is.numeric(x) || any(!is.finite(x)))
		stop("Expected finite numeric values")
	if (length(x) > 1)
		x <- approx(dates, x, xout = days)$y
	round(x, 2)
})

write.table(data.frame(days, values), row.names = FALSE, col.names = FALSE, quote = FALSE)
