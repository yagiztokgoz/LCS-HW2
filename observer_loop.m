function Acl = observer_loop(A_plant, A, B, C, K, L)
%OBSERVER_LOOP  8x8 matrix of observer feedback u = -K*xhat, state [x; xhat].
%   A_plant is the real plant, A is the model inside the observer.
%
%   d/dt [x; xhat] = [A_plant  -B*K; L*C  A - B*K - L*C] [x; xhat] + [0; L] n
Acl = [A_plant   -B*K
       L*C       A - B*K - L*C];
end
