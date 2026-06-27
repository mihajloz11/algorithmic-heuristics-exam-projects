% run_nsga2_tp1_2obj.m
% NSGA-II za Test Problem 1 (2 cilja), n=3

clc; clear; close all;

%% --- Problem (tp1: 2 cilja) ---
CostFunction = @tp1_2obj;      % mora da vrati [f1; f2] (kolona)
nVar   = 3;
VarSize = [nVar 1];

% Granice po pravilima tp1: x1∈[0,1], x2,x3∈[-1,1]
VarMin = [0; -1; -1];
VarMax = [1;  1;  1];

% broj ciljeva (2)
nObj = numel(CostFunction(VarMin));

%% --- NSGA-II parametri ---
MaxIt = 100;
nPop  = 80;

pCrossover = 0.7;
nCrossover = 2*round((pCrossover*nPop)/2);   % paran broj

pMutation  = 0.4;
nMutation  = round(pMutation*nPop);

mu    = 0.20;                                 % frakcija gena za mutaciju
sigma = 0.10*(VarMax-VarMin);                 % vektorski korak (po genu)

%% --- Struktura jedinke ---
empty_individual.Position = [];
empty_individual.Cost     = [];
empty_individual.Rank     = [];
empty_individual.DominationSet  = [];
empty_individual.DominatedCount = [];
empty_individual.CrowdingDistance = [];

%% --- Inicijalizacija populacije ---
pop = repmat(empty_individual, nPop, 1);
for i=1:nPop
    pop(i).Position = VarMin + rand(VarSize).*(VarMax-VarMin);
    pop(i).Cost     = CostFunction(pop(i).Position);
end

% prvi sort + crowding
[pop, F] = NonDominatedSorting(pop);
pop      = CalcCrowdingDistance(pop, F);
pop      = SortPopulation(pop);

%% --- Glavna petlja ---
for it = 1:MaxIt

    % ---------- Crossover potomci ----------
    popc = repmat(empty_individual, nCrossover/2, 2);
    for k=1:nCrossover/2
        % jednostavan binarni turnir po (Rank, pa CrowdingDistance)
        i1 = randi(nPop); j1 = randi(nPop);
        if  pop(i1).Rank < pop(j1).Rank || ...
           (pop(i1).Rank==pop(j1).Rank && pop(i1).CrowdingDistance > pop(j1).CrowdingDistance)
            p1 = pop(i1);
        else
            p1 = pop(j1);
        end

        i2 = randi(nPop); j2 = randi(nPop);
        if  pop(i2).Rank < pop(j2).Rank || ...
           (pop(i2).Rank==pop(j2).Rank && pop(i2).CrowdingDistance > pop(j2).CrowdingDistance)
            p2 = pop(i2);
        else
            p2 = pop(j2);
        end

        [y1, y2] = Crossover(p1.Position, p2.Position);   % utils/Crossover.m

        % klamp na vektorske granice
        y1 = min(max(y1, VarMin), VarMax);
        y2 = min(max(y2, VarMin), VarMax);

        popc(k,1).Position = y1;
        popc(k,2).Position = y2;
        popc(k,1).Cost     = CostFunction(y1);
        popc(k,2).Cost     = CostFunction(y2);
    end
    popc = popc(:);

    % ---------- Mutation potomci ----------
    popm = repmat(empty_individual, nMutation, 1);
    for k=1:nMutation
        i = randi(nPop);
        x = pop(i).Position;

        y = Mutate(x, mu, sigma);                 % utils/Mutate.m
        y = min(max(y, VarMin), VarMax);          % klamp

        popm(k).Position = y;
        popm(k).Cost     = CostFunction(y);
    end

    % ---------- Merge + NSGA-II selekcija ----------
    pop = [pop; popc; popm]; 

    [pop, F] = NonDominatedSorting(pop);
    pop      = CalcCrowdingDistance(pop, F);
    pop      = SortPopulation(pop);

    pop = pop(1:nPop);            % truncation

    % refresh metapodataka
    [pop, F] = NonDominatedSorting(pop);
    pop      = CalcCrowdingDistance(pop, F);
    pop      = SortPopulation(pop);

    % --- F1 za prikaz ---
    F1 = pop(F{1});
    fprintf('NSGA-II (2obj) it=%d |F1|=%d\n', it, numel(F1));

    figure(1); clf;
    if ~isempty(F1)
        C = [F1.Cost];
        plot(C(1,:), C(2,:), 'ro', 'MarkerSize', 6, 'LineWidth', 1.0);
        xlim([0 1]); ylim([0 2.3]); grid on;
    end
    title(sprintf('NSGA-II — tp1 (2 obj), it=%d |F_1|=%d', it, numel(F1)));
    xlabel('f_1'); ylabel('f_2');
    drawnow;
end

%% --- Snimi PF ---
RES = fullfile(pwd,'results');
if ~exist(RES,'dir'), mkdir(RES); end
if ~isempty(F) && ~isempty(F{1})
    Costs = [pop(F{1}).Cost];         % 2 x N
else
    Costs = [];
end
save(fullfile(RES,'front_nsga2_2obj.mat'),'Costs');

%% ===== Lokalne pomoćne funkcije =====

function P = CalcCrowdingDistance(P, F)
    for k = 1:numel(F)
        idx = F{k};
        if numel(idx)<=2
            for t = idx, P(t).CrowdingDistance = inf; end
            continue
        end
        M = numel(P(idx(1)).Cost);     % broj ciljeva (2)
        for t = idx, P(t).CrowdingDistance = 0; end
        Costs = [P(idx).Cost];         % M x |idx|
        for m=1:M
            [cm, so] = sort(Costs(m,:));
            ord = idx(so);
            P(ord(1)).CrowdingDistance   = inf;
            P(ord(end)).CrowdingDistance = inf;
            cmin = cm(1); cmax = cm(end);
            den = cmax - cmin; if den==0, den=eps; end
            for j=2:numel(ord)-1
                P(ord(j)).CrowdingDistance = ...
                    P(ord(j)).CrowdingDistance + (cm(j+1)-cm(j-1))/den;
            end
        end
    end
end

function P = SortPopulation(P)
    [~, so] = sortrows([ [P.Rank].' , -[P.CrowdingDistance].' ]);
    P = P(so);
end
