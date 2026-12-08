%% Hafta 9 - Ornek 3: Benzetimli tavlama - kabul olasiligi, sogutma cizelgesi, Rastrigin
clear; clc;
buradaki = fileparts(mfilename('fullpath'));
addpath(fullfile(buradaki, 'ortak'));
sekilKlasoru = fullfile(buradaki, '..', 'sekiller');
if ~exist(sekilKlasoru, 'dir'), mkdir(sekilKlasoru); end
rng(21);

%% (a) Metropolis kabul olasiligi tablosu
dF = [0.1 0.5 1 2 5]; Ts = [10 1 0.1 0.01];
fprintf('Kotulesme dF icin kabul olasiligi exp(-dF/T):\n%8s', 'T \ dF');
fprintf('%8.1f', dF); fprintf('\n');
for T = Ts, fprintf('%8g', T); fprintf('%8.3f', exp(-dF/T)); fprintf('\n'); end

%% (b) Baslangic sicakligi ve sogutma hizinin etkisi, Rastrigin 2B, 30 kosu, ~2000 degerlendirme
lb = -5.12*ones(1,2); ub = -lb; N = 30;
cizelgeler = {struct('T0', 'oto', 'alfa', 0.90, 'Lk', 23), struct('T0', 5, 'alfa', 0.90, 'Lk', 23), ...
              struct('T0', 0.5, 'alfa', 0.90, 'Lk', 23), struct('T0', 0.05, 'alfa', 0.90, 'Lk', 23), ...
              struct('T0', 0.5, 'alfa', 0.97, 'Lk', 7)};
adlar = {'T0 oto (%80 kabul kurali), alfa=0.90', 'T0 = 5, alfa=0.90', 'T0 = 0.5, alfa=0.90', ...
         'T0 = 0.05 (cok dusuk: ~yerel arama)', 'T0 = 0.5, alfa=0.97 (yavas soguma)'};
fprintf('\nRastrigin 2B (cukurlar arasi engel ~1-2 birim), SA, %d kosu:\n', N);
for k = 1:numel(cizelgeler)
    fk = zeros(N,1); nd = 0; T0k = 0;
    for r = 1:N, [~, fk(r), g] = sa_basit(@rastrigin, lb, ub, cizelgeler{k}); nd = nd + g.degerlendirme; T0k = T0k + g.T(1); end
    fprintf('  %-40s T0 = %6.2f, medyan %.4f, basari(<0.01) %3.0f%%, ort. degerlendirme %d\n', ...
        adlar{k}, T0k/N, median(fk), 100*mean(fk < 0.01), round(nd/N));
end
fprintf('  Yorum: T0, cukurlar arasi ENGEL yuksekligi mertebesinde olmali; %%80-kabul kurali burada cok sicak bir\n');
fprintf('  baslangic verir ve butcenin buyuk kismi rastgele yuruyuse harcanir. SA parametreye duyarlidir.\n');

%% Sekil: tek kosu - yol, sicaklik, kabul orani
[xb, fb, g] = sa_basit(@rastrigin, lb, ub, cizelgeler{3});
[X1, X2] = meshgrid(linspace(-5.12, 5.12, 250)); F = reshape(rastrigin([X1(:) X2(:)]), size(X1));
fig = figure('Visible', 'on', 'Position', [50 80 1100 380]);
subplot(1,3,1); contour(X1, X2, F, 20); hold on; axis equal tight;
plot(g.yol(:,1), g.yol(:,2), '-', 'Color', [1 0 0 0.35]); plot(xb(1), xb(2), 'gp', 'MarkerFaceColor', 'g', 'MarkerSize', 12);
title(sprintf('SA yolu, sonuc f = %.3f', fb)); xlabel('x_1'); ylabel('x_2');
subplot(1,3,2); semilogy(g.T, 'LineWidth', 1.5); hold on; semilogy(max(g.f, 1e-6), 'LineWidth', 1.2); semilogy(max(g.enIyi, 1e-6), 'k--');
grid on; xlabel('sicaklik adimi'); legend('T', 'f(mevcut)', 'f(en iyi)'); title('Sicaklik ve amac');
subplot(1,3,3); plot(g.kabul, 'LineWidth', 1.5); grid on; ylim([0 1]); xlabel('sicaklik adimi'); ylabel('kabul orani');
title('Kabul orani: sogudukca sifira iner');
exportgraphics(fig, fullfile(sekilKlasoru, 'hafta09_sa_ornek.png'), 'Resolution', 140);
