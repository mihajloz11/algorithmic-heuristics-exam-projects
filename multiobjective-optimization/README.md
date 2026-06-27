# Multi-Objective Optimization

MATLAB experiments comparing Pareto-front approximations for two- and three-objective variants of a test problem.

## Layout

- `problems` - objective functions.
- `utils` - common operators and Pareto sorting helpers.
- `runners` - NSGA-II, NSGA-III, SPEA2, and comparison scripts.
- `results` - saved Pareto-front outputs.

## Run

```matlab
addpath('runners', 'utils', 'problems')
run('runners/run_nsga2_tp1_2obj.m')
run('runners/run_nsga3_tp1_2obj.m')
run_spea2_tp1_2obj
run('runners/compare_2obj.m')
```

Use the `*_3obj.m` scripts for the three-objective experiment.
