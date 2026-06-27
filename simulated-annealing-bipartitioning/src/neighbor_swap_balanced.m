function part2 = neighbor_swap_balanced(part)
% Zamijeni po jedan čvor iz A i B -> balans uvijek očuvan
A = find(part==1); B = find(part==2);
i = A(randi(numel(A)));
j = B(randi(numel(B)));
part2 = part;
part2(i) = 2;
part2(j) = 1;
end
