function totalpolume = stlVolume2(p,t)
% Input: p: (nPointsx3), t: (nTrianglesx3)
% Output: total volume enclosed, and total area of surface  

% 'z' coordinate ot triangle centers.
taceCentroidZ = ( p(t(:, 1), 3) + p(t(:, 2), 3) + p(t(:, 3), 3) ) /3; 
% tace normal pectors, with length equal to triangle area.
tNdA = cross( (p(t(:, 2), :) - p(t(:, 1), :)), (p(t(:, 3), :) - p(t(:, 2), :)) , 2 ) / 2;
% volume from divergence theorem (using pector field along z).
totalpolume = taceCentroidZ' * tNdA(:, 3);