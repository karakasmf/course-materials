%% Hafta 1 - Ornek 3: Kisitlar ve uygun bolge (Pehlivanoglu, Sekil 1.71 uyarlamasi)
%   maks y
%   k.k.  -x + y = 1
%         3x + 2y <= 12
%         2x + 3y <= 12
%         x, y >= 0,  x, y tam sayi
clear; clc;
sekilKlasoru = fullfile(fileparts(mfilename('fullpath')), '..', 'sekiller');
if ~exist(sekilKlasoru, 'dir'), mkdir(sekilKlasoru); end

x = linspace(0, 6, 400);
fig = figure('Visible', 'on', 'Position', [100 100 640 520]); hold on; grid on;

% Esitsizlik kisitlarinin kesisimi (surekli uygun bolge, esitlik kisiti haric)
[X, Y] = meshgrid(linspace(0, 6, 300), linspace(0, 6, 300));
uygun = (3*X + 2*Y <= 12) & (2*X + 3*Y <= 12);
contourf(X, Y, double(uygun), [0.5 0.5], 'FaceColor', [0.85 0.93 1], 'LineStyle', 'none');

plot(x, 6 - 1.5*x, 'b', 'LineWidth', 1.6);     % 3x + 2y = 12
plot(x, 4 - (2/3)*x, 'g', 'LineWidth', 1.6);   % 2x + 3y = 12
plot(x, 1 + x, 'r--', 'LineWidth', 1.8);       % -x + y = 1 (esitlik)

% Tam sayi noktalarindan kisitlarin tumunu saglayanlar
[xi, yi] = meshgrid(0:6, 0:6);
ok = (-xi + yi == 1) & (3*xi + 2*yi <= 12) & (2*xi + 3*yi <= 12) & xi >= 0 & yi >= 0;
plot(xi(~ok), yi(~ok), 'k.', 'MarkerSize', 8);
plot(xi(ok), yi(ok), 'ro', 'MarkerSize', 11, 'MarkerFaceColor', 'r');

xlim([0 6]); ylim([0 6]); xlabel('x'); ylabel('y');
title('Kisitlar ve uygun bolge: maks y, -x+y=1, 3x+2y\leq12, 2x+3y\leq12, x,y\in Z_{\geq0}');
legend('Esitsizlik kisitlarinin kesisimi', '3x+2y=12', '2x+3y=12', '-x+y=1 (esitlik)', ...
       'Tam sayi izgarasi', 'Uygun tam sayi cozum', 'Location', 'northeast');
exportgraphics(fig, fullfile(sekilKlasoru, 'hafta01_uygun_bolge.png'), 'Resolution', 150);

fprintf('Tum kisitlari saglayan tam sayi nokta(lar):\n');
disp([xi(ok) yi(ok)]);
fprintf('Optimum: y* = %d\n', max(yi(ok)));
