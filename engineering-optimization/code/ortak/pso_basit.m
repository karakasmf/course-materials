function [gbest, fgbest, gecmis] = pso_basit(f, lb, ub, ayar)
%PSO_BASIT Parcacik suru optimizasyonu - ogretim amacli, sifirdan.
%   [gbest, fgbest, gecmis] = pso_basit(f, lb, ub, ayar)
%   ayar alanlari (varsayilan): Np (30), iter (100), w (0.7298 sabit; 'lineer' -> 0.9->0.4),
%     c1 (1.4962), c2 (1.4962), vmax (0.2, arama araligina oranla), kayit (false: suru anlik goruntuleri)
%   Varsayilan katsayilar Clerc-Kennedy daralma katsayisina (chi = 0.7298, c = 2.05) esdegerdir.
if nargin < 4, ayar = struct(); end
g = @(ad, vars) getfield_def(ayar, ad, vars);
Np = g('Np', 30); T = g('iter', 100); w0 = g('w', 0.7298); c1 = g('c1', 1.4962); c2 = g('c2', 1.4962);
vmaxOran = g('vmax', 0.2); kayit = g('kayit', false);
n = numel(lb); lb = lb(:)'; ub = ub(:)'; L = ub - lb; vmax = vmaxOran*L;

X = lb + rand(Np, n).*L;                        % konumlar
V = (rand(Np, n) - 0.5).*L*0.1;                 % hizlar (kucuk)
F = arrayfun(@(i) f(X(i,:)), 1:Np)';
P = X; Fp = F;                                  % kisisel en iyiler (pbest)
[fgbest, ig] = min(Fp); gbest = P(ig, :);       % kuresel en iyi (gbest)
gecmis.enIyi = zeros(1, T); gecmis.suru = {}; gecmis.degerlendirme = Np;
for t = 1:T
    if ischar(w0), w = 0.9 - 0.5*(t-1)/(T-1); else, w = w0; end     % lineer azalan atalet
    r1 = rand(Np, n); r2 = rand(Np, n);
    V = w*V + c1*r1.*(P - X) + c2*r2.*(gbest - X);                  % hiz guncelleme
    V = max(min(V, vmax), -vmax);                                    % hiz sinirlama
    X = X + V;                                                       % konum guncelleme
    disari = X < lb | X > ub;                                        % sinir: yansit ve hizi sifirla
    X = max(min(X, ub), lb); V(disari) = 0;
    F = arrayfun(@(i) f(X(i,:)), 1:Np)';
    iyi = F < Fp; P(iyi, :) = X(iyi, :); Fp(iyi) = F(iyi);           % pbest guncelle
    [fmin, im] = min(Fp);
    if fmin < fgbest, fgbest = fmin; gbest = P(im, :); end           % gbest guncelle
    gecmis.enIyi(t) = fgbest; gecmis.degerlendirme = gecmis.degerlendirme + Np;
    if kayit, gecmis.suru{end+1} = X; end
end
end

function val = getfield_def(s, ad, vars)
if isfield(s, ad), val = s.(ad); else, val = vars; end
end
