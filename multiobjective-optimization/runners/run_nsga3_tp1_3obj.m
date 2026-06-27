% NSGA-III on tp1 (3.5.5), 3 objectives, n=3
clc; clear; close all;
R = fileparts(mfilename('fullpath')); ROOT = fileparts(R);
RES = fullfile(ROOT,'results'); if ~exist(RES,'dir'), mkdir(RES); end

CostFunction=@tp1_3obj;
nVar=3; VarSize=[1 nVar];
VarMin=[0 0 -1]; VarMax=[1 1 1];

nObj = numel(CostFunction(VarMin + (VarMax-VarMin).*rand(VarSize)));

nDivision=12; Zr=GenerateReferencePoints(nObj,nDivision);

MaxIt=80; nPop=120;
pC=0.5; nC=2*round(pC*nPop/2);
pM=0.5; nM=round(pM*nPop);
mu=0.02; sigma=0.10*(VarMax-VarMin);

params.nPop=nPop; params.Zr=Zr; params.nZr=size(Zr,2);
params.zmin=[]; params.zmax=[]; params.smin=[];

empty.Position=[]; empty.Cost=[]; empty.Rank=[]; empty.DominationSet=[];
empty.DominatedCount=[]; empty.NormalizedCost=[]; empty.AssociatedRef=[];
empty.DistanceToAssociatedRef=[];

pop=repmat(empty,nPop,1);
for i=1:nPop
    pop(i).Position=VarMin+(VarMax-VarMin).*rand(VarSize);
    pop(i).Cost=CostFunction(pop(i).Position);
end

[pop,F,params]=SortAndSelectPopulation(pop,params);

for it=1:MaxIt
    popc=repmat(empty,nC/2,2);
    for k=1:nC/2
        i1=randi(nPop); i2=randi(nPop);
        [popc(k,1).Position,popc(k,2).Position]=...
            Crossover(pop(i1).Position,pop(i2).Position);
        popc(k,1).Cost=CostFunction(popc(k,1).Position);
        popc(k,2).Cost=CostFunction(popc(k,2).Position);
    end
    popc=popc(:);

    popm=repmat(empty,nM,1);
    for k=1:nM
        i=randi(nPop);
        popm(k).Position=Mutate(pop(i).Position,mu,sigma);
        popm(k).Position=max(min(popm(k).Position,VarMax),VarMin);
        popm(k).Cost=CostFunction(popm(k).Position);
    end

    pop=[pop; popc; popm]; 
    [pop,F,params]=SortAndSelectPopulation(pop,params);

    F1=pop(F{1});
    fprintf('NSGA-III (3obj) it=%d |F1|=%d\n',it,numel(F1));

    C=[F1.Cost]';
    figure(32); clf; scatter3(C(:,1),C(:,2),C(:,3),18,'filled','g');
    xlabel('f_1'); ylabel('f_2'); zlabel('f_3');
    title('NSGA-III — tp1 (3 obj)'); grid on; drawnow;
end

C=[F1.Cost]';
% --- Snimi rezultate (Pareto front) ---
RES = fullfile(pwd,'results');
if ~exist(RES,'dir'), mkdir(RES); end

Costs = [pop(F{1}).Cost];    % mat. 2 x N ili 3 x N, zavisno od problema
save(fullfile(RES,'front_nsga3_3obj.mat'), 'Costs');
