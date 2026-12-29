# Broadband access and partisan affect

The central result in [Table 1](../tabs/table1.csv) reproduces to the printed precision. Its causal interpretation depends on the state policy comparison. The most important measurement question is whether subsidies and other policies in the index changed political behavior through channels besides the number of providers.

## Which comparisons answer which questions?

| Question | Comparison and weighting | Evidence |
|---|---|---|
| Does policy predict providers? | Each county-year once, then each respondent once | [Table 1](../tabs/table1.csv), [county interactions](../tabs/C1.csv) |
| Do ratings vary with provider availability? | Equally weighted partisans and leaners in 2004 and 2008, using the part of log provider counts predicted by log policy scores after adjustment | [Main estimates](../tabs/table1.csv), [controls](../tabs/D1_D2.csv) |
| Is that relationship different by year or interest? | Instrument the corresponding provider interaction with the policy interaction | [Table 2](../tabs/table2.csv) |
| Does terrain give similar results? | Compare respondents across terrain categories or county slopes within year | [Tables D3–D4](../tabs/D3_D4.csv) |
| Do broadband users visit partisan sites more often? | Matched machines in comScore and matched respondents in ANES and Pew | [comScore visits](../tabs/visits.csv), [visits](../tabs/figure4.csv), [Pew](../tabs/E5.csv) |

## From the survey to the estimate

The [manuscript](../ms/BroadbandPolarization.pdf) reports 98,711 interviews in 2004 and 57,967 in 2008 before exclusions. The deposited respondent file starts at 81,422 and 57,967. No upstream script accounts for the first 17,289 missing 2004 interviews. The [sample ledger](../tabs/sample.csv) tracks available ratings and complete records. The analysis retains 66,124 and 48,679 people, respectively. It uses no survey weights.

[The reconstruction](../R/models.R) follows the column selections in [Table1.R](../data/original/Table1.R). It checks that every retained respondent maps to exactly one county-year and agrees with the county file on all 16 shared fields. The first three records for Autauga County, Alabama, in 2004 illustrate why the two first stages differ.

| County FIPS | Providers | Policy | In-party | Out-party | Rescaled gap |
|---|---:|---:|---:|---:|---:|
| 01001 | 3.7 | 18.4 | 1.00 | 0.30 | 0.85 |
| 01001 | 3.7 | 18.4 | 0.60 | 0.42857 | 0.58571 |
| 01001 | 3.7 | 18.4 | missing | 0.47143 | excluded |

The outcome equals (1 + in-party rating − out-party rating) / 2. The surveys asked about different candidates and traits. The archive contains summary ratings, so it cannot verify item coding, internal consistency, or equivalence across years. The regressions include year, region, racial composition, proportion male, low education, unemployment, density and logged household income. The text mentions median age and a sex ratio. The code uses the male share and omits median age, which is unavailable in the county file.

## What the instrument identifies

The county regression estimates 0.05312 (first-stage F = 8.44). The IV routine fits its own first stage on the same people as the outcome regression, giving 0.10422 (F = 11.16). Here F is the square of the state-clustered t statistic for the policy score. The paper's two-sample rationale for discounting weak instruments does not apply to this fit. Dividing the respondent outcome slope by the county slope gives 0.06195. That mixes two weighting schemes and has no role in the reported IV calculation.

The main IV coefficient is 0.03158 per log unit. The conventional 95% interval is [0.00317, 0.05998]. Standard errors allow errors to move together within each of 48 states, using HC1 and t critical values with 47 degrees of freedom. The [Anderson–Rubin interval](../tabs/anderson_rubin.csv) is [0.00270, 0.07541]. For each proposed effect b, the test asks whether policy still predicts the rating gap minus b times log providers. [Code](../R/diagnostics.R) solves the quadratic for the endpoints, and [tests](../tests/check.R) refit those two regressions directly. This allows a weak first stage while retaining the assumptions about policy validity and the approximation across independent states.

For a proportional increase g, multiply by log(1 + g). The paper's 32% and 64% growth scenarios imply [changes](../tabs/changes.csv) of 0.0088 and 0.0156. These extrapolations assume the same relationship over time. The archive lacks 2000 county counts.

### Policy measurement and other channels

Appendix A includes grants, tax incentives and discounts alongside permitting rules. For example, a discount could change subscriptions while the number of providers stands still. Even a direct association of 0.00329 rating units per log policy unit would account for the entire reduced form. That is a sensitivity benchmark, not an estimate of a direct effect. The same state score applies in both waves, so state fixed effects would absorb it. A causal reading requires comparable states conditional on the controls, no other policy channels and, for an interpretation as a weighted average of responses, provider changes in a consistent direction.

The [codebook](../data/original/Codebooks.html) defines Total as the sum of three components. [Only four of 51 rows](../tabs/index.csv) satisfy that identity. For Florida the reported components sum to 104.65 while Total is 80.60. Each component column separately descends with total rank. The file cannot establish how the columns were assembled. [Table A3 of CESifo Working Paper 6882](https://www.ifo.de/DocDL/cesifo1_wp6882.pdf#page=69) also reports 80.60 for Florida and 1 for Arkansas and Nevada. This corroborates published totals without establishing the component assignments. The build keeps Total. Replicating the component-only and reweighting claims requires state-keyed source scores.

The [validation regressions](../tabs/validation.csv) include prior partisan affect (0.00473, SE 0.00409, 48 states) and ideology (−0.00370, SE 0.02521, 50 states). They leave room for confounding. The original code examines even years for governors and legislatures and every fourth year for income. We report each fit because averaging p-values across overlapping states does not give a joint test. As in the script, the education regressions put policy on the left side.

## Sensitivity

* [Omitting one state](../tabs/omit_state.csv) gives 0.02436 without Texas through 0.04308 without Florida. Using the unlogged score without Michigan gives 0.03544. Omitting both states at the minimum score gives 0.03475 with a conventional interval crossing zero. These are exploratory changes to the population.
* [Footnote 7](../tabs/sensitivity.csv) sets ratings below the midpoint to zero, leaving ties at 0.5. This gives 0.05494. A continuous alternative gives zero to ties and reversed preferences and uses the raw positive gap otherwise. It gives 0.03737 (SE 0.02208). The two outcomes have different scales and treat a near tie differently.
* [Table 2](../tabs/table2.csv) gives a year interaction of 0.0048 with interval [−0.080, 0.090] and an interest interaction of 0.0216 [−0.078, 0.121]. Differences as large as the pooled effect remain plausible. Separate annual fits allow all control slopes to change. Their estimates are 0.0241 and 0.0516. The interest model retains 98,374 people.
* [Table D2](../tabs/D1_D2.csv) gives 0.0773 unadjusted, 0.0730 with individual controls and year, and 0.0307 with county controls added. The first two intervals span zero. County adjustment changes both magnitude and precision.
* [Table D3](../tabs/D3_D4.csv) prints 0.020 (SE 0.005, N = 95,279). The [deposited code](../data/original/TableD1D2D3.R) gives 0.02199 (0.00644, N = 114,235). Requiring complete terrain, slope and road data recovers 0.01954 (0.00485, N = 95,279). This is a reconstruction. The displayed first stage uses provider levels in 5,452 county-years. The IV uses log providers on respondents. Both first stages are saved.
* Table D4 gives 0.01483. Allowing common errors within states increases its SE from 0.00632 to 0.01543 across 42 states. Terrain could also affect isolation and media markets. The joint estimate of 0.01889 uses 81,561 complete records across all 28 columns and omits year, following the final archived call.

## Media and supporting figures

[Figures 1](../figs/1.png) and [A1](../figs/A1.png) show the logged and raw policy index. [Figure 2](../figs/2.png) smooths an ordinal subscription category per 1,000 households. The category number is not a subscriber count. [Figure C1](../figs/C1.png) uses a binomial smooth for binary high-speed use because the original Gaussian smooth can exceed one. Six 2008 ZIP codes repeat across states with identical counts. Collapsing identical ZIP-provider pairs removes [three extra joined records](../tabs/zip_join.csv).

[Figure 3](../figs/3.png) uses the deposited matched comScore file. The text on page 25 describes visit frequency, although the original axis says minutes. The outcome sums liberal and conservative site visits (`lib + con`) for each machine. Adjusted visits average 15.88 for broadband and 8.29 for dial-up. The 36,239 matched machines cannot reproduce the 39,393 unmatched observations in Table E1. The archive provides neither that full file nor code to derive the matched sample from it.

[Figure 4](../figs/4.png) and [Figure 3](../figs/3.png) predict at the average model design vector, with model-based 95% intervals conditional on the match. The historical plotting packages and their defaults are not required. For ANES, [Table E2](../tabs/E2.csv) compares dial-up with broadband before and after matching in bins of the observed covariates. The match retains 313 dial-up and 1,314 broadband respondents of 4,599. [Table E3](../tabs/E3.csv) uses unmatched party-specific regressions.

The [Figure 4 data](../tabs/figure4.csv) distinguish predictions, raw counts and weighted rates. For Republican visits to conservative sites the paper reports 20% versus 8%. The reconstructed predictions are 19.2% versus 4.9%, with raw counts of 108/499 and 8/93. Adding party to the match gives weighted rates of 28.9% versus 8.1%. Matching across parties can balance the full sample while leaving differences within parties.

Pew has 2,200 respondents, 517 complete cases and 248 matched cases. [Table E4](../tabs/E4.csv) compares high speed with dial-up. [Only 15/146 and 3/102](../tabs/pew_counts.csv) report visits. The log-odds coefficients in [Table E5](../tabs/E5.csv) reproduce at 1.360 (0.654) and 1.483 (0.677). The prose reports 1.43 (0.53). The original weighted binomial fits use fractional matching weights, which trigger R's non-integer successes warning. The conventional regression SEs omit uncertainty from constructing matches. Matching addresses measured differences only. None of these studies jointly observes the policy-induced change, browsing and resulting candidate evaluations for the same people.

## Sources and implementation

[Dataverse v1.2](https://doi.org/10.7910/DVN/W1YJZQ) distributes the original files under CC0. The [author manuscript](https://gsood.com/research/papers/BroadbandPolarization.pdf) is separate. The archived batch script omits Appendix D and several paths differ in capitalization. The replacement build reads original file names directly and uses [ivreg](https://cran.r-project.org/package=ivreg), [sandwich](https://cran.r-project.org/package=sandwich), [MatchIt](https://cran.r-project.org/package=MatchIt) and [mgcv](https://cran.r-project.org/package=mgcv). Generated CSV files preserve model terms, including reference-category coding. Narrative comparisons are manually transcribed.
