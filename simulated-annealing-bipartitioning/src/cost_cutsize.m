function z = cost_cutsize(W, part)
% part ∈ {1,2}^n; W simetrična
A = part(:)==1; B = ~A;
% Matrica koja označava presječene ivice
M = (A*B.' | B*A.');
z = 0.5 * sum(sum(W .* M));  % /2 jer brojimo (i,j) i (j,i)
end
