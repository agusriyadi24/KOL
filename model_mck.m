
function [A,B,C,D] = model_mck(m,c,k)
% MODEL_MCK  Matriks ruang keadaan sistem pegas–massa–peredam
% x = [y; ydot], y = Cx
A = [0 1;
     -k/m  -c/m];
B = [0;
     1/m];
C = [1 0];
D = 0;
end
