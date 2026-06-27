% NSGA-III runner za tp1 (2 cilja) — bez toolbox-a

clc; clear; close all;

%% --- Problem (tp1: 2 cilja) ---
CostFunction = @tp1_2obj;       % vraca [f1; f2] kolonu
nVar  = 3;

% Domen: x1 in [0,1], x2.. in [-1,1]
VarMin = [0; -1; -1];
VarMax = [1;  1;  1];
VarSize = [nVar 1];

nObj = numel(CostFunction(VarMin));   

%% --- Parametri ---
MaxIt = 80;
nPop  = 100;

pCrossover = 0.7;
nCrossover = 2*round((pCrossover*nPop)/2);

mu    = 0.2;                           % frakcija gena za mutaciju
sigma = 0.10*(VarMax-VarMin);          % vektorski korak mutacije

%% --- Inicijalizacija populacije ---
empty_individual.Position      = [];
empty_individual.Cost          = [];
empty_individual.Rank          = [];
empty_individual.Distance      = [];
empty_individual.DominationSet = [];   
empty_individual.DominatedCount= 0;    

pop = repmat(empty_individual, nPop, 1);
for i=1:nPop
    pop(i).Position = VarMin + rand(VarSize).*(VarMax-VarMin);
    pop(i).Cost     = CostFunction(pop(i).Position);
    pop(i).Rank     = [];              % placeholder
    pop(i).Distance = 0;
end

% prvi sort + crowding
[pop, F] = NonDominatedSorting(pop);
for k=1:numel(F)
    pop = CrowdingDistance(pop, F{k});
end

%% --- Glavna petlja ---
for it=1:MaxIt

    % --- Crossover potomci ---
    popc = repmat(empty_individual, nCrossover/2, 2);
    for c=1:nCrossover/2

        % binarni turnir po (Rank, pa Distance)
        i1 = randi(nPop); j1 = randi(nPop);
        if pop(i1).Rank < pop(j1).Rank || ...
           (pop(i1).Rank==pop(j1).Rank && pop(i1).Distance > pop(j1).Distance)
            p1 = pop(i1);
        else
            p1 = pop(j1);
        end

        i2 = randi(nPop); j2 = randi(nPop);
        if pop(i2).Rank < pop(j2).Rank || ...
           (pop(i2).Rank==pop(j2).Rank && pop(i2).Distance > pop(j2).Distance)
            p2 = pop(i2);
        else
            p2 = pop(j2);
        end

        [popc(c,1).Position, popc(c,2).Position] = ...
            Crossover(p1.Position, p2.Position);

        % klamp u domen
        popc(c,1).Position = min(max(popc(c,1).Position, VarMin), VarMax);
        popc(c,2).Position = min(max(popc(c,2).Position, VarMin), VarMax);

        % evaluacija
        popc(c,1).Cost = CostFunction(popc(c,1).Position);
        popc(c,2).Cost = CostFunction(popc(c,2).Position);

        % osiguraj ista polja
        popc(c,1).Rank = [];  popc(c,2).Rank = [];
        popc(c,1).Distance = 0; popc(c,2).Distance = 0;
        popc(c,1).DominationSet = []; popc(c,2).DominationSet = [];
        popc(c,1).DominatedCount = 0; popc(c,2).DominatedCount = 0;
    end
    popc = popc(:);

    % --- Mutacija potomci ---
    nMutation = nPop - numel(popc);
    popm = repmat(empty_individual, nMutation, 1);
    for m=1:nMutation
        i = randi(nPop);
        x = pop(i).Position;

        popm(m).Position = Mutate(x, mu, sigma);     % utils/Mutate.m
        popm(m).Position = min(max(popm(m).Position, VarMin), VarMax);
        popm(m).Cost     = CostFunction(popm(m).Position);

        % osiguraj ista polja
        popm(m).Rank = [];
        popm(m).Distance = 0;
        popm(m).DominationSet = [];
        popm(m).DominatedCount = 0;
    end

    % --- Kandidati ---
    cand = [pop; popc; popm];

    % sort + crowding nad kandidatima
    [cand, F] = NonDominatedSorting(cand);
    for k=1:numel(F)
        cand = CrowdingDistance(cand, F{k});
    end

    % --- Selektuj sledeću populaciju ---
    pop = repmat(empty_individual, nPop, 1);
    nFilled = 0; l = 1;
    while nFilled < nPop && l<=numel(F)
        idx = F{l};
        if nFilled + numel(idx) <= nPop
            pop(nFilled+1 : nFilled+numel(idx)) = cand(idx);
            nFilled = nFilled + numel(idx);
        else
            [~, so] = sort([cand(idx).Distance], 'descend');
            need = nPop - nFilled;
            pick = idx(so(1:need));
            pop(nFilled+1 : nPop) = cand(pick);
            nFilled = nPop;
        end
        l = l + 1;
    end

    % --- Plot F1 ---
    PF = cand(F{1});
    figure(1); clf;
    if ~isempty(PF)
        CostsPF = [PF.Cost];
        PlotFront2D(CostsPF, 'go', 'NSGA-III');
        xlim([0 1]); ylim([0 2.3]); grid on;
    end
    title(sprintf('NSGA-III — tp1 (2 obj)  it=%d |F1|=%d', it, numel(F{1})));
    xlabel('f_1'); ylabel('f_2');
    drawnow;
end

%% --- Snimi Pareto front ---
RES = fullfile(pwd,'results');
if ~exist(RES,'dir'), mkdir(RES); end
[pop2, Fcell] = NonDominatedSorting(pop);
if ~isempty(Fcell) && ~isempty(Fcell{1})
    Costs = [pop2(Fcell{1}).Cost];    % 2 x N
else
    Costs = [];
end
save(fullfile(RES,'front_nsga3_2obj.mat'), 'Costs');

%% --- Lokalna: crowding distance (radi za 2 cilja i generalno) ---
function P = CrowdingDistance(P, idx)
    if numel(idx) <= 2
        for t = idx, P(t).Distance = inf; end
        return;
    end
    M = numel(P(idx(1)).Cost);          % broj ciljeva
    for t = idx, P(t).Distance = 0; end
    Costs = [P(idx).Cost];              % M x |idx|
    for m = 1:M
        [cm, so] = sort(Costs(m,:));
        ord = idx(so);
        P(ord(1)).Distance   = inf;
        P(ord(end)).Distance = inf;
        cmin = cm(1); cmax = cm(end);
        denom = cmax - cmin; if denom==0, denom=eps; end
        for j = 2:numel(ord)-1
            P(ord(j)).Distance = P(ord(j)).Distance + (cm(j+1) - cm(j-1))/denom;
        end
    end
end
