function R = run_state_feedback(A, B, K, x0, t)
%RUN_STATE_FEEDBACK  Simulate u = -K*x on xdot = A*x + B*u and measure it.
%   R.x, R.u      state (one row per time) and force
%   R.ts          settling time: last t with ||(q1,q2)|| > 0.02
%   R.peak        largest |u|, and R.t_peak its time
%   R.energy      integral of u^2
x = simulate_lti(A - B*K, x0, t);
u = -x * K';
[peak, ipk] = max(abs(u));

R.x = x;
R.u = u;
R.ts = last_above(t, x(:, 1:2), 0.02);
R.peak = peak;
R.t_peak = t(ipk);
R.energy = trapz(t, u.^2);
end
