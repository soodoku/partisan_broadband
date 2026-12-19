interaction_fit <- function(d, term) {
  m <- fit(d, controls, treatment = paste(x, "*", term), instrument = paste(z, "*", term))
  report(m, term, d$state)
}
save_table(rbind(interaction_fit(people, "factor(year)"),
                 interaction_fit(sample_rows(c(1:16, 21:22, 28)), "unit_scale(interest)")), "table2")
who <- lm(providers ~ factor(year) + log(Total) * (region + percent_black +
            percent_white + percent_male + lowed + unemploymentrate + density +
            log(HHINC)), data = counties)
save_table(report(who, "C1", counties$state), "C1")

demo <- sample_rows(c(1:16, 20:27))
individual <- "factor(year) + pid + race + female + factor(agecut) + education + factor(incomecut)"
specs <- list(unadjusted = "1", individual = individual, both = paste(individual, "+", controls))
save_table(do.call(rbind, lapply(names(specs), function(label) {
  rhs <- specs[[label]]
  rbind(report(fit(demo, rhs), paste("D1", label), demo$state),
        report(fit(demo, rhs, treatment = x), paste("D2", label), demo$state))
})), "D1_D2")

terrain <- sample_rows(c(1:17, 21:22))
slope <- sample_rows(c(1:16, 18:22))
geo <- na.omit(countyproviders[, 1:19])
geography <- function(d, inst, label) {
  rhs <- "factor(year)"
  iv <- fit(d, rhs, treatment = x, instrument = inst)
  rbind(report(fit(d, rhs, x, instrument = inst), paste(label, "log first"), d$fipscode),
        report(fit(d, rhs, instrument = inst), paste(label, "reduced"), d$fipscode),
        report(iv, paste(label, "IV"), d$fipscode),
        report(iv, paste(label, "state IV"), d$state))
}
joint <- sample_rows(1:28)
save_table(rbind(
  report(lm(providers ~ factor(year) + typography, geo), "D3 county levels", geo$fipscode),
  geography(terrain, "typography", "D3"),
  geography(sample_rows(c(1:19, 21:22)), "typography", "D3 complete geography"),
  geography(slope, "unit_scale(slope)", "D4"),
  report(fit(joint, "1", treatment = x, instrument = "log(Total) + typography + unit_scale(slope)"),
         "joint", joint$state)
), "D3_D4")
