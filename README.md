# The Hostile Audience

## The Effect of Access to Broadband Internet on Partisan Affect

Yphtach Lelkes, Gaurav Sood, and Shanto Iyengar. 2017. *American Journal of Political Science* 61(1), 5–20.

[Paper](ms/BroadbandPolarization.pdf) · [Journal](https://doi.org/10.1111/ajps.12237) · [Harvard Dataverse](https://doi.org/10.7910/DVN/W1YJZQ) · [Replication and econometric checks](docs/analysis.md)

Did broadband expansion widen the gap between how partisans rated their own presidential candidate and the opposing candidate? The study links the 2004 and 2008 National Annenberg Election Studies to county provider counts and state broadband policies.

## Results

The published estimate reproduces. A 10% increase in county providers corresponds to a **0.0030 increase** in the candidate rating gap on a 0–1 scale (95% Anderson–Rubin interval 0.0003 to 0.0072). Equal ratings score 0.5. The mean was [0.694 in 2004 and 0.629 in 2008](tabs/baseline.csv). The model compares places within a pooled sample, so the estimate alone cannot explain the change over time.

The study uses state policy as an instrument, a source of variation in provider counts. A causal reading requires that, after adjustment, policy differences be unrelated to other causes of candidate ratings and affect ratings only through provider counts. The index includes demand subsidies that might affect internet use even where provider counts stay fixed. Respondents' own subscriptions are unobserved.

### How Table 1 fits together

| Regression | Observations | Estimate | State-clustered SE |
|---|---:|---:|---:|
| Policy predicting log providers, published first stage | 6,034 county-years | 0.05312 | 0.01829 |
| Policy predicting log providers, first stage used by IV | 114,803 people | 0.10422 | 0.03119 |
| Policy predicting the rating gap | 114,803 people | 0.00329 | 0.00153 |
| Log providers predicting the gap, instrumental variables (IV) | 114,803 people | 0.03158 | 0.01412 |

The policy predictor is the natural log of the state index. The IV regression gives each respondent equal weight. Counties with more respondents therefore count more. Dividing 0.00329 by 0.10422 yields the published 0.032 after rounding. The paper describes two samples, but the fitted IV uses the respondent sample in both stages. [Full coefficients](tabs/table1.csv) · [Omit one state at a time](tabs/omit_state.csv) · [Alternative specifications](tabs/sensitivity.csv)

The data allow substantial differences by year and political interest. The separate media studies find more partisan browsing among broadband users. Those comparisons do not establish how much of the candidate rating gap arose through browsing.

## Reproduce

From the repository root with R and Make installed, run

```sh
make setup
make check
```

Setup installs missing packages in the ignored local library. The analysis runs offline. For the versions used here, install renv and run `Rscript -e 'dir.create(".lib", showWarnings=FALSE); renv::restore(library=".lib", prompt=FALSE)'` before building. [renv.lock](renv.lock) records R 4.6.0 and package versions.

* `make verify` checks all 33 original files against the [Dataverse MD5 values](data/MD5).
* `make analysis` rebuilds Tables 1, 2, C1, D1–D4 and sensitivity checks.
* `make media` rebuilds the policy checks, matching analyses, Tables E2–E5 and six figures.
* `make check` runs both builds and [tests](tests/check.R) the resulting tables, intervals and figures.

[Original files](data/original) preserve Dataverse version 1.2, including historical R code. [Current code](R) starts from the deposited analysis files. The [analysis notes](docs/analysis.md) identify the missing inputs for Table E1 and explain differences from the paper. Tables are CSV files with unrounded estimates.

[State map](figs/1.png) · [Subscriptions](figs/2.png) · [comScore minutes](figs/3.png) · [ANES visits](figs/4.png) · [Policy scores](figs/A1.png) · [High-speed use](figs/C1.png)
