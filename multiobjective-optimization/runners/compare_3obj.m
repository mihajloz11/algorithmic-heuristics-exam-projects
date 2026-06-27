% ==============================================================
% compare_3obj.m  — Poređenje Pareto frontova (3 cilja)
% Učitava *.mat fajlove iz ./results i crta 3D scatter.
% Očekuje varijablu 'Costs' u svakom fajlu (dimenzije 3xN ili Nx3).
% ==============================================================

clear; clc; close all;

RES = fullfile(pwd,'results');

cfg = { ...
    'NSGA-II', fullfile(RES,'front_nsga2_3obj.mat'), 'r'; ...
    'SPEA2',   fullfile(RES,'front_spea2_3obj.mat'), 'b'; ...
    'NSGA-III',fullfile(RES,'front_nsga3_3obj.mat'), 'g' ...
};

figure('Color','k'); ax = axes; hold on; grid on; view(135,25);
set(ax,'Color','k','XColor',[.9 .9 .9],'YColor',[.9 .9 .9],'ZColor',[.9 .9 .9],...
    'GridColor',[.3 .3 .3],'LineWidth',1.1);
title('Poređenje Pareto frontova (3 cilja)','Color',[.95 .95 .95],'FontWeight','bold');

legendEntries = {};

for k = 1:size(cfg,1)
    name  = cfg{k,1};
    fpath = cfg{k,2};
    col   = cfg{k,3};
    if exist(fpath,'file') ~= 2
        warning('Nema fajla: %s', fpath);
        continue;
    end
    S = load(fpath);
    if ~isfield(S,'Costs')
        warning('Fajl ne sadrži varijablu Costs: %s', fpath);
        continue;
    end
    C = ensureCosts(S.Costs, 3);   % 3 x N
    scatter3(C(1,:), C(2,:), C(3,:), 18, col, 'filled','MarkerFaceAlpha',0.8);
    legendEntries{end+1} = name; 
end

xlabel('f_1','Color',[.95 .95 .95]);
ylabel('f_2','Color',[.95 .95 .95]);
zlabel('f_3','Color',[.95 .95 .95]);
if ~isempty(legendEntries)
    lg = legend(legendEntries,'TextColor',[.95 .95 .95], 'Location','northeastoutside');
    set(lg,'Color',[.1 .1 .1]);
end
axis tight; box on;

% ----------------- Lokalna pomoćna funkcija -------------------
function C = ensureCosts(Cin, M)
% Vrati M x N matricu ciljeva (kolone su tačke na PF).
    if istable(Cin), Cin = table2array(Cin); end
    C = double(Cin);
    if size(C,1) ~= M && size(C,2) == M
        C = C.';                  % transponuj ako je NxM
    end
    if size(C,1) ~= M
        error('Costs očekujem kao %dxN (ili Nx%d).', M, M);
    end
end
