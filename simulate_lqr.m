
function [x, y, u] = simulate_lqr(A,B,C,K,x0,dt,t)
N = numel(t);
x = zeros(2,N); y = zeros(N,1); u = zeros(N,1);
x(:,1) = x0; y(1) = C*x(:,1);
for k = 1:N-1
    u(k) = -K*x(:,k);         % u = -Kx
    dx = A*x(:,k) + B*u(k);
    x(:,k+1) = x(:,k) + dx*dt;
    y(k+1)   = C*x(:,k+1);
end
u(end) = u(end-1);
end
