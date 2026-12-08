%% Hafta 11 - Ornek 2: PSO - Rastrigin, atalet agirligi etkisi, GA ile kiyas, suru anlik goruntuleri
clear; clc;
buradaki = fileparts(mfilename('fullpath'));
addpath(fullfile(buradaki, 'ortak'));
sekilKlasoru = fullfile(buradaki, '..', 'sekiller');
if ~exist(sekilKlasoru, 'dir'), mkdir(sekilKlasoru); end
rng(10); N = 30;
lb2 = -5.12*ones(1,2); ub2 = -lb2;

%% (a) Atalet agirligi secenekleri, 2B, ~2000 degerlendirme
secenek = {struct('w', 0.4), struct('w', 0.9), struct('w', 'lineer'), struct('w', 0.7298)};
adlar = {'w = 0.4 sabit (somuru)', 'w = 0.9 sabit (kesif)', 'w: 0.9 -> 0.4 lineer', 'w = 0.7298 (daralma)'};
fprintf('Rastrigin 2B, PSO (Np=40, 48 iter, ~2000 degerl.), %d kosu:\n', N);
egriler = cell(1,4);
for k = 1:4
    a = secenek{k}; a.Np = 40; a.iter = 48; fk = zeros(N,1); ek = zeros(N, a.iter);
    for r = 1:N, [~, fk(r), g] = pso_basit(@rastrigin, lb2, ub2, a); ek(r,:) = g.enIyi; end
    egriler{k} = median(ek, 1);
    fprintf('  %-28s medyan %.4f, basari(<0.01) %3.0f%%, en kotu %.3f\n', adlar{k}, median(fk), 100*mean(fk < 0.01), max(fk));
end

%% (b) PSO vs GA, 2B ve 10B, esit butce
ayarGA = struct('Np', 40, 'nesil', 50, 'pc', 0.8, 'pm', 0.1, 'elit', 2);
ayarPSO = struct('Np', 40, 'iter', 48, 'w', 'lineer');
fp = zeros(N,1); fg = zeros(N,1);
for r = 1:N
    [~, fp(r)] = pso_basit(@rastrigin, lb2, ub2, ayarPSO);
    [~, fg(r)] = ga_gercek(@rastrigin, lb2, ub2, ayarGA);
end
fprintf('\n2B, ~2000 degerl.: PSO medyan %.4f (basari %3.0f%%) | GA medyan %.4f (basari %3.0f%%)\n', ...
    median(fp), 100*mean(fp < 0.01), median(fg), 100*mean(fg < 0.01));
lb10 = -5.12*ones(1,10); ub10 = -lb10;
ayarGA10 = struct('Np', 100, 'nesil', 200, 'pc', 0.8, 'pm', 0.1, 'elit', 4);
ayarPSO10 = struct('Np', 100, 'iter', 196, 'w', 'lineer');
fp10 = zeros(10,1); fg10 = zeros(10,1);
for r = 1:10
    [~, fp10(r)] = pso_basit(@rastrigin, lb10, ub10, ayarPSO10);
    [~, fg10(r)] = ga_gercek(@rastrigin, lb10, ub10, ayarGA10);
end
fprintf('10B, ~20000 degerl., 10 kosu: PSO medyan %.3f (min %.3f) | GA medyan %.3f (min %.3f)\n', ...
    median(fp10), min(fp10), median(fg10), min(fg10));

%% (c) Rosenbrock 2B: duzgun problemde PSO
fr = zeros(N,1);
for r = 1:N, [~, fr(r)] = pso_basit(@rosenbrock, [-2 -2], [2 2], struct('Np', 40, 'iter', 48, 'w', 'lineer')); end
fprintf('Rosenbrock 2B, PSO ~2000 degerl.: medyan f = %.2e (Newton ~50 cagriyla 1e-10''a iner: duzgun problemde klasik yontem kazanir)\n', median(fr));

%% Sekil 1: suru anlik goruntuleri
[~, ~, g] = pso_basit(@rastrigin, lb2, ub2, struct('Np', 40, 'iter', 48, 'w', 'lineer', 'kayit', true));
[X1, X2] = meshgrid(linspace(-5.12, 5.12, 250)); F = reshape(rastrigin([X1(:) X2(:)]), size(X1));
fig = figure('Visible', 'on', 'Position', [50 80 1200 340]);
anlar = [1 5 15 48];
for k = 1:4
    subplot(1,4,k); contour(X1, X2, F, 20); hold on; axis equal tight;
    S = g.suru{anlar(k)}; plot(S(:,1), S(:,2), 'r.', 'MarkerSize', 10);
    plot(0, 0, 'gp', 'MarkerFaceColor', 'g', 'MarkerSize', 10);
    title(sprintf('iterasyon %d', anlar(k))); xlabel('x_1'); ylabel('x_2');
end
exportgraphics(fig, fullfile(sekilKlasoru, 'hafta11_suru.png'), 'Resolution', 130);

%% Sekil 2: atalet secenekleri yakinsama
fig = figure('Visible', 'on', 'Position', [100 100 640 400]); hold on; grid on;
for k = 1:4, semilogy(1:48, egriler{k}, 'LineWidth', 1.6); end
set(gca, 'YScale', 'log'); xlabel('iterasyon'); ylabel('gbest f (medyan, 30 kosu)');
legend(adlar, 'Location', 'southwest'); title('Atalet agirligi: kesif-somuru ayari');
exportgraphics(fig, fullfile(sekilKlasoru, 'hafta11_atalet.png'), 'Resolution', 150);
