library(mgcv)
dir.create("figs", showWarnings = FALSE)
ink <- "#123958"
teal <- "#007C78"
start <- function(name, h = 5) {
  png(paste0("figs/", name, ".png"), width = 8, height = h, units = "in", res = 150)
  par(mar = c(4, 5, 3, 1), las = 1, bty = "n", col.main = ink, col.axis = ink, mgp = c(2.6,.7,0))
}
start("1")
palette_map <- colorRampPalette(c("#e0f4ef", teal, ink))(100)
states_map <- maps::map("state", plot = FALSE, fill = TRUE)
ids <- match(sub(":.*", "", states_map$names), tolower(index$state))
maps::map(states_map, fill = TRUE, col = palette_map[1 + floor(99 * log(index$Total[ids]) / 5)],
          border = "white")
title("State broadband policy index")
legend("bottomleft", legend = c("1","5","20","145"), fill = palette_map[c(1,33,60,99)],
       bty = "n", horiz = TRUE)
dev.off()
start("A1", 10)
par(mar = c(4, 10, 3, 1))
dotchart(rev(index$Total), labels = rev(index$state), color = teal,
         main = "State broadband policy index", xlab = "Index points")
dev.off()

zip_data <- function(y) {
  users <- read.csv(input(paste0("demographics", y, ".csv")))
  providers <- read.csv(input(paste0("providers_ziplevel", y, ".csv")))[,1:3]
  original <- na.omit(merge(users, providers, by.x = "zip_code", by.y = "zipcode"))
  lookup <- unique(providers[c("zipcode","zipproviders")])
  stopifnot(!anyDuplicated(lookup$zipcode))
  users$zipproviders <- lookup$zipproviders[match(users$zip_code, lookup$zipcode)]
  d <- na.omit(users)
  list(data = d, flow = data.frame(year = y, users = nrow(users), original = nrow(original), unique_join = nrow(d)))
}
zip <- lapply(c(2004, 2008), zip_data)
save_table(do.call(rbind, lapply(zip, "[[", "flow")), "zip_join")
users <- do.call(rbind, lapply(zip, "[[", "data"))
tracts <- read.csv(input("hstracts.csv"))
curve_plot <- function(x, y, name, heading, axis, label) {
  valid <- is.finite(x) & is.finite(y)
  link <- if (name == "C1") binomial() else gaussian()
  m <- gam(y ~ s(x, k = 3, bs = "cs"), family = link, data = data.frame(x, y)[valid, ])
  grid <- seq(min(x[valid]), max(x[valid]), length.out = 150)
  pred <- predict(m, data.frame(x = grid), se.fit = TRUE)
  lo <- link$linkinv(pred$fit - 1.96 * pred$se.fit)
  hi <- link$linkinv(pred$fit + 1.96 * pred$se.fit)
  pred$fit <- link$linkinv(pred$fit)
  save_table(data.frame(grid, fit = pred$fit, lower = lo, upper = hi), paste0("figure", name))
  start(name)
  plot(grid, pred$fit, type = "n", ylim = range(lo, hi), main = heading, xlab = axis, ylab = label)
  polygon(c(grid, rev(grid)), c(lo, rev(hi)), col = "#aadfd9", border = NA)
  lines(grid, pred$fit, col = teal, lwd = 2)
  dev.off()
}
curve_plot(log1p(tracts$total_prov), tracts$rfhsc_per_1000_hhs, "2", "FCC census tracts",
           "Log of one plus providers", "Subscription category (0–5)")
curve_plot(log(users$zipproviders), users$connection_speed, "C1", "comScore households",
           "Log of providers", "High-speed share")
intervals <- function(d, labels, heading, name) {
  start(name)
  par(mar = c(4, 11, 3, 1))
  i <- rev(seq_len(nrow(d)))
  plot(d$estimate, i, ylim = c(0.5, nrow(d)+.5), xlim = c(0, max(d$upper)*1.06), yaxt = "n", ylab = "", xlab = heading,
       pch = 19, col = teal, cex = 1.3)
  axis(2, at = i, labels = labels, tick = FALSE, cex.axis = .85)
  segments(d$lower, i, d$upper, i, col = teal, lwd = 2)
  dev.off()
}
intervals(as.data.frame(minutes), rownames(minutes), "Adjusted minutes on partisan sites", "3")
start("4")
par(mfrow = c(1,2), mar = c(4, 4, 3, 1))
for (y in outcomes) {
  d <- predictions[predictions$y == y, ]
  i <- c(1,4,2,5)
  plot(i, d$estimate, ylim = c(0, .26), xlim = c(.5, 5.5), xaxt = "n", xlab = "", ylab = "Probability",
       pch = 19, col = c(teal,teal,ink,ink), main = if (y == "conmedia") "Conservative sites" else "Liberal sites")
  segments(i, d$lower, i, d$upper, col = c(teal,teal,ink,ink), lwd = 2)
  axis(1, at = c(1.5,4.5), labels = parties, tick = FALSE)
  legend("topright", legend = c("Broadband","Dial-up"), pch = 19, col = c(teal,ink), bty = "n", cex = .8)
}
dev.off()
