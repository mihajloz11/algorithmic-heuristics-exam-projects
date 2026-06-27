function [best, hist] = sa_bipartition(W, part0, p)
% Simulated Annealing za bi-particionisanje
% P(accept) = exp(-Δ/T)

cost = @(part) cost_cutsize(W, part);

sol.part = part0(:);
sol.cost = cost(sol.part);

best = sol;
hist = zeros(p.MaxIt,1);
T = p.T0;

for it = 1:p.MaxIt
    for k = 1:p.InnerIt
        cand.part = neighbor_swap_balanced(sol.part);
        cand.cost = cost(cand.part);

        if cand.cost <= sol.cost
            sol = cand;
        else
            d = cand.cost - sol.cost;
            if rand <= exp(-d/T)
                sol = cand;  % prihvati lošije sa P=exp(-Δ/T)
            end
        end

        if sol.cost < best.cost
            best = sol;
        end
    end
    hist(it) = best.cost;
    T = p.alpha * T;
end
end
