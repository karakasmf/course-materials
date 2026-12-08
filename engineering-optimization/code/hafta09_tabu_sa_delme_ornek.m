function hafta09_tabu_sa_delme_ornek()
%% Hafta 9 - Ornek 2 (EEE): PCB delme sirasi - yerel arama, tabu arama, benzetimli tavlama
% 40 delik, matkap Manhattan hareket eder (X ve Y eksenleri). Esit butce, 30 kosu.
sekilKlasoru = fullfile(fileparts(mfilename('fullpath')), '..', 'sekiller');
if ~exist(sekilKlasoru, 'dir'), mkdir(sekilKlasoru); end
rng(9); n = 40;
P = [randi([0 100], n, 1), randi([0 80], n, 1)];
Q = [0 0; P]; D = abs(Q(:,1) - Q(:,1)') + abs(Q(:,2) - Q(:,2)');
butce = 40000; N = 30;

% En yakin komsu sezgiseli (hizli baslangic cozumu)
t = yakin(D); cNN = mal(t, D);
fprintf('Rastgele tur ortalamasi: %.0f mm, en yakin komsu sezgiseli: %d mm\n', mean(arrayfun(@(k) mal(randperm(n), D), 1:1000)), cNN);

% Tabu suresinin etkisi, sonra kiyas
sureler = [0 1 5 15 40 150];
fprintf('\nTabu suresinin etkisi (butce %d, %d kosu):\n', butce, N);
for s = sureler
    c = zeros(N,1); for r = 1:N, rng(100+r); [~, c(r)] = tabu(randperm(n), D, s, butce); end
    fprintf('  sure = %3d: en iyi %4d, medyan %6.1f, en kotu %4d\n', s, min(c), median(c), max(c));
end

cY = zeros(N,1); cT = zeros(N,1); cS = zeros(N,1);
for r = 1:N
    rng(200+r); cY(r) = cokluYerel(n, D, butce);
    rng(200+r); [tT, cT(r), eT] = tabu(randperm(n), D, 15, butce);
    rng(200+r); [tS, cS(r), eS] = sa(randperm(n), D, butce);
end
fprintf('\n40 delik, %d degerlendirme, %d kosu (toplam yol, mm):\n', butce, N);
fprintf('  %-34s en iyi %4d  medyan %6.1f  en kotu %4d\n', 'Yeniden baslatmali yerel arama', min(cY), median(cY), max(cY));
fprintf('  %-34s en iyi %4d  medyan %6.1f  en kotu %4d\n', 'Tabu arama (sure = 15)', min(cT), median(cT), max(cT));
fprintf('  %-34s en iyi %4d  medyan %6.1f  en kotu %4d\n', 'Benzetimli tavlama', min(cS), median(cS), max(cS));

fig = figure('Visible', 'on', 'Position', [60 60 1100 400]);
subplot(1,3,1); ciz(Q, [0 yakin(D) 0]); title(sprintf('En yakin komsu: %d mm', cNN));
subplot(1,3,2); ciz(Q, [0 tT 0]); title(sprintf('Tabu arama: %d mm', mal(tT, D)));
subplot(1,3,3); semilogx(eT(:,1), eT(:,2), 'LineWidth', 1.5); hold on; grid on;
semilogx(eS(:,1), eS(:,2), 'LineWidth', 1.5); xlabel('degerlendirme'); ylabel('en iyi yol [mm]');
legend('Tabu arama', 'Benzetimli tavlama'); title('Yakinsama (tek kosu)');
exportgraphics(fig, fullfile(sekilKlasoru, 'hafta09_delme.png'), 'Resolution', 140);
end

function ciz(Q, t)
plot(Q(t+1,1), Q(t+1,2), '-', 'Color', [0.2 0.45 0.8]); hold on; axis equal tight; grid on;
plot(Q(:,1), Q(:,2), 'k.', 'MarkerSize', 9); plot(0, 0, 'rs', 'MarkerFaceColor', 'r'); xlabel('x [mm]'); ylabel('y [mm]');
end
function c = mal(t, D), r = [1 t+1 1]; c = sum(D(sub2ind(size(D), r(1:end-1), r(2:end)))); end
function t = yakin(D)
n = size(D,1)-1; t = zeros(1,n); kalan = true(1,n); s = 0;
for i = 1:n, d = D(s+1, 2:end); d(~kalan) = inf; [~, j] = min(d); t(i) = j; kalan(j) = false; s = j; end
end
function [enT, en, egri] = tabu(t, D, sure, butce)
% Komsuluk: iki deligin yerini degistir (takas). Ornek aday listesi: her iterasyonda 100 rastgele takas.
n = numel(t); T = zeros(n); c = mal(t, D); en = c; enT = t; say = 1; k = 0; egri = [1 en];
while say < butce
    k = k + 1; enc = inf; secA = 0; secB = 0;
    for q = 1:100
        p = randperm(n, 2); i = p(1); j = p(2);
        m = t; m([i j]) = m([j i]); cm = mal(m, D); say = say + 1;
        a = min(t(i), t(j)); b = max(t(i), t(j));
        if (T(a,b) >= k && cm >= en), continue; end
        if cm < enc, enc = cm; secA = i; secB = j; end
    end
    if secA == 0, continue; end
    a = min(t(secA), t(secB)); b = max(t(secA), t(secB));
    t([secA secB]) = t([secB secA]); c = enc; T(a,b) = k + sure;
    if c < en, en = c; enT = t; egri(end+1,:) = [say en]; end %#ok<AGROW>
end
egri(end+1,:) = [butce en];
end
function [enT, en, egri] = sa(t, D, butce)
n = numel(t); c = mal(t, D); en = c; enT = t; T = 40; a = (0.2/T)^(1/butce); egri = [1 en];
for say = 2:butce
    p = randperm(n, 2); m = t; m(p) = m(fliplr(p)); cm = mal(m, D); d = cm - c;
    if d <= 0 || rand < exp(-d/T), t = m; c = cm; if c < en, en = c; enT = t; egri(end+1,:) = [say en]; end, end %#ok<AGROW>
    T = a*T;
end
egri(end+1,:) = [butce en];
end
function en = cokluYerel(n, D, butce)
en = inf; say = 0;
while say < butce
    t = randperm(n); c = mal(t, D); say = say + 1; basarisiz = 0;
    while basarisiz < 400 && say < butce
        p = randperm(n, 2); m = t; m(p) = m(fliplr(p)); cm = mal(m, D); say = say + 1;
        if cm < c, t = m; c = cm; basarisiz = 0; else, basarisiz = basarisiz + 1; end
    end
    en = min(en, c);
end
end
