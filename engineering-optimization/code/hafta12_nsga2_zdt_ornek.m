%% Hafta 12 - Ornek 3: NSGA-II (sifirdan) ve gamultiobj - ZDT1, ZDT2; hiperhacim ve IGD; kitabin kafes ornegi
clear; clc;
buradaki = fileparts(mfilename('fullpath'));
addpath(fullfile(buradaki, 'ortak'));
sekilKlasoru = fullfile(buradaki, '..', 'sekiller');
if ~exist(sekilKlasoru, 'dir'), mkdir(sekilKlasoru); end
rng(41);
n = 30; lb = zeros(1,n); ub = ones(1,n);
ayar = struct('Np', 100, 'nesil', 250);               % Deb vd. (2002) ile ayni butce: 25 000 degerlendirme
ref = [1.1 1.1];
fig = figure('Visible', 'on', 'Position', [50 80 1100 420]);
for tip = 1:2
    f = @(x) zdt(x, tip);
    tic; [X, F, g] = nsga2_basit(f, 2, lb, ub, ayar); t1 = toc;
    F1 = F(cephe_maskesi(F), :);
    % gercek cephe
    f1g = linspace(0, 1, 500)'; if tip == 1, f2g = 1 - sqrt(f1g); else, f2g = 1 - f1g.^2; end
    HVg = hiperhacim([f1g f2g], ref); HV = hiperhacim(F1, ref); igd = IGD([f1g f2g], F1);
    fprintf('ZDT%d, NSGA-II (Np=%d, %d nesil, %d degerl., %.1f s): cephe boyutu %d, HV = %.4f (gercek %.4f, oran %.3f), IGD = %.4f\n', ...
        tip, ayar.Np, ayar.nesil, g.degerlendirme, t1, size(F1,1), HV, HVg, HV/HVg, igd);
    if exist('gamultiobj', 'file') == 2
        go = optimoptions('gamultiobj', 'PopulationSize', 100, 'MaxGenerations', 250, 'ParetoFraction', 0.7, ...
            'MaxStallGenerations', 250, 'FunctionTolerance', 1e-9, 'Display', 'off');   % erken durmayi kapat: esit butce
        tic; [~, Fg, ~, out] = gamultiobj(f, n, [], [], [], [], lb, ub, go); t2 = toc;
        fprintf('       gamultiobj (%d degerl., %.1f s): cephe boyutu %d, HV oran %.3f, IGD = %.4f\n', ...
            out.funccount, t2, size(Fg,1), hiperhacim(Fg, ref)/HVg, IGD([f1g f2g], Fg));
    end
    subplot(1,2,tip); plot(f1g, f2g, 'k-', 'LineWidth', 1); hold on; grid on;
    plot(F1(:,1), F1(:,2), 'ro', 'MarkerSize', 5, 'MarkerFaceColor', 'r');
    if exist('Fg', 'var'), plot(Fg(:,1), Fg(:,2), 'b^', 'MarkerSize', 4); legend('gercek cephe', 'nsga2\_basit', 'gamultiobj'); end
    xlabel('f_1'); ylabel('f_2'); title(sprintf('ZDT%d (n = 30)', tip)); ylim([0 1.2]);
end
exportgraphics(fig, fullfile(sekilKlasoru, 'hafta12_zdt.png'), 'Resolution', 140);

%% Kitabin dort-kirisli kafes ornegi (s. 734-735) - gamultiobj
if exist('gamultiobj', 'file') == 2
    fk = @(A) [200*(2*A(1) + sqrt(2)*A(2) + sqrt(2)*A(3) + A(4)), ...
               10*200/2e5*(2/A(1) + 2*sqrt(2)/A(2) - 2*sqrt(2)/A(3) + 2/A(4))];
    lbk = [1 sqrt(2) sqrt(2) 1]; ubk = [3 3 3 3];
    [Ak, Fk] = gamultiobj(fk, 4, [], [], [], [], lbk, ubk, optimoptions('gamultiobj', 'Display', 'off', 'PopulationSize', 60));
    [~, o] = sort(Fk(:,1));
    fprintf('\nKafes kiris (kitap s. 735): %d Pareto noktasi; f1 (hacim) %.0f..%.0f cm3, f2 (sehim) %.4f..%.4f cm\n', ...
        size(Fk,1), Fk(o(1),1), Fk(o(end),1), Fk(o(1),2), Fk(o(end),2));
    fprintf('  Uc noktalar: en hafif A = %s, en sert A = %s\n', mat2str(round(Ak(o(1),:),2)), mat2str(round(Ak(o(end),:),2)));
    fig = figure('Visible', 'on', 'Position', [100 100 520 400]);
    plot(Fk(:,1), Fk(:,2), 'ko', 'MarkerFaceColor', 'w'); grid on; xlabel('f_1: hacim [cm^3]'); ylabel('f_2: sehim [cm]');
    title('Dort-kirisli kafes: Pareto cephesi (gamultiobj)');
    exportgraphics(fig, fullfile(sekilKlasoru, 'hafta12_kafes.png'), 'Resolution', 140);
end

function m = cephe_maskesi(F)
N = size(F,1); m = true(N,1);
for i = 1:N, m(i) = ~any(all(F <= F(i,:), 2) & any(F < F(i,:), 2)); end
end
function hv = hiperhacim(F, ref)
% 2 amacli hiperhacim (referans noktasina gore baskilanan alan)
F = F(all(F <= ref, 2), :); F = sortrows(F); hv = 0; onceki = ref(2);
for i = 1:size(F,1), hv = hv + (ref(1) - F(i,1))*(onceki - F(i,2)); onceki = F(i,2); end
end
function d = IGD(Fgercek, F)
d = 0; for i = 1:size(Fgercek,1), d = d + min(sqrt(sum((F - Fgercek(i,:)).^2, 2))); end; d = d/size(Fgercek,1);
end
