clc; close all;
warning off;

% Removal
[vol, convVolR]=viewANDvolume_org(9.165,15.81,Xr',Yr',Zr',0,0,1,dia_countR,[0;360]');
weightR=convVolR*.850;

subplot(1,2,2);
MeshgridPlot(Xr,Yr,Zr)
% solidCylinder(.5,Zr(1)-.7);
ttl='»—œ«‘  «“ ”Ì·Ê';
str=sprintf('ÕÃ„ = %6.2f „ —„ò⁄»        Ê“‰ = %6.2f  ‰', convVolR, weightR);
t=title({['\fontsize{24}',ttl];['\fontsize{14}',strrep(str, '.', '/')]});
t.FontWeight='normal';
t.FontName='B Nazanin';


% Settle
[vol, convVolS]=viewANDvolume_org(9.165,15.81,Xs',Ys',Zs',0,0,1,dia_countS,[0;360]');
weightS=convVolS*.850;

subplot(1,2,1);
MeshgridPlot(Xs,Ys,Zs)
% solidCylinder(.5,Zs(1)-.7);
ttl='Ê«—Ì“ »Â ”Ì·Ê';
str=sprintf('ÕÃ„ = %6.2f „ —„ò⁄»        Ê“‰ = %6.2f  ‰', convVolS, weightS);
t=title({['\fontsize{24}',ttl];['\fontsize{14}',strrep(str, '.', '/')]});
t.FontWeight='normal';
t.FontName='B Nazanin';

str=sprintf('Ê“‰ »«”òÊ· ‘œÂ = 29.3  ‰     «Œ ·«› Ê“‰ »—œ«‘ -Ê«—Ì“ = %6.2f  ‰     Œÿ« = %2.2f œ—’œ', weightS-weightR, 100-((weightS-weightR)*100/29.3));
annotate_plot(strrep(str, '.', '/'));

clearvars -except Xr Yr Zr dia_countR Xs Ys Zs dia_countS;
