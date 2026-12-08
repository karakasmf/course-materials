%% Hafta 3 - Ornek 3: linprog ile iki uygulama
% (a) Rafineri uretim plani (Pehlivanoglu s. 177, kapasiteler <= olarak)
% (b) EEE: baz istasyonunda bant genisligi tahsisi
clear; clc;
opts = optimoptions('linprog', 'Display', 'iter');

%% (a) Rafineri
%   maks 150x1 + 180x2
%   k.k. 7x1 + 11x2 <= 77 (hacim), 10x1 + 8x2 <= 80 (sure), 0<=x1<=10, 0<=x2<=8
c = [150; 180]; A = [7 11; 10 8]; b = [77; 80]; lb = [0 0]; ub = [10 8];
[x, fval, ef, ~, lambda] = linprog(-c, A, b, [], [], lb, ub, opts);
fprintf('(a) Rafineri: x* = (%.3f, %.3f) ton, kar = %.2f TL, exitflag %d\n', x, -fval, ef);
fprintf('    Golge fiyatlar (lambda.ineqlin): hacim %.2f TL/m3, sure %.2f TL/saat\n', lambda.ineqlin);

%% (b) Bant genisligi tahsisi
% 3 kullanici; spektral verimlilik r_i [bit/s/Hz], guc yogunlugu q_i [W/MHz]
% maks toplam veri hizi = sum r_i b_i   (b_i: MHz)
% k.k.  sum b_i <= B,  sum q_i b_i <= P,  b_i >= b_i^min (asgari hizmet)
r = [4.5 2.0 1.2];  q = [0.2 0.5 1.0];  B = 20;  P = 12;  Rmin = [5 5 5];   % Mbit/s
bmin = Rmin ./ r;
[bopt, fv, ef, ~, lam] = linprog(-r, [1 1 1; q], [B; P], [], [], bmin, [], opts);
fprintf('(b) Bant tahsisi: b* = (%.3f, %.3f, %.3f) MHz, toplam hiz = %.2f Mbit/s, exitflag %d\n', bopt, -fv, ef);
fprintf('    Kullanici hizlari: %.2f, %.2f, %.2f Mbit/s\n', r .* bopt');
fprintf('    Kullanilan guc: %.2f / %d W;  bant: %.2f / %d MHz\n', q*bopt, P, sum(bopt), B);
fprintf('    Golge fiyatlar: bant %.2f (Mbit/s)/MHz, guc %.2f (Mbit/s)/W\n', lam.ineqlin);
fprintf('    Alt sinir golge fiyatlari (lambda.lower): %.2f %.2f %.2f\n', lam.lower);

% Adil paylasim: esit hiz kisitlariyla tekrar (r_i b_i = R, R'yi maksimize et)
% degiskenler [b1 b2 b3 R]: maks R  k.k. r_i b_i - R = 0
Aeq = [diag(r) -ones(3,1)]; beq = zeros(3,1);
[z, Rv, ef2] = linprog([0 0 0 -1], [1 1 1 0; q 0], [B; P], Aeq, beq, zeros(1,4), [], opts);
fprintf('    Esit-hiz (adil) cozum: b = (%.3f, %.3f, %.3f), herkes %.2f Mbit/s, toplam %.2f, exitflag %d\n', ...
    z(1:3), -Rv, 3*(-Rv), ef2);
