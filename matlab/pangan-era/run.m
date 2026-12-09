clear; clc; close all;
warning off;


[x,y,z,r]=create_cone([9.165 5],60,16.5);
% [x,y,z,r]=create_flipcone([9.165 5],60,16.5);

[v_mathmatical,v_hull]=viewANDvolume([9.165 9.165],16.5,x,y,z,r);

clear r x y z;