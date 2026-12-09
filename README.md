# Predicting Market Impact Using Warranty Claims and Customer Satisfaction Scores

*Exploratory Data Analysis and Statistical Inference in R*

**Author:** Gomolemo Sebothoma

> **Please note:** this repository is a **reproduction** of a first year Statistical Inference project I completed at university,
> not the exact original. I rebuilt the analysis from my own notes and report outputs to show my
> work. The **dataset is simulated**, the code was rewritten, and parts of the write-up were changed
> and extended. Results therefore differ slightly from the submitted version. This repository does
> not contain the original submission, the original data, or any marks or feedback.

---

## Overview

An analysis of 244 vehicle records from six South African provinces, looking at how **warranty claims**
and **customer satisfaction** relate to a vehicle's **market impact score**.

The report covers:

- **Exploratory data analysis:** summary statistics, skewness and kurtosis, categorical distributions,
  scatter plot with regression line, boxplots by province, model-by-province heatmap.
- **Statistical inference:**
  - 95% *t* confidence interval for mean market impact
  - Poisson goodness-of-fit test (chi-squared) for warranty claims
  - Welch one-sided *t*-test: do hatchbacks have higher market impact?
  - ANOVA across car models and provinces
  - Multiple linear regression (added to the original)

---

## Main findings (on the simulated data)

- Customer satisfaction is linked to market impact, but only **moderately** (r ≈ 0.29, R² ≈ 8%).
- Warranty claims are **overdispersed**: the variance is about 3 times the mean, which is more than a Poisson model allows. The Poisson model is clearly rejected.
- There is **no significant evidence** that hatchbacks have a higher mean market impact than other vehicles.
- The data are observational, so the findings show links, not causes.

---

## Repository structure

```
.
├── report.qmd                 # The full report (Quarto): text, code and results
├── styles.css                 # Report styling
├── references.bib             # Bibliography
├── data/
│   └── car_data.csv           # SIMULATED dataset (244 rows, 6 columns)
├── scripts/
│   └── install_packages.R     # Installs the required R packages
└── docs/
    └── REVIEW_NOTES.md        # Notes on what I corrected or strengthened, and why
```

---

## Data

`data/car_data.csv` is **simulated**. It is not real vehicle data.

| Column | Description |
|:--|:--|
| `id` | Record identifier |
| `region` | Province (Eastern Cape, Free State, Gauteng, KwaZulu-Natal, Northern Cape, Western Cape) |
| `car_model` | Hatchback, Sedan or Compact SUV |
| `number_of_warranty_claims` | Count of warranty claims for the vehicle |
| `customer_satisfaction_score` | Satisfaction on a 1 to 10 scale |
| `market_impact_score` | Influence on brand reputation or market performance |

I made the warranty claims unrelated to market impact on purpose, because the original
report did not look at that link. **Do not use this data to draw real-world conclusions.**
If you have a dataset with the same columns, replace `data/car_data.csv` and re-render. The numbers in the
text update by themselves, but you should re-read the explanations to check they still match your results.

---

## How to run

Requirements: **R ≥ 4.1** and **Quarto ≥ 1.4** ([quarto.org](https://quarto.org)).

```r
source("scripts/install_packages.R")   # once
```

```bash
quarto render report.qmd               # produces report.html (self-contained)
```

---

## Notes on the analysis

I reviewed my original reasoning and corrected, improved or added some claims. The details are in
[`docs/REVIEW_NOTES.md`](docs/REVIEW_NOTES.md).

---

## Tools

R, Quarto, `ggplot2`, `dplyr`, `tidyr`, `skimr`, `e1071`, `knitr`.
