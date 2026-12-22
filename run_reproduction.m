function run_reproduction()
%RUN_REPRODUCTION Reproduce the simulation analyses and manuscript figures.
%
% This is the full computational workflow. It runs all simulation families,
% writes numerical summaries, regenerates manuscript figures, and validates
% the expected outputs. The full run is computationally substantial.

setup_project();
run_reporting('check');

fprintf('\n=== 1/10 Baseline parameter grid ===\n');
run_baseline_grid();
summarise_baseline_grid();

fprintf('\n=== 2/10 Quality dynamics for Fig. 3 trajectories ===\n');
run_quality_dynamics();

fprintf('\n=== 3/10 Mechanism controls and ancestry ===\n');
run_mechanism_controls();

fprintf('\n=== 4/10 Discrimination sensitivity ===\n');
run_discrimination_sensitivity();

fprintf('\n=== 5/10 Graded task landscapes ===\n');
run_graded_task_landscapes();

fprintf('\n=== 6/10 CSV result summaries ===\n');
summarise_extended_analyses();

fprintf('\n=== 7/10 Population dynamics, ancestry and controls ===\n');
run_population_dynamics('full');
fprintf('\n=== 8/10 Trace final lineages ===\n');
make_lineage_sankey(100);
fprintf('\n=== 9/10 Summaries and figures ===\n');
make_baseline_figures();
make_extended_figures();
run_reporting('all');
make_population_figures();
fprintf('\n=== 10/10 Validate outputs ===\n');
validate_outputs('generated');
end
