function hafta05_gradyan_newton_ornek()
%% Hafta 5 - Ornek 2: Rosenbrock uzerinde gradyan inisi ve Newton (sifirdan, Armijo geri izlemeli)
sekilKlasoru = fullfile(fileparts(mfilename('fullpath')), '..', 'sekiller');
if ~exist(sekilKlasoru, 'dir'), mkdir(sekilKlasoru); end
x0 = [-1.2; 1]; xstar = [1; 1]; tol = 1e-6;
[xg, Pg, ng] = gradyan_inisi(x0, tol, 20000);
[xn, Pn, nn] = newton(x0, tol, 200);
opts = optimoptions('fminunc', 'Algorithm', 'trust-region', 'Display', 'off', ...
    'OptimalityTolerance', 1e-8, 'SpecifyObjectiveGradient', true, 'HessianFcn', 'objective');
[xf, ~, ~, out] = fminunc(@(x) fgh(x), x0, opts);

fprintf('Rosenbrock, x0 = (-1.2, 1), durdurma ||grad|| < %g\n', tol);
fprintf('%-28s %10s %12s %14s\n', 'Yontem', 'Iterasyon', 'f(x) cagri', '||x - x*||');
fprintf('%-28s %10d %12d %14.2e\n', 'Gradyan inisi (Armijo)', ng.iter, ng.feval, norm(xg - xstar));
fprintf('%-28s %10d %12d %14.2e\n', 'Newton (Armijo, PD duzeltme)', nn.iter, nn.feval, norm(xn - xstar));
fprintf('%-28s %10d %12d %14.2e\n', 'fminunc trust-region', out.iterations, out.funcCount, norm(xf - xstar));

[X1, X2] = meshgrid(linspace(-2, 2, 300), linspace(-1, 3, 300));
F = 100*(X2 - X1.^2).^2 + (1 - X1).^2;
fig = figure('Visible', 'on', 'Position', [50 50 900 420]);
yollar = {Pg, Pn}; adlar = {sprintf('Gradyan inisi (%d it.)', ng.iter), sprintf('Newton (%d it.)', nn.iter)};
for k = 1:2
    subplot(1, 2, k);
    contour(X1, X2, F, logspace(-1, 3.5, 25)); hold on; axis equal tight;
    P = yollar{k};
    plot(P(1,:), P(2,:), 'r.-', 'LineWidth', 1, 'MarkerSize', 6);
    plot(1, 1, 'gp', 'MarkerFaceColor', 'g', 'MarkerSize', 12);
    plot(x0(1), x0(2), 'ks', 'MarkerFaceColor', 'y');
    title(adlar{k}); xlabel('x_1'); ylabel('x_2');
end
exportgraphics(fig, fullfile(sekilKlasoru, 'hafta05_rosenbrock_yollar.png'), 'Resolution', 140);

fig = figure('Visible', 'on', 'Position', [100 100 760 420]);
semilogy(0:size(Pn,2)-1, vecnorm(Pn - xstar), 'o-', 'LineWidth', 1.4); hold on; grid on;
semilogy(0:min(60, size(Pg,2)-1), vecnorm(Pg(:, 1:min(61, end)) - xstar), '.-', 'LineWidth', 1.2);
xlim([0 60]); ylim([1e-10 10]); xlabel('iterasyon k'); ylabel('||x_k - x^*||');
legend('Newton', 'Gradyan inisi', 'Location', 'southwest');
title('Yakinsama: Newton ikinci dereceden, gradyan inisi dogrusal');
exportgraphics(fig, fullfile(sekilKlasoru, 'hafta05_yakinsama.png'), 'Resolution', 140);
end

function [f, g, H] = fgh(x)
f = 100*(x(2) - x(1)^2)^2 + (1 - x(1))^2;
g = [-400*x(1)*(x(2) - x(1)^2) - 2*(1 - x(1)); 200*(x(2) - x(1)^2)];
H = [1200*x(1)^2 - 400*x(2) + 2, -400*x(1); -400*x(1), 200];
end

function [alpha, ne] = armijo(x, f0, g, d, alpha)
c1 = 1e-4; ne = 0;
while true
    fnew = fgh(x + alpha*d); ne = ne + 1;
    if fnew <= f0 + c1*alpha*(g'*d) || alpha < 1e-12, break; end
    alpha = alpha / 2;
end
end

function [x, P, info] = gradyan_inisi(x, tol, maxit)
P = x; feval = 0; alpha = 1;
for k = 1:maxit
    [f, g] = fgh(x); feval = feval + 1;
    if norm(g) < tol, break; end
    d = -g;
    [alpha, ne] = armijo(x, f, g, d, min(1, 4*alpha)); feval = feval + ne;
    x = x + alpha*d; P(:, end+1) = x; %#ok<AGROW>
end
info.iter = k - 1; info.feval = feval;
end

function [x, P, info] = newton(x, tol, maxit)
P = x; feval = 0;
for k = 1:maxit
    [f, g, H] = fgh(x); feval = feval + 1;
    if norm(g) < tol, break; end
    tau = 0;
    while true                                   % H + tau*I pozitif tanimli olana kadar
        [R, p] = chol(H + tau*eye(2));
        if p == 0, break; end
        tau = max(2*tau, 1e-3);
    end
    d = -(R \ (R' \ g));
    [alpha, ne] = armijo(x, f, g, d, 1); feval = feval + ne;
    x = x + alpha*d; P(:, end+1) = x; %#ok<AGROW>
end
info.iter = k - 1; info.feval = feval;
end
