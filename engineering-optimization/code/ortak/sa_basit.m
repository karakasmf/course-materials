function [xbest, fbest, gecmis] = sa_basit(f, lb, ub, ayar)
%SA_BASIT Benzetimli tavlama - ogretim amacli.
%   ayar alanlari (varsayilan): T0 (1, baslangic sicakligi; 'oto' -> ilk 50 rastgele farkin ort.),
%     alfa (0.95, geometrik sogutma), Lk (20, her sicaklikta deneme), Tmin (1e-4),
%     sigma (0.1, adim genligi arama araligina oranla; sicaklikla kucuklur)
if nargin < 4, ayar = struct(); end
g = @(ad, vars) getfield_def(ayar, ad, vars);
T0 = g('T0', 1); alfa = g('alfa', 0.95); Lk = g('Lk', 20); Tmin = g('Tmin', 1e-4); sigma0 = g('sigma', 0.1);
n = numel(lb); lb = lb(:)'; ub = ub(:)'; L = ub - lb;

x = lb + rand(1, n).*L; fx = f(x); xbest = x; fbest = fx;
if ischar(T0)                                   % otomatik T0: ortalama kotulesmenin ~ -1/ln(0.8) kati
    d = zeros(1, 50);
    for k = 1:50, y = min(max(x + sigma0*L.*randn(1,n), lb), ub); d(k) = abs(f(y) - fx); end
    T0 = mean(d) / (-log(0.8));
end
T = T0; Tmin = Tmin*T0;                          % Tmin, T0'a gore goreli: adim sayisi = log(Tmin)/log(alfa)
gecmis.T = []; gecmis.f = []; gecmis.enIyi = []; gecmis.kabul = []; gecmis.degerlendirme = 1 + 50*ischar(g('T0',1));
gecmis.yol = x;
while T > Tmin
    kabulSayisi = 0;
    for k = 1:Lk
        sigma = sigma0*L*max(sqrt(T/T0), 0.05);  % sogudukca adim kuculur (yumusak)
        y = min(max(x + sigma.*randn(1, n), lb), ub); fy = f(y);
        dF = fy - fx;
        if dF <= 0 || rand < exp(-dF/T)            % Metropolis kabulu
            x = y; fx = fy; kabulSayisi = kabulSayisi + 1;
            if fx < fbest, fbest = fx; xbest = x; end
        end
        gecmis.yol(end+1, :) = x; %#ok<AGROW>
    end
    gecmis.degerlendirme = gecmis.degerlendirme + Lk;
    gecmis.T(end+1) = T; gecmis.f(end+1) = fx; gecmis.enIyi(end+1) = fbest; gecmis.kabul(end+1) = kabulSayisi/Lk;
    T = alfa*T;                                   % geometrik sogutma
end
end

function val = getfield_def(s, ad, vars)
if isfield(s, ad), val = s.(ad); else, val = vars; end
end
