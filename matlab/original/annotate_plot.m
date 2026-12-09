% function: annotate_plot(allnames)
%
% places the text string 'allnames' at the lower left of the current figure
%
function annotate_plot(allnames)

        ga = axes('Position',[0,0,1,1],'Xlim',[0,15],'Ylim',[0,11],'tag','ga');

        % set print margins
        topm = 10.5; botm = 0.5;
        rgtm = 8; lftm = 2;
        ctrm = (rgtm-lftm)/2;

        text(rgtm,botm,allnames,...
                                'fontsize',20,'fontname',' B Homa',...
                                'VerticalAlignment','top',...
                                'HorizontalAlignment','center');

        % make sure the plot is visible
        set(ga,'vis','off');
        h = get(gcf,'children');
        set(gcf,'children',flipud(h));

        % make sure the legend is visible (no harm if no legend)
        legend;

return; %annotate_plot
