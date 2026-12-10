%% UUM 507E HW2, Task 3.2: same eigenvalues, different response
% Shared files: hw2_setup, observer_gain, run_state_feedback,
%               run_observer_feedback, sensor_noise.
% Output: part3_results/task_3_2.txt, task_3_2_C1.png and task_3_2_C12.png.

clear; close all; clc
here   = fileparts(mfilename('fullpath'));
addpath(here)   % shared helper functions live next to this script
outdir = fullfile(here, 'part3_results');
if ~exist(outdir, 'dir'), mkdir(outdir); end
logfile = fullfile(outdir, 'task_3_2.txt');
if exist(logfile, 'file'), delete(logfile); end
diary(logfile)

S  = hw2_setup();
A  = S.A;   B = S.B1;   t = S.t;
K  = place(A, B, S.P0);           % alpha = 1 throughout
xhat0 = zeros(4, 1);
betas = [1 2 5];

fprintf('=== 3.2 Same eigenvalues, different response ===\n')

% State feedback baseline (task 1.1): all states measured, no observer
sf = run_state_feedback(A, B, K, S.x0, t);
sf.q1_max = max(abs(sf.x(:, 1)));

%% Do: sensor C1; Change: sensor C12
sensor_sets = {'C1', S.C1; 'C12', S.C12};
for s = 1:size(sensor_sets, 1)
    [name, C] = sensor_sets{s, :};
    n = sensor_noise(S, size(C, 1));

    fprintf('\nSensor %s\n', name)
    fprintf('%-26s %10s %10s %8s %14s\n', 'Case', 'peak |u|', 'max |q1|', 't_s', 'noise RMS u')
    fprintf('%-26s %10.3f %10.3f %8.2f %14s\n', 'State feedback', sf.peak, sf.q1_max, sf.ts, '-')

    f = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 900 650]);
    subplot(2, 1, 1); plot(t, sf.x(:, 1), 'k', 'LineWidth', 1.6); hold on
    subplot(2, 1, 2); plot(t, sf.u,      'k', 'LineWidth', 1.6); hold on

    for beta = betas
        L     = observer_gain(A, C, beta*S.P0);
        clean = run_observer_feedback(A, A, B, C, K, L, S.x0, xhat0, t, []);
        noisy = run_observer_feedback(A, A, B, C, K, L, S.x0, xhat0, t, n);
        fprintf('%-26s %10.3f %10.3f %8.2f %14.4f\n', sprintf('Observer, beta = %d', beta), ...
                clean.peak, clean.q1_max, clean.ts, noisy.u_rms)

        subplot(2, 1, 1); plot(t, clean.x(:, 1), 'LineWidth', 1.1)
        subplot(2, 1, 2); plot(t, clean.u,      'LineWidth', 1.1)
    end
    if strcmp(name, 'C1'), fprintf('Check: t_s about 11.9 s at beta = 2\n'), end

    subplot(2, 1, 1); xlim([0 10]); grid on; ylabel('q_1 (m)')
    title(sprintf('Sensor %s', name))
    legend(['State feedback', compose('Observer, \\beta = %d', betas)])
    subplot(2, 1, 2); xlim([0 10]); grid on; ylabel('u (N)'); xlabel('Time (s)')
    saveas(f, fullfile(outdir, sprintf('task_3_2_%s.png', name)))
end

diary off
