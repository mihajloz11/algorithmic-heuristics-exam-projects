function run_spea2_tp1_2obj
% SPEA2 — tp1 (2 obj), n=3
clc; close all;

CostFunction = @tp1_2obj;

nVar   = 3;
% Per-var granice po pdf-u:
VarMinVec = [0;  -1; -1];
VarMaxVec = [1;   1;  1];

% SPEA2 parametri
MaxIt    = 100;
nPop     = 200;
nArchive = 140;
K        = round(sqrt(nPop+nArchive));

pCrossover = 0.7; nCrossover = 2*round(pCrossover*nPop/2);
pMutation  = 1-pCrossover;   nMutation  = nPop - nCrossover;

% util parametri (pozivamo Crossover/Mutate)
crossover_params.gamma  = 0.10;
crossover_params.VarMin = VarMinVec;
crossover_params.VarMax = VarMaxVec;

mutation_params.h       = 0.20;
mutation_params.VarMin  = VarMinVec;
mutation_params.VarMax  = VarMaxVec;

% inicijalizacija
empty = struct('Position',[],'Cost',[],'S',[],'R',[],'D',[],'F',[]);
pop = repmat(empty,nPop,1);
for i=1:nPop
    x = VarMinVec + (VarMaxVec-VarMinVec).*rand(nVar,1);
    pop(i).Position = x;
    pop(i).Cost     = CostFunction(x);
end
archive = empty([]); bestPF = empty([]);

for it=1:MaxIt
    % --- kandidat skup
    Q  = [pop; archive];
    nQ = numel(Q);

    % --- S i R
    for i=1:nQ, Q(i).S = 0; end
    dom = false(nQ,nQ);
    for i=1:nQ
        for j=i+1:nQ
            if Dominates(Q(i),Q(j))
                Q(i).S = Q(i).S + 1; dom(i,j)=true;
            elseif Dominates(Q(j),Q(i))
                Q(j).S = Q(j).S + 1; dom(j,i)=true;
            end
        end
    end
    S = [Q.S];
    for i=1:nQ, Q(i).R = sum(S(dom(:,i))); end

    % --- gustina D (KNN, scaled-euclid)
    Z = [Q.Cost]';            % N x 2
    Dmat = my_pdist2_seuclidean(Z);
    Dsorted = sort(Dmat,1,"ascend");
    for i=1:nQ
        kIdx = min(K+1,size(Dsorted,1));
        sigmaK = Dsorted(kIdx,i);
        Q(i).D = 1/(sigmaK+2);
        Q(i).F = Q(i).R + Q(i).D;
    end

    % --- arhiva
    isND = [Q.R]==0;
    if sum(isND) <= nArchive
        [~,so] = sort([Q.F],'ascend');
        archive = Q(so(1:min(nArchive,nQ)));
    else
        A   = Q(isND);
        Znd = [A.Cost]';
        archive = truncateArchive(A,Znd,nArchive);
    end

    % --- PF za prikaz
    if ~isempty(archive)
        [arch2,Fcell] = NonDominatedSorting(archive);
        if ~isempty(Fcell) && ~isempty(Fcell{1})
            bestPF = arch2(Fcell{1});
        else
            bestPF = archive;
        end
    end

    % --- plot
    if ~isempty(bestPF)
        figure(10); clf;
        C = [bestPF.Cost];
        PlotFront2D(C,'bx','SPEA2'); title('SPEA2 — tp1 (2 obj)'); drawnow;
    end
    fprintf('SPEA2(2obj) it=%d |PF|=%d\n',it,numel(bestPF));

    if it>=MaxIt, break; end

    % --- reprodukcija (roditelji iz arhive po F)
    fitA = [archive.F];

    % crossover
    popc = repmat(empty,nCrossover/2,2);
    for c=1:nCrossover/2
        p1 = BinaryTournamentSelection(archive,fitA);
        p2 = BinaryTournamentSelection(archive,fitA);
        [y1,y2] = Crossover(p1.Position,p2.Position,crossover_params);
        y1 = clampVec(y1,VarMinVec,VarMaxVec);
        y2 = clampVec(y2,VarMinVec,VarMaxVec);
        popc(c,1).Position = y1;  popc(c,1).Cost = CostFunction(y1);
        popc(c,2).Position = y2;  popc(c,2).Cost = CostFunction(y2);
    end
    popc = popc(:);

    % mutacija
    popm = repmat(empty,nMutation,1);
    for m=1:nMutation
        p  = BinaryTournamentSelection(archive,fitA);
        xm = Mutate(p.Position,mutation_params);
        xm = clampVec(xm,VarMinVec,VarMaxVec);
        popm(m).Position = xm; popm(m).Cost = CostFunction(xm);
    end

    pop = [popc; popm];
end

% snimi PF
if ~isempty(bestPF)
    RES = fullfile(pwd,'results'); if ~exist(RES,'dir'), mkdir(RES); end
    Costs = [bestPF.Cost]; %#ok<NASGU>
    save(fullfile(RES,'front_spea2_2obj.mat'),'Costs');
end
end

% --------- lokalni pomoćnici ---------
function A = truncateArchive(A,Z,nArchive)
    N = size(Z,1);
    if N<=nArchive, return; end
    D = my_pdist2_seuclidean(Z);
    D(1:size(D,1)+1:end) = inf;
    while numel(A)>nArchive
        [mn,~] = min(D,[],2);
        [~,k]  = min(mn);
        A(k)  = []; Z(k,:) = []; D(k,:) = []; D(:,k) = [];
        if ~isempty(D), D(1:size(D,1)+1:end)=inf; end
    end
end

function x = clampVec(x,lo,hi)
    x = min(max(x,lo),hi);
end
