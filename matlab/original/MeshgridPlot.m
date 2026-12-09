function MeshgridPlot(X,Y,Z)
% Square plot (Not recommended)
% [xi,yi]=meshgrid(-9.165:0.2:9.165);
% zi=griddata(X,Y,Z,xi,yi);
% surf(xi,yi,zi)
% axis([-11 11 -11 11 0 17]);

% Square plot (Not recommended)
% p=[X' Y' Z'];
% F = scatteredInterpolant(p(:,1:2),p(:,3),'linear');
% [xq,yq]=meshgrid(-9.165:0.2:9.165);
% zq = F(xq,yq);
% surf(xq,yq,zq);


% Accurate plot, but delayed
% x_plot = linspace(min(X),max(X),5000);
% y_plot = linspace(min(Y),max(Y),5000);
% [XI,YI] = ndgrid(x_plot,y_plot);
% F = TriScatteredInterp(X',Y',Z','natural');
% ZI = F(XI,YI);
% mesh(XI,YI,ZI)


dia_count=length(X)/72;
% Accurate plot (The best of all)
delaunay_surf(X,Y,Z,'maxpoints',2000);
shading interp 
hold on

% zz=linspace(0,Z(dia_count),Z(dia_count)/0.5);
zz=0:0.5:min(Z(dia_count:dia_count:length(Z)));
[Xc,Yc,Zc]=cylinder(X(dia_count),72);
xc=repmat(Xc(1,:),length(zz),1);
yc=repmat(Yc(1,:),length(zz),1);
zc=zeros(length(zz),73);
for i=1:length(zz)-1
   zc(i,:)=zz(i);
end
zc(length(zz),:)=[Z(dia_count:dia_count:length(Z)) Z(dia_count)];
surf(xc,yc,zc)

[xi,yi]=meshgrid(-9.165:0.4:9.165);
zi=griddata(X,Y,Z,xi,yi);
surf(xi,yi,zi)

axis([-10.665 10.665 -10.665 10.665 0 18.135]);
view(3)
