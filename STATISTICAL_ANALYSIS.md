# Statistical analysis

## Repeated simulation trials

The script runs multiple independent simulation trials for each condition. Each trial generates a new random set of binary memories and processes them through wake encoding, daytime forgetting, replay, and retrieval.

The dependent variable is **pattern recall accuracy**, defined as the proportion of memory patterns whose retrieved bits all match the original pattern after thresholding.

## Descriptive summaries

For each condition, the script calculates the sample mean and standard deviation across trials. It also calculates the standard error of the mean:

`SEM = SD / √n`

The plotted 95% confidence interval is approximated as:

`Mean ± 1.96 × SEM`

This interval is a normal-approximation confidence interval for the mean.

## Parameter sweep

For G1, the code varies replay strength while keeping the replay count fixed. It calculates mean pattern accuracy and SEM at each strength value. The curve is used to inspect whether recall changes gradually or shows a threshold-like transition.

## What the current MATLAB script does not calculate

The current script does **not** calculate:
- paired t-test statistics or p-values;
- paired effect sizes such as Cohen's dz;
- repeated-measures ANOVA;
- post-hoc comparison tests or multiple-comparison corrections;
- raw per-trial CSV files.

The script exports summary CSV files. If inferential tests are added later, their methods and results should be documented separately and should be based on the actual paired trial-level data.
