%% Hafta 5 - Ornek 1: Sabit adimli gradyan inisi - adim buyuklugu ve kosul sayisi
% f(x) = 0.5*(x1^2 + 10*x2^2): lambda_max = 10, kosul sayisi 10; kararlilik siniri alfa < 2/10 = 0.2
clear; clc;
buradaki = fileparts(mfilename('fullpath'));
sekilKlasoru = fullfile(buradaki, '..', 'sekiller');
if ~exist(sekilKlasoru, 'dir'), mkdir(sekilKlasoru); end
A = diag([1 10]); f = @(x) 0.5*x'*A*x;
x0 = [8; 1.5];
alfalar = [0.02 0.1 0.18 0.205];
adlar = {'\alpha = 0.02 (cok kucuk)', '\alpha = 0.10 (uygun)', '\alpha = 0.18 (sinira yakin: zikzak)', '\alpha = 0.205 (sinir asildi: iraksar)'};
[X1, X2] = meshgrid(linspace(-10, 10, 300), linspace(-4, 4, 300));
Z = 0.5*(X1.^2 + 10*X2.^2);
fig = figure('Visible', 'on', 'Position', [60 60 1100 560]);
fprintf('f = 0.5(x1^2 + 10 x2^2), x0 = (8, 1.5), kararlilik siniri alfa < 0.2\n');
fprintf('%8s %12s %12s\n', 'alfa', 'f(x_30)', '||x_30||');
for k = 1:numel(alfalar)
    x = x0; P = x;
    for i = 1:30, x = x - alfalar(k)*(A*x); P(:, end+1) = x; end %#ok<SAGROW>
    fprintf('%8.3f %12.4g %12.4g\n', alfalar(k), f(x), norm(x));
    subplot(2, 2, k);
    contour(X1, X2, Z, [0.5 2 5 10 20 40 70 100]); hold on; grid on;
    plot(P(1,:), P(2,:), 'r.-', 'LineWidth', 1, 'MarkerSize', 8);
    plot(0, 0, 'gp', 'MarkerFaceColor', 'g', 'MarkerSize', 11);
    xlim([-10 10]); ylim([-4 4]); title(adlar{k}); xlabel('x_1'); ylabel('x_2');
end
exportgraphics(fig, fullfile(sekilKlasoru, 'hafta05_adim_buyuklugu.png'), 'Resolution', 140);

% Newton: ayni fonksiyonda tek adim
x1 = x0 - A\(A*x0);
fprintf('Newton, tek adim: x1 = (%g, %g), f = %g\n', x1, f(x1));
