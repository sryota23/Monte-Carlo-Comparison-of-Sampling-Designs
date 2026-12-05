# What changes when we sample the same 1,000 students in different ways?

Suppose a university can ask 100 students how many hours they study each week. It has a list of 1,000 students and knows each student's academic year. Should it pick names at random, reserve places for each year, or simply take every tenth name? I built a synthetic population so I could check each answer against a mean I knew exactly.

## Building a population that could distinguish the methods

I generated 250 students per academic year. Baseline weekly hours came from normal distributions with means of 10, 15, 20, and 25 hours and standard deviations of 2, 4, 6, and 10. This gave academic year two roles: students in later years typically studied longer, and their hours also varied more.

To test whether list order mattered, I added nine hours to the first student in each block of ten and subtracted one hour from each of the other nine. I set negative totals to zero. The resulting mean was **17.2433 hours per week**. I kept these same 1,000 records throughout the experiment so differences between runs would come from drawing samples.

## Drawing and checking the samples

I ran 5,000 replications per condition. Simple random sampling provided two benchmarks: one allowed repeat selections, and the other drew 100 distinct students. For stratified sampling, I drew students independently within each year. Proportional allocation gave each year 25 places. Neyman allocation used the spread of hours within each year to assign 14, 20, 26, and 40 places. Each year still contributed one quarter of the estimated population mean.

For systematic sampling, I chose a starting position uniformly from 1 through 10 and took every tenth student. In one condition I shuffled the list before every draw. In the other I kept its original order. Both used the same interval calculation as simple random sampling without replacement, making it possible to check how that calculation performed under each ordering.

For every sample, I recorded the estimated mean and whether its nominal 95% confidence interval contained 17.2433 hours (using the unrounded mean in the calculation). The variance below measures how much the estimated mean varied across samples. Coverage is the percentage of intervals that contained the true mean.

| Sampling condition | Simulated variance (hours²) | Exact design variance (hours²) | Simulated coverage |
| --- | ---: | ---: | ---: |
| Simple random, without replacement | 0.7073 | 0.7058 | 94.78% |
| Simple random, with replacement | 0.7739 | 0.7835 | 94.48% |
| Stratified, proportional | 0.4801 | 0.4628 | 94.02% |
| Stratified, Neyman | 0.3855 | 0.3932 | 94.70% |
| Systematic, reshuffled each time | 0.7199 | 0.7058 | 94.64% |
| Systematic, fixed periodic order | 10.5359 | 10.4646 | 69.62% |

## Why the starting position mattered

The fixed-order sample always contained 25 students from each academic year. Yet starting at position 1 selected *only* students who had received the nine-hour increase. Their mean was 26.88 hours, and their interval ran from 25.27 to 28.50 hours. Even perfect balance across years could leave a sample unrepresentative of positions within the cycle.

There were only ten possible starts, so I could check every interval directly. Starts 1, 5, and 9 missed the population mean. The other seven covered it, giving **exactly 70% coverage**. The simulation estimate of 69.62% was within one Monte Carlo standard error (0.65 percentage points) of that result. A random start made the mean unbiased across all possible samples, but the variation *within* a single sample failed to capture the large shift *between* starts.

## What carries over to a survey?

For this population, allocating more places to the most variable year gave the most precise estimate. In a real survey, that choice would require pilot data or previous estimates of variation by year. The systematic result also depends on how the list was built: a fresh shuffle gave every set of 100 students the same selection probability as simple random sampling without replacement. Keeping a cycle that matched the sampling interval produced a very different outcome. These comparisons concern one constructed population, one sample size, and equal sampling costs.

To follow the calculations, start at `population-generation` in the [R script](FinalProject.R), then look for `combined-results` for the six-condition comparison and `exact-systematic-coverage` for the ten-start check. The [README](README.md) gives the command to reproduce the tables and plots.
