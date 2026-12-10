function R = run_observer_feedback(A_plant, A, B, C, K, L, x0, xhat0, t, n)
%RUN_OBSERVER_FEEDBACK  Simulate u = -K*xhat with an observer and measure it.
%   A_plant is the real plant, A is the model inside the observer.
%   n holds sensor noise, one row per time step; pass [] for none.
%   R.x, R.xhat, R.u   plant state, estimate and force
%   R.ts               settling time: last t with ||(q1,q2)|| > 0.02
%   R.peak             largest |u|
%   R.q1_max           largest |q1|
%   R.energy           integral of u^2
%   R.u_rms            RMS of u over 30-60 s (noise RMS of u)
N = size(A, 1);
p = size(C, 1);
if isempty(n), n = zeros(numel(t), p); end

Acl = observer_loop(A_plant, A, B, C, K, L);
z = simulate_lti(Acl, [x0; xhat0], t, [zeros(N, p); L], n);

R.x    = z(:, 1:N);
R.xhat = z(:, N+1:end);
R.u    = -R.xhat * K';
R.ts     = last_above(t, R.x(:, 1:2), 0.02);
R.peak   = max(abs(R.u));
R.q1_max = max(abs(R.x(:, 1)));
R.energy = trapz(t, R.u.^2);
R.u_rms  = tail_rms(t, R.u);
end
