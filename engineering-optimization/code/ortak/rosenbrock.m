function f = rosenbrock(X)
%ROSENBROCK "Muz vadisi" test fonksiyonu. Genel minimum f(1,...,1) = 0.
%   X: n x d matris (her satir bir nokta). d >= 2.
%   Onerilen arama araligi: [-2, 2]^d
f = sum(100*(X(:,2:end) - X(:,1:end-1).^2).^2 + (1 - X(:,1:end-1)).^2, 2);
end
