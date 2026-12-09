# Predicting Market Impact Using Warranty Claims and Customer Satisfaction Scores

*Exploratory Data Analysis and Statistical Inference*

**Author:** Gomolemo Sebothoma | **Published:** 2025

**Abstract.** This report looks at 244 cars from six provinces in South Africa. It checks how customer satisfaction and warranty claims are linked to a car's market impact score. Happier customers go with a higher market impact, but the link is only moderate. Warranty claims vary more than a Poisson model expects. There is no clear proof that hatchbacks do better than other cars. The data is observational, so we can only talk about links, not causes.

---

> **Note:** This is a reproduction of a university project. The data is simulated, so the numbers are a little different from the original.

# Introduction

In this report we look at how customer feedback is linked to how well a car does in the market. We use two things a company can measure: warranty claims (how often a car has problems) and customer satisfaction (how happy the owner is).

We want to answer four questions:

1.  How are the cars spread across car models and provinces?
2.  Is customer satisfaction linked to market impact?
3.  Can the number of warranty claims be described by a Poisson distribution?
4.  Do hatchbacks have a higher market impact than other cars?

The methods come from the STAS102 course (Friskin et al. 2025). The work was done in R (R Core Team 2025).

# Data

First we load the packages we need.

``` r
library(dplyr)
library(tidyr)
library(ggplot2)
library(skimr)
library(e1071)
library(knitr)
```

Then we read the data and store it in `car_data`.

``` r
car_data <- read.csv("data/car_data.csv")
```

The data has these columns:

| Column | What it means |
|:---|:---|
| `id` | Number for each car |
| `region` | Province where the data was collected |
| `car_model` | Hatchback, Sedan or Compact SUV |
| `number_of_warranty_claims` | How many warranty claims the car had |
| `customer_satisfaction_score` | How happy the customer is, from 1 to 10 |
| `market_impact_score` | How much the car helps the brand or sells in the market |

These are the first six cars:

``` r
kable(head(car_data))
```

| id | region | car_model | number_of_warranty_claims | customer_satisfaction_score | market_impact_score |
|---:|:---|:---|---:|---:|---:|
| 1 | Eastern Cape | Hatchback | 5 | 6.9 | 6.67 |
| 2 | Eastern Cape | Hatchback | 2 | 6.9 | 6.46 |
| 3 | Eastern Cape | Hatchback | 3 | 7.8 | 7.60 |
| 4 | Eastern Cape | Compact SUV | 4 | 5.5 | 6.29 |
| 5 | KwaZulu-Natal | Hatchback | 2 | 6.4 | 6.37 |
| 6 | Free State | Compact SUV | 3 | 7.0 | 7.63 |

We count the cars and save the number, so we can use it in the text.

``` r
number_of_cars <- nrow(car_data)
```

The data has 244 cars.

# Descriptive Statistics

## Summary Statistics

First, a quick summary of every column.

``` r
skim(car_data)
```

|                                                  |          |
|:-------------------------------------------------|:---------|
| Name                                             | car_data |
| Number of rows                                   | 244      |
| Number of columns                                | 6        |
| \_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_   |          |
| Column type frequency:                           |          |
| character                                        | 2        |
| numeric                                          | 4        |
| \_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_ |          |
| Group variables                                  | None     |

Data summary

**Variable type: character**

| skim_variable | n_missing | complete_rate | min | max | empty | n_unique | whitespace |
|:--------------|----------:|--------------:|----:|----:|------:|---------:|-----------:|
| region        |         0 |             1 |   7 |  13 |     0 |        6 |          0 |
| car_model     |         0 |             1 |   5 |  11 |     0 |        3 |          0 |

**Variable type: numeric**

| skim_variable | n_missing | complete_rate | mean | sd | p0 | p25 | p50 | p75 | p100 | hist |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|:---|
| id | 0 | 1 | 122.50 | 70.58 | 1.00 | 61.75 | 122.50 | 183.25 | 244.00 | \<U+2587\>\<U+2587\>\<U+2587\>\<U+2587\>\<U+2587\> |
| number_of_warranty_claims | 0 | 1 | 4.02 | 3.52 | 0.00 | 1.00 | 3.00 | 5.00 | 17.00 | \<U+2587\>\<U+2585\>\<U+2582\>\<U+2581\>\<U+2581\> |
| customer_satisfaction_score | 0 | 1 | 6.95 | 0.80 | 4.60 | 6.47 | 6.90 | 7.50 | 9.00 | \<U+2581\>\<U+2583\>\<U+2587\>\<U+2586\>\<U+2581\> |
| market_impact_score | 0 | 1 | 7.07 | 0.94 | 4.65 | 6.40 | 7.14 | 7.68 | 9.47 | \<U+2582\>\<U+2585\>\<U+2587\>\<U+2586\>\<U+2581\> |

Now we check for missing values.

``` r
number_missing <- sum(is.na(car_data))
```

The data has 0 missing values, so we don’t need to fix anything.

Next we look closer at the three number columns. We give each one a short name.

``` r
claims <- car_data$number_of_warranty_claims
satisfaction <- car_data$customer_satisfaction_score
market_impact <- car_data$market_impact_score
```

**Skewness** tells us if the data leans to one side. Zero means balanced. A positive number means a long tail on the right, so a few very high values.

**Kurtosis** tells us if there are more extreme values than a normal bell curve. Zero means the same as a bell curve. A positive number means more extreme values.

``` r
claims_skewness <- skewness(claims)
satisfaction_skewness <- skewness(satisfaction)
market_impact_skewness <- skewness(market_impact)

claims_kurtosis <- kurtosis(claims)
satisfaction_kurtosis <- kurtosis(satisfaction)
market_impact_kurtosis <- kurtosis(market_impact)
```

We put the results in one table.

``` r
summary_table <- data.frame(
  column = c("Warranty claims", "Satisfaction", "Market impact"),
  mean = c(mean(claims), mean(satisfaction), mean(market_impact)),
  median = c(median(claims), median(satisfaction), median(market_impact)),
  sd = c(sd(claims), sd(satisfaction), sd(market_impact)),
  skewness = c(claims_skewness, satisfaction_skewness, market_impact_skewness),
  kurtosis = c(claims_kurtosis, satisfaction_kurtosis, market_impact_kurtosis)
)

kable(summary_table, digits = 2)
```

| column          | mean | median |   sd | skewness | kurtosis |
|:----------------|-----:|-------:|-----:|---------:|---------:|
| Warranty claims | 4.02 |   3.00 | 3.52 |     1.43 |     2.08 |
| Satisfaction    | 6.95 |   6.90 | 0.80 |     0.02 |     0.07 |
| Market impact   | 7.07 |   7.14 | 0.94 |    -0.19 |    -0.27 |

**Warranty claims** lean to the right (skewness 1.43). Most cars have a few claims, but some have a lot. The kurtosis is 2.08, so there are more extreme values than a bell curve.

There is one more thing to notice. A Poisson distribution has a variance equal to its mean. Let’s check this for our claims.

``` r
claims_mean <- mean(claims)
claims_variance <- var(claims)
variance_to_mean <- claims_variance / claims_mean
```

The mean is 4.02 and the variance is 12.4. That is about 3.1 times bigger. We will test this properly later.

**Customer satisfaction** is almost balanced. Skewness is 0.02 and kurtosis is 0.07, both close to zero. It looks a lot like a bell curve.

**Market impact** is also close to balanced. Skewness is -0.19, a very small lean to the left. Kurtosis is -0.27, so slightly fewer extreme values than a bell curve.

Only warranty claims are clearly different from a bell curve.

## Car Models and Provinces

These two columns hold categories, so we count how many cars are in each one.

``` r
model_counts <- table(car_data$car_model)
region_counts <- table(car_data$region)
```

Here is a bar chart for the car models.

``` r
ggplot(car_data, aes(x = car_model)) +
  geom_bar(fill = "#3b4a7a") +
  labs(x = "Car model", y = "Number of cars")
```

<figure>
<img src="figures/01-car-models.png" alt="Number of cars by car model" />
<figcaption aria-hidden="true">Number of cars by car model</figcaption>
</figure>

And one for the provinces.

``` r
ggplot(car_data, aes(x = region)) +
  geom_bar(fill = "#3b4a7a") +
  labs(x = "Province", y = "Number of cars") +
  theme(axis.text.x = element_text(angle = 30, hjust = 1))
```

<figure>
<img src="figures/02-provinces.png" alt="Number of cars by province" />
<figcaption aria-hidden="true">Number of cars by province</figcaption>
</figure>

The same counts as tables:

``` r
model_table <- as.data.frame(model_counts)
colnames(model_table) <- c("Car model", "Number of cars")
kable(model_table)
```

| Car model   | Number of cars |
|:------------|---------------:|
| Compact SUV |             72 |
| Hatchback   |             83 |
| Sedan       |             89 |

``` r
region_table <- as.data.frame(region_counts)
colnames(region_table) <- c("Province", "Number of cars")
kable(region_table)
```

| Province      | Number of cars |
|:--------------|---------------:|
| Eastern Cape  |             65 |
| Free State    |             33 |
| Gauteng       |             67 |
| KwaZulu-Natal |             45 |
| Northern Cape |             16 |
| Western Cape  |             18 |

We save the biggest and smallest groups so we can write about them.

``` r
biggest_model <- names(which.max(model_counts))
biggest_model_count <- max(model_counts)

smallest_model <- names(which.min(model_counts))
smallest_model_count <- min(model_counts)

biggest_region <- names(which.max(region_counts))
biggest_region_count <- max(region_counts)

smallest_region <- names(which.min(region_counts))
smallest_region_count <- min(region_counts)
```

The three car models are fairly even. Sedan has the most cars (89) and Compact SUV has the fewest (72).

The provinces are less even. Gauteng has the most cars (67) and Northern Cape has the fewest (16).

These counts only tell us who is in the data. They do not tell us which cars people like most or how big each car’s share of the market is. Small groups are also harder to learn from, so we should be careful when we compare provinces later.

## Satisfaction and Market Impact

A scatter plot shows two number columns together. Each dot is one car. The blue line is the line of best fit, the straight line that sits closest to all the dots.

``` r
ggplot(car_data, aes(x = customer_satisfaction_score, y = market_impact_score)) +
  geom_point(alpha = 0.6) +
  geom_smooth(method = "lm", formula = y ~ x, color = "#3b4a7a") +
  labs(x = "Customer satisfaction score", y = "Market impact score")
```

<figure>
<img src="figures/03-scatter.png" alt="Customer satisfaction and market impact" />
<figcaption aria-hidden="true">Customer satisfaction and market impact</figcaption>
</figure>

The line goes up, so happier customers go with a higher market impact. To see how strong the link is, we use the **correlation**. It is a number between -1 and 1. Zero means no link, and the closer to 1 the stronger the link.

``` r
correlation <- cor(satisfaction, market_impact)
```

Squaring the correlation tells us how much of the changes in market impact the satisfaction score explains.

``` r
share_explained <- correlation^2
```

We also fit the line of best fit to get its slope. The slope tells us how much market impact goes up for every extra satisfaction point.

``` r
best_fit_line <- lm(market_impact ~ satisfaction)
slope <- unname(coef(best_fit_line)[2])
```

The correlation is 0.29. The slope is 0.34, so each extra satisfaction point goes with about 0.34 more market impact points.

Satisfaction explains about 8% of the changes in market impact. The link is real, but the dots are spread out around the line, so satisfaction is only part of the story.

Also, this is not proof that satisfaction causes a higher market impact. It only shows the two go together.

## Scores by Province

A boxplot shows how a column is spread out. The box covers the middle half of the cars, and the line inside it is the median (the middle value). Dots outside the lines are unusual cars.

Here is market impact for each province.

``` r
ggplot(car_data, aes(x = region, y = market_impact_score)) +
  geom_boxplot(fill = "#3b4a7a", alpha = 0.6) +
  labs(x = "Province", y = "Market impact score") +
  theme(axis.text.x = element_text(angle = 30, hjust = 1))
```

<figure>
<img src="figures/04-boxplot-market-impact.png" alt="Market impact score by province" />
<figcaption aria-hidden="true">Market impact score by province</figcaption>
</figure>

And customer satisfaction for each province.

``` r
ggplot(car_data, aes(x = region, y = customer_satisfaction_score)) +
  geom_boxplot(fill = "#fec60f", alpha = 0.6) +
  labs(x = "Province", y = "Customer satisfaction score") +
  theme(axis.text.x = element_text(angle = 30, hjust = 1))
```

<figure>
<img src="figures/05-boxplot-satisfaction.png" alt="Customer satisfaction score by province" />
<figcaption aria-hidden="true">Customer satisfaction score by province</figcaption>
</figure>

We find the median market impact of each province.

``` r
region_medians <- tapply(market_impact, car_data$region, median)

highest_median <- max(region_medians)
highest_region <- names(which.max(region_medians))

lowest_median <- min(region_medians)
lowest_region <- names(which.min(region_medians))
```

The median market impact goes from 6.7 in Western Cape to 7.39 in Northern Cape. Every province has some spread and a few unusual cars.

These boxplots only split the cars by province. They do not show how each car model does inside a province. For that, we work out the average market impact for every province and car model together.

``` r
cell_means <- aggregate(market_impact_score ~ region + car_model, data = car_data, FUN = mean)
cell_counts <- aggregate(market_impact_score ~ region + car_model, data = car_data, FUN = length)
```

We add the number of cars to the table, and make a label for each box in the chart.

``` r
cell_means$cars <- cell_counts$market_impact_score
cell_means$label <- paste0(round(cell_means$market_impact_score, 2), "\n(n=", cell_means$cars, ")")
```

Now we draw a heatmap. Each box is one province and car model. The colour shows the average market impact, and `n` is the number of cars in the box.

``` r
ggplot(cell_means, aes(x = car_model, y = region, fill = market_impact_score)) +
  geom_tile(color = "white") +
  geom_text(aes(label = label), size = 3, color = "white") +
  labs(x = "Car model", y = "Province", fill = "Average market impact")
```

<figure>
<img src="figures/06-heatmap.png" alt="Average market impact by province and car model" />
<figcaption aria-hidden="true">Average market impact by province and car model</figcaption>
</figure>

``` r
number_of_boxes <- nrow(cell_means)
smallest_box <- min(cell_means$cars)
small_boxes <- sum(cell_means$cars < 10)
```

The smallest box has only 4 cars, and 6 of the 18 boxes have fewer than 10 cars. An average from so few cars can change a lot with just one or two cars. So if one box looks very high or low, we should treat it as an idea to check later, not as a result.

# Statistical Inference

Until now we only described the cars in our data. Statistical inference goes one step further. It uses the cars we have to say something about all cars like them (Friskin et al. 2025).

## Confidence Interval for Market Impact

Our cars have an average market impact score. A different set of cars would give a slightly different average. A 95% confidence interval gives a range of values that the true average could reasonably be.

``` r
average_impact <- mean(market_impact)
ci_result <- t.test(market_impact)
ci_lower <- ci_result$conf.int[1]
ci_upper <- ci_result$conf.int[2]
```

The average market impact score is 7.07. The 95% confidence interval goes from 6.95 to 7.18.

This means that if we collected new samples again and again and built an interval each time, about 95% of those intervals would catch the true average. It does not mean that 95% of cars are between these two numbers.

## Do Warranty Claims Follow a Poisson Distribution?

A Poisson distribution is a common model for counting how often something happens. Warranty claims are counts, so it is a natural first choice. It has one number, the average (called lambda). We use the average number of claims.

``` r
lambda <- mean(claims)
```

Now we compare the real counts with what a Poisson distribution with this lambda would give. We group every car with 16 or more claims together.

``` r
claims_grouped <- pmin(claims, 16)
observed <- as.integer(table(factor(claims_grouped, levels = 0:16)))
```

For the Poisson counts, `dpois` gives the chance of each number of claims. Multiplying by the number of cars gives how many cars we would expect.

``` r
chance_0_to_15 <- dpois(0:15, lambda)
chance_16_or_more <- ppois(15, lambda, lower.tail = FALSE)
expected <- c(chance_0_to_15, chance_16_or_more) * number_of_cars
```

We put both in one table so we can draw them side by side.

``` r
labels <- c(0:15, "16+")

compare_table <- data.frame(
  claims = factor(rep(labels, 2), levels = labels),
  type = rep(c("Observed", "Poisson expected"), each = 17),
  cars = c(observed, expected)
)
```

``` r
ggplot(compare_table, aes(x = claims, y = cars, fill = type)) +
  geom_col(position = "dodge") +
  scale_fill_manual(values = c("Observed" = "#3b4a7a", "Poisson expected" = "#fec60f")) +
  labs(x = "Number of warranty claims", y = "Number of cars", fill = "")
```

<figure>
<img src="figures/07-poisson-comparison.png" alt="Real warranty claims compared with a Poisson distribution" />
<figcaption aria-hidden="true">Real warranty claims compared with a Poisson distribution</figcaption>
</figure>

The real data has more cars with very few claims, and more with a lot of claims, than the Poisson model expects. The model puts most cars in the middle.

We can test this with a chi-squared test. The two ideas we compare are:

- **Null hypothesis:** the number of claims follows a Poisson distribution with our lambda.
- **Alternative hypothesis:** it does not.

To keep the groups big enough, we count each number from 0 to 7 on its own, and put 8 or more into one group.

``` r
claims_for_test <- pmin(claims, 8)
observed_for_test <- as.integer(table(factor(claims_for_test, levels = 0:8)))

chance_0_to_7 <- dpois(0:7, lambda)
chance_8_or_more <- ppois(7, lambda, lower.tail = FALSE)
chances <- c(chance_0_to_7, chance_8_or_more)
```

``` r
chi_result <- chisq.test(observed_for_test, p = chances)
chi_square <- unname(chi_result$statistic)
p_value <- chi_result$p.value
```

The test statistic is 176.2 and the p-value is 6.46e-34. This is far smaller than 0.05, so we reject the null hypothesis. Warranty claims do not follow a Poisson distribution.

One more detail. We worked out lambda from the same data, which costs one extra degree of freedom. The p-value below accounts for that.

``` r
groups <- length(observed_for_test)
degrees_of_freedom <- groups - 1 - 1
p_value_adjusted <- pchisq(chi_square, degrees_of_freedom, lower.tail = FALSE)
```

With 7 degrees of freedom the p-value is 1.24e-34. We reach the same answer.

**What this means:** the claims vary more than a Poisson model allows. We saw this earlier, when the variance was about 3.1 times the mean. A Poisson model would give poor predictions of how many repairs to expect, especially for cars with many claims.

## Do Hatchbacks Have a Higher Market Impact?

The company thinks hatchbacks get a higher market impact score than other cars. We test this idea with two competing statements:

- **Null hypothesis:** hatchbacks and other cars have the same average market impact.
- **Alternative hypothesis:** hatchbacks have a higher average market impact.

First we split the market impact scores into two groups.

``` r
hatchbacks <- market_impact[car_data$car_model == "Hatchback"]
other_cars <- market_impact[car_data$car_model != "Hatchback"]
```

We count the cars in each group and find their averages.

``` r
number_of_hatchbacks <- length(hatchbacks)
number_of_other_cars <- length(other_cars)

average_hatchbacks <- mean(hatchbacks)
average_other_cars <- mean(other_cars)
difference <- average_hatchbacks - average_other_cars
```

There are 83 hatchbacks and 161 other cars. The hatchbacks average 7.11 and the other cars average 7.04. The difference is 0.07.

The test we use assumes the two groups are equally spread out. We check this by comparing their standard deviations.

``` r
spread_hatchbacks <- sd(hatchbacks)
spread_other_cars <- sd(other_cars)
```

The spread is 0.9 for hatchbacks and 0.96 for other cars. These are close, so the assumption is reasonable.

Now we run the test. We use `alternative = "greater"` because the company expects hatchbacks to be higher, not just different.

``` r
test_result <- t.test(hatchbacks, other_cars, var.equal = TRUE, alternative = "greater")
test_statistic <- unname(test_result$statistic)
test_p_value <- test_result$p.value
```

The test statistic is 0.51 and the p-value is 0.3.

The p-value is bigger than 0.05, so we **cannot reject the null hypothesis**. The difference we see between the two groups is small enough that it could easily be random. We have no clear evidence that hatchbacks do better.

This does not prove hatchbacks and other cars are the same. It only means our data gives no support for the company’s idea.

# Summary

## Main Findings

1.  **The cars:** the three car models are fairly even, but the provinces are not. Gauteng has the most cars and Northern Cape the fewest. These counts only describe our data, not the whole market.
2.  **Satisfaction and market impact:** happier customers go with a higher market impact. The correlation is 0.29, so the link is real but only moderate. Satisfaction explains about 8% of the changes in market impact.
3.  **Warranty claims:** the claims do not follow a Poisson distribution (p-value 1.24e-34). The variance is about 3.1 times the mean, so the claims vary more than a Poisson model allows.
4.  **Hatchbacks:** we have no clear evidence that hatchbacks do better than other cars (p-value 0.3).

## Limitations

- The data is observational, so we can only talk about links, not causes.
- We do not know how the market impact score was worked out.
- Some province and car model groups have very few cars.
- We do not know how the cars in the data were chosen, so the results may not apply to the whole market.

## Conclusion

Customer satisfaction has a moderate link with market impact. Warranty claims vary more than a Poisson model expects, and we have no clear evidence that hatchbacks do better than other cars. To learn more we would need a better model for the claims and more cars in each province and car model.

# Sources

The analysis was done in R (R Core Team 2025) and the report was built with Quarto (Allaire et al. 2022). We used the packages dplyr (Wickham et al. 2023), tidyr (Wickham et al. 2024), ggplot2 (Wickham 2016), skimr (Waring et al. 2022) and e1071 (Meyer et al. 2024). The Poisson distribution is covered in the STAS101 lecture notes (Clohessy et al. 2024).

# References

<div id="refs" class="references csl-bib-body hanging-indent">

<div id="ref-quarto" class="csl-entry">

Allaire, J. J., Charles Teague, Carlos Scheidegger, Yihui Xie, and Christophe Dervieux. 2022. *Quarto*. <https://doi.org/10.5281/zenodo.5960048>.

</div>

<div id="ref-stas101" class="csl-entry">

Clohessy, Chantelle, Gerhard Mels, and David Friskin. 2024. *Lecture Notes for STAS101: Probability Theory*. Nelson Mandela University.

</div>

<div id="ref-stas102" class="csl-entry">

Friskin, D., G. Mels, A. Gqwaka, and W. Brettenny. 2025. *STAS102: Introduction to Statistical Inference*. Nelson Mandela University, Faculty of Science.

</div>

<div id="ref-meyer_e1071" class="csl-entry">

Meyer, David, Evgenia Dimitriadou, Kurt Hornik, Andreas Weingessel, and Friedrich Leisch. 2024. *E1071: Misc Functions of the Department of Statistics, Probability Theory Group (Formerly: E1071), TU Wien*. <https://CRAN.R-project.org/package=e1071>.

</div>

<div id="ref-rcore" class="csl-entry">

R Core Team. 2025. *R: A Language and Environment for Statistical Computing*. R Foundation for Statistical Computing. <https://www.R-project.org/>.

</div>

<div id="ref-waring_skimr" class="csl-entry">

Waring, Elin, Michael Quinn, Amelia McNamara, Eduardo Arino de la Rubia, Hao Zhu, and Shannon Ellis. 2022. *Skimr: Compact and Flexible Summaries of Data*. <https://CRAN.R-project.org/package=skimr>.

</div>

<div id="ref-wickham2016" class="csl-entry">

Wickham, Hadley. 2016. *Ggplot2: Elegant Graphics for Data Analysis*. Springer-Verlag New York. <https://ggplot2.tidyverse.org>.

</div>

<div id="ref-wickham_dplyr" class="csl-entry">

Wickham, Hadley, Romain François, Lionel Henry, Kirill Müller, and Davis Vaughan. 2023. *Dplyr: A Grammar of Data Manipulation*. <https://dplyr.tidyverse.org>.

</div>

<div id="ref-wickham_tidyr" class="csl-entry">

Wickham, Hadley, Davis Vaughan, and Maximilian Girlich. 2024. *Tidyr: Tidy Messy Data*. <https://tidyr.tidyverse.org>.

</div>

</div>
