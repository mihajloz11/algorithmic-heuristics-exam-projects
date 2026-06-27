function PlotFront3D(F, style, nameForLegend)
% F može biti 3xN ili Nx3
    if size(F,1)==3, P = F'; else, P = F; end
    plot3(P(:,1), P(:,2), P(:,3), style, 'LineWidth', 1.2, 'MarkerSize', 6); hold on; grid on;
    xlabel('f_1'); ylabel('f_2'); zlabel('f_3'); view(45,25);
    if nargin>=3 && ~isempty(nameForLegend), legend('-dynamiclegend'); legend show; end
end
