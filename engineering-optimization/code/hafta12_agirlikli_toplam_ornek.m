%% Hafta 12 - Ornek 2: Agirlikli toplam ve epsilon-kisit; disbukey ve disbukey olmayan cephe
clear; clc;
sekilKlasoru = fullfile(fileparts(mfilename('fullpath')), '..', 'sekiller');
if ~exist(sekilKlasoru, 'dir'), mkdir(sekilKlasoru); end
opts = optimoptions('fmincon', 'Display', 'off', 'Algorithm', 'sqp');

%% (a) Kitap ornegi (s. 724-729): f1 = x^2 - 3x + 2, f2 = x^2 - 2x  -> disbukey gaye uzayi
f1 = @(x) x.^2 - 3*x + 2; f2 = @(x) x.^2 - 2*x;
w = 0:0.1:1; xs = (2 + w)/2;                           % analitik: x* = (2 + w)/2 (kitap s. 729)
fprintf('(a) Kitap ornegi, agirlikli toplam: w1 -> x*, (f1, f2)\n');
for k = 1:numel(w), fprintf('    w1 = %.2f -> x* = %.3f, (%.4f, %.4f)\n', w(k), xs(k), f1(xs(k)), f2(xs(k))); end
fprintf('    Pareto kumesi x in [1, 1.5]; ideal nokta (-0.25, -1). Disbukey cephe: her nokta bir agirlikla bulunur.\n');

%% (b) Disbukey OLMAYAN cephe: f1 = x1, f2 = 1 - x1^2 (ZDT2 tipi), x1 in [0,1]
g1 = @(x) x; g2 = @(x) 1 - x.^2;
fprintf('\n(b) f1 = x, f2 = 1 - x^2 (icbukey cephe): agirlikli toplam sonuclari\n');
bul = zeros(size(w));
for k = 1:numel(w)
    J = @(x) w(k)*g1(x) + (1 - w(k))*g2(x);
    en = inf;
    for x0 = [0.05 0.5 0.95]
        [x, fv] = fmincon(J, x0, [], [], [], [], 0, 1, [], opts);
        if fv < en, en = fv; bul(k) = x; end
    end
    fprintf('    w1 = %.2f -> x* = %.3f\n', w(k), bul(k));
end
fprintf('    -> yalnizca uc noktalar (x = 0 ve x = 1): agirlikli toplam icbukey cephenin icini ASLA bulamaz.\n');

% epsilon-kisit: min f2 k.k. f1 <= eps
epsler = 0:0.1:1; xe = zeros(size(epsler));
for k = 1:numel(epsler)
    xe(k) = fmincon(g2, 0.5, 1, epsler(k), [], [], 0, 1, [], opts);
end
fprintf('    epsilon-kisit (min f2, f1 <= eps): x* = %s -> tum cephe.\n', mat2str(round(xe, 2)));

%% Sekil
fig = figure('Visible', 'on', 'Position', [50 100 1000 400]);
subplot(1,2,1); xx = linspace(-1, 3, 300); plot(f1(xx), f2(xx), 'Color', [0.7 0.7 0.7]); hold on; grid on;
xp = linspace(1, 1.5, 100); plot(f1(xp), f2(xp), 'g', 'LineWidth', 2.5);
plot(f1(xs), f2(xs), 'ro', 'MarkerFaceColor', 'r'); xlim([-0.5 1]); ylim([-1.2 0.5]);
xlabel('f_1'); ylabel('f_2'); title('(a) Disbukey cephe: agirlikli toplam her noktayi bulur');
subplot(1,2,2); xx = linspace(0, 1, 200); plot(g1(xx), g2(xx), 'g', 'LineWidth', 2.5); hold on; grid on;
plot(g1(bul), g2(bul), 'ro', 'MarkerFaceColor', 'r', 'MarkerSize', 9);
plot(g1(xe), g2(xe), 'bs', 'MarkerSize', 7);
for k = [3 6 9], xx2 = linspace(0, 1, 50); c = w(k)*g1(bul(k)) + (1-w(k))*g2(bul(k)); plot(xx2, (c - w(k)*xx2)/(1-w(k)), ':k'); end
xlabel('f_1'); ylabel('f_2'); ylim([0 1.1]); legend('gercek cephe', 'agirlikli toplam', '\epsilon-kisit', 'es-agirlik dogrulari', 'Location', 'southwest');
title('(b) Icbukey cephe: agirlikli toplam yalnizca uclari bulur');
exportgraphics(fig, fullfile(sekilKlasoru, 'hafta12_agirlikli.png'), 'Resolution', 140);
