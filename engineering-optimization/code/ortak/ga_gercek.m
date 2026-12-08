function [xbest, fbest, gecmis] = ga_gercek(f, lb, ub, ayar)
%GA_GERCEK Gercek (reel) kodlamali genetik algoritma - ogretim amacli, sifirdan.
%   [xbest, fbest, gecmis] = ga_gercek(f, lb, ub, ayar)
%   f   : amac fonksiyonu, satir vektor alir, skaler dondurur (minimize edilir)
%   ayar: struct, alanlar (varsayilan): Np (40), nesil (100), pc (0.8), pm (0.1),
%         elit (2), turnuva (3), alfa (0.5, BLX-alfa), sigma0 (0.1, arama araligina oranla)
%   gecmis: nesil basina en iyi f (1 x nesil) ve toplam degerlendirme sayisi
if nargin < 4, ayar = struct(); end
v = @(ad, vars) getfield_def(ayar, ad, vars);
Np = v('Np', 40); G = v('nesil', 100); pc = v('pc', 0.8); pm = v('pm', 0.1);
Ne = v('elit', 2); k = v('turnuva', 3); alfa = v('alfa', 0.5); sigma0 = v('sigma0', 0.1);
n = numel(lb); lb = lb(:)'; ub = ub(:)'; genislik = ub - lb;

X = lb + rand(Np, n).*genislik;                       % 1) baslangic nufusu
F = arrayfun(@(i) f(X(i,:)), 1:Np)';                   % 2) degerlendirme
gecmis.enIyi = zeros(1, G); gecmis.degerlendirme = Np;
for g = 1:G
    [F, idx] = sort(F); X = X(idx, :);
    gecmis.enIyi(g) = F(1);
    Y = X(1:Ne, :);                                    % 3) elitizm: en iyiler aynen gecer
    sigma = sigma0*(1 - 0.9*g/G).*genislik;             % mutasyon genligi nesille azalir (kesif -> somuru)
    while size(Y, 1) < Np
        % 4) secim: turnuva (k rastgele birey, en iyisi kazanir)
        e = turnuva(F, k); d = turnuva(F, k);
        % 5) caprazlama: BLX-alfa (kitap 3.116-3.118 ruhunda)
        if rand < pc
            u = rand(1, n); a = -alfa + (1 + 2*alfa)*u;
            c1 = a.*X(e,:) + (1 - a).*X(d,:);
            c2 = (1 - a).*X(e,:) + a.*X(d,:);
        else
            c1 = X(e,:); c2 = X(d,:);
        end
        % 6) mutasyon: Gauss, her gen pm olasilikla
        m = rand(1, n) < pm; c1(m) = c1(m) + sigma(m).*randn(1, nnz(m));
        m = rand(1, n) < pm; c2(m) = c2(m) + sigma(m).*randn(1, nnz(m));
        Y = [Y; min(max(c1, lb), ub); min(max(c2, lb), ub)]; %#ok<AGROW>
    end
    X = Y(1:Np, :);
    F = [F(1:Ne); arrayfun(@(i) f(X(i,:)), Ne+1:Np)'];  % elitler yeniden hesaplanmaz
    gecmis.degerlendirme = gecmis.degerlendirme + Np - Ne;
end
[fbest, i] = min(F); xbest = X(i, :);
end

function i = turnuva(F, k)
aday = randi(numel(F), 1, k);
[~, j] = min(F(aday)); i = aday(j);
end

function val = getfield_def(s, ad, vars)
if isfield(s, ad), val = s.(ad); else, val = vars; end
end
