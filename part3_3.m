%% UUM 507E HW2, Task 3.3: when the model is wrong
% Shared files: hw2_setup, cart_plant, observer_gain, observer_loop,
%               run_observer_feedback.
% Output: part3_results/task_3_3.txt and task_3_3.png.

clear; close all; clc
here   = fileparts(mfilename('fullpath'));
addpath(here)   % shared helper functions live next to this script
outdir = fullfile(here, 'part3_results');
if ~exist(outdir, 'dir'), mkdir(outdir); end
logfile = fullfile(outdir, 'task_3_3.txt');
if exist(logfile, 'file'), delete(logfile); end
diary(logfile)

S  = hw2_setup();
A  = S.A;   B = S.B1;
K  = place(A, B, S.P0);                 % designed for k = 1
A_plant = cart_plant(0.8, S.kc);        % real wall springs 20 % softer
betas = [1 2 5];

fprintf('=== 3.3 When the model is wrong ===\n')
fprintf('A_plant - A is nonzero only in the spring entries: ||A_plant - A|| = %.2f\n', ...
        norm(A_plant - A))

%% Do: largest real part of the closed-loop eigenvalues, real plant k = 0.8
fprintf('\n%-24s %18s %18s\n', 'Case', 'max Re, k = 1', 'max Re, k = 0.8')
fprintf('%-24s %18.4f %18.4f\n', 'State feedback', ...
        max(real(eig(A - B*K))), max(real(eig(A_plant - B*K))))
fprintf('Check: -0.42 for state feedback\n')

for sensor = {'C1', 'C12'}
    C = S.(sensor{1});
    for beta = betas
        L = observer_gain(A, C, beta*S.P0);
        nominal = max(real(eig(observer_loop(A,       A, B, C, K, L))));
        wrong   = max(real(eig(observer_loop(A_plant, A, B, C, K, L))));
        fprintf('%-24s %18.4f %18.4f%s\n', sprintf('Observer %s, beta = %d', sensor{1}, beta), ...
                nominal, wrong, repmat('   UNSTABLE', 1, wrong >= 0))
    end
end

%% Do: simulate C1, beta = 5, perfect initial estimate, 30 s
t30 = (0:S.dt:30)';
L5  = observer_gain(A, S.C1, 5*S.P0);
real_plant  = run_observer_feedback(A_plant, A, B, S.C1, K, L5, S.x0, S.x0, t30, []);
model_plant = run_observer_feedback(A,       A, B, S.C1, K, L5, S.x0, S.x0, t30, []);
e_real = real_plant.x - real_plant.xhat;
fprintf('\nC1, beta = 5, xhat(0) = x(0):\n')
fprintf('  plant = model (k = 1):  max |e| = %.2e,  max |q1| = %.3f,  |q1(30)| = %.2e\n', ...
        max(vecnorm(model_plant.x - model_plant.xhat, 2, 2)), model_plant.q1_max, abs(model_plant.x(end, 1)))
fprintf('  real plant (k = 0.8):   max |e| = %.2e,  max |q1| = %.3e,  |q1(30)| = %.3e\n', ...
        max(vecnorm(e_real, 2, 2)), real_plant.q1_max, abs(real_plant.x(end, 1)))

%% Figure: q1 for the real plant and for the nominal plant
f = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 900 600]);
subplot(2, 1, 1)
plot(t30, model_plant.x(:, 1), 'LineWidth', 1.1); hold on
plot(t30, real_plant.x(:, 1),  'LineWidth', 1.1); grid on
ylabel('q_1 (m)'); legend('Plant = model (k = 1)', 'Real plant (k = 0.8)')
title('Observer feedback, C_1, \beta = 5, estimate starts at x(0)')
subplot(2, 1, 2)
semilogy(t30, abs(real_plant.x(:, 1)) + eps, 'LineWidth', 1.1); grid on
ylabel('|q_1| (m), real plant'); xlabel('Time (s)')
saveas(f, fullfile(outdir, 'task_3_3.png'))

diary off
