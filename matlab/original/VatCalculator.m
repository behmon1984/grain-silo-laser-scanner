% ind1=10:14:length(X);
% X(ind1)=[]; 
% Y(ind1)=[]; 
% Z(ind1)=[]; 
% ind2=13:13:length(X);
% X(ind2)=[];
% Y(ind2)=[];
% Z(ind2)=[];

fi=0:5:55;
vat=(z_max-Z(1:length(fi)))./cosd(fi);
xc=vat.*sind(fi);
xc=[xc,r_max];
teta=0:5:355;

l=0;

a_end=(Z(12:13:length(Z))-Z(11:13:length(Z)))./(xc(12:13:length(xc))-xc(11:13:length(xc)));
b_end=-a_end*xc(12)+Z(12:13:length(Z));
Z(13:13:length(Z))=a_end*r_max+b_end;

for i=1:length(teta)
   for j=1:length(xc) 
        xx((i-1)*length(xc)+j)=xc(j)*cosd(teta(i));
        yy((i-1)*length(xc)+j)=xc(j)*sind(teta(i));
   end   
end
x(l+1:l+length(xx))=xx;
y(l+1:l+length(yy))=yy;
l=l+length(xx);

faceColor=[.9 0.6941 0];
rm=r_max+2.5; zm=z_max+2.5;
tri=delaunay(x,y);
trisurf(tri,x,y,Z,'FaceColor',faceColor,'Facealpha',1)
axis([-rm rm -rm rm 0 zm])

