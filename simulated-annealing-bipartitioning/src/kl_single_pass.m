function res = kl_single_pass(W, part0)
% KL single-pass (Kernighan-Lin) za biparticionisanje
% Ulaz:
%   W      - simetrična matrica težina (n x n)
%   part0  - početna particija u {1,2}^n (balans 50/50)
% Izlaz (res):
%   .part, .cost                 - particija i cut-size nakon pass-a
%   .cost_before                 - početni cut-size
%   .pairs (t x 2)               - redoslijed odabranih parova (a,b)
%   .gains (t x 1)               - dobit po koraku g_t
%   .cumG (t x 1)                - kumulativno G_t
%   .kbest, .Gbest               - najbolji prefix i dobit
%   .cost_by_step (t x 1)        - cut-size nakon 1..t swapova

n = numel(part0);
assert(mod(n,2)==0,'KL: očekujem paran broj čvorova.');

% pomoćne funkcije
cut = @(p) cost_cutsize(W,p);
D_of = @(p) arrayfun(@(v) sum(W(v,p~=p(v))) - sum(W(v,p==p(v))), (1:n)');

% inicijalizacija
part = part0(:);
locked = false(n,1);
A = find(part==1); B = find(part==2);
tmax = n/2;

gains = zeros(tmax,1);
pairs = zeros(tmax,2);

% inicijalni D
D = D_of(part);

for t = 1:tmax
    Au = A(~locked(A));  Bu = B(~locked(B));
    % odabir para (a iz A, b iz B) sa max g = D(a)+D(b)-2*w_ab
    gbest = -inf; a_best = NaN; b_best = NaN;
    for ia = Au(:)'
        Dab = D(ia);
        wrow = W(ia,:);
        for ib = Bu(:)'
            g = Dab + D(ib) - 2*wrow(ib);
            if g > gbest
                gbest = g; a_best = ia; b_best = ib;
            end
        end
    end
    gains(t) = gbest;
    pairs(t,:) = [a_best, b_best];
    % "zaključaj" odabrani par
    locked([a_best b_best]) = true;

    % ažuriraj D za otključane (KL formula)
    Au = A(~locked(A));  Bu = B(~locked(B));
    if ~isempty(Au)
        D(Au) = D(Au) + 2*W(Au,a_best) - 2*W(Au,b_best);
    end
    if ~isempty(Bu)
        D(Bu) = D(Bu) + 2*W(Bu,b_best) - 2*W(Bu,a_best);
    end
end

% kumulativni dobici i najbolji prefix
cumG = cumsum(gains);
[Gbest, kbest] = max(cumG);

% primijeni samo prvih kbest swapova ako je Gbest>0
part_new = part;
if Gbest > 0
    for t = 1:kbest
        a = pairs(t,1); b = pairs(t,2);
        tmp = part_new(a); part_new(a)=part_new(b); part_new(b)=tmp;
    end
end

res.cost_before = cut(part);
res.part  = part_new;
res.cost  = cut(part_new);
res.pairs = pairs;
res.gains = gains;
res.cumG  = cumG;
res.kbest = kbest;
res.Gbest = Gbest;
res.cost_by_step = res.cost_before - cumG;   % cut nakon 1..t swapova
end
