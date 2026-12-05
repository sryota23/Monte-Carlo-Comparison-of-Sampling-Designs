# Final Project | STAT 410
# Extracted from FinalProject.Rmd in chunk order.
# Knitr-only formatting is replaced with base R output.
# Usage: Rscript FinalProject.R

# ---- setup ----
# Notebook-only setup: knitr::opts_chunk$set(echo = TRUE)

# ---- population-generation ----
set.seed(410)

# Population size and strata
N <- 1000
year <- rep(1:4, each = 250)

# Mean and SD for each academic year
mu <- c(10, 15, 20, 25)
sigma <- c(2, 4, 6, 10)

# Periodic effect: every 10th student
periodic_position <- rep(1:10, times = 100)
periodic_effect <- ifelse(periodic_position == 1, 9, -1)

# Generate weekly study hours
study_hours <- rnorm(
  N,
  mean = mu[year],
  sd = sigma[year]
) + periodic_effect

study_hours <- pmax(study_hours, 0)

# Create the finite population
population <- data.frame(
  student_id = 1:N,
  year = year,
  study_hours = study_hours,
  periodic_position = periodic_position
)

# Verify the population
nrow(population)
mean(population$study_hours)
table(population$year)

# ---- srswor-example ----
set.seed(411)

# Draw a sample of 100 students without replacement
n <- 100
sample_indices <- sample(1:N, size = n, replace = FALSE)
srswor_sample <- population[sample_indices, ]

# Sample mean
sample_mean <- mean(srswor_sample$study_hours)

# Estimated variance of the sample mean
sample_variance <- var(srswor_sample$study_hours)
estimated_variance <- (1 - n / N) * sample_variance / n

# 95% confidence interval
standard_error <- sqrt(estimated_variance)
CI_lower <- sample_mean - 1.96 * standard_error
CI_upper <- sample_mean + 1.96 * standard_error

# Display results
data.frame(
  Sample_Mean = sample_mean,
  Estimated_Variance = estimated_variance,
  CI_Lower = CI_lower,
  CI_Upper = CI_upper
)

# ---- srswr-example ----
set.seed(413)

# Draw 100 students with replacement
srswr_indices <- sample(1:N, size = n, replace = TRUE)
srswr_sample <- population[srswr_indices, ]

# Sample mean
srswr_mean <- mean(srswr_sample$study_hours)

# Estimated variance (with replacement)
srswr_vhat <- var(srswr_sample$study_hours) / n

# 95% confidence interval
srswr_margin <- 1.96 * sqrt(srswr_vhat)

data.frame(
  Sample_Mean = srswr_mean,
  Estimated_Variance = srswr_vhat,
  CI_Lower = srswr_mean - srswr_margin,
  CI_Upper = srswr_mean + srswr_margin
)

# ---- stratified-proportional-example ----
set.seed(415)

# Sample 25 students from each stratum
n_h <- 25
strata_samples <- lapply(1:4, function(h) {
  stratum <- population[population$year == h, ]
  stratum[sample(nrow(stratum), n_h, replace = FALSE), ]
})

# Combine sampled students
strat_sample <- do.call(rbind, strata_samples)

# Stratum weights and sample means
N_h <- as.numeric(table(population$year))
W_h <- N_h / N

stratum_means <- sapply(1:4, function(h) {
  mean(strat_sample$study_hours[strat_sample$year == h])
})

stratum_vars <- sapply(1:4, function(h) {
  var(strat_sample$study_hours[strat_sample$year == h])
})

# Stratified estimator
strat_mean <- sum(W_h * stratum_means)

# Estimated variance
strat_vhat <- sum(
  W_h^2 * (1 - n_h / N_h) * stratum_vars / n_h
)

# 95% confidence interval
strat_margin <- 1.96 * sqrt(strat_vhat)

data.frame(
  Sample_Mean = strat_mean,
  Estimated_Variance = strat_vhat,
  CI_Lower = strat_mean - strat_margin,
  CI_Upper = strat_mean + strat_margin
)

# ---- neyman-allocation ----
# True stratum standard deviations
S_h <- sapply(1:4, function(h) {
  sd(population$study_hours[population$year == h])
})

N_h <- as.numeric(table(population$year))
W_h <- N_h / N

# Neyman allocation before rounding
n_neyman_raw <- n * N_h * S_h / sum(N_h * S_h)

# Round while preserving total sample size of 100
n_neyman <- floor(n_neyman_raw)
remaining <- n - sum(n_neyman)

if (remaining > 0) {
  order_remainder <- order(
    n_neyman_raw - n_neyman,
    decreasing = TRUE
  )
  n_neyman[order_remainder[1:remaining]] <-
    n_neyman[order_remainder[1:remaining]] + 1
}

data.frame(
  Year = 1:4,
  Population_Size = N_h,
  True_SD = S_h,
  Raw_Allocation = n_neyman_raw,
  Final_Allocation = n_neyman
)

sum(n_neyman)

# ---- systematic-setup ----
# Systematic sampling interval
k <- N / n

# Fixed periodic ordering
periodic_pop <- population

# Systematic sampling function
systematic_sample <- function(data, start, k = 10) {
  positions <- seq(start, nrow(data), by = k)
  data[positions, ]
}

# Check all 10 possible samples under periodic ordering
periodic_means <- sapply(1:k, function(start) {
  sample_data <- systematic_sample(periodic_pop, start, k)
  mean(sample_data$study_hours)
})

data.frame(
  Start = 1:k,
  Sample_Mean = periodic_means
)

# ---- srswor-simulation ----
set.seed(412)

B <- 5000
true_mean <- mean(population$study_hours)

# Store simulation results
estimates <- numeric(B)
ci_covered <- logical(B)

for (b in 1:B) {
  indices <- sample(1:N, size = n, replace = FALSE)
  y <- population$study_hours[indices]

  # Sample mean and estimated variance
  estimates[b] <- mean(y)
  v_hat <- (1 - n / N) * var(y) / n

  # 95% confidence interval
  margin <- 1.96 * sqrt(v_hat)
  lower <- estimates[b] - margin
  upper <- estimates[b] + margin

  ci_covered[b] <- (lower <= true_mean && true_mean <= upper)
}

# Empirical performance
empirical_bias <- mean(estimates) - true_mean
empirical_variance <- var(estimates)
coverage <- mean(ci_covered)

# Theoretical variance under SRSWOR
theoretical_variance <- (1 - n / N) *
  var(population$study_hours) / n

# Monte Carlo standard error of estimated coverage
mcse_coverage <- sqrt(coverage * (1 - coverage) / B)

data.frame(
  Design = "SRSWOR",
  Bias = empirical_bias,
  Empirical_Variance = empirical_variance,
  Theoretical_Variance = theoretical_variance,
  Coverage = coverage,
  MCSE_Coverage = mcse_coverage
)

# ---- srswr-simulation ----
set.seed(414)

# Store simulation results
wr_estimates <- numeric(B)
wr_covered <- logical(B)

for (b in 1:B) {
  indices <- sample(1:N, size = n, replace = TRUE)
  y <- population$study_hours[indices]

  # Sample mean and estimated variance
  wr_estimates[b] <- mean(y)
  v_hat <- var(y) / n

  # 95% confidence interval
  margin <- 1.96 * sqrt(v_hat)
  lower <- wr_estimates[b] - margin
  upper <- wr_estimates[b] + margin

  wr_covered[b] <- (lower <= true_mean && true_mean <= upper)
}

# Empirical performance
wr_bias <- mean(wr_estimates) - true_mean
wr_empirical_variance <- var(wr_estimates)
wr_coverage <- mean(wr_covered)

# Exact theoretical variance under SRSWR
wr_theoretical_variance <- ((N - 1) / N) *
  var(population$study_hours) / n

# Monte Carlo standard error of coverage
wr_mcse_coverage <- sqrt(
  wr_coverage * (1 - wr_coverage) / B
)

srswr_results <- data.frame(
  Design = "SRSWR",
  Bias = wr_bias,
  Empirical_Variance = wr_empirical_variance,
  Theoretical_Variance = wr_theoretical_variance,
  Coverage = wr_coverage,
  MCSE_Coverage = wr_mcse_coverage
)

print(srswr_results)

# ---- stratified-proportional-simulation ----
set.seed(416)

prop_estimates <- numeric(B)
prop_covered <- logical(B)

# Population information for each stratum
N_h <- as.numeric(table(population$year))
W_h <- N_h / N
n_prop <- rep(25, 4)

# True stratum variances
S2_h <- sapply(1:4, function(h) {
  var(population$study_hours[population$year == h])
})

for (b in 1:B) {

  # Draw an SRSWOR sample within each stratum
  samples <- lapply(1:4, function(h) {
    y_h <- population$study_hours[population$year == h]
    sample(y_h, size = n_prop[h], replace = FALSE)
  })

  # Sample means and variances by stratum
  means_h <- sapply(samples, mean)
  vars_h <- sapply(samples, var)

  # Stratified estimate of population mean
  prop_estimates[b] <- sum(W_h * means_h)

  # Estimated variance of stratified mean
  v_hat <- sum(
    W_h^2 * (1 - n_prop / N_h) * vars_h / n_prop
  )

  # 95% confidence interval
  margin <- 1.96 * sqrt(v_hat)

  prop_covered[b] <- (
    prop_estimates[b] - margin <= true_mean &&
    true_mean <= prop_estimates[b] + margin
  )
}

# Monte Carlo results
prop_bias <- mean(prop_estimates) - true_mean
prop_empirical_variance <- var(prop_estimates)
prop_coverage <- mean(prop_covered)

# Exact theoretical variance
prop_theoretical_variance <- sum(
  W_h^2 * (1 - n_prop / N_h) * S2_h / n_prop
)

# Monte Carlo standard error for coverage
prop_mcse_coverage <- sqrt(
  prop_coverage * (1 - prop_coverage) / B
)

prop_results <- data.frame(
  Design = "Stratified Proportional",
  Bias = prop_bias,
  Empirical_Variance = prop_empirical_variance,
  Theoretical_Variance = prop_theoretical_variance,
  Coverage = prop_coverage,
  MCSE_Coverage = prop_mcse_coverage
)

print(prop_results)

# ---- neyman-simulation ----
set.seed(417)

neyman_estimates <- numeric(B)
neyman_covered <- logical(B)

for (b in 1:B) {

  # SRSWOR within each stratum using Neyman allocation
  samples <- lapply(1:4, function(h) {
    y_h <- population$study_hours[population$year == h]
    sample(y_h, size = n_neyman[h], replace = FALSE)
  })

  means_h <- sapply(samples, mean)
  vars_h <- sapply(samples, var)

  # Stratified population mean estimator
  neyman_estimates[b] <- sum(W_h * means_h)

  # Estimated variance
  v_hat <- sum(
    W_h^2 * (1 - n_neyman / N_h) *
      vars_h / n_neyman
  )

  # 95% confidence interval
  margin <- 1.96 * sqrt(v_hat)

  neyman_covered[b] <- (
    neyman_estimates[b] - margin <= true_mean &&
    true_mean <= neyman_estimates[b] + margin
  )
}

# Monte Carlo performance
neyman_bias <- mean(neyman_estimates) - true_mean
neyman_empirical_variance <- var(neyman_estimates)
neyman_coverage <- mean(neyman_covered)

# Exact theoretical variance under the chosen integer allocation
neyman_theoretical_variance <- sum(
  W_h^2 * (1 - n_neyman / N_h) *
    S2_h / n_neyman
)

# Monte Carlo standard error for coverage
neyman_mcse_coverage <- sqrt(
  neyman_coverage * (1 - neyman_coverage) / B
)

neyman_results <- data.frame(
  Design = "Stratified Neyman",
  Bias = neyman_bias,
  Empirical_Variance = neyman_empirical_variance,
  Theoretical_Variance = neyman_theoretical_variance,
  Coverage = neyman_coverage,
  MCSE_Coverage = neyman_mcse_coverage
)

print(neyman_results)

# ---- systematic-simulation ----
set.seed(418)

sys_random_estimates <- numeric(B)
sys_periodic_estimates <- numeric(B)

sys_random_covered <- logical(B)
sys_periodic_covered <- logical(B)

for (b in 1:B) {

  # Random ordering: reshuffle in every repetition
  random_indices <- sample(1:N, N, replace = FALSE)
  random_data <- population[random_indices, ]

  start_random <- sample(1:k, 1)
  sample_random <- systematic_sample(
    random_data, start_random, k
  )

  # Periodic ordering: fixed order, random start
  start_periodic <- sample(1:k, 1)
  sample_periodic <- systematic_sample(
    periodic_pop, start_periodic, k
  )

  # Store sample means
  sys_random_estimates[b] <- mean(sample_random$study_hours)
  sys_periodic_estimates[b] <- mean(sample_periodic$study_hours)

  # SRSWOR variance approximation for systematic samples
  v_random <- (1 - n / N) *
    var(sample_random$study_hours) / n

  v_periodic <- (1 - n / N) *
    var(sample_periodic$study_hours) / n

  # 95% confidence intervals
  margin_random <- 1.96 * sqrt(v_random)
  margin_periodic <- 1.96 * sqrt(v_periodic)

  sys_random_covered[b] <- (
    abs(sys_random_estimates[b] - true_mean) <= margin_random
  )

  sys_periodic_covered[b] <- (
    abs(sys_periodic_estimates[b] - true_mean) <= margin_periodic
  )
}

# Exact design variance for fixed periodic ordering
periodic_theoretical_variance <- mean(
  (periodic_means - true_mean)^2
)

# Random reshuffling is equivalent to SRSWOR
random_theoretical_variance <- theoretical_variance

# Summarize performance
systematic_results <- data.frame(
  Design = c("Systematic Random", "Systematic Periodic"),
  Bias = c(
    mean(sys_random_estimates) - true_mean,
    mean(sys_periodic_estimates) - true_mean
  ),
  Empirical_Variance = c(
    var(sys_random_estimates),
    var(sys_periodic_estimates)
  ),
  Theoretical_Variance = c(
    random_theoretical_variance,
    periodic_theoretical_variance
  ),
  Coverage = c(
    mean(sys_random_covered),
    mean(sys_periodic_covered)
  )
)

systematic_results$MCSE_Coverage <- sqrt(
  systematic_results$Coverage *
    (1 - systematic_results$Coverage) / B
)

print(systematic_results)

# ---- combined-results ----
# Combine results from all sampling designs
srswor_results <- data.frame(
  Design = "SRSWOR",
  Bias = empirical_bias,
  Empirical_Variance = empirical_variance,
  Theoretical_Variance = theoretical_variance,
  Coverage = coverage,
  MCSE_Coverage = mcse_coverage
)

all_results <- rbind(
  srswor_results,
  srswr_results,
  prop_results,
  neyman_results,
  systematic_results
)

print(all_results, digits = 8)

# ---- variance-comparison ----
png("figure1.png", width = 1500, height = 610, res = 230)
par(mar = c(4, 4.4, 0.7, 0.5), las = 1)
# First five conditions (excluding periodic ordering)
regular_results <- all_results[1:5, ]

variance_matrix <- rbind(
  Empirical = regular_results$Empirical_Variance,
  Theoretical = regular_results$Theoretical_Variance
)

barplot(
  variance_matrix,
  beside = TRUE,
  names.arg = c(
    "SRSWOR", "SRSWR", "Strat. Prop.",
    "Strat. Neyman", "Sys. Random"
  ),
  col = c("#325674", "#b7c8d4"),
  ylab = "Variance (hours squared)",
  ylim = c(0, 1),
  legend.text = TRUE,
  args.legend = list(x = "topright", bty = "n"),
  cex.names = 0.85
)
invisible(dev.off())

# ---- systematic-ordering-comparison ----
png("figure2.png", width = 1500, height = 610, res = 230)
par(mar = c(4, 4.4, 0.7, 0.5), las = 1)
barplot(
  rbind(
    Empirical = systematic_results$Empirical_Variance,
    Theoretical = systematic_results$Theoretical_Variance
  ),
  beside = TRUE,
  names.arg = c("Random", "Periodic"),
  col = c("#325674", "#b7c8d4"),
  ylab = "Variance (hours squared)",
  legend.text = TRUE,
  args.legend = list(x = "topleft", bty = "n")
)
invisible(dev.off())

# ---- exact-systematic-coverage ----
# Evaluate all 10 possible systematic samples
exact_covered <- sapply(1:k, function(start) {

  y <- systematic_sample(
    periodic_pop, start, k
  )$study_hours

  estimate <- mean(y)

  # SRSWOR-based variance approximation
  v_hat <- (1 - n / N) * var(y) / n

  margin <- 1.96 * sqrt(v_hat)

  abs(estimate - true_mean) <= margin
})

exact_coverage <- mean(exact_covered)

data.frame(
  Start = 1:k,
  Sample_Mean = periodic_means,
  CI_Covers_True_Mean = exact_covered
)

exact_coverage

# ---- Report summaries and exact intervals ----
print(aggregate(study_hours ~ year, population, mean))
print(data.frame(Year = 1:4, SD = S_h, Neyman = n_neyman))
print(true_mean, digits = 10)
exact_halfwidth <- sapply(seq_len(k), function(start) {
  y <- systematic_sample(periodic_pop, start, k)$study_hours
  1.96 * sqrt((1 - n / N) * var(y) / n)
})
exact_intervals <- data.frame(
  Start = seq_len(k), Mean = periodic_means,
  Lower = periodic_means - exact_halfwidth,
  Upper = periodic_means + exact_halfwidth,
  Covers = exact_covered
)
print(exact_intervals, digits = 8)
print(exact_coverage)
stopifnot(
  abs(mean(periodic_means) - true_mean) < 1e-12,
  sum(n_neyman) == n,
  exact_coverage == 0.70,
  all(sys_periodic_estimates %in% periodic_means)
)
