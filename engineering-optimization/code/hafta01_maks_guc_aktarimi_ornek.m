%% Hafta 1 - Ornek 1: Maksimum guc aktarimi (tek degiskenli optimizasyon)
% Ic direnci Rs olan bir kaynaktan yuk direncine (RL) aktarilan gucu
% maksimize eden RL degerini bulur. Analitik cevap: RL = Rs.
clear; clc;
sekilKlasoru = fullfile(fileparts(mfilename('fullpath')), '..', 'sekiller');
if ~exist(sekilKlasoru, 'dir'), mkdir(sekilKlasoru); end

Vs = 12;      % kaynak gerilimi [V]
Rs = 50;      % kaynak ic direnci [ohm]

% Amac fonksiyonu: yuke aktarilan guc (maksimize edilecek)
P = @(RL) Vs^2 .* RL ./ (Rs + RL).^2;

% Standart form: minimize -P(RL)
f = @(RL) -P(RL);

% Tek degiskenli sinirli arama (altin kesit + parabolik interpolasyon)
[RL_opt, fval, exitflag, output] = fminbnd(f, 60, 500);
P_opt = -fval;

fprintf('Optimum yuk direnci  : RL* = %.4f ohm (analitik: %.4f ohm)\n', RL_opt, Rs);
fprintf('Maksimum guc         : P*  = %.4f W  (analitik: %.4f W)\n', P_opt, Vs^2/(4*Rs));
fprintf('Fonksiyon degerlendirme sayisi: %d\n', output.funcCount);

% Grafik
RL = linspace(1, 300, 600);
fig = figure('Visible', 'on', 'Position', [100 100 700 420]);
plot(RL, P(RL), 'LineWidth', 1.8); hold on; grid on;
plot(RL_opt, P_opt, 'ro', 'MarkerSize', 9, 'MarkerFaceColor', 'r');
xline(Rs, '--k', 'R_L = R_s');
xlabel('Yuk direnci R_L [\Omega]'); ylabel('Yuke aktarilan guc P [W]');
title('Maksimum guc aktarimi: P(R_L) = V_s^2 R_L / (R_s + R_L)^2');
legend('P(R_L)', 'fminbnd cozumu', 'Location', 'northeast');
exportgraphics(fig, fullfile(sekilKlasoru, 'hafta01_maks_guc.png'), 'Resolution', 150);
