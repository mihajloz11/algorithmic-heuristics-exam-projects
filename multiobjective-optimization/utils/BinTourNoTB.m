function p = BinTourNoTB(pop, f)
% Binary tournament bez randsample (nema Statistics TB).
    n = numel(pop);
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
