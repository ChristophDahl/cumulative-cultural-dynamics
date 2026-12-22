# Repository manifest

The [README](README.md) maps the figures to their analyses. The [workflow](docs/REPRODUCIBILITY.md) covers the complete run.

- `setup_project.m` configures MATLAB paths and output directories.
- `smoke_test.m` checks model behaviour on small examples.
- `run_reproduction.m` executes simulation, analysis, plotting and validation.
- `run_manuscript_figures.m` draws all manuscript figures from saved data.
- `validate_outputs.m` checks the published or regenerated figures and numerical outputs.
- `matlab/` contains the model, simulation, plotting, reporting and utility functions.
- `python/` contains the numerical audit, summary and plotting routines called from MATLAB.
- `requirements.txt` lists Python dependencies.
- `results/` contains baseline, mechanism, discrimination, graded task, discovery and ancestry data.
- `figures/` contains the published figures.
- `docs/` contains the model description, reproduction guide and output definitions.
