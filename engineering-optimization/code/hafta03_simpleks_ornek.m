%% Hafta 3 - Ornek 2: Tablo Simpleks, adim adim (ayni problem)
clear; clc;
buradaki = fileparts(mfilename('fullpath'));
addpath(fullfile(buradaki, 'ortak'));
sekilKlasoru = fullfile(buradaki, '..', 'sekiller');
if ~exist(sekilKlasoru, 'dir'), mkdir(sekilKlasoru); end

A = [-1 1; 1 1; 2 5]; b = [11; 27; 90]; c = [4; 6];
[x, f, ~, gecmis] = simpleks_maks(A, b, c, {'x1', 'x2'}, true);
fprintf('\nSonuc: x* = (%g, %g), f* = %g\n', x(1), x(2), f);
fprintf('Ziyaret edilen koseler:\n'); disp(gecmis);

% linprog ile dogrulama (linprog minimize eder -> -c)
opts = optimoptions('linprog', 'Display', 'off');
[xl, fl, ef] = linprog(-c, A, b, [], [], [0 0], [], opts);
fprintf('linprog: x* = (%.4f, %.4f), f* = %.4f, exitflag = %d\n', xl, -fl, ef);

% Sekil: Simpleks'in kose kose yolculugu
[X1, X2] = meshgrid(linspace(0, 30, 300), linspace(0, 30, 300));
Atum = [A; -eye(2)]; btum = [b; 0; 0];
uygun = all(reshape(Atum*[X1(:) X2(:)]', 5, []) <= btum, 1);
fig = figure('Visible', 'on', 'Position', [100 100 560 480]); hold on; grid on;
contourf(X1, X2, double(reshape(uygun, size(X1))), [0.5 0.5], 'FaceColor', [0.85 0.93 1], 'LineStyle', 'none');
xx = linspace(0, 30, 200);
plot(xx, 11 + xx, 'b', xx, 27 - xx, 'g', xx, (90 - 2*xx)/5, 'm', 'LineWidth', 1.3);
plot(gecmis(:,1), gecmis(:,2), 'r-o', 'LineWidth', 2, 'MarkerFaceColor', 'y', 'MarkerSize', 8);
for k = 1:size(gecmis,1)
    text(gecmis(k,1)+0.6, gecmis(k,2)+0.8, sprintf('%d: (%g,%g)', k-1, gecmis(k,1), gecmis(k,2)), 'FontSize', 9);
end
xlim([0 30]); ylim([0 30]); xlabel('x_1'); ylabel('x_2');
title('Simpleks: (0,0) -> (0,11) -> (5,16) -> (15,12)');
exportgraphics(fig, fullfile(sekilKlasoru, 'hafta03_simpleks_yol.png'), 'Resolution', 150);
