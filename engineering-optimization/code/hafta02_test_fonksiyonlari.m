%% Hafta 2 - Ornek 1: Tek tepeli / cok tepeli test fonksiyonlari
% Sphere (disbukey), Rosenbrock (disbukey degil, tek minimum), Rastrigin ve
% Ackley (cok tepeli). Yuzeyler ve es yukselti egrileri.
clear; clc;
buradaki = fileparts(mfilename('fullpath'));
addpath(fullfile(buradaki, 'ortak'));
sekilKlasoru = fullfile(buradaki, '..', 'sekiller');
if ~exist(sekilKlasoru, 'dir'), mkdir(sekilKlasoru); end

fonk = {@sphere_fn, @rosenbrock, @rastrigin, @ackley};
adlar = {'Sphere: f = x_1^2 + x_2^2', 'Rosenbrock: 100(x_2 - x_1^2)^2 + (1-x_1)^2', ...
         'Rastrigin', 'Ackley'};
aralik = {[-3 3], [-2 2], [-5.12 5.12], [-5 5]};

fig = figure('Visible', 'on', 'Position', [50 50 1100 800]);
for k = 1:4
    [X1, X2] = meshgrid(linspace(aralik{k}(1), aralik{k}(2), 200));
    F = reshape(fonk{k}([X1(:) X2(:)]), size(X1));
    subplot(2, 4, k);
    surf(X1, X2, F, 'EdgeColor', 'none'); view(-40, 35); title(adlar{k}, 'FontSize', 9);
    xlabel('x_1'); ylabel('x_2');
    subplot(2, 4, 4 + k);
    contour(X1, X2, F, 25); axis equal tight; xlabel('x_1'); ylabel('x_2');
    fprintf('%-12s: izgara uzerindeki en kucuk deger = %.4f\n', func2str(fonk{k}), min(F(:)));
end
exportgraphics(fig, fullfile(sekilKlasoru, 'hafta02_test_fonksiyonlari.png'), 'Resolution', 130);
