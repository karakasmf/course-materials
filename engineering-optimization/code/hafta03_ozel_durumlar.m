%% Hafta 3 - Ornek 4: LP'de ozel durumlar (linprog exitflag'leri)
clear; clc;
sekilKlasoru = fullfile(fileparts(mfilename('fullpath')), '..', 'sekiller');
if ~exist(sekilKlasoru, 'dir'), mkdir(sekilKlasoru); end
opts = optimoptions('linprog', 'Display', 'off');

% (1) Sinirsiz: maks x1 + x2  k.k. x1 - x2 <= 1, x >= 0
[~, ~, ef1] = linprog(-[1 1], [1 -1], 1, [], [], [0 0], [], opts);
fprintf('(1) Sinirsiz problem      -> exitflag = %d\n', ef1);

% (2) Uygunsuz: x1 + x2 <= 1 ve x1 + x2 >= 3
[~, ~, ef2] = linprog([1 1], [1 1; -1 -1], [1; -3], [], [], [0 0], [], opts);
fprintf('(2) Uygunsuz problem      -> exitflag = %d\n', ef2);

% (3) Coklu optimum: maks 2x1 + 2x2  k.k. x1 + x2 <= 4, x1 <= 3, x2 <= 3
[x3, f3, ef3] = linprog(-[2 2], [1 1], 4, [], [], [0 0], [3 3], opts);
fprintf('(3) Coklu optimum         -> exitflag = %d, linprog''un dondurdugu: (%.2f, %.2f), f = %.2f\n', ef3, x3, -f3);
fprintf('    (1,3) ile (3,1) arasindaki tum noktalar da optimaldir: f(1,3) = %g, f(3,1) = %g\n', 2*1+2*3, 2*3+2*1);

% (4) Dejenere kose: uc kisit ayni noktadan geciyor
[x4, f4, ef4] = linprog(-[1 1], [1 1; 1 0; 0 1; 1 2], [2; 1; 1; 3], [], [], [0 0], [], opts);
fprintf('(4) Dejenere problem      -> exitflag = %d, x = (%.2f, %.2f), f = %.2f (sonuc dogru; sadece bazi tablo adimlari ilerleme saglamaz)\n', ef4, x4, -f4);

% Sekil: coklu optimum
fig = figure('Visible', 'on', 'Position', [100 100 480 420]); hold on; grid on; axis equal;
fill([0 3 3 1 0], [0 0 1 3 3], [0.85 0.93 1], 'EdgeColor', 'none');
x = linspace(0, 4, 100);
plot(x, 4 - x, 'b', 'LineWidth', 1.6); xline(3, 'g', 'LineWidth', 1.4); yline(3, 'm', 'LineWidth', 1.4);
for fv = [2 4 6 8], plot(x, (fv - 2*x)/2, '--', 'Color', [0.5 0.5 0.5]); end
plot([1 3], [3 1], 'r-', 'LineWidth', 4);
plot(x3(1), x3(2), 'kp', 'MarkerFaceColor', 'y', 'MarkerSize', 14);
xlim([0 4]); ylim([0 4]); xlabel('x_1'); ylabel('x_2');
title({'Coklu optimum: es-kar dogrusu (f=2x_1+2x_2) kisita paralel', 'kirmizi kenar boyunca her nokta optimaldir'});
exportgraphics(fig, fullfile(sekilKlasoru, 'hafta03_coklu_optimum.png'), 'Resolution', 150);
