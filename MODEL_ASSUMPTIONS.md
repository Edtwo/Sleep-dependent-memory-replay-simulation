# Model assumptions and limitations

## Memory representation

- Each trial generates a matrix of random binary memories.
- A row represents one memory; each column represents one bit in that memory.
- Binary values (0 and 1) are computational labels, not literal representations of a specific real-world memory.

## Wake encoding

The initial stored value is:

`S0(i,j) = 0.10 + 0.80 × M(i,j)`

Thus, an original 0 begins at 0.10 and an original 1 begins at 0.90. These values are chosen model parameters.

## Daytime forgetting

Stored values drift toward 0.50, representing increasing uncertainty. Random bit flips can also occur according to the configured daytime noise probability.

## Sleep replay

Replay moves a stored value toward the corresponding original bit. Replay strength controls the size of each update. Replay noise can randomly flip stored values.

## Selective replay

The code estimates each memory's certainty using its average distance from 0.50. It selects the least-certain memories first, then replays within that selected pool. This is an operational model of prioritizing uncertain memories; it does not directly model emotional importance, salience, or biological memory tagging.

## Replay timing

- Distributed replay divides the total replay events across ten time bins.
- Bursty replay concentrates the same total number of events in the first two bins.
- Between-bin drift and noise are used as a simplified interference mechanism.

These schedules are abstractions. They are not measured sleep-stage sequences.

## ADHD-like condition

The code uses a reduced replay count, replay noise, and fragmentation-related parameters to create an ADHD-like simulation condition. These are model assumptions used to explore possible mechanisms. They should not be presented as measured or universal characteristics of ADHD.

## Nap model

The nap-duration experiment uses 0, 20, 50, and 90 minutes. Nap replay events are drawn from a fixed total replay budget shared with the later night replay. The code also changes replay strength, noise, and selectivity by nap-duration category. The long-nap condition includes an additional modeled interference step.

Consequently, G5 does not isolate duration alone. It compares duration categories under the specific bundled assumptions encoded in the script.

## Outcome

A memory is counted as correctly recalled only if every retrieved bit in its row matches the original row. Pattern accuracy is the fraction of memory rows meeting that criterion.

## Interpretation

The outputs describe the behavior of this mathematical simulation. They do not establish that the modeled mechanisms occur in the same way or magnitude in human brains. The results are hypotheses and model-based predictions that would require empirical research to evaluate biologically.
