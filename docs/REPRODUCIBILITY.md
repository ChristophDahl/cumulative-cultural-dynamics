# Reproduction guide

Run MATLAB from the repository root. To redraw all 13 figures using MATLAB alone, run `run_manuscript_figures('plot')`.

For validation and full reproduction, install the Python dependencies from a terminal with `python -m pip install -r requirements.txt`. To select a Python installation on Windows, adapt the following example to its actual location.

```matlab
setenv('CULTURE_PYTHON','C:\Python311\python.exe')
setup_project
run_reporting('check')
```

## Check the archived results

`smoke_test` checks the update rules, inheritance and scoring on small simulations. `validate_outputs('published')` checks the published PNG and PDF files and the saved result tables. The Python checks compare target distributions at three observation times with the ancestry records, compare nine target outcomes against the archived MATLAB reference and recompute paired contrasts and summaries.

## Regenerate figures

`run_manuscript_figures` reads saved simulation results and writes all figures under `figures/manuscript/`. It also refreshes the derived discovery and early-origin tables. It uses saved lineage paths for S4. Use `validate_outputs('generated')` to check this set explicitly.

## Reproduce simulations

`run_reproduction` runs the baseline grid, trajectories, mechanism controls, discrimination and task scoring analyses. It then runs the population design, traces ancestral sequences for S4, generates the figures and checks the outputs. The population design records both individual departures and lineage histories in the same simulation. Its 43 conditions have 100 independent populations each. The 18 long conditions provide observations at three horizons.

The population stage saves progress every five replicates in `results/ancestry/checkpoints/`. After an interruption, resume this stage with `setup_project` and `run_population_dynamics('full')`. To complete the remaining stages run `make_lineage_sankey(100)` and `run_manuscript_figures`. A full restart also reruns the earlier simulation families. If the design or source has changed, use a clean working copy to avoid mixing checkpoints.

The archived `results/discovery/verified_full.csv` is an independent reference for verification and remains unchanged during simulation. Use MATLAB with the original random-number behaviour when checking exact trajectories. The Python analysis can be checked separately with `python python/report.py audit`. The full workflow invokes it automatically.
