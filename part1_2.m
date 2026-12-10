%% UUM 507E HW2, Task 1.2: faster poles cost force
% Shared files: hw2_setup, cart_plant, run_state_feedback.
% Output: part1_results/task_1_2.txt and task_1_2.png.

clear; close all; clc
here   = fileparts(mfilename('fullpath'));
addpath(here)   % shared helper functions live next to this script
outdir = fullfile(here, 'part1_results');
if ~exist(outdir, 'dir'), mkdir(outdir); end
logfile = fullfile(outdir, 'task_1_2.txt');
if exist(logfile, 'file'), delete(logfile); end
diary(logfile)

S  = hw2_setup();
A  = S.A;   B1 = S.B1;   t = S.t;

fprintf('=== 1.2 Faster poles cost force ===\n')

%% Do: place the poles at alpha*P0 and run the standard test
alphas = [0.5 1 2 4];
fprintf('%5s  %-40s %9s %10s %8s %11s %7s\n', ...
        'alpha', 'K', '||K||', 'peak (N)', 'at (s)', 'energy', 't_s')

f = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 900 600]);
for alpha = alphas
    Ka = place(A, B1, alpha*S.P0);
    R  = run_state_feedback(A, B1, Ka, S.x0, t);
    fprintf('%5.1f  [%8.3f %8.3f %8.3f %8.3f]  %9.3f %10.3f %8.2f %11.3f %7.2f\n', ...
            alpha, Ka, norm(Ka), R.peak, R.t_peak, R.energy, R.ts)

    subplot(2, 1, 1); plot(t, R.x(:, 1), 'LineWidth', 1.1); hold on
    subplot(2, 1, 2); semilogy(t, abs(R.u) + eps, 'LineWidth', 1.1); hold on
end
fprintf('Check: ||K|| = 53.2 at alpha = 2\n')

%% Figure: q1 and |u| for every alpha, first 20 s
subplot(2, 1, 1); xlim([0 20]); ylabel('q_1 (m)'); grid on
legend(compose('\\alpha = %g', alphas))
subplot(2, 1, 2); xlim([0 20]); ylim([1e-4 1e3]); ylabel('|u| (N)'); xlabel('Time (s)'); grid on
saveas(f, fullfile(outdir, 'task_1_2.png'))

%% Change 1: alpha = 4 with cart 2 displaced instead of cart 1
K4 = place(A, B1, 4*S.P0);
R1 = run_state_feedback(A, B1, K4, S.x0,         t);
R2 = run_state_feedback(A, B1, K4, [0; 1; 0; 0], t);
fprintf('\nalpha = 4%22s %10s %11s %7s\n', '', 'peak (N)', 'energy', 't_s')
fprintf('  cart 1 displaced, x(0) = (1,0,0,0) %9.3f %11.3f %7.2f\n', R1.peak, R1.energy, R1.ts)
fprintf('  cart 2 displaced, x(0) = (0,1,0,0) %9.3f %11.3f %7.2f\n', R2.peak, R2.energy, R2.ts)

%% Change 2: weak coupling kc = 0.05, alpha = 1 (no simulation needed)
A_weak = cart_plant(S.k, 0.05);
K_weak = place(A_weak, B1, S.P0);
K_nom  = place(A, B1, S.P0);
fprintf('\nalpha = 1%24s %-40s %9s %6s\n', '', 'K', '||K||', 'rank')
fprintf('  kc = 0.5  (nominal)              [%8.3f %8.3f %8.3f %8.3f]  %9.3f %6d\n', ...
        K_nom, norm(K_nom), rank(ctrb(A, B1)))
fprintf('  kc = 0.05 (weak coupling)        [%8.3f %8.3f %8.3f %8.3f]  %9.3f %6d\n', ...
        K_weak, norm(K_weak), rank(ctrb(A_weak, B1)))

diary off
