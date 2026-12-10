function L = observer_gain(A, C, poles)
%OBSERVER_GAIN  Gain L that puts the eigenvalues of A - L*C at poles.
%   eig(A - L*C) = eig(A' - C'*L'), so L is pole placement on the
%   transposed pair (A', C'). This needs (A, C) observable.
L = place(A', C', poles)';
end
