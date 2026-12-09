function [tVolume, convVolume]=viewANDvolume_org(r_max,z_max,xx,yy,zz,r,Arc_degree,rev_count,dia_count,sAngle)
    faceColor  = [.9 0.6941 0];
%     close all;
    hold on;
   
    DT = delaunayTriangulation(xx,yy,zz-zz(dia_count));
    [K,convVolume] = convexHull(DT);
    convVolume=convVolume+(pi*r_max^2*zz(dia_count));
    
%     tetramesh(DT,'FaceColor',faceColor,'FaceAlpha',1);
 
%     for i=1:length(x)/rev_count-1
%         X=xs((i-1)*rev_count+1:(i+1)*rev_count,:);
%         Y=ys((i-1)*rev_count+1:(i+1)*rev_count,:);
%         Z=zs((i-1)*rev_count+1:(i+1)*rev_count,:);
%         DT = delaunayTriangulation(X,Y,Z);
%         % Calculate convex hull and volume
%         
%         if isempty(DT.ConnectivityList)==0
%             [K,HVolume] = convexHull(DT);
%             % Volume of original cone & cylinder
%             HullVolume = HullVolume + HVolume;
%         else
%             if ConeVolume==0
%                 ConeVolume = pi*r(i)^2*abs(z_max-z((i-1)*rev_count+2))/3;
%             end
%         end
%         
%         % PLOT DELAUNAY-TRIANGULATION VIEW
%         tri=delaunay(X,Y);
%         trisurf(tri,X,Y,Z,'FaceColor',faceColor,'FaceAlpha',1)    
%         view(3);
%         
% %         % PLOT FULL TRIANGULATION VIEW
% %         tetramesh(DT,'FaceColor',faceColor,'FaceAlpha',1);
% 
% %         % PLOT BOUNDARY OF TRIANGULATION VIEW
% %         [tri, Xb]= freeBoundary(DT); 
% %         trisurf(tri,Xb(:,1),Xb(:,2),Xb(:,3), 'FaceColor', 'cyan', 'faceAlpha', 0.8);
%     end
%     axis([-r_max(1) r_max(1) -r_max(1) r_max(1) 0 z_max+5]);
%     view(3);
%     hold off;
    
    
  
% %     % PLOT ORIGINAL DELAUNAY
    tri=delaunay(xx,yy);
    ConeVolume1=stlVolume2([xx yy zz-zz(dia_count)],tri);
%     % with triareas & triheights functions
%     % Integral=sum(triareas(x,y,tri).*triheights(z-z(length(z)),tri));
%         
% % % % % %     trisurf(tri,xx,yy,zz,'FaceColor',faceColor,'FaceAlpha',1, 'linestyle', '-','marker', 'none', 'markersize', 1)
% % % % % %     axis([-r_max(1) r_max(1) -r_max(1) r_max(1) 0 z_max+5]);
% %     % Create Cylinder
% %     [xc,yc,zc]=cylinder(r_max(1), 359);
% %     zc=z(length(z))*zc;
% %     hold on;
% %     surf(xc,yc,zc,'FaceColor',faceColor,'FaceAlpha',1)
% % % % % %      view(3);
    
%     % PLOT SCATTER POINTS
%     figure;
%     scatter3(x,y,z,5,z,'filled');
%     colormap(jet);
%     axis([-r_max(1) r_max(1) -r_max(1) r_max(1) 0 z_max+5]);
%     % PLOT POINT CLOUD
%     pc = pointCloud([x y z]);
%     pc.plot('MarkerSize',10);
%     axis([-r_max(1) r_max(1) -r_max(1) r_max(1) 0 z_max+5]);
%     view(3);

%==============================
% Calculate volume of diameter revolved on Y-axes 
dia=zeros(dia_count,2);
for i=1:dia_count
    dia(i,1)=xx(1+(i-1));
    dia(i,2)=zz(1+(i-1))-zz(dia_count);
end
ab=zeros(dia_count-1,2);
for i=1:dia_count-1
    % a = (y2-y1)/(x2-x1)
    ab(i,1)=(dia(i+1,2)-dia(i,2))/(dia(i+1,1)-dia(i,1)); 
    % b = -a*x1+y1
    ab(i,2)=-ab(i,1)*dia(i,1)+dia(i,2);
end
v=zeros(dia_count-1,1);
ConeVolume=0;
for r=1:rev_count
    for i=1:dia_count-1
        %v(i)=((sAngle(r,2)-sAngle(r,1))*pi/180)*((ab(i,1)*dia(i+1,1)^3/3+ab(i,2)*dia(i+1,1)^2/2)-(ab(i,1)*dia(i,1)^3/3+ab(i,2)*dia(i,1)^2/2));
        %v(i)=2*pi*((ab(i,1)*dia(i+1,1)^3/3+ab(i,2)*dia(i+1,1)^2/2)-(ab(i,1)*dia(i,1)^3/3+ab(i,2)*dia(i,1)^2/2));
    end
    v=((sAngle(r,2)-sAngle(r,1))*pi/180)*((ab(1:end,1).*dia(2:end,1).^3./3+ab(1:end,2).*dia(2:end,1).^2./2)-(ab(1:end,1).*dia(1:end-1,1).^3./3+ab(1:end,2).*dia(1:end-1,1).^2./2));
    ConeVolume=ConeVolume+sum(v(:));
end
%==============================

%      CylinderVolume = pi*r_max(1)^2*zz(length(zz));
CylinderVolume=pi*r_max^2*zz(dia_count:dia_count:rev_count*dia_count).*(sAngle(1:rev_count,2)-sAngle(1:rev_count,1))/360;
%     MathmaticalVolume = [ConeVolume, CylinderVolume, ConeVolume+CylinderVolume];
%     MeasuredVolume = [Integral, Integral+CylinderVolume];
%     
%     VolumeError = MathmaticalVolume(3)-MeasuredVolume(2);

tVolume=ConeVolume+sum(CylinderVolume(:));
end