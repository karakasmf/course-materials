%% Hafta 10 - Ornek 1: Tek nesil elle - kodlama, secim olasiliklari, caprazlama, mutasyon
%   Problem: min f(x) = (x - 3)^2 + 2,  x in [0, 15.9375], 8 bitlik ikili kodlama (cozunurluk 1/16)
clear; clc; rng(9);
f = @(x) (x - 3).^2 + 2;
Np = 6; nbit = 8; xL = 0; xU = 15.9375;
kodcoz = @(B) xL + (xU - xL) * (B * 2.^(nbit-1:-1:0)') / (2^nbit - 1);   % ikili -> gercek (kitap 1.193-1.194)

P = randi([0 1], Np, nbit);                    % baslangic nufusu (kromozomlar)
x = kodcoz(P); fx = f(x);
fprintf('Baslangic nufusu:\n%4s %10s %8s %8s\n', 'no', 'kromozom', 'x', 'f(x)');
for i = 1:Np, fprintf('%4d %10s %8.3f %8.3f\n', i, num2str(P(i,:), '%d'), x(i), fx(i)); end

% --- Secim olasiliklari (kitap 3.104-3.106) ---
[fs, sira] = sort(fx);
Ns = Np;                                        % tum nufus adayi
Prank = (Ns - (1:Ns) + 1) / sum(1:Ns);          % siralama agirligi
Fm = fs - (max(fs) + 1e-9); Pcost = abs(Fm) / sum(abs(Fm));   % amac degeri agirligi
Pfit = (1./fs) / sum(1./fs);                    % uygunluk orani (min problemde 1/f)
fprintf('\nSecim olasiliklari (siralanmis):\n%4s %8s %10s %10s %10s\n', 'no', 'f', 'siralama', 'amac-agir.', '1/f orani');
for m = 1:Ns, fprintf('%4d %8.3f %10.3f %10.3f %10.3f\n', sira(m), fs(m), Prank(m), Pcost(m), Pfit(m)); end

% --- Rulet cark: iki ebeveyn sec (siralama agirligiyla) ---
kum = cumsum(Prank);
r1 = rand; e = sira(find(kum >= r1, 1)); r2 = rand; d = sira(find(kum >= r2, 1));
fprintf('\nRulet: rand = %.3f -> birey %d (x = %.3f);  rand = %.3f -> birey %d (x = %.3f)\n', r1, e, x(e), r2, d, x(d));
% --- Turnuva (k = 3) ---
aday = randi(Np, 1, 3); [~, j] = min(fx(aday));
fprintf('Turnuva: adaylar %s -> kazanan %d (f = %.3f)\n', mat2str(aday), aday(j), fx(aday(j)));

% --- Tek nokta caprazlama ---
p = randi(nbit - 1);
c1 = [P(e, 1:p) P(d, p+1:end)]; c2 = [P(d, 1:p) P(e, p+1:end)];
fprintf('\nTek-nokta caprazlama, kesim = %d:\n  %s x %s\n  -> %s (x = %.3f, f = %.3f)\n  -> %s (x = %.3f, f = %.3f)\n', ...
    p, num2str(P(e,:), '%d'), num2str(P(d,:), '%d'), num2str(c1, '%d'), kodcoz(c1), f(kodcoz(c1)), num2str(c2, '%d'), kodcoz(c2), f(kodcoz(c2)));
% --- Mutasyon: bir bit cevir ---
b = randi(nbit); c1m = c1; c1m(b) = 1 - c1m(b);
fprintf('Mutasyon, bit %d: %s -> %s (x = %.3f, f = %.3f)\n', b, num2str(c1, '%d'), num2str(c1m, '%d'), kodcoz(c1m), f(kodcoz(c1m)));

% --- Tam bir nesil: elit 1 + turnuva/caprazlama/mutasyon (pm = 1/nbit) ---
Y = P(sira(1), :);
while size(Y, 1) < Np
    a1 = randi(Np,1,3); [~,j] = min(fx(a1)); e = a1(j); a2 = randi(Np,1,3); [~,j] = min(fx(a2)); d = a2(j);
    p = randi(nbit-1); c1 = [P(e,1:p) P(d,p+1:end)]; c2 = [P(d,1:p) P(e,p+1:end)];
    m = rand(1,nbit) < 1/nbit; c1(m) = 1 - c1(m); m = rand(1,nbit) < 1/nbit; c2(m) = 1 - c2(m);
    Y = [Y; c1; c2]; %#ok<AGROW>
end
Y = Y(1:Np, :); xy = kodcoz(Y); fy = f(xy);
fprintf('\nYeni nesil: ortalama f %.3f -> %.3f, en iyi f %.3f -> %.3f (x* = 3, f* = 2)\n', mean(fx), mean(fy), min(fx), min(fy));
