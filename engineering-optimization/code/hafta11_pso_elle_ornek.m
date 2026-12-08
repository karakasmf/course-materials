%% Hafta 11 - Ornek 1: PSO elle - 3 parcacik, 2 iterasyon, f = x1^2 + x2^2
clear; clc;
f = @(x) sum(x.^2, 2);
w = 0.7; c1 = 1.5; c2 = 1.5;
X = [ 3  2;  -2  4;   1 -3];          % baslangic konumlari
V = [ 0  0;   0  0;   0  0];          % baslangic hizlari
% Onceden belirlenmis "rastgele" sayilar (tahtada ayni sonuc icin)
R1 = cat(3, [0.2 0.7; 0.5 0.1; 0.9 0.4], [0.3 0.6; 0.8 0.2; 0.1 0.5]);
R2 = cat(3, [0.6 0.3; 0.4 0.9; 0.2 0.8], [0.7 0.1; 0.3 0.6; 0.9 0.4]);

F = f(X); P = X; Fp = F; [fg, ig] = min(Fp); G = P(ig, :);
fprintf('t = 0: konumlar ve f:\n'); disp([X F]);
fprintf('pbest = konumlar; gbest = parcacik %d: (%g, %g), f = %g\n\n', ig, G, fg);
for t = 1:2
    fprintf('--- Iterasyon %d (w = %.1f, c1 = c2 = %.1f) ---\n', t, w, c1);
    for i = 1:3
        v_new = w*V(i,:) + c1*R1(i,:,t).*(P(i,:) - X(i,:)) + c2*R2(i,:,t).*(G - X(i,:));
        fprintf('Parcacik %d: v = %.1f*(%g,%g) + %.1f*(%.1f,%.1f).*((%g,%g)-(%g,%g)) + %.1f*(%.1f,%.1f).*((%g,%g)-(%g,%g)) = (%.3f, %.3f)\n', ...
            i, w, V(i,:), c1, R1(i,:,t), P(i,:), X(i,:), c2, R2(i,:,t), G, X(i,:), v_new);
        V(i,:) = v_new; X(i,:) = X(i,:) + V(i,:);
        fprintf('            x = (%.3f, %.3f), f = %.3f', X(i,:), f(X(i,:)));
        if f(X(i,:)) < Fp(i), P(i,:) = X(i,:); Fp(i) = f(X(i,:)); fprintf('  -> pbest guncellendi'); end
        fprintf('\n');
    end
    [fg, ig] = min(Fp); G = P(ig, :);
    fprintf('gbest = parcacik %d: (%.3f, %.3f), f = %.3f\n\n', ig, G, fg);
end
fprintf('Not: gbest''in kendisi icin pbest = gbest = konum oldugundan yalnizca atalet terimi kalir;\n');
fprintf('     diger parcaciklar gbest''e dogru cekilir ama rastgele katsayilar onu asip gecmelerine izin verir (kesif).\n');
