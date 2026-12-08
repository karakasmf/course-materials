%% Hafta 12 - Ornek 4 (EEE): Buck donusturucu tasarimi - kayip vs hacim, NSGA-II
%   Degiskenler: L [uH], C [uF], fs [kHz].  Vin = 24 V, Vo = 12 V (D = 0.5), Io = 5 A
%   f1: toplam kayip [W] (anahtarlama ~ fs, iletim ~ Irms^2, cekirdek ~ dI^2 fs)
%   f2: pasif eleman hacmi [cm3] (~ L*Ipk^2 + C*Vo)
%   Kisit: cikis dalgalanmasi dVo <= %1 Vo (ceza ile)
clear; clc;
buradaki = fileparts(mfilename('fullpath'));
addpath(fullfile(buradaki, 'ortak'));
sekilKlasoru = fullfile(buradaki, '..', 'sekiller');
if ~exist(sekilKlasoru, 'dir'), mkdir(sekilKlasoru); end
rng(42);
prm = struct('Vin', 24, 'Vo', 12, 'Io', 5); prm.D = prm.Vo/prm.Vin;
lb = [5 10 50]; ub = [200 500 500];
amacH = @(x) buck_amac(x, prm);

[X, F] = nsga2_basit(amacH, 2, lb, ub, struct('Np', 60, 'nesil', 120));
m = true(size(F,1),1); for i = 1:size(F,1), m(i) = ~any(all(F <= F(i,:), 2) & any(F < F(i,:), 2)); end
X = X(m,:); F = F(m,:); [~, o] = sort(F(:,1)); X = X(o,:); F = F(o,:);
fprintf('Buck donusturucu Pareto cephesi: %d tasarim\n', size(F,1));
fprintf('%10s %10s %10s | %10s %11s | %8s %8s\n', 'L [uH]', 'C [uF]', 'fs [kHz]', 'kayip [W]', 'hacim [cm3]', 'dI [A]', 'dVo [mV]');
sec = unique(round(linspace(1, size(F,1), 6)));
for i = sec
    x = X(i,:); dI = (prm.Vin-prm.Vo)*prm.D/(x(1)*1e-6*x(3)*1e3); dVo = dI/(8*x(2)*1e-6*x(3)*1e3);
    fprintf('%10.1f %10.1f %10.1f | %10.3f %11.2f | %8.2f %8.1f\n', x, F(i,:), dI, 1e3*dVo);
end
Fn = (F - min(F))./(max(F) - min(F)); [~, ik] = min(sum(Fn.^2, 2));      % diz noktasi
fprintf('Diz noktasi: L = %.1f uH, C = %.1f uF, fs = %.0f kHz -> kayip %.3f W (verim %%%.1f), hacim %.2f cm3\n', ...
    X(ik,:), F(ik,1), 100*prm.Vo*prm.Io/(prm.Vo*prm.Io + F(ik,1)), F(ik,2));

fig = figure('Visible', 'on', 'Position', [100 100 1000 400]);
subplot(1,2,1); plot(F(:,1), F(:,2), 'bo-', 'MarkerFaceColor', 'w'); hold on; grid on;
plot(F(ik,1), F(ik,2), 'rp', 'MarkerFaceColor', 'r', 'MarkerSize', 14);
xlabel('f_1: toplam kayip [W]'); ylabel('f_2: pasif hacim [cm^3]'); title('Buck: kayip-hacim Pareto cephesi (yildiz = diz)');
subplot(1,2,2); scatter(F(:,1), X(:,3), 30, X(:,1), 'filled'); grid on; c = colorbar; c.Label.String = 'L [uH]';
ylabel('f_s [kHz]'); xlabel('kayip [W]'); title('Cephe boyunca anahtarlama frekansi');
exportgraphics(fig, fullfile(sekilKlasoru, 'hafta12_buck.png'), 'Resolution', 140);

function f = buck_amac(x, p)
L = x(1)*1e-6; C = x(2)*1e-6; fs = x(3)*1e3;
dI = (p.Vin - p.Vo)*p.D/(L*fs);                    % enduktor akim dalgalanmasi [A]
dVo = dI/(8*C*fs);                                  % cikis gerilim dalgalanmasi [V]
Irms2 = p.Io^2 + dI^2/12;
Psw = 20e-6*fs;                                     % 20 uJ/cevrim anahtarlama enerjisi
Pcond = 0.03*Irms2;                                 % MOSFET + DCR ~ 30 mOhm
Pcore = 2e-9*dI^2*fs;                               % cekirdek kaybi (yaklasik)
f1 = Psw + Pcond + Pcore;
f2 = 0.02*x(1)*(p.Io + dI/2)^2 + 0.004*x(2)*p.Vo;   % hacim [cm3]
ceza = 1000*max(0, dVo - 0.01*p.Vo) + 100*max(0, dI - 2*p.Io);
f = [f1 + ceza, f2 + ceza];
end
