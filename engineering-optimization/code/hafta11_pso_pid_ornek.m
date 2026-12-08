%% Hafta 11 - Ornek 3 (EEE): PID ayari - PSO vs GA vs cok baslangicli fminunc vs particleswarm (toolbox)
clear; clc;
buradaki = fileparts(mfilename('fullpath'));
addpath(fullfile(buradaki, 'ortak'));
sekilKlasoru = fullfile(buradaki, '..', 'sekiller');
if ~exist(sekilKlasoru, 'dir'), mkdir(sekilKlasoru); end
rng(6);
plant = [1, 2, 0.3]; J = @(K) pid_itae(K, plant);
lb = [0 0 0]; ub = [40 10 5];
N = 10;

Jp = zeros(N,1); Jg = zeros(N,1); Jn = zeros(N,1);
opts = optimoptions('fminunc', 'Algorithm', 'quasi-newton', 'Display', 'off', 'MaxFunctionEvaluations', 160, 'OptimalityTolerance', 1e-4, 'StepTolerance', 1e-4);
for r = 1:N
    [Kp, Jp(r), gp] = pso_basit(J, lb, ub, struct('Np', 20, 'iter', 24, 'w', 'lineer'));
    [~, Jg(r)] = ga_gercek(J, lb, ub, struct('Np', 20, 'nesil', 25, 'pc', 0.8, 'pm', 0.15, 'elit', 1));
    en = inf; for k = 1:3, [~, Jv] = fminunc(J, lb + (ub-lb).*rand(1,3), opts); en = min(en, Jv); end
    Jn(r) = en;
end
fprintf('PID, ~500 degerlendirme, %d kosu (ITAE):\n', N);
fprintf('  %-22s min %.4f  medyan %.4f  maks %.4f\n', 'PSO (Np=20, 24 it.)', min(Jp), median(Jp), max(Jp));
fprintf('  %-22s min %.4f  medyan %.4f  maks %.4f\n', 'GA (Np=20, 25 nesil)', min(Jg), median(Jg), max(Jg));
fprintf('  %-22s min %.4f  medyan %.4f  maks %.4f\n', 'fminunc x3', min(Jn), median(Jn), max(Jn));
fprintf('  Son PSO kosusu: K = (%.3f, %.3f, %.3f), ITAE = %.4f\n', Kp, Jp(end));

if exist('particleswarm', 'file') == 2
    po = optimoptions('particleswarm', 'SwarmSize', 20, 'MaxIterations', 24, 'Display', 'off');
    [Kt, Jt, ~, out] = particleswarm(J, 3, lb, ub, po);
    fprintf('  particleswarm (toolbox): K = (%.3f, %.3f, %.3f), ITAE = %.4f, %d degerlendirme\n', Kt, Jt, out.funccount);
end

[~, t, y] = pid_itae(Kp, plant);
fig = figure('Visible', 'on', 'Position', [100 100 1000 400]);
subplot(1,2,1); plot(t, y, 'LineWidth', 1.6); yline(1, ':k'); grid on; ylim([0 1.4]);
xlabel('t [s]'); ylabel('y(t)'); title(sprintf('PSO ile PID: K = (%.2f, %.2f, %.2f), ITAE = %.4f', Kp, Jp(end)));
subplot(1,2,2); plot(1:24, gp.enIyi, 'o-', 'LineWidth', 1.4); grid on; xlabel('iterasyon'); ylabel('gbest ITAE'); title('PSO yakinsama (tek kosu)');
exportgraphics(fig, fullfile(sekilKlasoru, 'hafta11_pso_pid_ornek.png'), 'Resolution', 140);
