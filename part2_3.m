%% UUM 507E HW2, Task 2.3: what L cannot fix, and what a second sensor fixes
% Shared files: hw2_setup, cart_plant, observer_gain, run_observer,
%               sensor_noise, show_eigs.
% Output: part2_results/task_2_3.txt.

clear; close all; clc
here   = fileparts(mfilename('fullpath'));
addpath(here)   % shared helper functions live next to this script
outdir = fullfile(here, 'part2_results');
if ~exist(outdir, 'dir'), mkdir(outdir); end
logfile = fullfile(outdir, 'task_2_3.txt');
if exist(logfile, 'file'), delete(logfile); end
diary(logfile)

S  = hw2_setup();
A  = S.A;   B = S.B1;   t = S.t;
xhat0 = zeros(4, 1);

fprintf('=== 2.3 What L cannot fix, and what a second sensor fixes ===\n')

%% Do: sum sensor C_sum with two arbitrary gains
any_L = [ 1  2  3  4
         -2  0.5 1 -1 ]';
fprintf('C_sum: eigenvalues of A - L C_sum\n')
show_eigs('L = 0:', eig(A))
for j = 1:size(any_L, 2)
    show_eigs(sprintf('L = [%g %g %g %g]''', any_L(:, j)), eig(A - any_L(:, j)*S.Csum))
end
fprintf('Observability rank:  C1 = %d,  C_sum = %d,  C_diff = %d,  C12 = %d\n', ...
        rank(obsv(A, S.C1)), rank(obsv(A, S.Csum)), rank(obsv(A, S.Cdiff)), rank(obsv(A, S.C12)))
show_eigs('eig(A), k = -0.5 plant:', eig(cart_plant(-0.5, S.kc)))

%% Do: two sensors C12 at beta = 5, noise on both, against C1 at beta = 5
beta = 5;
L1  = observer_gain(A, S.C1,  beta*S.P0);
L12 = observer_gain(A, S.C12, beta*S.P0);
fprintf('\nC12 gain at beta = 5 (columns: sensor q1, sensor q2):\n')
disp(L12)
show_eigs('eig(A - L12 C12):', eig(A - L12*S.C12))

sensors = {'C1',  S.C1,  L1
           'C12', S.C12, L12};
fprintf('\n%-6s %4s %9s %10s %7s   %-38s\n', 'Sensor', 'beta', '||L||', 'err peak', 't_c', ...
        'noise RMS of e1 .. e4')
for i = 1:size(sensors, 1)
    [name, C, L] = sensors{i, :};
    clean = run_observer(A, B, C, L, S.x0, xhat0, t, [], []);
    noisy = run_observer(A, B, C, L, S.x0, xhat0, t, [], sensor_noise(S, size(C, 1)));
    fprintf('%-6s %4d %9.2f %10.3f %7.2f   [%.2e %.2e %.2e %.2e]\n', ...
            name, beta, norm(L), clean.err_peak, clean.tc, noisy.noise_rms)
end
fprintf('Check: ||L|| for C12 is a few tens, not about 2000\n')

diary off
