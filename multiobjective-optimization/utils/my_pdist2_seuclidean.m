function D = my_pdist2_seuclidean(Z)
% Z : n x d (n tačaka, d ciljeva)
% vraća D : n x n scaled-Euclidean distance matrica
    varZ = var(Z,0,1);
    varZ(varZ==0) = 1;         % zaštita od deljenja nulom
    n = size(Z,1);
    D = zeros(n,n);
    % ručna varijanta (bez tool-boxa)
    for i = 1:n
        for j = 1:n
            diff = (Z(i,:) - Z(j,:)).^2 ./ varZ;
            D(i,j) = sqrt(sum(diff));
        end
    end
end
