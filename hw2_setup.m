function S = hw2_setup()
%HW2_SETUP  Shared data for UUM 507E HW2: plant, actuators, sensors, poles, test.
%   S = hw2_setup() returns a struct used by part1.m, part2.m and part3.m.

% Physical parameters
S.m  = 1;     % cart mass (kg)
S.k  = 1;     % wall spring (N/m)
S.b  = 0.2;   % wall damper (N s/m)
S.kc = 0.5;   % coupling spring (N/m)

% Nominal plant, state x = [q1; q2; q1dot; q2dot]
S.A = cart_plant(S.k, S.kc);

% Actuator layouts
S.B1 = [0; 0; 1;  0];   % force on cart 1 only
S.B2 = [0; 0; 1;  1];   % equal forces on both carts
S.B3 = [0; 0; 1; -1];   % push-pull

% Sensor sets
S.C1    = [1  0 0 0];               % position of cart 1
S.Csum  = [1  1 0 0];               % q1 + q2
S.Cdiff = [1 -1 0 0];               % q1 - q2
S.C12   = [1 0 0 0; 0 1 0 0];       % both positions

% Pole set P0: controller poles alpha*P0, observer poles beta*P0
S.P0 = [(-1+1i)/sqrt(2), (-1-1i)/sqrt(2), -1+1i, -1-1i];

% Standard test
S.dt = 0.01;
S.t  = (0:S.dt:60)';
S.x0 = [1; 0; 0; 0];          % cart 1 pulled 1 m and released
S.noise_std  = 0.01;          % sensor noise (m)
S.noise_seed = 507;           % fixed seed for repeatable runs
S.tol = 0.02;                 % threshold for settling / convergence time
end
