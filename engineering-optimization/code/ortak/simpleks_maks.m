function [x, f, T, gecmis] = simpleks_maks(A, b, c, adlar, goster)
%SIMPLEKS_MAKS Tablo (cizelge) Simpleks yontemi - ogretim amacli.
%   maks f = c'x  k.k.  A x <= b,  x >= 0,  b >= 0
%   Her iterasyonda cizelgeyi kesirli (rats) olarak yazdirir.
%   [x, f, T, gecmis] = simpleks_maks(A, b, c, adlar, goster)
%     adlar : karar degiskeni adlari (hucre dizisi), ornek {'x1','x2'}
%     goster: true ise cizelgeler ekrana yazilir
%     gecmis: her iterasyonda ziyaret edilen kose noktalari (satirlar)
if nargin < 5, goster = true; end
[m, n] = size(A);
if nargin < 4 || isempty(adlar), adlar = arrayfun(@(k) sprintf('x%d', k), 1:n, 'Uni', 0); end
sAdlar = arrayfun(@(k) sprintf('s%d', k), 1:m, 'Uni', 0);
tum = [adlar sAdlar];

% Cizelge: [A I b; -c' 0 0]   (son satir: f - c'x = 0 denklemi)
T = [A eye(m) b(:); -c(:)' zeros(1, m) 0];
taban = n + (1:m);                       % baslangicta taban = gevsek degiskenler
gecmis = zeros(1, n);
it = 0;
if goster, yazdir(T, taban, tum, it); end
while true
    satir = T(end, 1:end-1);
    [enNeg, giren] = min(satir);
    if enNeg >= -1e-12, break; end       % optimallik: negatif katsayi kalmadi
    sutun = T(1:m, giren);
    oran = inf(m, 1);
    poz = sutun > 1e-12;
    oran(poz) = T(poz, end) ./ sutun(poz);
    if all(isinf(oran))
        warning('Problem sinirsiz (unbounded): %s sutununda pozitif eleman yok.', tum{giren});
        x = nan(n,1); f = inf; return;
    end
    [~, cikan] = min(oran);
    if goster
        fprintf('  Giren: %s (katsayi %s), cikan: %s (oran %s)\n', tum{giren}, ...
            strtrim(rats(enNeg)), tum{taban(cikan)}, strtrim(rats(oran(cikan))));
    end
    % Pivot
    T(cikan, :) = T(cikan, :) / T(cikan, giren);
    for r = 1:m+1
        if r ~= cikan, T(r, :) = T(r, :) - T(r, giren) * T(cikan, :); end
    end
    taban(cikan) = giren;
    it = it + 1;
    x = zeros(n + m, 1); x(taban) = T(1:m, end);
    gecmis(end+1, :) = x(1:n)'; %#ok<AGROW>
    if goster, yazdir(T, taban, tum, it); end
end
x = zeros(n + m, 1); x(taban) = T(1:m, end);
f = T(end, end);
x = x(1:n);
end

function yazdir(T, taban, tum, it)
[m, ~] = size(T); m = m - 1;
kesir = @(v) strtrim(rats(v, 8));
fprintf('\n  Cizelge %d\n', it);
fprintf('  %-6s', 'Taban'); fprintf('%8s', tum{:}); fprintf('%8s\n', 'b');
for r = 1:m
    fprintf('  %-6s', tum{taban(r)});
    h = arrayfun(kesir, T(r, :), 'UniformOutput', false);
    fprintf('%8s', h{:}); fprintf('\n');
end
fprintf('  %-6s', 'f');
h = arrayfun(kesir, T(end, :), 'UniformOutput', false);
fprintf('%8s', h{:}); fprintf('\n');
end
