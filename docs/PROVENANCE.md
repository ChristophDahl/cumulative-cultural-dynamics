# Simulation provenance

All simulations use deterministic seeds. The baseline grid, mechanism controls, discrimination analyses, graded landscapes and population design use separate simulation families. Comparisons are made within the relevant family.

The population design uses a common model to record the ancestry of accepted variants and the exact solution held by each individual. The stored target counts and departures were checked against MATLAB for all 1,800 long trajectories. The saved MATLAB table provides a reference for the numerical audit. The 4,300 populations include these same trajectories.

For the S4 lineage diagram, final individuals are followed back through their ancestral variants at five-round intervals. These paths describe the ancestors of final individuals. Their weights do not estimate historical prevalence.
