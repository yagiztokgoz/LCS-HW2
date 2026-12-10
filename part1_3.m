%% UUM 507E HW2, Task 1.3: what K cannot move
% Shared files: hw2_setup, cart_plant, show_eigs.
% Output: part1_results/task_1_3.txt.

clear; close all; clc
here   = fileparts(mfilename('fullpath'));
addpath(here)   % shared helper functions live next to this script
outdir = fullfile(here, 'part1_results');
if ~exist(outdir, 'dir'), mkdir(outdir); end
logfile = fullfile(outdir, 'task_1_3.txt');
if exist(logfile, 'file'), delete(logfile); end
diary(logfile)

S  = hw2_setup();
A  = S.A;   B2 = S.B2;   B3 = S.B3;

fprintf('=== 1.3 What K cannot move ===\n')

% Three arbitrary gains, reused for B2 and B3
any_gains = [ 0 0 0   0
              1 2 3   4
             -2 1 0.5 -1];

%% Do: equal forces on both carts (B2)
fprintf('B2, k = 1: eigenvalues of A - B2 K\n')
for i = 1:size(any_gains, 1)
    show_eigs(sprintf('K = [%g %g %g %g]', any_gains(i, :)), eig(A - B2*any_gains(i, :)))
end

fprintf('place(A, B2, P0):\n')
try
    K_b2 = place(A, B2, S.P0);
    show_eigs('returned K gives', eig(A - B2*K_b2))
catch err
    fprintf('  place failed: %s\n', err.message)
end

%% Change: negative wall springs, in-phase mode unstable
A_neg = cart_plant(-0.5, S.kc);
fprintf('\n')
show_eigs('open loop, k = -0.5:', eig(A_neg))
fprintf('Controllability rank, k = -0.5:  B1 = %d,  B2 = %d,  B3 = %d\n', ...
        rank(ctrb(A_neg, S.B1)), rank(ctrb(A_neg, B2)), rank(ctrb(A_neg, B3)))

% B2 hand design: s'' + (b + 2 kappa2) s' + (k + 2 kappa1) s = 0,
% matched to s^2 + 2 s + 2 (poles -1 +/- j)
kappa1 = (2 - (-0.5)) / 2;
kappa2 = (2 - S.b) / 2;
K_hand = [kappa1 kappa1 kappa2 kappa2];
fprintf('Hand design: kappa1 = %.4f, kappa2 = %.4f\n', kappa1, kappa2)
show_eigs('eig(A - B2 K_hand):', eig(A_neg - B2*K_hand))

fprintf('B3, k = -0.5: eigenvalues of A - B3 K\n')
for i = 1:size(any_gains, 1)
    show_eigs(sprintf('K = [%g %g %g %g]', any_gains(i, :)), eig(A_neg - B3*any_gains(i, :)))
end

diary off
