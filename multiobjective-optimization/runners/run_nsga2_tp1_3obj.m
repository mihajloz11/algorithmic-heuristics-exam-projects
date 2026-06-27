% run_nsga2_tp1_3obj.m
% NSGA-II za Test Problem 1 (3 cilja) sa n=3

clc; clear; close all;

%% Problem Definition (TP1 3obj)
CostFunction = @tp1_3obj;    % <- funkcija ciljeva (3D varijanta)

nVar    = 3;                 % broj varijabli
VarSize = [1 nVar];

% Opsezi varijabli (po pdf-u TP1 [0,1])
VarMin = 0;
VarMax = 1;

% Broj ciljeva
xprobe = VarMin + (VarMax-VarMin)*rand(VarSize);
nObj   = numel(CostFunction(xprobe));  %#ok<NASGU>

%% NSGA-II Parametri
MaxIt = 120;         % može malo više za 3D da se ljepše popuni
nPop  = 100;

pCrossover = 0.7;
nCrossover = 2*round(pCrossover*nPop/2);

pMutation  = 0.4;
nMutation  = round(pMutation*nPop);

mu    = 0.02;
sigma = 0.10*(VarMax-VarMin);

%% Struktura jedinke
empty_individual.Position = [];
empty_individual.Cost     = [];
empty_individual.Rank     = [];
empty_individual.DominationSet  = [];
empty_individual.DominatedCount = [];
empty_individual.CrowdingDistance = [];

%% Inicijalizacija
pop = repmat(empty_individual, nPop, 1);
for i=1:nPop
    pop(i).Position = VarMin + (VarMax-VarMin)*rand(VarSize);
    pop(i).Cost     = CostFunction(pop(i).Position);
end

[pop, F] = NonDominatedSorting(pop);
pop      = CalcCrowdingDistance(pop, F);
[pop, F] = SortPopulation(pop);

%% Glavna petlja
for it = 1:MaxIt

    % --- Crossover ---
    popc = repmat(empty_individual, nCrossover/2, 2);
    for k=1:nCrossover/2
        i1 = randi([1 nPop]); p1 = pop(i1);
        i2 = randi([1 nPop]); p2 = pop(i2);

        [y1, y2] = Crossover(p1.Position, p2.Position);
        popc(k,1).Position = min(max(y1, VarMin), VarMax);
        popc(k,2).Position = min(max(y2, VarMin), VarMax);

        popc(k,1).Cost = CostFunction(popc(k,1).Position);
        popc(k,2).Cost = CostFunction(popc(k,2).Position);
    end
    popc = popc(:);

    % --- Mutation ---
    popm = repmat(empty_individual, nMutation, 1);
    for k=1:nMutation
        i = randi([1 nPop]); p = pop(i);
        y = Mutate(p.Position, mu, sigma);
        y = min(max(y, VarMin), VarMax);
        popm(k).Position = y;
        popm(k).Cost     = CostFunction(y);
    end

    % --- Merge + selekcija ---
    pop = [pop; popc; popm]; 

    [pop, F] = NonDominatedSorting(pop);
    pop      = CalcCrowdingDistance(pop, F);
    pop      = SortPopulation(pop);

    pop = pop(1:nPop);

    [pop, F] = NonDominatedSorting(pop);
    pop      = CalcCrowdingDistance(pop, F);
    [pop, F] = SortPopulation(pop);

    F1 = pop(F{1});

    fprintf('NSGA-II (3obj) it=%d |F1|=%d\n', it, numel(F1));
    figure(1); clf;
    plotF3([F1.Cost]);
    title(sprintf('NSGA-II TP1 (3obj)  it=%d  |F_1|=%d', it, numel(F1)));
    drawnow;

end

%% Snimi rezultate (Pareto front)
R = fullfile(pwd, 'results');
if ~exist(R, 'dir'), mkdir(R); end
Costs = [pop(F{1}).Cost];  % samo F1
save(fullfile(R,'front_nsga2_3obj.mat'), 'Costs');

function plotF3(C)
    % C = [3 x N] matrica ciljeva
    plot3(C(1,:), C(2,:), C(3,:), 'r.', 'MarkerSize', 10);
    xlabel('f_1'); ylabel('f_2'); zlabel('f_3'); grid on; axis vis3d;
    view(135, 20);
end
