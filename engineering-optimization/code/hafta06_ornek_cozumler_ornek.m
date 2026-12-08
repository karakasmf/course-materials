%% Hafta 6: Gradyan inisi ve Newton - slaytlardaki elle cozumlerin sayisal dogrulamasi
clear; clc;
sekilKlasoru = fullfile(fileparts(mfilename('fullpath')), '..', 'sekiller');
if ~exist(sekilKlasoru, 'dir'), mkdir(sekilKlasoru); end

%% Ornek 1: Duragan noktalar  f = x1^3 - 12*x1 + x2^2 + 2*x2
fprintf('--- Ornek 1 ---\n');
for x = [2 -1; -2 -1]'
    H = [6*x(1) 0; 0 2];
    fprintf('(%g, %g): f = %g, ozdegerler %s\n', x, x(1)^3 - 12*x(1) + x(2)^2 + 2*x(2), mat2str(eig(H)'));
end

%% Ornek 2: Sabit adimli gradyan inisi  f = x1^2 + 2*x2^2 - 2*x1*x2 - 2*x2, alfa = 0.25
fprintf('\n--- Ornek 2: alfa = 0.25 ---\n');
f = @(x) x(1)^2 + 2*x(2)^2 - 2*x(1)*x(2) - 2*x(2);
g = @(x) [2*x(1) - 2*x(2); 4*x(2) - 2*x(1) - 2];
x = [0; 0];
for k = 0:4
    gk = g(x); fprintf('k=%d x=(%.4f, %.4f) f=%.4f g=(%.4f, %.4f) |g|=%.4f\n', k, x, f(x), gk, norm(gk));
    x = x - 0.25*gk;
end
A = [2 -2; -2 4]; fprintf('Hessian ozdegerleri: %s, alfa siniri 2/lmax = %.4f\n', mat2str(eig(A)', 5), 2/max(eig(A)));
fprintf('Analitik x* = %s, f* = %.4f\n', mat2str((A\[0;2])'), f(A\[0;2]));

%% Ornek 3: Kesin dogru aramali gradyan inisi (ayni f)
fprintf('\n--- Ornek 3: kesin dogru arama ---\n');
x = [0; 0];
for k = 0:3
    gk = g(x); a = (gk'*gk)/(gk'*A*gk);
    fprintf('k=%d x=(%.4f, %.4f) f=%.4f g=(%.4f, %.4f) alfa=%.4f\n', k, x, f(x), gk, a);
    x = x - a*gk;
end
xs = []; x = [0;0]; for k = 1:100, gk = g(x); if norm(gk)<1e-6, break; end, x = x - (gk'*gk)/(gk'*A*gk)*gk; end
fprintf('||g||<1e-6 icin %d iterasyon\n', k-1);

%% Ornek 4: Newton, ayni f: tek adim
fprintf('\n--- Ornek 4: Newton ---\n');
x = [0;0]; x1 = x - A\g(x); fprintf('x1 = (%g, %g), f = %g, g = %s\n', x1, f(x1), mat2str(g(x1)'));

%% Ornek 5: Tek degiskenli Newton f = x^4 - 4x^2 + x  (cok tepeli, baslangica bagimli)
fprintf('\n--- Ornek 5: 1B Newton ---\n');
f5 = @(x) x^4 - 4*x^2 + x; d1 = @(x) 4*x^3 - 8*x + 1; d2 = @(x) 12*x^2 - 8;
for x0 = [2 -2 0.5]
    x = x0; fprintf('x0 = %g\n', x0);
    for k = 0:5
        fprintf('  k=%d x=%.6f f=%.6f f1=%.6f f2=%.6f\n', k, x, f5(x), d1(x), d2(x));
        x = x - d1(x)/d2(x);
    end
end

%% Ornek 6: Newton, ikinci dereceden olmayan iki degiskenli f = x1^4 + x2^2 - 2*x1*x2 + ...
fprintf('\n--- Ornek 6: 2B Newton ---\n');
f6 = @(x) (x(1)-1)^4 + (x(1) - 2*x(2))^2;
g6 = @(x) [4*(x(1)-1)^3 + 2*(x(1)-2*x(2)); -4*(x(1)-2*x(2))];
H6 = @(x) [12*(x(1)-1)^2 + 2, -4; -4, 8];
x = [0; 1];
for k = 0:5
    gk = g6(x); Hk = H6(x);
    fprintf('k=%d x=(%.5f, %.5f) f=%.6f g=(%.5f, %.5f) H=[%.4f %.4f; %.4f %.4f]\n', k, x, f6(x), gk, Hk');
    x = x - Hk\gk;
end
% gradyan inisi ayni problem (Armijo, 200 iterasyon)
x = [0;1]; n = 0;
while norm(g6(x)) > 1e-3 && n < 20000
    a = 1; gk = g6(x); while f6(x - a*gk) > f6(x) - 1e-4*a*(gk'*gk), a = a/2; end
    x = x - a*gk; n = n + 1;
end
fprintf('Gradyan inisi (Armijo), ||g||<1e-3 icin %d iterasyon, x = (%.4f, %.4f)\n', n, x);
x = [0;1]; n = 0; while norm(g6(x)) > 1e-3 && n < 100, x = x - H6(x)\g6(x); n = n + 1; end
fprintf('Newton, ||g||<1e-3 icin %d iterasyon, x = (%.4f, %.4f)\n', n, x);

%% Ornek 7 (EEE): Maksimum guc aktarimi Newton ile  P(R) = Vs^2 R/(Rs+R)^2, Vs = 12, Rs = 50
fprintf('\n--- Ornek 7: maks. guc, Newton ---\n');
Vs = 12; Rs = 50;
P = @(R) Vs^2*R/(Rs+R)^2; d1P = @(R) Vs^2*(Rs-R)/(Rs+R)^3; d2P = @(R) Vs^2*(2*R-4*Rs)/(Rs+R)^4;
for R0 = [30 120]
    R = R0; fprintf('R0 = %g\n', R0);
    for k = 0:5
        fprintf('  k=%d R=%.4f P=%.5f dP=%.6f d2P=%.3e\n', k, R, P(R), d1P(R), d2P(R));
        R = R - d1P(R)/d2P(R);
    end
end

%% Ornek 8 (EEE): Iki ureteci kisiti yerine koyarak dagitmak (kisitsiz hale gelir)
fprintf('\n--- Ornek 8: yuk dagitimi ---\n');
c = @(P1) 0.01*P1^2 + 2*P1 + 0.02*(100-P1)^2 + (100-P1);
dc = @(P1) 0.02*P1 + 2 - 0.04*(100-P1) - 1; ddc = 0.06;
P1 = 20;
fprintf('Newton: P1 = %g -> %g, C = %.2f\n', P1, P1 - dc(P1)/ddc, c(P1 - dc(P1)/ddc));
fprintf('dc(20) = %.4f, d2c = %.4f\n', dc(20), ddc);
fprintf('alfa=10 ile gradyan inisi: ');
x = 20; for k = 1:4, fprintf('%.3f ', x); x = x - 10*dc(x); end, fprintf('%.3f\n', x);
fprintf('alfa=40 ile gradyan inisi: ');
x = 20; for k = 1:4, fprintf('%.3f ', x); x = x - 40*dc(x); end, fprintf('%.3f\n', x);
fprintf('C(20)=%.2f, C(50)=%.2f\n', c(20), c(50));

%% Sekil: Ornek 2-3-4 ayni fonksiyonda
[X1, X2] = meshgrid(linspace(-0.5, 2.8, 300), linspace(-0.5, 1.9, 300));
Z = X1.^2 + 2*X2.^2 - 2*X1.*X2 - 2*X2;
Pa = [0;0]; x = [0;0]; for k = 1:12, x = x - 0.25*g(x); Pa(:,end+1) = x; end %#ok<SAGROW>
Pb = [0;0]; x = [0;0]; for k = 1:12, gk = g(x); x = x - (gk'*gk)/(gk'*A*gk)*gk; Pb(:,end+1) = x; end %#ok<SAGROW>
fig = figure('Visible', 'on', 'Position', [80 80 1100 420]);
baslik = {'Sabit adim \alpha = 0.25', 'Kesin dogru arama', 'Newton: tek adim'};
PP = {Pa, Pb, [[0;0] A\[0;2]]};
for k = 1:3
    subplot(1,3,k); contour(X1, X2, Z, 18); hold on; axis equal tight; grid on;
    plot(PP{k}(1,:), PP{k}(2,:), 'r.-', 'LineWidth', 1.3, 'MarkerSize', 10);
    plot(1, 1, 'gp', 'MarkerFaceColor', 'g', 'MarkerSize', 12); title(baslik{k}); xlabel('x_1'); ylabel('x_2');
end
exportgraphics(fig, fullfile(sekilKlasoru, 'hafta06_uc_yontem.png'), 'Resolution', 140);

%% Sekil: 1B Newton
fig = figure('Visible', 'on', 'Position', [80 80 820 400]);
xx = linspace(-2.3, 2.3, 400); plot(xx, xx.^4 - 4*xx.^2 + xx, 'LineWidth', 1.6); hold on; grid on;
renk = {'r', 'b', 'm'}; ad = {};
for j = 1:3
    x0 = [2 -2 0.5]; x = x0(j); yol = x;
    for k = 1:5, x = x - d1(x)/d2(x); yol(end+1) = x; end %#ok<SAGROW>
    hh(j) = plot(yol, arrayfun(f5, yol), [renk{j} 'o-'], 'MarkerFaceColor', renk{j}); %#ok<SAGROW>
    ad{j} = sprintf('x_0 = %g \\rightarrow x = %.3f (f'''' = %.1f)', x0(j), x, d2(x)); %#ok<SAGROW>
end
xlabel('x'); ylabel('f(x)'); legend(hh, ad, 'Location', 'north'); title('f = x^4 - 4x^2 + x: Newton, duragan noktanin turune bakmaz');
exportgraphics(fig, fullfile(sekilKlasoru, 'hafta06_newton_1b.png'), 'Resolution', 140);
