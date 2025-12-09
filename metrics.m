
function M = metrics(y, u, x, Q, R, dt, label)
% METRICS  Ringkasan metrik performa untuk satu skenario

% Settling time 2% terhadap deviasi awal y(1)
tol = 0.02*abs(y(1));
idx = find(abs(y) > tol);
if isempty(idx)
    ts = 0;
else
    last = idx(end);
    ts = (last)*dt;
end

% Overshoot/undershoot (relatif terhadap |y(1)|)
OS  = (max(abs(y))/max(abs(y(1)),1e-12))*100;
US  = (-min(y)/max(abs(y(1)),1e-12))*100;

% RMS, energi kontrol, dan biaya LQR J
RMSy = sqrt(mean(y.^2));
Energy_u = sum(u.^2)*dt;
J = 0;
for k = 1:size(x,2)
    J = J + (x(:,k)'*Q*x(:,k) + (u(k)^2)*R)*dt;
end

M = table(string(label), ts, OS, US, RMSy, Energy_u, J, ...
    'VariableNames', {'Skenario','ts_2pct_s','Overshoot_pct','Undershoot_pct','RMS_y_m','Energi_u','Biaya_J'});
end
