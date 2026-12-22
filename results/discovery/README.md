# Discovery, spread and retention

The 1,800 populations cover three tasks, three population sizes and two
scaffolding levels. All simulations used mu=0.15 and phi=0.98. Replicate
seeds are shared across tasks and scaffolding within each size.

In replay.mat, rows index populations. Columns 1 through 501 refer to
rounds 0 through 500. counts gives the number of exact holders. departures
counts agents who lost the target since the preceding round, starting
with zero. taskID 0, 1, 2 denotes smooth, opaque and strict sequence.
scaffold 0 and 1 denote tau 0 and 0.60. Join tables using N, task, tau
and seed, since row order can differ. Fractions and rates range from 0 to 1.
## Reading the tables

- target_replicates.csv contains event times per population. target_summary.csv reports valid counts, means, medians and standard errors. target_means.csv is a compact version. curves.csv distinguishes ever reaching a threshold from its current prevalence.
- first, half and ninety are the first rounds with any, at least half or at least 90% holding the exact solution. lagHalf includes interruptions. Multiple independent discoveries can contribute. These measures do not establish descent from a particular innovator.
- Missing event times are censored at 500. Means of event times and lags condition on observed events. restrictedFirst assigns 500 to undiscovered runs. found80, found250 and found500 use all runs.
- firstLoss is the first transition from some holders to zero. losses counts all such transitions. recovery is the first subsequent reappearance. ByEnd outcomes have unequal follow-up. Recovery is conditional on a loss.
- Metrics ending in 50 require the anchoring event by round 450. loss50, half50 and occupancy50 use the next 50 rounds after discovery. recovery50 starts at first loss. postHalf50, stayHalf50 and exitRate50 start at first half adoption. These capture mean prevalence, continuous maintenance of at least half, and total individual departures divided by total holders at the start of the 50 transitions. Rates are averaged across eligible populations with equal weights. Eligibility varies by task.
- Late outcomes use rounds 451 through 500. A rate with zero exposure is undefined.

