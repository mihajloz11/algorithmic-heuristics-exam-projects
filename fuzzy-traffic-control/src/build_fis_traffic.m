function fis = build_fis_traffic()

% Mamdani FIS za fazi kontrolu semafora (AV, QV, Fog -> GD)
% - Svi MF-ovi su TROUGLOVI (trimf) sa 0 na krajevima i 1 u centru
% - Izlaz GD ograničen na [2, 60] s 
% - Pravila 1..27 eksplicitno po tabeli iz rada

%% 1) FIS osnove
fis = mamfis('Name','TrafficFIS', ...
    'AndMethod','min','OrMethod','max', ...
    'ImplicationMethod','min','AggregationMethod','max', ...
    'DefuzzificationMethod','centroid');

%% 2) Varijable i domeni
% Ulazi: AV, QV (0–50 vozila), Fog (50–1500 m)
fis = addInput(fis,[0 50],'Name','AV');
fis = addInput(fis,[0 50],'Name','QV');
fis = addInput(fis,[50 1500],'Name','Fog');

% Izlaz: GD (2–60 s)
fis = addOutput(fis,[2 60],'Name','GD');

%% 3) Membership funkcije — TROUGLOVI
% AV (0–50)
fis = addMF(fis,'AV','trimf',[ 0   5  10],'Name','Less');
fis = addMF(fis,'AV','trimf',[ 7  16  25],'Name','Medium');
fis = addMF(fis,'AV','trimf',[20  35  50],'Name','High');

% QV (0–50)
fis = addMF(fis,'QV','trimf',[ 0   5  10],'Name','Less');
fis = addMF(fis,'QV','trimf',[ 7  16  25],'Name','Medium');
fis = addMF(fis,'QV','trimf',[20  35  50],'Name','High');

% Fog (50–1500 m)
fis = addMF(fis,'Fog','trimf',[1000 1250 1500],'Name','Low');    % dobra vidljivost
fis = addMF(fis,'Fog','trimf',[ 400  800  1200],'Name','Medium');
fis = addMF(fis,'Fog','trimf',[  50  275   500],'Name','High');  % jaka magla

% GD (2–60 s)
fis = addMF(fis,'GD','trimf',[ 2   6  10],'Name','Short');
fis = addMF(fis,'GD','trimf',[ 8  20  30],'Name','Medium');
fis = addMF(fis,'GD','trimf',[25 42.5 60],'Name','Long');

%% 4) Pravila (27 kom) 
% Indeksi MF-ova po redoslijedu dodavanja:
% AV/QV: Less(1) Medium(2) High(3)
% Fog:   Low(1)  Medium(2) High(3)
% GD:    Short(1) Medium(2) Long(3)
idx.AV   = struct('Less',1,'Medium',2,'High',3);
idx.QV   = struct('Less',1,'Medium',2,'High',3);
idx.Fog  = struct('Low',1,'Medium',2,'High',3);
idx.GD   = struct('Short',1,'Medium',2,'Long',3);

namedRules = {
% --- AV = High ---
  'High','Less','Low','Short';      %  1
  'High','Less','Medium','Medium';  %  2
  'High','Less','High','Long';      %  3
  'High','Medium','Low','Medium';   %  4
  'High','Medium','Medium','Medium';%  5
  'High','Medium','High','Long';    %  6
  'High','High','Low','Long';       %  7
  'High','High','Medium','Long';    %  8
  'High','High','High','Long';      %  9
% --- AV = Medium ---
  'Medium','Less','Low','Short';    % 10
  'Medium','Less','Medium','Medium';% 11
  'Medium','Less','High','Medium';  % 12
  'Medium','Medium','Low','Medium'; % 13
  'Medium','Medium','Medium','Medium';%14
  'Medium','Medium','High','Medium';% 15
  'Medium','High','Low','Long';     % 16
  'Medium','High','Medium','Long';  % 17
  'Medium','High','High','Medium';  % 18
% --- AV = Less ---
  'Less','Less','Low','Short';      % 19
  'Less','Less','Medium','Medium';  % 20
  'Less','Less','High','Medium';    % 21
  'Less','Medium','Low','Medium';   % 22
  'Less','Medium','Medium','Long';  % 23
  'Less','Medium','High','Medium';  % 24
  'Less','High','Low','Short';      % 25
  'Less','High','Medium','Medium';  % 26
  'Less','High','High','Long'       % 27
};

ruleList = zeros(size(namedRules,1),6);
for i = 1:size(namedRules,1)
    AV  = idx.AV.(namedRules{i,1});
    QV  = idx.QV.(namedRules{i,2});
    Fog = idx.Fog.(namedRules{i,3});
    GD  = idx.GD.(namedRules{i,4});
    ruleList(i,:) = [AV QV Fog GD 1 1];  % weight=1, AND=min
end
fis = addRule(fis, ruleList);

%% 5) Snimanje .fis u ../out
outDir = fullfile(fileparts(mfilename('fullpath')), '..', 'out');
if ~exist(outDir,'dir'), mkdir(outDir); end
writefis(fis, fullfile(outDir,'TrafficFIS.fis'));

end
