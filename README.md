# Cumulative Cultural Dynamics

**Christoph D. Dahl**  
*Task structure and learning mechanisms shape cumulative cultural evolution*

This repository contains the MATLAB simulations, analysis scripts, data and figures accompanying the manuscript. The model asks how populations discover behavioural solutions, how those solutions spread and which improvements survive long enough for others to build on them.

[View the manuscript figures](figures/) · [Browse the simulation results](results/) · [Find the code for each figure](#figure-mapping)

## What this repository reproduces

Agents can innovate, select demonstrators, copy actions with varying accuracy and decide whether to retain a new behaviour. The same set of action sequences is available in all three tasks. What changes is how partial progress affects performance.

| Task | How performance is scored |
|---|---|
| Smooth | Each correct action contributes equally to performance. |
| Opaque | Early improvements yield little benefit. Their value increases as the sequence approaches the complete solution. |
| Strict sequence | An action contributes only if every preceding action is correct. |

The analyses follow both populations and individual behavioural lineages. At the population level, they distinguish the first appearance of a complete solution from its spread, disappearance and recovery. At the individual level, they measure how often agents give up a complete solution.

Along a lineage, **functional depth** counts increases in payoff and **structural depth** counts increases in the proportion of correct actions. An action can therefore increase structural depth before it improves performance. The ancestry records allow us to trace whether another individual copied that action and whether it later contributed to a longer correct sequence.

## Quick start

To regenerate all 13 figures from the supplied data, open MATLAB in the repository root and run

```matlab
run_manuscript_figures('plot')
```

MATLAB writes the figures to `figures/manuscript/`. The shared style is defined in [culture_figure_style.m](matlab/plotting/culture_figure_style.m).

For numerical validation and full reproduction, MATLAB also calls Python 3 to check the results and calculate summary tables. Install the dependencies once from a terminal at the repository root.

```bash
python -m pip install -r requirements.txt
```

Open MATLAB in the repository root. To check the model and the published results, run

```matlab
setup_project
smoke_test
validate_outputs('published')
```

To refresh the derived tables, regenerate the figures and validate the outputs, run

```matlab
run_manuscript_figures
```

To simulate every condition, calculate the summaries, regenerate all figures and verify the results, run

```matlab
run_reproduction
```

The full run writes into `results/`. Use a separate working copy if you want to preserve the supplied results. Published figures are in [figures/](figures/). The plotting routines write to `figures/manuscript/` so the published copies remain available for comparison.

If MATLAB cannot locate Python, set the environment variable `CULTURE_PYTHON` to the full path of the Python executable in MATLAB. See the [reproduction guide](docs/REPRODUCIBILITY.md) for environment setup and checkpoint handling.

## Repository structure

| Directory | Contents |
|---|---|
| [matlab/model](matlab/model/) | Model configuration and simulation engines |
| [matlab/analyses](matlab/analyses/) | Simulation designs, controls and lineage tracking |
| [matlab/reporting](matlab/reporting/) | Summary tables and the Python interface |
| [matlab/plotting](matlab/plotting/) | Performance, mechanism and lineage plots |
| [python](python/) | Numerical checks and discovery summaries |
| [results](results/) | Simulation outputs grouped by scientific question |
| [results/discovery](results/discovery/) | Target counts, individual departures and persistence measures |
| [results/ancestry](results/ancestry/) | Lineage histories, controls, paired contrasts and S4 paths |
| [figures](figures/) | Published figures |
| [docs](docs/) | Model description, reproduction instructions and data definitions |

## Analysis sequence

1. **Discovery and social learning.** `run_baseline_grid` compares asocial search with social transmission across innovation, copying fidelity and scaffolding conditions.
2. **Performance over time.** `run_quality_dynamics` traces mean behavioural quality across update rounds.
3. **Learning mechanisms.** `run_mechanism_controls` varies demonstrator choice, whether copying errors can repair incorrect actions and how agents accept candidates.
4. **Discrimination.** `run_discrimination_sensitivity` varies the strength of success bias and the ability to distinguish candidates with different payoffs.
5. **Task structure.** `run_graded_task_landscapes` varies opacity and sequence dependence. Component accuracy, correct-prefix length and exact-solution prevalence provide common measures across scoring rules.
6. **Discovery and persistence.** The population simulations track the first appearance of the target, the time until half the population holds it and its persistence over the next 50 rounds.
7. **Inheritance and controls.** The ancestry analysis distinguishes new ancestral records from recoveries, traces actions copied before they became useful and compares linear and squared payoffs under different ordering requirements. Separate controls vary how often agents accept candidates with equal payoffs.

## Core parameters

| Parameter | Meaning | Values |
|---|---|---|
| `N` | Population size | 30 in the baseline grid. Population-size comparisons use 10, 30 and 100. |
| `T` | Cultural update rounds | 80 in the baseline grid. Long trajectories are sampled at 80, 250 and 500. |
| `D` | Sequence length | 10 |
| `A` | Possible actions per position | 5 |
| `mu` | Innovation probability | 0, 0.03, 0.08, 0.15 |
| `P_social` | Social-learning probability | 0.80 |
| `k` | Demonstrators sampled | 5 |
| `beta` | Success-bias strength | Baseline 5. Sensitivity analysis uses 0, 1, 2, 5 and 10. |
| `phi` | Copying fidelity | 0.45, 0.65, 0.80, 0.92, 0.98 |
| `tau` | Scaffolding | 0, 0.60 |
| `gamma` | Evaluation strength | Baseline 10. Sensitivity analysis uses 2, 5, 10, 20 and infinity. |
| Replicates | Independent populations | 100 per condition |

The population-size, persistence and ancestry controls use `mu = 0.15` and `phi = 0.98`. At infinite evaluation strength, agents accept improvements, reject deteriorations and accept ties with probability 0.5. The tie controls compare probabilities of 0, 0.5 and 1.

## Figure mapping

| Figure | Analysis | Figure routine |
|---|---|---|
| [Fig. 1](figures/Fig1.pdf) | Asocial discovery and social accumulation | `make_baseline_figures` |
| [Fig. 2](figures/Fig2.pdf) | Loss of peak performance and cumulative ancestry | `make_baseline_figures` |
| [Fig. 3](figures/Fig3.pdf) | Quality trajectories (A–B) and mechanism controls (C–D) | `make_extended_figures` |
| [Fig. 4](figures/Fig4.pdf) | Graded task structure and component accuracy | `make_extended_figures` |
| [Fig. 5](figures/Fig5.pdf) | Discovery, spread and persistence | [make_population_figures](matlab/plotting/make_population_figures.m) |
| [Fig. 6](figures/Fig6.pdf) | Transmission of correct actions before they improve performance | [make_population_figures](matlab/plotting/make_population_figures.m) |
| [S1 Fig.](figures/S1_fig.pdf) | Normalised social gain | `make_baseline_figures` |
| [S2 Fig.](figures/S2_fig.pdf) | Effects of learning mechanisms | `make_extended_figures` |
| [S3 Fig.](figures/S3_fig.pdf) | Functional and structural lineage depth | `make_extended_figures` |
| [S4 Fig.](figures/S4_fig.pdf) | Ancestral correctness distributions across generations (stacked bars) | `make_lineage_sankey` |
| [S5 Fig.](figures/S5_fig.pdf) | Population size and observation period | [make_population_figures](matlab/plotting/make_population_figures.m) |
| [S6 Fig.](figures/S6_fig.pdf) | Alternative measures applied to the same lineages | [make_population_figures](matlab/plotting/make_population_figures.m) |
| [S7 Fig.](figures/S7_fig.pdf) | Ordering, payoff curvature and acceptance of ties | [make_population_figures](matlab/plotting/make_population_figures.m) |

The manuscript reports the sensitivity analyses for `beta` and `gamma` numerically. Their tables are in [results/discrimination_sensitivity/](results/discrimination_sensitivity/).

## Reproducibility and random seeds

The model uses deterministic seeds. Matched controls reuse seeds so that differences can be calculated within replicate pairs. Separately simulated analyses can yield slightly different means at the same parameter values. Use the corresponding baseline within each analysis.

**Discovery and ancestry analyses share 1,800 trajectories.** These are included in the 4,300 simulations in the population design. The 7,900 endpoint records include repeated observations of the same populations at rounds 80, 250 and 500. Count each population once when calculating the number of independent replicates.

Monte Carlo intervals describe variation across simulated populations. They do not estimate sampling uncertainty for real animal populations.

For details, see the [reproducibility guide](docs/REPRODUCIBILITY.md), [output definitions](docs/OUTPUTS.md) and the data dictionaries for [S1 Data](results/discovery/README.md) and [S2 Data](results/ancestry/README.md).

## License

The code is released under the [MIT License](LICENSE). See [COPYRIGHT](COPYRIGHT) for attribution.

## Citation

Please cite the manuscript and the software release if you use this code. Citation metadata are available in [CITATION.cff](CITATION.cff) and [CITATION.bib](CITATION.bib).
