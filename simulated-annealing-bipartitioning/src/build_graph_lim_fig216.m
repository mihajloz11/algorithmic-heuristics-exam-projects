function [W, labels] = build_graph_lim_fig216()
% Kreira matricu susjedstva W (simetrična) za kolo sa Slike 2.16 (Lim).
% Težine iz cliqué modela sa Figure 2.17: dotted=0.5, plain(no label)=0.25.
% Ref: Lim – lista figura i objašnjenje težina. 

labels = arrayfun(@(k) char('a'+k-1), 1:10, 'uni', 0); % {'a','b',...,'j'}
W = zeros(10,10);

% Učitaj ivice iz data fajla
edges = lim_fig216_edges();  % [u v w] sa u,v kao slovne etikete ili indeksi

% Ako su u/v stringovi ('a'..'j'), mapiraj na indekse
if iscell(edges{1})
    E = cell2mat(cellfun(@(e) [label2idx(e{1},labels), label2idx(e{2},labels), e{3}], ...
        edges, 'uni', 0));
else
    E = edges;  % već numerički [i j w]
end

% Upis u W (simetrično)
for k=1:size(E,1)
    i = E(k,1); j = E(k,2); w = E(k,3);
    W(i,j) = W(i,j) + w;
    W(j,i) = W(i,j);
end
end

function idx = label2idx(ch, labels)
idx = find(strcmp(labels, ch));
end
