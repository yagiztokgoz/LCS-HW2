function A = cart_plant(k, kc, m, b)
%CART_PLANT  State matrix of the two coupled carts, x = [q1; q2; q1dot; q2dot].
%   A = cart_plant(k, kc) uses m = 1 and b = 0.2.
if nargin < 3, m = 1;   end
if nargin < 4, b = 0.2; end

A = [ 0            0           1     0
      0            0           0     1
     -(k+kc)/m     kc/m       -b/m   0
      kc/m        -(k+kc)/m    0    -b/m ];
end
