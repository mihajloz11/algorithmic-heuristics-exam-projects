function z = tp1_3obj(x)
% Three-Objective Test Problem 1 (3.5.5), n=3
% Domen: x1,x2 in [0,1]; x3 in [-1,1]
% Parametri: alpha=0.75, beta=10

    alpha = 0.75;
    beta  = 10;

    x1 = x(1);
    x2 = x(2);

    % h(x1,x2)
    h = 2 - x1.^2 - x2.^2;

    % g(x) = sum_{i=3..n} [10 + xi^2 - 10 cos(4*pi*xi)]
    if numel(x) >= 3
        xi = x(3:end);
        g  = sum( 10 + xi.^2 - 10*cos(4*pi*xi) );
    else
        g = 0;   % ako n<3 (nije naš slučaj)
    end

    % S(x1,x2)
    S = alpha./(0.2 + x1) + beta*x1.^8 + alpha./(0.2 + x2) + beta*x2.^8;

    % ciljevi
    f1 = x1;
    f2 = x2;
    f3 = h + g.*S;

    z = [f1; f2; f3];   % vrati kolonu (3 cilja)
end
