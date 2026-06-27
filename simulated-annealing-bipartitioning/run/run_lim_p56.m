clc; clear; close all;
this = mfilename('fullpath');        % ...\run\run_lim_p56.m
proj = fileparts(fileparts(this));   % korijen projekta
addpath(fullfile(proj,'src'));
addpath(fullfile(proj,'data'));


% 1) Učitaj graf (etikete su 'a'..'j' redom)
[W, labels] = build_graph_lim_fig216();

n = numel(labels);

% 2) Inicijalna biparticija iz zadatka (Problem 2, str. 56):
%    {a c e g i}  vs  {b d f h j}
A0 = ismember(labels, {'a','c','e','g','i'});
part0 = ones(n,1); part0(~A0) = 2;

% 3) SA parametri (start pa ih po potrebi prilagodi)
params.MaxIt   = 600;     % broj temperatura
params.InnerIt = 60;      % poteza po temperaturi
params.T0      = 5.0;     % početna temperatura
params.alpha   = 0.98;    % damping

% 4) Pokreni SA
[best, hist] = sa_bipartition(W, part0, params);

% 5) Ispis
A = find(best.part==1); B = find(best.part==2);
fprintf('Best cut-size = %.4f\n', best.cost);
fprintf('A = {%s}\n', strjoin(labels(A), ','));
fprintf('B = {%s}\n', strjoin(labels(B), ','));

% 6) Kriva konvergencije
figure; plot(hist, 'LineWidth', 2); grid on;
xlabel('Iteracija'); ylabel('Najbolji cut-size');
title('SA konvergencija za Lim Fig 2.16');
