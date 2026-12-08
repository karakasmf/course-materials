function f = zdt(x, tip)
%ZDT ZDT1 (disbukey cephe) ve ZDT2 (disbukey olmayan cephe) test problemleri, x in [0,1]^n.
%   Gercek Pareto cephesi: g = 1 -> ZDT1: f2 = 1 - sqrt(f1);  ZDT2: f2 = 1 - f1^2
n = numel(x); f1 = x(1); g = 1 + 9*sum(x(2:end))/(n-1);
if tip == 1, f2 = g*(1 - sqrt(f1/g)); else, f2 = g*(1 - (f1/g)^2); end
f = [f1 f2];
end
