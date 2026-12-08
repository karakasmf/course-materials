function hafta09_tabu_elle_ornek()
%% Hafta 9 - Ornek 1: Tabu arama elle - 4 delikli PCB, delme sirasi (Manhattan mesafe)
% Matkap O(0,0)'dan cikar, A B C D deliklerini deler, O'ya doner. Komsuluk: iki deligin yerini degistirmek.
% Tabu niteligi: yeri degistirilen delik cifti; tabu suresi 2 iterasyon; yikma olcutu: bugune kadarki en iyiden iyiyse.
P = [0 0; 8 4; 5 2; 1 4; 8 1]; ad = 'OABCD';
D = abs(P(:,1) - P(:,1)') + abs(P(:,2) - P(:,2)');
fprintf('Mesafeler:\n    O  A  B  C  D\n');
for i = 1:5, fprintf('%s %s\n', ad(i), sprintf('%3d', D(i,:))); end
t = [1 2 3 4]; fprintf('\nBaslangic: %s, maliyet %d\n', sirala(t), mal(t, D));
sure = zeros(4); enIyi = mal(t, D); enT = t;
for k = 1:6
    fprintf('\nIterasyon %d, mevcut %s (%d):\n', k, sirala(t), mal(t, D));
    aday = [];
    for i = 1:3
        for j = i+1:4
            n = t; n([i j]) = n([j i]); c = mal(n, D);
            a = min(t(i), t(j)); b = max(t(i), t(j));
            tabu = sure(a, b) >= k;
            izin = ~tabu || c < enIyi;
            fprintf('  takas %s-%s -> %s  maliyet %2d%s\n', ad(a+1), ad(b+1), sirala(n), c, ternary(tabu, ternary(izin, '  (tabu, yikma ile serbest)', '  (tabu)'), ''));
            if izin, aday(end+1, :) = [c a b n]; end %#ok<AGROW>
        end
    end
    aday = sortrows(aday, [1 2 3]);
    c = aday(1,1); a = aday(1,2); b = aday(1,3); t = aday(1,4:7);
    sure(a, b) = k + 2;
    if c < enIyi, enIyi = c; enT = t; end
    l = find(sure >= k+1); [ia, ib] = ind2sub([4 4], l);
    fprintf('  secilen: takas %s-%s -> %s (%d); en iyi %d; tabu listesi:', ad(a+1), ad(b+1), sirala(t), c, enIyi);
    for q = 1:numel(l), fprintf(' %s-%s(k<=%d)', ad(ia(q)+1), ad(ib(q)+1), sure(l(q))); end
    fprintf('\n');
end
fprintf('\nEn iyi: %s, maliyet %d\n', sirala(enT), enIyi);
% tam sayim
pp = perms(1:4); m = zeros(size(pp,1),1); for i = 1:size(pp,1), m(i) = mal(pp(i,:), D); end
fprintf('Tam sayim: min %d, maks %d, farkli tur (yon dahil) %d; min sayisi %d\n', min(m), max(m), numel(m), sum(m == min(m)));

%% Benzetimli tavlama, ayni problem: kabul olasiliklari
fprintf('\nSA: mevcut C B A D (28)\n');
for T = [10 2]
    for dF = [2 14]
        fprintf('  dF = %2d, T = %2d: P = exp(-dF/T) = %.3f\n', dF, T, exp(-dF/T));
    end
end
end
function c = mal(t, D), r = [1 t+1 1]; c = 0; for i = 1:numel(r)-1, c = c + D(r(i), r(i+1)); end, end
function s = sirala(t), ad = 'ABCD'; s = ad(t); end
function o = ternary(k, a, b), if k, o = a; else, o = b; end, end
