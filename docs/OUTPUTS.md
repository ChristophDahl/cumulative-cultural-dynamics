# Outputs and manuscript mapping

See the [figure guide](../README.md#figure-mapping) and [reproduction instructions](REPRODUCIBILITY.md).

## Baseline

- `baseline_grid_results.mat`: complete baseline social/asocial parameter grid; source for Fig. 1, Fig. 2, and Fig. S1.
- `baseline_conditions.csv`: long-format numerical summary for every baseline task × scaffolding × innovation × copying-fidelity condition.
- `baseline_key_metrics.csv`: compact maxima/minima and corresponding parameter values for each task and scaffolding level.
- `threshold_summary.csv`: threshold-crossing summary for final mean quality.

## Mechanism controls and trajectories

- `quality_dynamics_results.mat`: representative baseline trajectories used in Fig. 3A–B.
- `mechanism_controls_results.mat`: seed-level baseline and mechanism-control results used in Fig. 3C–D and Fig. S2.
- `mechanism_controls_full_grid.csv`: long-format summaries over the complete mechanism-control grid.
- `mechanism_controls_representative.csv`: the favourable manuscript condition (`mu = 0.15`, `phi = 0.98`).

## Discrimination sensitivity

- `discrimination_sensitivity_results.mat`: seed-level success-bias (`beta`) and evaluation-strength (`gamma`) sweeps.
- `beta_sensitivity.csv`: success-bias sweep with baseline evaluation strength held fixed.
- `gamma_sensitivity.csv`: evaluation-strength sweep with baseline success bias held fixed.

## Graded task landscapes

- `graded_task_landscapes_results.mat`: complete graded opacity and sequence-dependence analyses.
- `opacity_results.csv`: task-specific endpoint quality and loss across the opacity continuum.
- `sequence_dependence_results.csv`: task-specific endpoint quality and loss across the sequence-dependence continuum.
- `common_scale_validation.csv`: severity-independent component-accuracy, exact-target, and prefix diagnostics across both landscape families.
- `lineage_depth_results.csv`: functional and structural best-solution lineage depth across both landscape families.

## Discovery and ancestry

[Discovery](../results/discovery/README.md) includes the full series of exact holders and departures, event times, summaries and archived reference values. [Ancestry](../results/ancestry/README.md) contains population outcomes, individual component origins, paired contrasts, early-origin follow-up and S4 paths.

## Figures

The [published figures](../figures/) are supplied in PDF and PNG. Generated files go into `figures/manuscript/`. See the [figure guide](../README.md#figure-mapping) for the mapping of all 13 figures.
