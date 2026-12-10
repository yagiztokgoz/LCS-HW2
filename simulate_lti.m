function z = simulate_lti(Acl, z0, t, Bw, w)
%SIMULATE_LTI  Simulate zdot = Acl*z + Bw*w from z(0) = z0.
%   z = simulate_lti(Acl, z0, t)          free response (no input)
%   z = simulate_lti(Acl, z0, t, Bw, w)   with input samples w (one row per time)
%   Each row of z is the state at the matching time in t.
%   Inputs are held constant over each time step (zero-order hold), so a
%   noise sample keeps its value for one step.
n = size(Acl, 1);
if nargin < 4 || isempty(Bw)
    Bw = zeros(n, 1);
    w  = zeros(numel(t), 1);
end
sys = ss(Acl, Bw, eye(n), zeros(n, size(Bw, 2)));
z = lsim(sys, w, t, z0, 'zoh');
end
