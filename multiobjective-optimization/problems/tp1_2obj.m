function z = tp1_2obj(x)
% Test Problem 1 (3.5.1), n=3
% Domen: x1 in [0,1]; x2,x3 in [-1,1]


    alpha = 1;
    beta  = 1;

    x1 = x(1);

    % h(x1)
    h = 1 - x1.^2;

    if numel(x) >= 2
        xi = x(2:end);
        g  = sum( 10 + xi.^2 - 10*cos(4*pi*xi) );
    else
        g = 0;  
    end

    % S(x1)
    S = alpha./(0.2 + x1) + beta*x1.^2;

    % ciljevi
    f1 = x1;
    f2 = h + g.*S;

    z = [f1; f2];   % vrati kolonu (2 cilja)
end
