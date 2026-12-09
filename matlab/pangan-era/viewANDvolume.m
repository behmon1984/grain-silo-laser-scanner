function [MathmaticalVolume, MeasuredVolume]=viewANDvolume(r_max,z_max,x,y,z,r)
    faceColor  = [0.6875 0.8750 0.8984];
    close all;
    hold on;
    
    HullVolume=0;
    ConeVolume=0;
    for i=1:length(x)/72-1
        X=x((i-1)*72+1:(i+1)*72,:);
        Y=y((i-1)*72+1:(i+1)*72,:);
        Z=z((i-1)*72+1:(i+1)*72,:);
        DT = delaunayTriangulation(X,Y,Z);
        % Calculate convex hull and volume
        
        if isempty(DT.ConnectivityList)==0
            [K,HVolume] = convexHull(DT);
            % Volume of original cone & cylinder
            HullVolume = HullVolume + HVolume;
            
%             % PLOT CONVEX HULL
%             trisurf(K,DT.Points(:,1),DT.Points(:,2),DT.Points(:,3),'FaceColor',faceColor,'FaceAlpha',.5);
        else
            if ConeVolume==0
                ConeVolume = pi*r(i)^2*abs(z_max-z((i-1)*72+2))/3;
            end
        end
        
%         % PLOT DELAUNAY-TRIANGULATION VIEW
%         tri=delaunay(X,Y);
%         trisurf(tri,X,Y,Z,'FaceColor',faceColor,'FaceAlpha',1)    

%         % PLOT FULL TRIANGULATION VIEW
%         tetramesh(DT,'FaceColor',faceColor,'FaceAlpha',1);

%         % PLOT BOUNDARY OF TRIANGULATION VIEW
%         [tri, Xb]= freeBoundary(DT); 
%         trisurf(tri,Xb(:,1),Xb(:,2),Xb(:,3), 'FaceColor', 'cyan', 'faceAlpha', 0.8);
    end
%     axis([-r_max(1) r_max(1) -r_max(1) r_max(1) 0 z_max+5]);
%     view(3);
%     hold off;
    
    % PLOT POINT CLOUD
    pc = pointCloud([x y z]);
    pc.plot('MarkerSize',10);
    axis([-r_max(1) r_max(1) -r_max(1) r_max(1) 0 z_max+5]);
    view(3);
  
    % PLOT ORIGINAL DELAUNAY
    figure
    tri=delaunay(x,y);
    trisurf(tri,x,y,z,'FaceColor',faceColor,'FaceAlpha',1)
    axis([-r_max(1) r_max(1) -r_max(1) r_max(1) 0 z_max+5]);
   
    
%     % Create Cylinder
%     [xc,yc,zc]=cylinder(r_max(1), 360);
%     zc=z(length(z))*zc;
%     % PLOT Cylinder
%     hold on;
%     surf(X,Y,Z,'FaceColor',faceColor,'FaceAlpha',1)

    % Calculate Volumes
    if ConeVolume==0
        ConeVolume = pi*r_max(1)^2*abs(z_max-z(length(z)))/3;
    end
    CylinderVolume = pi*r_max(1)^2*z(length(z));
    MathmaticalVolume = [ConeVolume, CylinderVolume, ConeVolume+CylinderVolume];
    MeasuredVolume = [HullVolume, HullVolume+CylinderVolume];
end