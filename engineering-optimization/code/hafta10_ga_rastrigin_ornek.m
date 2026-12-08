%% Hafta 10 - Ornek 2: Gercek kodlamali GA - Rastrigin (2B ve 10B), parametre etkisi, cok baslangicli fminunc ile kiyas
clear; clc;
buradaki = fileparts(mfilename('fullpath'));
addpath(fullfile(buradaki, 'ortak'));
sekilKlasoru = fullfile(buradaki, '..', 'sekiller');
if ~exist(sekilKlasoru, 'dir'), mkdir(sekilKlasoru); end
rng(2);
N = 30;

%% (a) 2B: GA vs yeniden baslatmali fminunc, esit butce (~2000 degerlendirme)
ayar = struct('Np', 40, 'nesil', 50, 'pc', 0.8, 'pm', 0.1, 'elit', 2);
fga = zeros(N,1); fnm = zeros(N,1); egri = zeros(N, ayar.nesil);
opts = optimoptions('fminunc', 'Algorithm', 'quasi-newton', 'Display', 'off', 'MaxFunctionEvaluations', 150, 'OptimalityTolerance', 1e-6, 'StepTolerance', 1e-6);
for r = 1:N
    [~, fga(r), g] = ga_gercek(@rastrigin, -5.12*ones(1,2), 5.12*ones(1,2), ayar);
    egri(r,:) = g.enIyi;
    en = inf; kullanilan = 0;
    while kullanilan < g.degerlendirme
        [~, fv, ~, out] = fminunc(@rastrigin, -5.12 + 10.24*rand(1,2), opts);
        kullanilan = kullanilan + out.funcCount; en = min(en, fv);
    end
    fnm(r) = en;
end
fprintf('Rastrigin 2B, %d kosu, ~%d degerlendirme:\n', N, g.degerlendirme);
fprintf('  %-32s medyan %.4f, basari(<0.01) %3.0f%%, en kotu %.3f\n', 'GA (Np=40, 50 nesil)', median(fga), 100*mean(fga < 0.01), max(fga));
fprintf('  %-32s medyan %.4f, basari(<0.01) %3.0f%%, en kotu %.3f\n', 'Yeniden baslatma + fminunc', median(fnm), 100*mean(fnm < 0.01), max(fnm));

%% (b) Mutasyon oraninin etkisi (2B)
fprintf('\nMutasyon orani etkisi (2B, %d kosu):\n', N);
pms = [0 0.02 0.1 0.3 0.6]; egriler = cell(numel(pms),1);
for k = 1:numel(pms)
    a2 = ayar; a2.pm = pms(k); fk = zeros(N,1); ek = zeros(N, ayar.nesil);
    for r = 1:N, [~, fk(r), g] = ga_gercek(@rastrigin, -5.12*ones(1,2), 5.12*ones(1,2), a2); ek(r,:) = g.enIyi; end
    egriler{k} = median(ek, 1);
    fprintf('  pm = %.2f: medyan %.4f, basari %3.0f%%\n', pms(k), median(fk), 100*mean(fk < 0.01));
end

%% (c) 10B: boyut artinca
a10 = struct('Np', 100, 'nesil', 200, 'pc', 0.8, 'pm', 0.1, 'elit', 4);
f10 = zeros(10,1);
for r = 1:10, [~, f10(r)] = ga_gercek(@rastrigin, -5.12*ones(1,10), 5.12*ones(1,10), a10); end
fprintf('\nRastrigin 10B, GA (Np=100, 200 nesil, ~%d degerlendirme), 10 kosu: medyan f = %.3f, en iyi %.3f\n', ...
    100 + 196*200, median(f10), min(f10));

%% Sekil: yakinsama egrileri
fig = figure('Visible', 'on', 'Position', [100 100 1000 400]);
subplot(1,2,1); semilogy(1:ayar.nesil, median(egri, 1), 'LineWidth', 1.8); hold on; grid on;
semilogy(1:ayar.nesil, prctile(egri, 25, 1), '--', 1:ayar.nesil, prctile(egri, 75, 1), '--');
xlabel('nesil'); ylabel('en iyi f (medyan, %25-%75)'); title('GA yakinsama egrisi, Rastrigin 2B (30 kosu)');
subplot(1,2,2); hold on; grid on;
for k = 1:numel(pms), semilogy(1:ayar.nesil, egriler{k}, 'LineWidth', 1.5); end
set(gca, 'YScale', 'log'); xlabel('nesil'); ylabel('en iyi f (medyan)');
legend(arrayfun(@(p) sprintf('p_m = %.2f', p), pms, 'Uni', 0), 'Location', 'southwest');
title('Mutasyon orani: cok az -> erken yakinsama, cok fazla -> rastgele arama');
exportgraphics(fig, fullfile(sekilKlasoru, 'hafta10_ga_yakinsama.png'), 'Resolution', 140);
