%% Hafta 2 - Ornek 3: Yerel yontem + cok tepeli fonksiyon = baslangica bagimlilik
% Rastrigin uzerinde 30 rastgele baslangictan fminunc (yerel, gradyan tabanli yontem; gradyan sayisal).
clear; clc;
buradaki = fileparts(mfilename('fullpath'));
addpath(fullfile(buradaki, 'ortak'));
sekilKlasoru = fullfile(buradaki, '..', 'sekiller');
if ~exist(sekilKlasoru, 'dir'), mkdir(sekilKlasoru); end

rng(1);                                   % tekrarlanabilirlik
N = 30;
x0 = -5 + 10*rand(N, 2);
xs = zeros(N, 2); fs = zeros(N, 1);
opts = optimoptions('fminunc', 'Algorithm', 'quasi-newton', 'Display', 'off', 'OptimalityTolerance', 1e-8, 'StepTolerance', 1e-8);
for i = 1:N
    [xs(i,:), fs(i)] = fminunc(@(x) rastrigin(x(:)'), x0(i,:), opts);
end
basari = sum(fs < 1e-3);
fprintf('Rastrigin, 30 baslangic, fminunc:\n');
fprintf('  Genel minimuma (f<1e-3) ulasan: %d / %d\n', basari, N);
fprintf('  Bulunan f degerleri: min %.4f, medyan %.4f, maks %.4f\n', min(fs), median(fs), max(fs));
fprintf('  Farkli yerel minimum sayisi (yuvarlanmis): %d\n', size(unique(round(xs, 2), 'rows'), 1));

% Ayni deney Sphere (disbukey) uzerinde
for i = 1:N
    [~, fs2(i)] = fminunc(@(x) sphere_fn(x(:)'), x0(i,:), opts); %#ok<SAGROW>
end
fprintf('Sphere, ayni 30 baslangic: genel minimuma ulasan: %d / %d\n', sum(fs2 < 1e-3), N);

% Sekil
[X1, X2] = meshgrid(linspace(-5.12, 5.12, 300));
F = reshape(rastrigin([X1(:) X2(:)]), size(X1));
fig = figure('Visible', 'on', 'Position', [100 100 620 540]);
contour(X1, X2, F, 30); hold on; axis equal tight; grid on;
for i = 1:N
    plot([x0(i,1) xs(i,1)], [x0(i,2) xs(i,2)], '-', 'Color', [0.6 0.6 0.6]);
end
plot(x0(:,1), x0(:,2), 'ks', 'MarkerFaceColor', 'y', 'MarkerSize', 6);
plot(xs(:,1), xs(:,2), 'ro', 'MarkerFaceColor', 'r', 'MarkerSize', 6);
plot(0, 0, 'gp', 'MarkerFaceColor', 'g', 'MarkerSize', 16);
xlabel('x_1'); ylabel('x_2');
title(sprintf('Rastrigin, fminunc: baslangic (sari) -> yerel min (kirmizi). Genel mine ulasan: %d/30', basari), 'FontSize', 9);
exportgraphics(fig, fullfile(sekilKlasoru, 'hafta02_yerel_global_ornek.png'), 'Resolution', 150);
