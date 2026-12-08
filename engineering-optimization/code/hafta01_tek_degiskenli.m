%% Hafta 1 - Ornek 5: Yerel/genel optimum ve maks->min donusumu
% f(x) = 0.1x^2 - sin(x)cos(2x)  (Pehlivanoglu, Sekil 1.79 uyarlamasi)
clear; clc;
sekilKlasoru = fullfile(fileparts(mfilename('fullpath')), '..', 'sekiller');
if ~exist(sekilKlasoru, 'dir'), mkdir(sekilKlasoru); end

f  = @(x) 0.1*x.^2 - sin(x).*cos(2*x);
x  = linspace(-6, 6, 2000);
fx = f(x);

% Birden fazla baslangictan fminbnd ile yerel minimumlar
baslangic = [-6 -4; -4 -2; -2 0; 0 2; 2 4; 4 6];
yerel = zeros(size(baslangic,1), 2);
for k = 1:size(baslangic,1)
    [xm, fm] = fminbnd(f, baslangic(k,1), baslangic(k,2));
    yerel(k,:) = [xm fm];
end
% Aralik sinirina yapisan sahte cozumleri ele
ic = abs(yerel(:,1) - baslangic(:,1)) > 1e-3 & abs(yerel(:,1) - baslangic(:,2)) > 1e-3;
yerel = yerel(ic, :);
[~, ig] = min(yerel(:,2));

fprintf('Yerel minimumlar (x, f):\n'); disp(yerel);
fprintf('Genel (global) minimum: x* = %.4f, f* = %.4f\n', yerel(ig,1), yerel(ig,2));

fig = figure('Visible', 'on', 'Position', [100 100 1000 400]);
subplot(1,2,1);
plot(x, fx, 'LineWidth', 1.6); hold on; grid on;
plot(yerel(:,1), yerel(:,2), 'bo', 'MarkerSize', 8, 'MarkerFaceColor', 'w');
plot(yerel(ig,1), yerel(ig,2), 'rp', 'MarkerSize', 14, 'MarkerFaceColor', 'r');
xlabel('x'); ylabel('f(x)'); title('Yerel ve genel minimumlar');
legend('f(x)', 'yerel min', 'genel min', 'Location', 'north');
subplot(1,2,2);
plot(x, fx, 'LineWidth', 1.4); hold on; grid on;
plot(x, -fx, 'r--', 'LineWidth', 1.4);
xlabel('x'); title('maks f(x)  \Leftrightarrow  min -f(x)');
legend('f(x)', '-f(x)', 'Location', 'north');
exportgraphics(fig, fullfile(sekilKlasoru, 'hafta01_yerel_genel.png'), 'Resolution', 150);
