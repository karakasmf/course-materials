%% Hafta 4: Tahtada cozulen Simpleks problemlerinin linprog ile kontrolu
% linprog daima minimize eder: maksimizasyonda -c verilir, sonucun isareti geri cevrilir.
clear; clc;
o = optimoptions('linprog', 'Display', 'off');

fprintf('P1: '); [x, f, e] = linprog(-[5 4], [6 4; 1 2], [24; 6], [], [], [0 0], [], o); yaz(x, -f, e);
fprintf('P2: '); [x, f, e] = linprog(-[3 2 5], [1 2 1; 3 0 2; 1 4 0], [430; 460; 420], [], [], [0 0 0], [], o); yaz(x, -f, e);
fprintf('P3: '); [x, f, e] = linprog(-[3 2], [2 1; 2 3; 3 1], [18; 42; 24], [], [], [0 0], [], o); yaz(x, -f, e);
fprintf('P4: '); [x, f, e] = linprog([1 -3 2], [3 -1 2; -2 4 0; -4 3 8], [7; 12; 10], [], [], [0 0 0], [], o); yaz(x, f, e);
fprintf('P5: '); [x, f, e] = linprog([2 3], -[1 1; 1 2], -[4; 6], [], [], [0 0], [], o); yaz(x, f, e);
fprintf('P6: '); [x, f, e] = linprog([4 1], [-4 -3; 1 2], [-6; 4], [3 1], 3, [0 0], [], o); yaz(x, f, e);
fprintf('P7a (sinirsiz, exitflag -3): '); [~, ~, e] = linprog(-[2 1], [1 -1; 2 0], [10; 40], [], [], [0 0], [], o); fprintf('exitflag = %d\n', e);
fprintf('P7b (coklu optimum): '); [x, f, e] = linprog(-[2 4], [1 2; 1 1], [5; 4], [], [], [0 0], [], o); yaz(x, -f, e);
fprintf('P7c (dejenere): '); [x, f, e] = linprog(-[3 9], [1 4; 1 2], [8; 4], [], [], [0 0], [], o); yaz(x, -f, e);
fprintf('P7d (uygunsuz, exitflag -2): '); [~, ~, e] = linprog(-[3 2], [2 1; -3 -4], [2; -12], [], [], [0 0], [], o); fprintf('exitflag = %d\n', e);

function yaz(x, f, e)
fprintf('x* = %s, f* = %.4f, exitflag = %d\n', mat2str(round(x', 4)), f, e);
end
