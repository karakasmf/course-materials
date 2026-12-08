function hafta11_eee_anten_ornek()
%% Hafta 11 - Ornek 4 (EEE): Dogrusal anten dizisinde yalniz-faz sentezi (huzme yonlendirme + sifir yerlestirme)
%   N = 12 eleman, d = lambda/2, esit genlik. Degiskenler: faz phi_n in [-pi, pi].
%   Amac: ana huzme theta0 = 20 derecede kalsin, 50 ve -40 derecelerde (girisim) sifirlar olussun.
buradaki = fileparts(mfilename('fullpath'));
addpath(fullfile(buradaki, 'ortak'));
sekilKlasoru = fullfile(buradaki, '..', 'sekiller');
if ~exist(sekilKlasoru, 'dir'), mkdir(sekilKlasoru); end
rng(12);
Nel = 12; d = 0.5; n = (0:Nel-1)';
th = linspace(-90, 90, 721); u = sind(th);
th0 = 20; sifirlar = [50 -40];
[~, i0] = min(abs(th - th0));
is = false(size(th)); for s = sifirlar, is = is | abs(th - s) <= 2; end
yan = abs(th - th0) > 12;

AF = @(phi) abs(sum(exp(1j*(2*pi*d*n*u + phi(:))), 1)) / Nel;             % 1 x numel(th)
J  = @(phi) hedef(AF(phi), i0, is);

phi0 = -2*pi*d*n*sind(th0);                                                 % klasik ilerlemeli faz
A0 = AF(phi0);
fprintf('Sadece yonlendirme (klasik): ana huzme %.3f, sifir bolgesi maks %.1f dB, yan lob maks %.1f dB\n', ...
    A0(i0), 10*log10(max(A0(is).^2)), 10*log10(max(A0(yan).^2)));

lb = -pi*ones(1,Nel); ub = pi*ones(1,Nel);
[phiP, JP] = pso_basit(J, lb, ub, struct('Np', 40, 'iter', 100, 'w', 'lineer'));
[phiG, JG] = ga_gercek(J, lb, ub, struct('Np', 40, 'nesil', 100, 'pc', 0.8, 'pm', 0.1, 'elit', 2));
opts = optimoptions('fminunc', 'Algorithm', 'quasi-newton', 'Display', 'off', 'MaxFunctionEvaluations', 4000, 'OptimalityTolerance', 1e-8, 'StepTolerance', 1e-6);
[phiN, JN] = fminunc(J, phi0', opts);
sonuclar = {'PSO (~4000 degerl.)', phiP, JP; 'GA (~4000 degerl.)', phiG, JG; 'fminunc (phi0''dan, 4000)', phiN, JN};
for k = 1:3
    A = AF(sonuclar{k,2});
    fprintf('%-28s J = %.4f, ana huzme %.3f, sifir bolgesi maks %.1f dB, yan lob maks %.1f dB\n', sonuclar{k,1}, sonuclar{k,3}, ...
        A(i0), 10*log10(max(A(is).^2)), 10*log10(max(A(yan).^2)));
end

fig = figure('Visible', 'on', 'Position', [100 100 800 420]);
plot(th, 20*log10(A0), '--', th, 20*log10(AF(phiP)), 'LineWidth', 1.5); hold on; grid on;
xline(th0, 'g:'); for s = sifirlar, xline(s, 'r:'); end
ylim([-50 0]); xlabel('\theta [derece]'); ylabel('|AF| [dB]');
legend('Yalniz yonlendirme', 'PSO: yonlendirme + sifirlar', 'Location', 'south');
title('12 elemanli dizi, yalniz-faz sentezi: 20^o huzme, 50^o ve -40^o sifirlar');
exportgraphics(fig, fullfile(sekilKlasoru, 'hafta11_anten.png'), 'Resolution', 150);
end

function J = hedef(A, i0, is)
% sifir bolgesindeki en buyuk normalize guc + ana huzme kaybi cezasi
J = max(A(is).^2) / A(i0)^2 + 5*max(0, 0.9 - A(i0));
end
