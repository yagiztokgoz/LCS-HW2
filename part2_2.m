%% UUM 507E HW2, Task 2.2: a fast observer amplifies noise
% Shared files: hw2_setup, observer_gain, run_observer, sensor_noise.
% Output: part2_results/task_2_2.txt and task_2_2.png.

clear; close all; clc
here   = fileparts(mfilename('fullpath'));
addpath(here)   % shared helper functions live next to this script
outdir = fullfile(here, 'part2_results');
if ~exist(outdir, 'dir'), mkdir(outdir); end
logfile = fullfile(outdir, 'task_2_2.txt');
if exist(logfile, 'file'), delete(logfile); end
diary(logfile)

S  = hw2_setup();
A  = S.A;   B = S.B1;   C = S.C1;   t = S.t;
xhat0 = zeros(4, 1);
n = sensor_noise(S, 1);

fprintf('=== 2.2 A fast observer amplifies noise ===\n')

%% Do: beta = 1, 2, 5 with sensor C1, without and with noise
betas = [1 2 5];
fprintf('%4s  %-44s %9s %10s %7s   %-38s\n', 'beta', 'L', '||L||', 'err peak', 't_c', ...
        'noise RMS of e1 .. e4')

f = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 1000 700]);
for beta = betas
    L     = observer_gain(A, C, beta*S.P0);
    clean = run_observer(A, B, C, L, S.x0, xhat0, t, [], []);
    noisy = run_observer(A, B, C, L, S.x0, xhat0, t, [], n);
    fprintf('%4d  [%9.3f %9.3f %9.3f %9.3f]  %9.2f %10.3f %7.2f   [%.2e %.2e %.2e %.2e]\n', ...
            beta, L, norm(L), clean.err_peak, clean.tc, noisy.noise_rms)

    subplot(2, 1, 1); semilogy(t, vecnorm(clean.e, 2, 2), 'LineWidth', 1.1); hold on
    subplot(2, 1, 2); plot(t, noisy.e(:, 2), 'LineWidth', 0.8); hold on
end
fprintf('Check: ||L|| = 7.3, 53, 2160\n')

%% Figure: error norm without noise, and the cart-2 estimate error with noise
subplot(2, 1, 1); xlim([0 20]); ylim([1e-4 1e3]); grid on
ylabel('||e(t)||, no noise'); legend(compose('\\beta = %d', betas))
subplot(2, 1, 2); xlim([30 60]); grid on
ylabel('e_2 = q_2 - q_2 hat (m), noise'); xlabel('Time (s)')
saveas(f, fullfile(outdir, 'task_2_2.png'))

diary off
