
%% RUN_LQR_LQG.M
% Simulasi & desain LQR-LQG untuk sistem pegas–massa–peredam


clear; close all; clc;

%% 1) Parameter Plant (ubah sesuai data sebenarnya)
m = 1.0;      % kg
k = 100.0;    % N/m
c = 2.0;      % N*s/m

% Model ruang keadaan (x = [y; ydot], y = Cx)
[A,B,C,D] = model_mck(m,c,k);

%% 2) Desain LQR (kontinu)
% Penalti keadaan/kecepatan dan penalti gaya kontrol
Q = diag([100, 1]);   % bobot pada y dan ydot
R = 0.1;              % bobot pada u
% MATLAB: lqr untuk sistem kontinu => K 1x2
K = lqr(A,B,Q,R);

%% 3) Desain LQG (Kalman-Bucy / continuous-time Kalman filter)
% Asumsi kovariansi derau proses & pengukuran (sesuaikan)
W = diag([1e-2, 1e-2]);   % Qn proses
V = 1e-3;                 % Rn pengukuran posisi
% MATLAB: lqe(A,G,C,Qn,Rn) dengan G = eye(n) jika derau masuk ke state
L = lqe(A, eye(2), C, W, V);

%% 4) Simulasi
T  = 10.0;           % durasi [s]
dt = 1e-3;           % langkah integrasi [s]
t  = (0:dt:T).';     % vektor waktu
x0 = [0.05; 0.0];    % kondisi awal: deviasi 5 cm

% Open-loop (u = 0)
[x_ol, y_ol, u_ol]       = simulate_open_loop(A,B,C,x0,dt,t);

% LQR (full state feedback)
[x_lqr, y_lqr, u_lqr]    = simulate_lqr(A,B,C,K,x0,dt,t);

% LQG (Kalman + LQR, dengan derau proses & pengukuran)
rng(1);  % reproducible
[x_lqg, y_lqg, u_lqg, xhat_lqg] = simulate_lqg(A,B,C,K,L,x0,dt,t,W,V);

%% 5) Analisis kestabilan (eigenvalues)
lamA    = eig(A);
lamAcl  = eig(A - B*K);
lamAest = eig(A - L*C);

%% 6) Metrik performa
M_ol  = metrics(y_ol, u_ol, x_ol, Q, R, dt, "Open-loop");
M_lqr = metrics(y_lqr, u_lqr, x_lqr, Q, R, dt, "LQR");
M_lqg = metrics(y_lqg, u_lqg, x_lqg, Q, R, dt, "LQG");

%% 7) Plot
f1 = figure('Name','Posisi y(t)'); 
plot(t, y_ol, 'LineWidth',1.2); hold on;
plot(t, y_lqr,'LineWidth',1.2);
plot(t, y_lqg,'LineWidth',1.2);
yline(0,'k-'); grid on; xlabel('Waktu [s]'); ylabel('Posisi y [m]');
title(sprintf('Respon posisi – y0=%.3f m', x0(1)));
legend('Open-loop','LQR','LQG (dengan derau)','Location','best');
saveas(f1, 'plot_posisi_semua.png');

f2 = figure('Name','Gaya kontrol u(t) – LQR'); 
plot(t, u_lqr,'LineWidth',1.2); grid on;
xlabel('Waktu [s]'); ylabel('Gaya [N]');
title('Gaya kontrol u(t) – LQR'); saveas(f2, 'plot_u_lqr.png');

f3 = figure('Name','Gaya kontrol u(t) – LQG'); 
plot(t, u_lqg,'LineWidth',1.2); grid on;
xlabel('Waktu [s]'); ylabel('Gaya [N]');
title('Gaya kontrol u(t) – LQG'); saveas(f3, 'plot_u_lqg.png');

%% 8) Tampilkan ringkasan di Command Window
disp('=== Gain & Kutub ===');
disp(table(K, 'VariableNames',{'K_LQR'}));
disp('Eigen(A):');    disp(lamA.');
disp('Eigen(A-BK):'); disp(lamAcl.');
disp('Eigen(A-LC):'); disp(lamAest.');

disp('=== Metrik ===');
M_all = [M_ol; M_lqr; M_lqg];
disp(M_all);

%% 9) (Opsional) Buat PPT otomatis
% Perlu toolbox: mlreportgen.ppt
% Uncomment baris di bawah jika toolbox tersedia
% make_ppt(M_all, K, L, lamA, lamAcl, lamAest);
