
function [x, y, u, xhat] = simulate_lqg(A,B,C,K,L,x0,dt,t,W,V)
% LQG = LQR + Kalman-Bucy (continuous) di-discretkan via Euler
N = numel(t);
x    = zeros(2,N);   y    = zeros(N,1);
u    = zeros(N,1);   xhat = zeros(2,N);

x(:,1)    = x0;
y(1)      = C*x(:,1);
xhat(:,1) = [0;0];

% Sampling white noise ~ sqrt(dt) dengan kovariansi W, V
Wchol = chol(W + 1e-12*eye(size(W)),'lower');
Vchol = chol(V + 1e-12*eye(size(V)),'lower');

for k = 1:N-1
    % kontrol pakai estimasi
    u(k) = -K*xhat(:,k);

    % derau proses & pengukuran
    w = Wchol*randn(2,1)*sqrt(dt);
    v = Vchol*randn(1,1)*sqrt(dt);

    % plant
    dx = A*x(:,k) + B*u(k) + w;
    x(:,k+1) = x(:,k) + dx*dt;
    y(k+1)   = C*x(:,k+1) + v;

    % estimator (Kalman-Bucy disc via Euler)
    residual = y(k) - C*xhat(:,k);
    dxhat = A*xhat(:,k) + B*u(k) + L*residual;
    xhat(:,k+1) = xhat(:,k) + dxhat*dt;
end
u(end) = u(end-1);
end
