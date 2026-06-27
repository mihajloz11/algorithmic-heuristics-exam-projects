function p = BinaryTournamentSelection(pop, f)
% Izbor boljeg od 2 nasumična jedinka, bez randsample (nema tool-boxa).

    n = numel(pop);

    % izaberi dva različita indeksa bez Statistics TB
    i1 = randi(n);
    i2 = randi(n);
    while i2 == i1
        i2 = randi(n);
    end

    if f(i1) < f(i2)
        p = pop(i1);
    else
        p = pop(i2);
    end
end
