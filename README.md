# Algorithmic Heuristics Exam Projects

MATLAB projects from the algorithmic heuristics course: fuzzy control, multi-objective evolutionary optimization and simulated annealing for graph bipartitioning.

## Project structure

- `fuzzy-traffic-control` - Mamdani fuzzy inference system for adaptive traffic-light green time.
- `multiobjective-optimization` - NSGA-II, NSGA-III, and SPEA2 runners for two- and three-objective test problems.
- `simulated-annealing-bipartitioning` - graph bipartitioning with simulated annealing and Kernighan-Lin comparison.
- `docs` - PDF reports for the three assignments.

## Requirements

- MATLAB.
- Fuzzy Logic Toolbox for `fuzzy-traffic-control`.
- Base MATLAB is enough for the multi-objective and simulated annealing scripts.

## Quick start

Open MATLAB in the repository root and run:

```matlab
startup
```

### Fuzzy traffic control

```matlab
cd fuzzy-traffic-control/src
build_fis_traffic
demo_fis_traffic
```

### Multi-objective optimization

```matlab
cd multiobjective-optimization
addpath('runners', 'utils', 'problems')
run('runners/run_nsga2_tp1_2obj.m')
run('runners/run_nsga3_tp1_2obj.m')
run_spea2_tp1_2obj
run('runners/compare_2obj.m')
```

For the three-objective setup, use the matching `*_3obj.m` runners.

### Simulated annealing bipartitioning

```matlab
cd simulated-annealing-bipartitioning/run
run_lim_p56
```

## Reports

- `docs/fuzzy-traffic-control-report.pdf`
- `docs/multiobjective-optimization-report.pdf`
- `docs/simulated-annealing-bipartitioning-report.pdf`

## Notes

`out` and `results` keep the results of my runs. The scripts above regenerate them.
