clc; clear; close all;

this = mfilename('fullpath');
proj = fileparts(fileparts(this));    % ..\sa_bipartition
addpath(fullfile(proj,'src'));
addpath(fullfile(proj,'data'));

% --- graf i početna particija kao prije ---
[W, labels] = build_graph_lim_fig216();
n = numel(labels);

A0 = ismember(labels, {'a','c','e','g','i'});  % iz teksta zadatka
part0 = ones(n,1); part0(~A0) = 2;

% --- SA  ---
params.MaxIt   = 600;
params.InnerIt = 60;
params.T0      = 5.0;
params.alpha   = 0.98;

[best_sa, hist_sa] = sa_bipartition(W, part0, params);

% --- KL single-pass ---
res = kl_single_pass(W, part0);

% --- ispis rezultata ---
fprintf('\n=== SA ===\n');
A = find(best_sa.part==1); B = find(best_sa.part==2);
fprintf('Best cut-size (SA) = %.4f\n', best_sa.cost);
fprintf('A = {%s}\n', strjoin(labels(A), ','));
fprintf('B = {%s}\n', strjoin(labels(B), ','));

fprintf('\n=== KL single-pass ===\n');
Ak = find(res.part==1); Bk = find(res.part==2);
fprintf('Start cut-size = %.4f\n', res.cost_before);
fprintf('After pass cut-size (KL) = %.4f\n', res.cost);
fprintf('kbest = %d, Gbest = %.4f\n', res.kbest, res.Gbest);
fprintf('A = {%s}\n', strjoin(labels(Ak), ','));
fprintf('B = {%s}\n', strjoin(labels(Bk), ','));

% --- grafičko poređenje ---
tiledlayout(1,2);

% SA konvergencija
nexttile;
plot(hist_sa,'LineWidth',2);
grid on; xlabel('Iteracija'); ylabel('Najbolji cut-size');
title('SA konvergencija');

% KL cost po koraku i najbolji prefix
nexttile;
plot(res.cost_by_step,'-o','LineWidth',2, 'MarkerSize',5); hold on;
[minpref, idx] = min(res.cost_by_step);
yline(minpref,'--','Najbolji prefix','LabelHorizontalAlignment','left');
xline(idx,'--');
grid on; xlabel('Korak (broj swapova)'); ylabel('cut-size');
title('KL single-pass (cost nakon 1..t swapova)');
