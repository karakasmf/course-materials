%% Hafta 8 - Ornek 2 (EEE): Kara kutu amac fonksiyonu - PID ayari
% Amac fonksiyonu bir benzetim (pid_itae): analitik turev yok, her cagri ~ms suruyor.
% (a) fminunc: gradyani sonlu farkla tahmin eder. (b) yerel rastgele yuruyus: hic turev kullanmaz.
clear; clc;
buradaki = fileparts(mfilename('fullpath'));
addpath(fullfile(buradaki, 'ortak'));
sekilKlasoru = fullfile(buradaki, '..', 'sekiller');
if ~exist(sekilKlasoru, 'dir'), mkdir(sekilKlasoru); end

plant = [1, 2, 0.3];                         % G(s) = 4/(s^2 + 1.2 s + 4): az sonumlu
J = @(K) pid_itae(K, plant);
K0 = [1 0.5 0.1];
butce = 400;
opts = optimoptions('fminunc', 'Algorithm', 'quasi-newton', 'Display', 'off', ...
    'MaxFunctionEvaluations', butce, 'OptimalityTolerance', 1e-4, 'StepTolerance', 1e-4);

[Kfu, Jfu, ~, out] = fminunc(J, K0, opts);
fprintf('Baslangic K0 = (%.2f, %.2f, %.2f): ITAE = %.4f\n', K0, J(K0));
fprintf('fminunc (sayisal gradyan): K = (%.3f, %.3f, %.3f), ITAE = %.4f, %d degerlendirme\n', Kfu, Jfu, out.funcCount);

rng(1); [Kry, Jry] = yuruyus(J, K0, butce);
fprintf('Yerel rastgele yuruyus:    K = (%.3f, %.3f, %.3f), ITAE = %.4f, %d degerlendirme\n', Kry, Jry, butce);

% Cok baslangic: yerel yontem baslangica bagimli mi?
rng(1); s1 = zeros(1,5); s2 = zeros(1,5); K0lar = [5 3 1].*rand(5,3);
for r = 1:5
    [~, s1(r)] = fminunc(J, K0lar(r,:), opts);
    [~, s2(r)] = yuruyus(J, K0lar(r,:), butce);
end
fprintf('5 rastgele baslangic, fminunc ITAE:  %s\n', mat2str(round(s1, 4)));
fprintf('5 rastgele baslangic, yuruyus ITAE:  %s\n', mat2str(round(s2, 4)));

% Sekil: adim yanitlari
[~, t, y0] = pid_itae(K0, plant); [~, ~, y1] = pid_itae(Kfu, plant); [~, ~, y2] = pid_itae(Kry, plant);
fig = figure('Visible', 'on', 'Position', [100 100 640 400]);
plot(t, y0, '--', t, y1, t, y2, 'LineWidth', 1.6); hold on; yline(1, ':k'); grid on;
xlabel('t [s]'); ylabel('y(t)'); ylim([0 1.6]);
legend(sprintf('K_0, ITAE=%.3f', J(K0)), sprintf('fminunc, ITAE=%.3f', Jfu), ...
       sprintf('rastgele yuruyus, ITAE=%.3f', Jry), 'Location', 'southeast');
title('PID ayari: benzetim tabanli (kara kutu) amac fonksiyonu');
exportgraphics(fig, fullfile(sekilKlasoru, 'hafta08_pid.png'), 'Resolution', 150);

function [x, fx] = yuruyus(f, x, butce)
% Gauss adimi at, iyilesirse kabul et; adim genligi degiskenle orantili
fx = f(x); s = [2 0.5 0.3];
for k = 1:butce-1
    y = x + s.*randn(1,3); fy = f(y);
    if fy < fx, x = y; fx = fy; end
end
end
