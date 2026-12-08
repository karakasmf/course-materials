function f = rastrigin(X)
%RASTRIGIN Cok tepeli test fonksiyonu. Genel minimum f(0,...,0) = 0.
%   X: n x d matris (her satir bir nokta) veya 1 x d vektor.
%   Onerilen arama araligi: [-5.12, 5.12]^d
d = size(X, 2);
f = 10*d + sum(X.^2 - 10*cos(2*pi*X), 2);
end
