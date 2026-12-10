%% UUM 507E HW2, Task 2.1: a model copy against an observer
% Shared files: hw2_setup, cart_plant, observer_gain, run_observer, show_eigs.
% Output: part2_results/task_2_1.txt and task_2_1.png.

clear; close all; clc
here   = fileparts(mfilename('fullpath'));
addpath(here)   % shared helper functions live next to this script
outdir = fullfile(here, 'part2_results');
if ~exist(outdir, 'dir'), mkdir(outdir); end
logfile = fullfile(outdir, 'task_2_1.txt');
if exist(logfile, 'file'), delete(logfile); end
diary(logfile)

S  = hw2_setup();
A  = S.A;   B = S.B1;   C = S.C1;   t = S.t;
xhat0 = zeros(4, 1);

fprintf('=== 2.1 A model copy against an observer ===\n')

%% Do: observer gain for sensor C1, poles at 2*P0
L = observer_gain(A, C, 2*S.P0);
fprintf('L = [%.4f  %.4f  %.4f  %.4f]''\n', L)
fprintf('||L|| = %.4f   (check 53.1),   L(1) = %.4f   (check 6.428)\n', norm(L), L(1))
show_eigs('eig(A - L C):', eig(A - L*C))
show_eigs('eig(A), the L = 0 copy:', eig(A))

%% Do: L = 0 against the designed L, plant in open loop (u = 0)
copy = run_observer(A, B, C, zeros(4, 1), S.x0, xhat0, t, [], []);
obs  = run_observer(A, B, C, L,           S.x0, xhat0, t, [], []);

fprintf('\n%-20s %12s %10s\n', 'Observer', 'error peak', 't_c (s)')
fprintf('%-20s %12.4f %10.2f\n', 'L = 0 (model copy)', copy.err_peak, copy.tc)
fprintf('%-20s %12.4f %10.2f\n', 'L at 2 P0',          obs.err_peak,  obs.tc)

%% Change: drive plant and observer with the same input u = sin t
obs_sin = run_observer(A, B, C, L, S.x0, xhat0, t, sin(t), []);
fprintf('\nu = sin t:  error peak = %.4f, t_c = %.2f s\n', obs_sin.err_peak, obs_sin.tc)
fprintf('max |e(sin t) - e(u = 0)| = %.2e\n', max(abs(obs_sin.e - obs.e), [], 'all'))
fprintf('max |x(sin t) - x(u = 0)| = %.4f   (the plant itself does move differently)\n', ...
        max(abs(obs_sin.x - obs.x), [], 'all'))

% For explanation: the k = -0.5 plant of task 1.3
show_eigs('eig(A), k = -0.5 plant:', eig(cart_plant(-0.5, S.kc)))

%% Figure: the four error components, L = 0, designed L, and designed L with sin t
f = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 1000 750]);
names = {'e_1 (q_1)', 'e_2 (q_2)', 'e_3 (q_1 dot)', 'e_4 (q_2 dot)'};
for i = 1:4
    subplot(4, 1, i); hold on; grid on
    plot(t, copy.e(:, i), 'LineWidth', 1.1)
    plot(t, obs.e(:, i), 'LineWidth', 1.1)
    plot(t, obs_sin.e(:, i), ':', 'LineWidth', 1.6)
    ylabel(names{i})
end
xlabel('Time (s)')
subplot(4, 1, 1); legend('L = 0 (model copy)', 'L at 2P_0', 'L at 2P_0, u = sin t')
saveas(f, fullfile(outdir, 'task_2_1.png'))

diary off
