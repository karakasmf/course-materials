function [X, F, gecmis] = nsga2_basit(fobj, nobj, lb, ub, ayar)
%NSGA2_BASIT NSGA-II (Deb vd., 2002) - ogretim amacli, sifirdan.
%   fobj: satir vektor alir, 1 x nobj amac vektoru dondurur (hepsi minimize)
%   ayar (varsayilan): Np (50), nesil (100), pc (0.9), pm (1/n), etac (15, SBX), etam (20, polinom mutasyon)
%   Cikti: son nufus X, amaclari F (ilk cephe ust siralarda), gecmis.degerlendirme
if nargin < 5, ayar = struct(); end
g = @(ad, vars) getfield_def(ayar, ad, vars);
n = numel(lb); lb = lb(:)'; ub = ub(:)';
Np = g('Np', 50); G = g('nesil', 100); pc = g('pc', 0.9); pm = g('pm', 1/n); etac = g('etac', 15); etam = g('etam', 20);
if mod(Np, 2), Np = Np + 1; end

X = lb + rand(Np, n).*(ub - lb); F = degerlendir(fobj, X, nobj);
gecmis.degerlendirme = Np;
for gen = 1:G
    [rank, cd] = sirala(F);
    Q = zeros(Np, n);
    for i = 1:2:Np
        p1 = turnuva(rank, cd); p2 = turnuva(rank, cd);
        [c1, c2] = sbx(X(p1,:), X(p2,:), pc, etac, lb, ub);
        Q(i,:) = polimut(c1, pm, etam, lb, ub); Q(i+1,:) = polimut(c2, pm, etam, lb, ub);
    end
    FQ = degerlendir(fobj, Q, nobj); gecmis.degerlendirme = gecmis.degerlendirme + Np;
    R = [X; Q]; FR = [F; FQ];
    [rank, cd] = sirala(FR);                          % ebeveyn + cocuk birlikte (elitizm)
    [~, ord] = sortrows([rank, -cd]);                 % once cephe, sonra kalabalik mesafesi (buyuk iyi)
    X = R(ord(1:Np), :); F = FR(ord(1:Np), :);
end
[rank, cd] = sirala(F); [~, ord] = sortrows([rank, -cd]); X = X(ord,:); F = F(ord,:);
end

function F = degerlendir(fobj, X, nobj)
F = zeros(size(X,1), nobj);
for i = 1:size(X,1), F(i,:) = fobj(X(i,:)); end
end

function [rank, cd] = sirala(F)
% Baskinlik siralamasi (cepheler) + kalabalik mesafesi
N = size(F,1); rank = zeros(N,1); cd = zeros(N,1);
dom = false(N);                                       % dom(i,j): i, j'yi baskilar
for i = 1:N
    dom(i,:) = all(F(i,:) <= F, 2)' & any(F(i,:) < F, 2)';
end
kalan = true(N,1); r = 0;
while any(kalan)
    r = r + 1;
    baskilanma = sum(dom(kalan, :), 1)';              % kalanlar tarafindan kac kez baskilaniyor
    cephe = kalan & (baskilanma == 0);
    rank(cephe) = r; kalan(cephe) = false;
    idx = find(cephe); m = numel(idx);
    if m <= 2, cd(idx) = inf; continue; end
    for k = 1:size(F,2)
        [v, o] = sort(F(idx, k)); aralik = max(v(end) - v(1), eps);
        cd(idx(o(1))) = inf; cd(idx(o(end))) = inf;
        for j = 2:m-1, cd(idx(o(j))) = cd(idx(o(j))) + (v(j+1) - v(j-1))/aralik; end
    end
end
end

function i = turnuva(rank, cd)
a = randi(numel(rank)); b = randi(numel(rank));
if rank(a) < rank(b) || (rank(a) == rank(b) && cd(a) > cd(b)), i = a; else, i = b; end
end

function [c1, c2] = sbx(p1, p2, pc, eta, lb, ub)
% Benzetimli ikili caprazlama (Deb & Agrawal, 1995)
if rand > pc, c1 = p1; c2 = p2; return; end
u = rand(size(p1));
beta = (u <= 0.5).*(2*u).^(1/(eta+1)) + (u > 0.5).*(1./(2*(1-u))).^(1/(eta+1));
c1 = 0.5*((1+beta).*p1 + (1-beta).*p2); c2 = 0.5*((1-beta).*p1 + (1+beta).*p2);
c1 = min(max(c1, lb), ub); c2 = min(max(c2, lb), ub);
end

function c = polimut(c, pm, eta, lb, ub)
% Polinom mutasyon (Deb & Goyal, 1996)
m = rand(size(c)) < pm; u = rand(size(c));
delta = (u < 0.5).*((2*u).^(1/(eta+1)) - 1) + (u >= 0.5).*(1 - (2*(1-u)).^(1/(eta+1)));
c(m) = c(m) + delta(m).*(ub(m) - lb(m));
c = min(max(c, lb), ub);
end

function val = getfield_def(s, ad, vars)
if isfield(s, ad), val = s.(ad); else, val = vars; end
end
