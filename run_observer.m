function R = run_observer(A, B, C, L, x0, xhat0, t, u, n)
%RUN_OBSERVER  Simulate the plant and the observer side by side and measure e.
%   Plant:     xdot    = A x + B u,        measured y = C x + n
%   Observer:  xhatdot = A xhat + B u + L (y - C xhat)
%
%   d/dt [x; xhat] = [A 0; L*C A-L*C] [x; xhat] + [B 0; B L] [u; n]
%
%   u and n hold one row per time step; pass [] for zero.
%   R.x, R.xhat, R.e   states and error e = x - xhat
%   R.err_peak         largest ||e(t)||
%   R.tc               convergence time: last t with ||e|| > 0.02
%   R.noise_rms        RMS of each component of e over 30-60 s
N = size(A, 1);
p = size(C, 1);
if isempty(u), u = zeros(numel(t), size(B, 2)); end
if isempty(n), n = zeros(numel(t), p);          end

Aaug = [A        zeros(N)
        L*C      A - L*C ];
Baug = [B   zeros(N, p)
        B   L          ];
z = simulate_lti(Aaug, [x0; xhat0], t, Baug, [u n]);

R.x    = z(:, 1:N);
R.xhat = z(:, N+1:end);
R.e    = R.x - R.xhat;
R.err_peak  = max(vecnorm(R.e, 2, 2));
R.tc        = last_above(t, R.e, 0.02);
R.noise_rms = tail_rms(t, R.e);
end
