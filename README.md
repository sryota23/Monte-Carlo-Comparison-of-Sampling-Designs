# Monte Carlo Comparison of Sampling Designs

How well can a sample of 100 students estimate average weekly study hours in a population of 1,000? This STAT 410 project compares simple random sampling with and without replacement, proportional and Neyman stratified allocation, and systematic sampling on shuffled and periodic lists.

[Research walkthrough](STUDY.md) · [Presentation slides (.pptx)](STAT410_Project7.pptx) · [Analysis code (.R)](FinalProject.R)

The [population dataset](data/population.csv) contains one row per simulated student. The R script generates these 1,000 records using seed 410. Each row gives a synthetic student ID, academic year, weekly study hours, and position in the repeating 10-student cycle.

## Reproduce the analysis

From the repository directory, run:

```sh
Rscript --vanilla FinalProject.R
```

The script uses base R and fixed random seeds. It generates the synthetic population, runs 5,000 replications per condition, prints bias, empirical and theoretical variance, coverage, and Monte Carlo standard errors, and writes two plots (`figure1.png` and `figure2.png`) to the working directory.

## Findings

Neyman allocation gave the smallest empirical variance (0.3855 hours squared), compared with 0.7073 for simple random sampling without replacement. When the systematic interval matched the 10-student cycle, the nominal 95% interval covered the population mean in 69.62% of replications. Checking all 10 possible starts gave an exact coverage of 70%.
