function [J, t, y] = pid_itae(K, plant, Tson, dt)
%PID_ITAE PID ile kontrol edilen 2. derece sistemin birim adim yanitindan ITAE hesaplar.
%   K = [Kp Ki Kd];  plant = [K_p, wn, zeta]: G(s) = Kp*wn^2/(s^2 + 2*zeta*wn*s + wn^2)
%   Benzetim: sabit adimli Euler (toolbox gerektirmez). J = int t*|e| dt (+ asim cezasi)
if nargin < 3, Tson = 5; end
if nargin < 4, dt = 1e-3; end
Kp = K(1); Ki = K(2); Kd = K(3);
Kg = plant(1); wn = plant(2); z = plant(3);
n = round(Tson/dt); t = (0:n-1)'*dt;
y = zeros(n,1); x1 = 0; x2 = 0;             % x1 = y, x2 = y'
ei = 0; e_onceki = 1; J = 0;
for k = 1:n
    e = 1 - x1;
    ei = ei + e*dt;
    ed = (e - e_onceki)/dt; e_onceki = e;
    u = Kp*e + Ki*ei + Kd*ed;
    u = max(min(u, 10), -10);                % aktuator doyumu
    x2 = x2 + dt*(Kg*wn^2*u - 2*z*wn*x2 - wn^2*x1);
    x1 = x1 + dt*x2;
    y(k) = x1;
    J = J + t(k)*abs(e)*dt;
end
J = J + 2*max(0, max(y) - 1.05);             % %5 uzeri asim icin ceza
end
