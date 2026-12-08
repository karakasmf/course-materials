%% Hafta 3 - Ornek 1: Grafik yontem (Pehlivanoglu s. 198 ornegi)
%   maks f = 4x1 + 6x2
%   k.k.  -x1 +  x2 <= 11
%          x1 +  x2 <= 27
%         2x1 + 5x2 <= 90,  x1, x2 >= 0
clear; clc;
sekilKlasoru = fullfile(fileparts(mfilename('fullpath')), '..', 'sekiller');
if ~exist(sekilKlasoru, 'dir'), mkdir(sekilKlasoru); end

A = [-1 1; 1 1; 2 5]; b = [11; 27; 90]; c = [4; 6];

% Tum kisit ciftlerinin kesisimleri -> uygun olanlar kose noktalaridir
Atum = [A; -eye(2)]; btum = [b; 0; 0];          % x1>=0, x2>=0 dahil
kose = [];
for i = 1:size(Atum,1)
    for j = i+1:size(Atum,1)
        M = Atum([i j], :);
        if abs(det(M)) > 1e-9
            p = M \ btum([i j]);
            if all(Atum*p <= btum + 1e-9), kose(end+1, :) = p'; end %#ok<SAGROW>
        end
    end
end
kose = unique(round(kose, 6), 'rows');
kose(abs(kose) < 1e-9) = 0;              % -0.00 gorunumunu engelle
fk = kose * c;
[fmax, im] = max(fk);
fprintf('Kose noktalari ve amac degerleri:\n');
fprintf('  (%6.2f, %6.2f)  f = %7.2f\n', [kose fk]');
fprintf('Optimum: x* = (%.2f, %.2f), f* = %.2f\n', kose(im,1), kose(im,2), fmax);

% Sekil: uygun bolge + es-kar dogrulari + optimum
[X1, X2] = meshgrid(linspace(0, 30, 400), linspace(0, 30, 400));
uygun = all(reshape(Atum*[X1(:) X2(:)]', size(Atum,1), []) <= btum, 1);
fig = figure('Visible', 'on', 'Position', [100 100 640 540]); hold on; grid on;
contourf(X1, X2, double(reshape(uygun, size(X1))), [0.5 0.5], 'FaceColor', [0.85 0.93 1], 'LineStyle', 'none');
x = linspace(0, 30, 200);
plot(x, 11 + x, 'b', x, 27 - x, 'g', x, (90 - 2*x)/5, 'm', 'LineWidth', 1.5);
for fv = [40 80 120 132]
    plot(x, (fv - 4*x)/6, '--', 'Color', [0.5 0.5 0.5]);
    text(1, (fv - 4)/6 + 0.6, sprintf('f=%d', fv), 'Color', [0.4 0.4 0.4], 'FontSize', 8);
end
plot(kose(:,1), kose(:,2), 'ko', 'MarkerFaceColor', 'w', 'MarkerSize', 7);
plot(kose(im,1), kose(im,2), 'rp', 'MarkerFaceColor', 'r', 'MarkerSize', 14);
xlim([0 30]); ylim([0 30]); xlabel('x_1'); ylabel('x_2');
title('Grafik yontem: uygun bolge, es-kar dogrulari (f = 4x_1 + 6x_2) ve optimum');
legend('Uygun bolge', '-x_1+x_2=11', 'x_1+x_2=27', '2x_1+5x_2=90', 'es-kar', ...
       'Location', 'northeast');
exportgraphics(fig, fullfile(sekilKlasoru, 'hafta03_grafik_yontem.png'), 'Resolution', 150);
