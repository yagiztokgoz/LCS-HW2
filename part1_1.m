%% UUM 507E HW2, Task 1.1: a first design
% Shared files: hw2_setup, run_state_feedback, show_eigs.
% Output: part1_results/task_1_1.txt and task_1_1.png.

clear; close all; clc
here   = fileparts(mfilename('fullpath'));
addpath(here)   % shared helper functions live next to this script
outdir = fullfile(here, 'part1_results');
if ~exist(outdir, 'dir'), mkdir(outdir); end
logfile = fullfile(outdir, 'task_1_1.txt');
if exist(logfile, 'file'), delete(logfile); end
diary(logfile)

S  = hw2_setup();
A  = S.A;   B1 = S.B1;   t = S.t;

fprintf('=== 1.1 A first design ===\n')

%% Do: place the poles at P0
K = place(A, B1, S.P0);
fprintf('K = [%.4f  %.4f  %.4f  %.4f]\n', K)
fprintf('||K|| = %.4f   (check 7.68),   k3 = %.4f   (check 3.014)\n', norm(K), K(3))
show_eigs('eig(A - B1 K):', eig(A - B1*K))

%% Change: keep only the cart-1 entries, a PD controller on cart 1
Kpd = [K(1) 0 K(3) 0];
[Vpd, Dpd] = eig(A - B1*Kpd);
lam_pd = diag(Dpd);
show_eigs('eig(A - B1 Kpd):', lam_pd)
show_eigs('zeros of u -> q1:', tzero(ss(A, B1, S.C1, 0)))

% Shape of the lightly damped PD mode, scaled so that q2 = 1
[~, islow] = max(real(lam_pd));
v = Vpd(:, islow) / Vpd(2, islow);
fprintf('Lightly damped PD mode: |q1/q2| = %.4f, angle = %.1f deg\n', ...
        abs(v(1)), rad2deg(angle(v(1))))

%% Standard test
open_loop = run_state_feedback(A, B1, zeros(1, 4), S.x0, t);
full_sf   = run_state_feedback(A, B1, K,           S.x0, t);
pd_only   = run_state_feedback(A, B1, Kpd,         S.x0, t);

fprintf('\n%-22s %10s %14s\n', 'Loop', 't_s (s)', 'peak |u| (N)')
cases = {'Open loop', open_loop; 'Full state feedback', full_sf; 'PD on cart 1', pd_only};
for i = 1:size(cases, 1)
    fprintf('%-22s %10.2f %14.4f\n', cases{i, 1}, cases{i, 2}.ts, cases{i, 2}.peak)
end

%% Figure: q1, q2 and u for the three loops
f = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 900 750]);
labels = {'q_1 (m)', 'q_2 (m)', 'u (N)'};
for p = 1:3
    subplot(3, 1, p); hold on; grid on
    if p < 3
        plot(t, open_loop.x(:, p), t, full_sf.x(:, p), 'LineWidth', 1.1)
        plot(t, pd_only.x(:, p), '--', 'LineWidth', 1.1)
    else
        plot(t, open_loop.u, t, full_sf.u, 'LineWidth', 1.1)
        plot(t, pd_only.u, '--', 'LineWidth', 1.1)
        xlabel('Time (s)')
    end
    ylabel(labels{p})
end
subplot(3, 1, 1); legend('Open loop', 'State feedback', 'PD on cart 1')
saveas(f, fullfile(outdir, 'task_1_1.png'))

diary off
