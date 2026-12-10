%% UUM 507E HW2, Task 3.1: the separation principle
% Shared files: hw2_setup, observer_gain, observer_loop, show_eigs.
% Output: part3_results/task_3_1.txt.

clear; close all; clc
here   = fileparts(mfilename('fullpath'));
addpath(here)   % shared helper functions live next to this script
outdir = fullfile(here, 'part3_results');
if ~exist(outdir, 'dir'), mkdir(outdir); end
logfile = fullfile(outdir, 'task_3_1.txt');
if exist(logfile, 'file'), delete(logfile); end
diary(logfile)

S  = hw2_setup();
A  = S.A;   B = S.B1;   C = S.C1;

fprintf('=== 3.1 The separation principle ===\n')

K1 = place(A, B, S.P0);            % controller, alpha = 1 (task 1.1)
K2 = place(A, B, 2*S.P0);          % controller, alpha = 2 (task 1.2)
L2 = observer_gain(A, C, 2*S.P0);  % observer,   beta = 2  (task 2.1)
L5 = observer_gain(A, C, 5*S.P0);  % observer,   beta = 5  (task 2.2)

%% Do: the 8x8 loop with K (alpha = 1) and L (beta = 2)
show_eigs('eig(A - B K), alpha = 1:', eig(A - B*K1))
show_eigs('eig(A - L C), beta = 2:',  eig(A - L2*C))
show_eigs('8x8 loop, K1 and L2:',     eig(observer_loop(A, A, B, C, K1, L2)))

%% Change: swap K, then swap L
fprintf('\nChange K to alpha = 2, keep L (beta = 2):\n')
show_eigs('8x8 loop, K2 and L2:', eig(observer_loop(A, A, B, C, K2, L2)))
fprintf('Restore K (alpha = 1), change L to beta = 5:\n')
show_eigs('8x8 loop, K1 and L5:', eig(observer_loop(A, A, B, C, K1, L5)))

%% Explain: the loop in (x, e) coordinates, e = x - xhat
% [x; e] = T [x; xhat] with T = [I 0; I -I], and T is its own inverse.
T = [eye(4) zeros(4); eye(4) -eye(4)];
Axe = T * observer_loop(A, A, B, C, K1, L2) / T;
fprintf('\n(x, e) coordinates, blocks of the 8x8 matrix:\n')
fprintf('  ||top-left    - (A - B K)|| = %.1e\n', norm(Axe(1:4, 1:4) - (A - B*K1)))
fprintf('  ||top-right   - B K      || = %.1e\n', norm(Axe(1:4, 5:8) - B*K1))
fprintf('  ||bottom-left            || = %.1e   (zero block)\n', norm(Axe(5:8, 1:4)))
fprintf('  ||bottom-right - (A - L C)|| = %.1e\n', norm(Axe(5:8, 5:8) - (A - L2*C)))

% The observer plus K as a controller from y to u: its own poles
fprintf('\nController from y to u, poles = eig(A - B K - L C), beta = 2:\n')
lam_ctrl = eig(A - B*K1 - L2*C);
show_eigs('eig(A - B K - L C):', lam_ctrl)
if all(real(lam_ctrl) < 0)
    fprintf('  The controller is stable on its own.\n')
else
    fprintf('  The controller is UNSTABLE on its own (largest real part %.4f).\n', max(real(lam_ctrl)))
end

diary off
