function demo_fis_traffic()
%% DEMO_FIS_TRAFFIC  — test, grafici i snimanje rezultata
% Radi sa build_fis_traffic.m 
% Snima slike u fig i koristi writefis/readfis 

%% 0) Setup
clearvars -except fis; clc; close all
format shortG

% Kreiraj izlazne foldere ako ne postoje
if ~exist(fullfile('..','fig'),'dir'), mkdir(fullfile('..','fig')); end
if ~exist(fullfile('..','out'),'dir'), mkdir(fullfile('..','out')); end

%% 1) Izgradi ili učitaj FIS
fisPath = fullfile('..','out','TrafficFIS.fis');
if exist(fisPath,'file')
    % Ako već postoji .fis, učitaj
    fis = readfis(fisPath);
else
    % Inače izgradi i snimi
    fis = build_fis_traffic(); 
    fis = readfis(fisPath);    
end

%% 2) Ispis osnovnih info i pravila
disp('== FIS informacije ==')
disp(['Ime: ', fis.Name])
disp('Ulazi: AV, QV, Fog   | Izlaz: GD (2..60 s)')
disp('Broj pravila:'); disp(numel(fis.Rules))

%% 3) Test tačke (isto kao ranije)
tests = [ ...
   10 35  400;   % mala AV, veća QV, srednja magla
   40 10 1200;   % velika AV, mala QV, dobra vidljivost
   25 25  800;   % balans AV/QV, srednja magla
   45 45  150;   % sve veliko + jaka magla
    5  5 1300];  % sve malo + dobra vidljivost

out = evalfis(fis, tests);
out = max(2, min(60, out));

disp('Test [AV QV Fog] -> GD (s):'); disp([tests out])

%% 4) MF grafici — snimi PNG
figure('Color','w'); plotmf(fis,'input',1); title('MF — AV');  grid on
saveas(gcf, fullfile('..','fig','mf_AV.png'));

figure('Color','w'); plotmf(fis,'input',2); title('MF — QV');  grid on
saveas(gcf, fullfile('..','fig','mf_QV.png'));

figure('Color','w'); plotmf(fis,'input',3); title('MF — Fog'); grid on
saveas(gcf, fullfile('..','fig','mf_Fog.png'));

figure('Color','w'); plotmf(fis,'output',1);title('MF — GD');  grid on
saveas(gcf, fullfile('..','fig','mf_GD.png'));

%% 5) 3D površine
% Izbjegavamo tačno 0 i 50 jer su outer MF-ovi trouglovi sa 0 pripadnošću na krajevima
AVv = linspace(0.001, 49.999, 41);
QVv = linspace(0.001, 49.999, 41);
[AV, QV] = meshgrid(AVv, QVv);

fogCuts = [150 800 1300];

for k = 1:numel(fogCuts)
    fogVal = fogCuts(k);
    X = [AV(:) QV(:) repmat(fogVal,numel(AV),1)];
    Z = reshape(evalfis(fis, X), size(AV));
    Z = max(2, min(60, Z));  % sigurnosna saturacija

    figure('Color','w');

    % Površina sa blagom transparencijom i mrežom
    s = surf(AV, QV, Z, ...
        'FaceAlpha', 0.85, ...
        'EdgeColor', [0.3 0.3 0.3], ...
        'EdgeAlpha', 0.35, ...
        'LineStyle', '-', ...
        'LineWidth', 0.5);
    hold on

    % Konture (starije verzije nemaju LineAlpha → koristimo tanju liniju)
    [~, hC] = contour3(AV, QV, Z, 12, 'k');
    set(hC, 'LineWidth', 0.5);  % bez 'LineAlpha' (nije podržano)

    % Dodatni "wireframe" za čitljivost
    m = mesh(AV, QV, Z);
    m.FaceColor = 'none';
    m.EdgeColor = [0 0 0];
    m.LineWidth = 0.35;
    m.EdgeAlpha = 0.18;

    colormap(parula)
    shading interp
    colorbar; caxis([2 60])
    box on; grid on
    xlabel('AV (vehicles)'); ylabel('QV (vehicles)'); zlabel('GD (s)');
    title(sprintf('Decision Surface @ Fog = %d m', fogVal), 'FontWeight','bold')
    view(135, 30)
    zlim([2 60])

    camlight headlight; lighting phong

    hold off
    saveas(gcf, fullfile('..','fig', sprintf('surface_Fog_%dm.png', fogVal)));
end


%% 6) (opciono) GUI pregledi
ruleview(fis);                 % interaktivni pregled pravila
fuzzyLogicDesigner(fis);       % cijeli FIS u dizajneru

disp('OK ✅  Slike su u ..\fig\, a FIS je u ..\out\TrafficFIS.fis');
end
