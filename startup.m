rootDir = fileparts(mfilename('fullpath'));

addpath(fullfile(rootDir, 'fuzzy-traffic-control', 'src'));

addpath(fullfile(rootDir, 'multiobjective-optimization', 'runners'));
addpath(fullfile(rootDir, 'multiobjective-optimization', 'utils'));
addpath(fullfile(rootDir, 'multiobjective-optimization', 'problems'));

addpath(fullfile(rootDir, 'simulated-annealing-bipartitioning', 'src'));
addpath(fullfile(rootDir, 'simulated-annealing-bipartitioning', 'data'));
addpath(fullfile(rootDir, 'simulated-annealing-bipartitioning', 'run'));

fprintf('Algorithmic heuristics project paths added.\n');
