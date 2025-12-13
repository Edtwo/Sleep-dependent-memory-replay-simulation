# Sleep-Dependent Memory Replay Simulation

A MATLAB simulation exploring how replay strength, replay selection, replay timing, and nap duration affect the recall of randomly generated binary memory patterns.

**Project type:** Computational / simulation-based science fair project  
**Primary script:** `matlab/SleepMemoryReplay_ScienceFairBoard_G0toG5.m`  
**Outputs:** Six figures (G0–G5) and summary CSV files in `plots/`

## Research question

How do changes in simulated sleep-dependent memory replay affect memory-pattern recall, and can more structured replay partially compensate for disrupted replay conditions?

## What the model investigates

| Figure | Question | Comparison |
|---|---|---|
| G0 | What does added replay variability look like? | Smooth reference signal vs. the same signal with synthetic random noise |
| G1 | Does replay strength have a threshold-like relationship with recall? | A sweep of replay-strength values |
| G2 | Does replay selection matter when total replay is held constant? | Uniform vs. selective replay |
| G3 | Does replay timing matter when total replay is held constant? | Bursty vs. distributed replay |
| G4 | Can a combined structured-replay intervention improve the ADHD-like model condition? | Neurotypical reference, ADHD-like baseline, structured-replay intervention |
| G5 | How does the model respond to different nap durations? | No nap, 20-minute, 50-minute, and 90-minute nap conditions |

## Requirements

- MATLAB with support for local functions in scripts.
- The script uses `exportgraphics`, `writetable`, `table`, and standard plotting functions.

## Run the simulation

1. Download or clone this repository.
2. Open MATLAB and set the Current Folder to the repository directory.
3. Run:

   ```matlab
   matlab/SleepMemoryReplay_ScienceFairBoard_G0toG5
   ```

4. The script creates a `plots/` folder containing PNG figures and CSV summaries.

The script sets `rng(1)` for repeatable pseudorandom results. It also sets `keepFiguresOpen = true`, so figures remain open after export.

## Model overview

Each trial creates random binary memories. A memory is represented as a row of zeros and ones. The model converts each bit into an initial stored-confidence value, applies daytime forgetting, simulates replay during sleep or a nap, and evaluates recall using a fixed threshold.

The processing sequence is:

`Random memories → Wake encoding → Daytime forgetting → Sleep / nap replay → Threshold retrieval → Pattern accuracy`

The dependent variable is **pattern recall accuracy**: the fraction of memory rows for which every retrieved bit matches the original binary pattern.

## Important interpretation limits

This is a **computational model**, not a clinical study and not a measurement of real neural activity or real students with ADHD. The ADHD-like condition is represented through selected model parameters such as reduced replay count, added replay noise, and replay timing assumptions. Those settings are simulation assumptions, not clinical measurements.

G0 is a conceptual signal illustration. Its noisy trace is mathematically generated and should not be described as an EEG recording or direct evidence of ADHD neural activity.

G4 combines multiple changes (selective replay, distributed timing, and reduced replay noise). It therefore tests the combined intervention rather than identifying the independent contribution of each component.

G5 also changes nap replay settings according to duration category. Its output should be interpreted as the behavior of the specified model assumptions, not as proof that a particular nap duration is optimal for people.

## Statistical outputs currently produced by the script

The script runs repeated simulation trials and exports condition means, standard deviations, and standard errors for G2–G4, plus mean and SEM summaries for G1 and G5. It plots 95% confidence intervals using `mean ± 1.96 × SEM`.

**The script does not currently calculate paired t-test p-values, effect sizes, or repeated-measures ANOVA results.** Do not report those tests as completed unless they are run separately and their outputs are added to the project.

## Project history

The team reports that the broader research work began in 2025. The exact day-by-day development history has not been reconstructed from contemporaneous Git commits. The repository's Git history records the dates on which files were actually added here; the retrospective project timeline is kept separately in [PROJECT_TIMELINE.md](PROJECT_TIMELINE.md).

## Repository contents

- `matlab/SleepMemoryReplay_ScienceFairBoard_G0toG5.m` — main MATLAB simulation.
- `plots/README.md` — instructions for generated graph and CSV outputs.
- `MODEL_ASSUMPTIONS.md` — explanation of the model's assumptions and limitations.
- `STATISTICAL_ANALYSIS.md` — description of the statistical summaries actually produced by the script.
- `PROJECT_TIMELINE.md` — retrospective, team-reported project timeline.
- `.gitignore` — excludes generated MATLAB and plot artifacts by default.

## Reproducibility

The random-number generator is initialized with `rng(1)`. This makes the pseudorandom sequence reproducible in the same MATLAB environment, although exact plotting or numerical behavior may vary across MATLAB versions.
