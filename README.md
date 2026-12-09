# Predicting Market Impact Using Warranty Claims and Customer Satisfaction Scores

*Exploratory Data Analysis and Statistical Inference in R*

**Author:** Gomolemo Sebothoma

> **Please note:** this repository is a **reproduction** of a first year Statistical Inference project I completed at university, not the exact original. I rebuilt the analysis from my own notes and report outputs to show my work. The **dataset is simulated**, the code was rewritten, and parts of the write-up were changed. Results therefore differ slightly from the submitted version. This repository does not contain the original submission, the original data, or any marks or feedback.

---

## Overview

An analysis of 244 cars from six South African provinces, looking at how **warranty claims** and **customer satisfaction** relate to a car's **market impact score**.

The report covers:

- **Exploring the data:**
  - summary numbers, skewness and kurtosis
  - bar charts and tables for car models and provinces
  - scatter plot with a line of best fit
  - boxplots and a heatmap by province and car model
- **Statistical inference:**
  - 95% confidence interval for the average market impact
  - chi-squared test to check if warranty claims follow a Poisson distribution
  - t-test to check if hatchbacks have a higher market impact than other cars

---

## Main findings (on the simulated data)

- Customer satisfaction is linked to market impact, but only **moderately**.
- Warranty claims vary more than a Poisson model allows, so the Poisson model is rejected.
- There is **no clear evidence** that hatchbacks have a higher market impact than other cars.
- The data is observational, so the findings show links, not causes.

---

## Still to come

I have not learned some methods yet, so they are **not** in this report:

- ANOVA (comparing the average of more than two groups)
- Multiple linear regression
- Models for counts that vary more than Poisson allows (such as the negative binomial)

I will add them and update this README as soon as I learn them.

---

## Files in this repo

```
.
├── report.qmd                 # The full report (text, code and results)
├── styles.css                 # Report colours and fonts
├── references.bib             # List of sources
├── data/
│   └── car_data.csv           # SIMULATED data (244 rows, 6 columns)
└── scripts/
    └── install_packages.R     # Installs the R packages needed
```

---

## Data

`data/car_data.csv` is **simulated**. It is not real car data.

| Column | What it means |
|:--|:--|
| `id` | Number for each car |
| `region` | Province (Eastern Cape, Free State, Gauteng, KwaZulu-Natal, Northern Cape, Western Cape) |
| `car_model` | Hatchback, Sedan or Compact SUV |
| `number_of_warranty_claims` | How many warranty claims the car had |
| `customer_satisfaction_score` | How happy the customer is, from 1 to 10 |
| `market_impact_score` | How much the car helps the brand or sells in the market |

**Please do not use this data to make real-world decisions.**

If you have your own data with the same columns, replace `data/car_data.csv` and build the report again. The numbers in the text update by themselves, but you should re-read the explanations to check they still match your results.

---

## How to run

You need **R (4.1 or higher)** and **Quarto (1.4 or higher)**. Get Quarto at [quarto.org](https://quarto.org).

1. Install the R packages (only once):

```r
source("scripts/install_packages.R")
```

2. Build the report:

```bash
quarto render report.qmd
```

This creates `report.html`, which you can open in any browser.
You can also read the finished report here: [report.md](report.md)

---

## Tools used

R, Quarto, `ggplot2`, `dplyr`, `tidyr`, `skimr`, `e1071`, `knitr`.
