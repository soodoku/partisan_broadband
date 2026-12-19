library(ivreg)
library(sandwich)
load("data/original/mergeddataset.rdata")
load("data/original/mergedcounty.RData")
unit_scale <- function(x) (x - min(x)) / diff(range(x))
sample_rows <- function(cols) {
  d <- droplevels(na.omit(merged[, cols]))
  d$y <- unit_scale(d$infeels - d$outfeels)
  d
}
people <- sample_rows(c(1:16, 21:22))
counties <- droplevels(na.omit(countyproviders[, 1:16]))
key <- function(d) paste(d$fipscode, d$year)
idx <- match(key(people), key(counties))
stopifnot(!anyDuplicated(key(counties)), !anyNA(idx))
for (field in names(counties)) {
  stopifnot(all(as.character(people[[field]]) == as.character(counties[[field]][idx])))
}
controls <- "factor(year) + region + percent_black + percent_white + percent_male +
             lowed + unemploymentrate + density + log(HHINC)"
x <- "log(providers)"
z <- "log(Total)"
fit <- function(d, rhs, response = "y", treatment = NULL, instrument = z) {
  rhs <- paste(rhs, "+", instrument)
  if (!is.null(treatment)) {
    structural <- sub(instrument, treatment, rhs, fixed = TRUE)
    return(ivreg(as.formula(paste(response, "~", structural, "|", rhs)), data = d))
  }
  lm(as.formula(paste(response, "~", rhs)), data = d)
}
report <- function(model, label, cluster) {
  cluster <- factor(cluster)
  b <- coef(model)
  se <- sqrt(diag(vcovCL(model, cluster = cluster, type = "HC1")))
  g <- length(unique(cluster))
  delta <- qt(.975, g - 1) * se
  data.frame(model = label, term = names(b), n = nobs(model), groups = g,
             estimate = b, se, lower = b - delta, upper = b + delta,
             p = 2 * pt(-abs(b / se), g - 1), row.names = NULL)
}
first <- fit(people, controls, x)
reduced <- fit(people, controls)
main <- fit(people, controls, treatment = x)
t1 <- rbind(report(fit(counties, controls, x), "county first", counties$state),
            report(first, "respondent first", people$state),
            report(reduced, "reduced", people$state),
            report(main, "IV", people$state))
save_table(t1, "table1")
print(subset(t1, term %in% c(x, z)), digits = 5)
