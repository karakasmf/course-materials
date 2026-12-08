%% Hafta 10 - Ornek 3 (EEE): PID ayari - GA (sifirdan) vs cok baslangicli fminunc vs ga (toolbox)
clear; clc;
buradaki = fileparts(mfilename('fullpath'));
addpath(fullfile(buradaki, 'ortak'));
sekilKlasoru = fullfile(buradaki, '..', 'sekiller');
if ~exist(sekilKlasoru, 'dir'), mkdir(sekilKlasoru); end
rng(5);
plant = [1, 2, 0.3];
J = @(K) pid_itae(K, plant);
lb = [0 0 0]; ub = [40 10 5];               % tum yontemlerde ayni arama uzayi (adil kiyas)

% GA (sifirdan): Np = 20, 25 nesil -> ~470 degerlendirme
ayar = struct('Np', 20, 'nesil', 25, 'pc', 0.8, 'pm', 0.15, 'elit', 1);
tic; [Kga, Jga, g] = ga_gercek(J, lb, ub, ayar); tga = toc;
fprintf('GA (sifirdan): K = (%.3f, %.3f, %.3f), ITAE = %.4f, %d degerlendirme, %.1f s\n', Kga, Jga, g.degerlendirme, tga);

% fminunc (sayisal gradyan), ayni butce, 3 rastgele baslangic
opts = optimoptions('fminunc', 'Algorithm', 'quasi-newton', 'Display', 'off', 'MaxFunctionEvaluations', 160, 'OptimalityTolerance', 1e-4, 'StepTolerance', 1e-4);
en = inf;
for r = 1:3, [K, Jv] = fminunc(J, ub.*rand(1,3), opts); if Jv < en, en = Jv; Knm = K; end, end
fprintf('fminunc x3 (~480 degerl.): K = (%.3f, %.3f, %.3f), ITAE = %.4f\n', Knm, en);

% Global Optimization Toolbox varsa: ga
if exist('ga', 'file') == 2
    go = optimoptions('ga', 'PopulationSize', 20, 'MaxGenerations', 25, 'Display', 'off', 'UseVectorized', false);
    tic; [Kt, Jt, ~, out] = ga(J, 3, [], [], [], [], lb, ub, [], go); tt = toc;
    fprintf('ga (toolbox):  K = (%.3f, %.3f, %.3f), ITAE = %.4f, %d degerlendirme, %.1f s\n', Kt, Jt, out.funccount, tt);
else
    fprintf('ga (toolbox): Global Optimization Toolbox bulunamadi, atlandi.\n');
end

% 10 bagimsiz GA kosusu: dagilim
Jd = zeros(10,1);
for r = 1:10, [~, Jd(r)] = ga_gercek(J, lb, ub, ayar); end
fprintf('GA 10 kosu: ITAE min %.4f, medyan %.4f, maks %.4f\n', min(Jd), median(Jd), max(Jd));

% Sekil
[~, t, yga] = pid_itae(Kga, plant); [~, ~, ynm] = pid_itae(Knm, plant);
fig = figure('Visible', 'on', 'Position', [100 100 1000 400]);
subplot(1,2,1); plot(t, yga, t, ynm, '--', 'LineWidth', 1.6); yline(1, ':k'); grid on; ylim([0 1.4]);
xlabel('t [s]'); ylabel('y(t)'); legend(sprintf('GA, ITAE=%.3f', Jga), sprintf('fminunc, ITAE=%.3f', en), 'Location', 'southeast');
title('PID adim yaniti');
subplot(1,2,2); plot(1:ayar.nesil, g.enIyi, 'o-', 'LineWidth', 1.4); grid on;
xlabel('nesil'); ylabel('en iyi ITAE'); title('GA yakinsama (tek kosu)');
exportgraphics(fig, fullfile(sekilKlasoru, 'hafta10_ga_pid_ornek.png'), 'Resolution', 140);
