function W = util_add_edge(W, u, v, w)
W(u,v) = W(u,v) + w;
W(v,u) = W(u,v);
end
