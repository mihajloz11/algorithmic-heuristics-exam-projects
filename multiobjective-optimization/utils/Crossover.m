function [y1, y2] = Crossover(x1, x2, params)
    if nargin>=3 && ~isempty(params) && isfield(params,'gamma')
        % SPEA2
        gamma = params.gamma;
        alpha = -gamma + (1+2*gamma)*rand(size(x1));
        y1 = alpha.*x1 + (1-alpha).*x2;
        y2 = alpha.*x2 + (1-alpha).*x1;

        if isfield(params,'VarMin'), VarMin = params.VarMin; else, VarMin = -inf; end
        if isfield(params,'VarMax'), VarMax = params.VarMax; else, VarMax =  inf; end
        y1 = min(max(y1,VarMin),VarMax);
        y2 = min(max(y2,VarMin),VarMax);
    else
        % NSGA-II / NSGA-III
        alpha = rand(size(x1));
        y1 = alpha.*x1 + (1-alpha).*x2;
        y2 = alpha.*x2 + (1-alpha).*x1;
    end
end
