% ==============================================================
% compare_2obj.m  — Poređenje Pareto frontova (2 cilja)
% Učitava *.mat fajlove iz ./results i crta ih na isti graf.
% Očekuje varijablu 'Costs' u svakom fajlu (dimenzije 2xN ili Nx2).
% ==============================================================

clear; clc; close all;

RES = fullfile(pwd,'results');

cfg = { ...
    'NSGA-II', fullfile(RES,'front_nsga2_2obj.mat'), 'r', 'o'; ...
    'SPEA2',   fullfile(RES,'front_spea2_2obj.mat'), 'b', 'x'; ...
    'NSGA-III',fullfile(RES,'front_nsga3_2obj.mat'), 'g', 'o' ...
};

figure('Color','k'); ax = gca; hold on; grid on;
set(ax,'Color','k','XColor',[.9 .9 .9],'YColor',[.9 .9 .9],...
    'GridColor',[.3 .3 .3],'LineWidth',1.1);
title('Poređenje Pareto frontova (2 cilja)','Color',[.95 .95 .95],'FontWeight','bold');

legendEntries = {};

for k = 1:size(cfg,1)
    name  = cfg{k,1};
    fpath = cfg{k,2};
    col   = cfg{k,3};
    mk    = cfg{k,4};
    if exist(fpath,'file') ~= 2
        warning('Nema fajla: %s', fpath);
        continue;
    end
    S = load(fpath);
    if ~isfield(S,'Costs')
        warning('Fajl ne sadrži varijablu Costs: %s', fpath);
        continue;
    end
    C = ensureCosts(S.Costs, 2);    % 2 x N
    plot(C(1,:), C(2,:), [col mk], 'MarkerSize', 6, 'LineWidth', 1.0);
    legendEntries{end+1} = name;
end

xlabel('f_1','Color',[.95 .95 .95]);
ylabel('f_2','Color',[.95 .95 .95]);
if ~isempty(legendEntries)
    lg = legend(legendEntries,'TextColor',[.95 .95 .95], 'Location','best');
    set(lg,'Color',[.1 .1 .1]);
end
axis tight;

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
