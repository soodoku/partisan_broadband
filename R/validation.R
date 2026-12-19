index <- read.csv(input("bbindex.csv"))
index$state <- index$State <- gsub("_", " ", index$State)
join <- function(d) merge(d, index, by = "state")
states <- function(abbr) state.name[match(abbr, state.abb)]
ideology <- join(transform(read.csv(input("T_S_ideologystate.csv")), state = states(abb)))
governors <- join(read.csv(input("Partisan_Balance_For_Use2011_06_09b.csv")))
load(input("shor mccarty 1993-2013 state aggregate data public July 2014.rdata"))
chambers <- join(transform(x, state = states(st)))
income <- merge(read.csv(input("medianincomebystate.csv")), index, by = "State")
education <- merge(read.csv(input("education.csv")), index, by = "State")
load(input("naes200aff.RData"))
prior <- join(transform(naes2000aff, state = states(state)))
slope_row <- function(m, label, year = NA) {
  s <- coef(summary(m))[2, ]
  data.frame(model = label, year, n = nobs(m), estimate = s[1], se = s[2], p = s[4], row.names = NULL)
}
annual <- lapply(seq(1996, 2008, 2), function(t) {
  d <- subset(chambers, year == t)
  rbind(slope_row(glm(govparty_c == 1 ~ log(Total), binomial(), subset(governors, year == t)), "governor", t),
        slope_row(lm(sen_chamber ~ log(Total), d), "senate", t),
        slope_row(lm(hou_chamber ~ log(Total), d), "house", t))
})
earnings <- lapply(seq(1996, 2008, 4), function(t) {
  slope_row(lm(log(income[[paste0("X", t, ".income")]]) ~ log(Total), income), "income", t)
})
save_table(rbind(do.call(rbind, annual), do.call(rbind, earnings),
                 slope_row(lm(mrp_estimate ~ log(Total), ideology), "ideology"),
                 slope_row(lm(log(Total) ~ bachelors.1990, education), "education", 1990),
                 slope_row(lm(log(Total) ~ bachelors.2000, education), "education", 2000),
                 slope_row(lm(inout ~ log(Total), prior), "prior gap", 2000)), "validation")
