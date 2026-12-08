function f = ackley(X)
%ACKLEY Cok tepeli test fonksiyonu. Genel minimum f(0,...,0) = 0.
%   X: n x d matris (her satir bir nokta).
%   Onerilen arama araligi: [-5, 5]^d (klasik: [-32.768, 32.768]^d)
d = size(X, 2);
f = -20*exp(-0.2*sqrt(sum(X.^2, 2)/d)) - exp(sum(cos(2*pi*X), 2)/d) + 20 + exp(1);
end
