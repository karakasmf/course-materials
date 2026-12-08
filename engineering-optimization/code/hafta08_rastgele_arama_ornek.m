%% Hafta 8 - Ornek 2: Rastgele arama turleri ve kesif/somuru dengesi (Rastrigin, 2B)
% (a) Saf rastgele arama (yalnizca kesif)
% (b) Yerel rastgele yuruyus (yalnizca somuru)
% (c) Yeniden baslatmali yerel arama: rastgele baslangic + fminunc (ikisi birlikte)
clear; clc;
buradaki = fileparts(mfilename('fullpath'));
addpath(fullfile(buradaki, 'ortak'));
sekilKlasoru = fullfile(buradaki, '..', 'sekiller');
if ~exist(sekilKlasoru, 'dir'), mkdir(sekilKlasoru); end
rng(3);
f = @(x) rastrigin(x);
butce = 2000;                                  % her yontem icin fonksiyon degerlendirme sayisi
N = 30;                                        % bagimsiz kosu
sonuc = zeros(N, 3);
for r = 1:N
    % (a) saf rastgele arama
    X = -5.12 + 10.24*rand(butce, 2); F = f(X); sonuc(r,1) = min(F);
    % (b) yerel rastgele yuruyus: kucuk adim, iyilesirse kabul
    x = -5.12 + 10.24*rand(1,2); fx = f(x);
    for k = 1:butce-1
        xn = x + 0.1*randn(1,2); fn = f(xn);
        if fn < fx, x = xn; fx = fn; end
    end
    sonuc(r,2) = fx;
    % (c) yeniden baslatmali yerel arama (butce fminunc cagrilarina bolunur)
    en = inf; kullanilan = 0;
    opts = optimoptions('fminunc', 'Algorithm', 'quasi-newton', 'Display', 'off', 'MaxFunctionEvaluations', 150, 'OptimalityTolerance', 1e-6, 'StepTolerance', 1e-6);
    while kullanilan < butce
        [~, fv, ~, out] = fminunc(f, -5.12 + 10.24*rand(1,2), opts);
        kullanilan = kullanilan + out.funcCount; en = min(en, fv);
    end
    sonuc(r,3) = en;
end
adlar = {'Saf rastgele arama (kesif)', 'Yerel rastgele yuruyus (somuru)', 'Yeniden baslatma + fminunc'};
fprintf('Rastrigin 2B, %d degerlendirme butcesi, %d kosu:\n', butce, N);
fprintf('%-34s %10s %10s %10s %12s\n', 'Yontem', 'en iyi', 'medyan', 'en kotu', 'basari(<0.01)');
for k = 1:3
    fprintf('%-34s %10.3f %10.3f %10.3f %11.0f%%\n', adlar{k}, min(sonuc(:,k)), median(sonuc(:,k)), max(sonuc(:,k)), 100*mean(sonuc(:,k) < 0.01));
end

fig = figure('Visible', 'on', 'Position', [100 100 640 400]); hold on; grid on;
for k = 1:3
    plot(k + 0.15*(rand(N,1) - 0.5), sonuc(:,k), 'o', 'MarkerSize', 5);
    plot([k-0.25 k+0.25], median(sonuc(:,k))*[1 1], 'k-', 'LineWidth', 2);
end
set(gca, 'XTick', 1:3, 'XTickLabel', {'Saf rastgele', 'Yerel yuruyus', 'Yeniden baslatma'}); xlim([0.5 3.5]);
ylabel('Bulunan en iyi f (genel min = 0)'); title('Kesif ve somuru: 30 kosu, esit butce (cizgi = medyan)');
exportgraphics(fig, fullfile(sekilKlasoru, 'hafta08_kesif_somuru.png'), 'Resolution', 150);
