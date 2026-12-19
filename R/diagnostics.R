# With one excluded instrument, testing beta amounts to testing the index
# coefficient in a regression of y - beta*x. Its variance is quadratic in beta.
ar_interval <- function(d, rhs, fs, rf, instrument) {
  variance <- function(m) tail(diag(vcovCL(m, cluster = d$state, type = "HC1")), 1)
  a <- tail(coef(rf), 1)
  b <- tail(coef(fs), 1)
  vx <- variance(fs)
  vy <- variance(rf)
  vd <- variance(fit(d, rhs, "I(y - log(providers))", instrument = instrument))
  q <- qt(.975, length(unique(d$state)) - 1)^2
  polynomial <- c(a^2 - q * vy, q * (vx + vy - vd) - 2 * a * b, b^2 - q * vx)
  roots <- polyroot(polynomial)
  stopifnot(polynomial[3] > 0, all(abs(Im(roots)) < 1e-8))
  sort(Re(roots))
}
bounds <- ar_interval(people, controls, first, reduced, z)
save_table(data.frame(lower = bounds[1], upper = bounds[2]), "anderson_rubin")

# Solve the two regressions together so both use exactly the same rows.
design <- model.matrix(first)
responses <- with(people, cbind(y, log(providers)))
ratio <- function(keep) {
  b <- lm.fit(design[keep, ], responses[keep, ])$coefficients[ncol(design), ]
  c(first = unname(b[2]), reduced = unname(b[1]), iv = unname(b[1] / b[2]))
}
deletions <- t(sapply(levels(people$state), function(s) ratio(people$state != s)))
save_table(data.frame(omitted = rownames(deletions), deletions), "omit_state")
print(deletions[c(which.min(deletions[,3]), which.max(deletions[,3])), ])
save_table(do.call(rbind, lapply(split(people, people$year), function(d) {
  data.frame(year = d$year[1], n = nrow(d), counties = length(unique(d$fipscode)),
             mean_gap = mean(d$y), mean_providers = mean(d$providers),
             sd_gap = sd(d$y))
})), "baseline")
scores <- read.csv("data/original/bbindex.csv")
scores$State <- gsub("_", " ", scores$State)
scores$component_sum <- with(scores, Deployment + Supply + Demand)
scores$gap <- round(scores$Total - scores$component_sum, 5)
stopifnot(all(people$Total == scores$Total[match(people$state, scores$State)]))
save_table(scores, "index")

contrast <- function(label, d, inst = z, rhs = controls) {
  fs <- report(fit(d, rhs, x, instrument = inst), label, d$state)
  iv <- report(fit(d, rhs, treatment = x, instrument = inst), label, d$state)
  data.frame(model = label, n = nrow(d), first = tail(fs$estimate, 1),
             F_stat = tail((fs$estimate / fs$se)^2, 1),
             tail(iv[c("estimate", "se", "lower", "upper")], 1))
}
save_table(rbind(
  contrast("raw score without Michigan", subset(people, state != "Michigan"), "Total"),
  contrast("omit both minimum scores", subset(people, Total > 1)),
  contrast("literal footnote 7", transform(people, y = ifelse(infeels < outfeels, 0, y))),
  contrast("positive gap", transform(people, y = pmax(0, infeels - outfeels))),
  contrast("2004", subset(people, year == 2004), rhs = sub("factor(year) + ", "", controls, fixed = TRUE)),
  contrast("2008", subset(people, year == 2008), rhs = sub("factor(year) + ", "", controls, fixed = TRUE))
), "sensitivity")
growth <- c(.10, .32, .64, max(people$providers) / min(people$providers) - 1)
save_table(data.frame(growth, change = log1p(growth) * unname(coef(main)[x]),
                      lower = log1p(growth) * bounds[1],
                      upper = log1p(growth) * bounds[2]), "changes")
save_table(do.call(rbind, lapply(split(merged, merged$year), function(d) {
  ratings <- complete.cases(d[, 21:22])
  keep <- complete.cases(d[, c(1:16, 21:22)])
  data.frame(year = d$year[1], input = nrow(d), both_ratings = sum(ratings),
             complete = sum(keep), negative = sum(d$infeels[keep] < d$outfeels[keep]))
})), "sample")
