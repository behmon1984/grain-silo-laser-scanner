function [x,y,z,r]=create_flipcone(r_max, fi, z_min)
    % r_max=[r_real, r_max]=[9.165 6];
    % fi=60;

    r=linspace(0.1,r_max(1),20);
    teta=linspace(0,360,72);

    x=zeros(length(r)*length(teta),1);
    y=zeros(length(r)*length(teta),1);
    z=zeros(length(r)*length(teta),1);
    if ~exist('z_min', 'var')
        z_min=r_max(1)*cosd(fi)*sind(fi);
    end    

    zz=0;
    for i=1:length(r)
        if r(i)<=r_max(2)
            zz=z_min+r(i)*cosd(fi)*sind(fi);
        end
        for j=1:length(teta)
            x((i-1)*length(teta)+j)=r(i)*cosd(teta(j));
            y((i-1)*length(teta)+j)=r(i)*sind(teta(j));
            z((i-1)*length(teta)+j)=zz;
        end
    end
end