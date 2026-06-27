function y = Mutate(x, a, b)
% Mutate.m  (radi i za NSGA i za SPEA2)
% Režim A (NSGA):   y = Mutate(x, mu, sigma)
%   - mu    : frakcija gena koji mutiraju (0..1)
%   - sigma : skalar ili vektor (nVarx1) intenziteta mutacije
% Režim B (SPEA2):  y = Mutate(x, params)
%   - params.h, params.VarMin, params.VarMax

    if isstruct(a)                  % -------- Režim B (SPEA2)
        params = a;
        VarMin = params.VarMin;
        VarMax = params.VarMax;

        % sigma iz h (može biti skalar ili vektor)
        if isfield(params,'h')
            h = params.h;
        else
            h = 0.15;               % default
        end
        sigma = h.*(VarMax-VarMin); % vektor iste dimenzije kao x

        y = x + sigma.*randn(size(x));
        y = min(max(y, VarMin), VarMax);

    else                            % -------- Režim A (NSGA)
        mu    = a;
        sigma = b;

        nVar = numel(x);
        nMu  = max(1, ceil(mu*nVar));   % broj gena koji mutiraju
        j    = randperm(nVar, nMu);     % indeksi gena

        % sigma može biti skalar ili vektor; uskladiti dimenzije
        if isscalar(sigma)
            sigj = sigma.*ones(nMu,1);
        else
            sigma = sigma(:);           % nVar x 1
            sigj  = sigma(j);           % nMu x 1
        end

        y      = x;
        y(j)   = x(j) + sigj.*randn(nMu,1);
    end
end
