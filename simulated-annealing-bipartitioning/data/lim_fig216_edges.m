function edges = lim_fig216_edges()
% Ivce (u,v,w) za Lim Fig. 2.16–2.18 (clique model).
% Dotted = 0.5, solid bez oznake = 0.25, teze ivice kao u Fig. 2.17/2.18.

edges = {
    {'a','d',0.5}
    {'a','f',0.5}

    {'b','d',0.25}
    {'b','e',0.25}
    {'b','g',0.25}
    {'b','h',0.25}

    {'c','e',0.5}
    {'c','h',0.5}

    {'d','e',0.25}
    {'d','f',1.0}
    {'d','g',0.75}
    {'d','h',0.25}

    {'e','g',0.58}
    {'e','h',1.08}
    {'e','j',0.33}

    {'f','g',0.5}
    {'f','i',1.0}

    {'g','h',0.58}
    {'g','i',0.5}
    {'g','j',0.83}

    {'h','j',1.33}

    {'i','j',0.5}
};
end
