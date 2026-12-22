function run_manuscript_figures(mode)
% Draw all 13 figures from the saved results, with no simulations.
% Use run_manuscript_figures('plot') for MATLAB-only plotting.
% The default also refreshes the summary tables and checks the outputs.
if nargin == 0
    mode = 'validate';
end
mode = validatestring(mode,{'plot','validate'});
setup_project();
if strcmp(mode,'validate')
    run_reporting('all');
end
make_baseline_figures();
make_extended_figures();
make_lineage_sankey();
make_population_figures();
if strcmp(mode,'validate')
    validate_outputs('generated');
end
end
