%% Hafta 2 - Ornek 2: Disbukeylik testleri
% (a) Kiris (chord) testi: f(t*x + (1-t)*y) <= t*f(x) + (1-t)*f(y) ?
% (b) Hessian testi: ozdegerler her noktada >= 0 mi?
clear; clc;
buradaki = fileparts(mfilename('fullpath'));
addpath(fullfile(buradaki, 'ortak'));
sekilKlasoru = fullfile(buradaki, '..', 'sekiller');
if ~exist(sekilKlasoru, 'dir'), mkdir(sekilKlasoru); end

%% (a) Tek degiskenli kiris testi - gorsel
f1 = @(x) x.^2 - 2*x + 3;                 % disbukey
f2 = @(x) 0.1*x.^2 - sin(x).*cos(2*x);    % disbukey degil
x = linspace(-3, 4, 400);
xa = -2; xb = 3.2; t = linspace(0, 1, 50);
fig = figure('Visible', 'on', 'Position', [100 100 1000 380]);
for k = 1:2
    if k == 1, f = f1; ad = 'Disbukey: kiris egrinin ustunde kalir'; ...
    else,      f = f2; ad = 'Disbukey degil: kiris egriyi keser'; end
    subplot(1, 2, k);
    plot(x, f(x), 'LineWidth', 1.8); hold on; grid on;
    plot([xa xb], [f(xa) f(xb)], 'r--o', 'LineWidth', 1.5);
    xk = t*xa + (1-t)*xb;
    ihlal = f(xk) > t*f(xa) + (1-t)*f(xb) + 1e-12;
    plot(xk(ihlal), f(xk(ihlal)), 'r.', 'MarkerSize', 12);
    title(ad); xlabel('x'); ylabel('f(x)');
end
exportgraphics(fig, fullfile(sekilKlasoru, 'hafta02_kiris_testi.png'), 'Resolution', 150);

%% (b) Iki degiskenli fonksiyonlarda Hessian ozdegerleri (izgara uzerinde)
% Hessianlar analitik:
H_sphere  = @(x) [2 0; 0 2];
H_saddle  = @(x) [2 0; 0 -2];                                   % f = x1^2 - x2^2
H_rosen   = @(x) [1200*x(1)^2 - 400*x(2) + 2, -400*x(1); -400*x(1), 200];
H_rastr   = @(x) diag(2 + 40*pi^2*cos(2*pi*x));
adlar  = {'Sphere', 'x1^2 - x2^2 (semer)', 'Rosenbrock', 'Rastrigin'};
Hs     = {H_sphere, H_saddle, H_rosen, H_rastr};
[X1, X2] = meshgrid(linspace(-2, 2, 41));
fprintf('%-22s %12s %12s\n', 'Fonksiyon', 'min ozdeger', 'PD nokta %');
for k = 1:4
    lam_min = zeros(size(X1)); pd = false(size(X1));
    for i = 1:numel(X1)
        e = eig(Hs{k}([X1(i) X2(i)]));
        lam_min(i) = min(e); pd(i) = all(e > 0);
    end
    fprintf('%-22s %12.2f %11.1f%%\n', adlar{k}, min(lam_min(:)), 100*mean(pd(:)));
end
fprintf(['\nYorum: Hessian her noktada pozitif (yari)tanimli ise fonksiyon disbukeydir.\n' ...
         'Rosenbrock tek minimuma sahip olmasina ragmen disbukey DEGILDIR.\n']);
