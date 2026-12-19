library(MatchIt)
library(gtools)
input <- function(name) file.path("data/original", name)
balance <- function(m, name) {
  s <- summary(m)
  save_table(data.frame(variable = rownames(s$sum.all), before = s$sum.all[, 1:2],
                        after = s$sum.matched[, 1:2]), name)
}
estimates <- function(m, label) {
  s <- coef(summary(m))
  data.frame(model = label, n = nobs(m), term = rownames(s), estimate = s[,1], se = s[,2])
}
load(input("gentzkow.RData"))
media <- lm(sum ~ speed + household_size + hoh_oldest_age + household_income +
              children + racial_background + country_of_origin, weights = weights, data = matched12)
save_table(estimates(media, "matched comScore"), "figure3")
means <- function(m, d, values) {
  # Predict at the average design vector, including proportions for factors.
  for (v in names(values)) d[[v]] <- factor(values[[v]], levels = levels(d[[v]]))
  a <- colMeans(model.matrix(delete.response(terms(m)), d, contrasts.arg = m$contrasts))
  b <- sum(a * coef(m))
  se <- sqrt(drop(a %*% vcov(m) %*% a))
  family(m)$linkinv(c(estimate = b, lower = b - 1.96 * se, upper = b + 1.96 * se))
}
minutes <- t(sapply(levels(matched12$speed), function(s) means(media, matched12, list(speed = s))))
save_table(data.frame(speed = rownames(minutes), minutes), "minutes")

# Despite the suffix, the archive stores an R workspace here.
load(input("CopyOfanes_timeseries_2012.sav"))
anes <- transform(formatch, interest_following = as.numeric(droplevels(interest_following)),
                  income = quantcut(as.numeric(inc_incgroup_pre), q = 4),
                  race = droplevels(dem_raceeth_x), age = quantcut(as.numeric(dem_age_r_x), q = 4))
matching <- as.numeric(broadband) - 1 ~ interest_following + income + race + educ + age + gender_respondent_x
am <- matchit(matching, data = anes, method = "cem")
balance(am, "E2")
a <- match_data(am, data = anes)
by_party <- matchit(update(matching, . ~ . + pid2), data = anes, method = "cem")
within_party <- match_data(by_party, data = anes)
parties <- c("Democrat", "Republican")
outcomes <- c("conmedia", "libmedia")
anes$educ <- relevel(anes$educ, "HS or Less")
save_table(do.call(rbind, lapply(outcomes, function(y) {
  do.call(rbind, lapply(parties, function(party) {
    m <- glm(as.formula(paste(y, "> 0 ~ broadband + interest_following + income + race + educ + age + gender_respondent_x")),
             data = subset(anes, pid2 == party), family = binomial())
    estimates(m, paste(y, party))
  }))
})), "E3")
predictions <- do.call(rbind, lapply(outcomes, function(y) {
  m <- glm(as.formula(paste(y, "> 0 ~ pid2 * broadband + interest_following + income + race + educ + age + gender_respondent_x")),
           data = a, weights = weights, family = binomial())
  grid <- expand.grid(pid2 = parties, broadband = levels(a$broadband), stringsAsFactors = FALSE)
  do.call(rbind, lapply(seq_len(nrow(grid)), function(i) {
    v <- grid[i, ]
    stats <- function(d) {
      s <- subset(d, pid2 == v$pid2 & broadband == v$broadband)
      c(n = nrow(s), events = sum(s[[y]] > 0), rate = weighted.mean(s[[y]] > 0, s$weights))
    }
    data.frame(y, v, t(means(m, a, v)), t(stats(a)), within = t(stats(within_party)))
  }))
}))
save_table(predictions, "figure4")

pew <- read.csv(input("CopyOfNov 2004 Post-Election_csv.csv"), stringsAsFactors = TRUE)
p <- na.omit(pew[c("broadband","blogs","onlinenews","income","age","race","educ1","interest","age1","sex","pid")])
p <- transform(p, age1 = relevel(age1, "[18,40]"), income = relevel(income, "[1,4]"),
               educ1 = relevel(educ1, "HS or Less"), sex = relevel(sex, "Male"))
pm <- matchit(as.numeric(broadband) - 1 ~ age1 + income + educ1 + interest + race + pid + sex,
              data = p, method = "cem")
balance(pm, "E4")
pd <- match_data(pm, data = p)
pd$visit <- with(pd, onlinenews == 1 | blogs == 1)
simple <- glm(visit ~ broadband, data = pd, family = binomial(), weights = weights)
adjusted <- update(simple, . ~ . + age1 + income + educ1 + interest + race + pid + sex)
save_table(rbind(estimates(simple, "simple"), estimates(adjusted, "adjusted")), "E5")
save_table(as.data.frame(with(pd, table(broadband, visit))), "pew_counts")
