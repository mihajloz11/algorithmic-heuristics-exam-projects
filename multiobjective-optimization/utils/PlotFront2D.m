function PlotFront2D(F, style, nameForLegend)
% F može biti 2xN ili Nx2
    if size(F,1)==2, P = F'; else, P = F; end
    plot(P(:,1), P(:,2), style, 'LineWidth', 1.2, 'MarkerSize', 6); hold on; grid on;
    xlabel('f_1'); ylabel('f_2');
    if nargin>=3 && ~isempty(nameForLegend), legend('-dynamiclegend'); legend show; end
end
