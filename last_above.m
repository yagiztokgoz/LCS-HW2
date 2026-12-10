function T = last_above(t, X, tol)
%LAST_ABOVE  Last time at which the row norm of X exceeds tol.
%   Settling time:    last_above(t, x(:,1:2), 0.02)
%   Convergence time: last_above(t, e, 0.02)
%   Returns 0 if X never exceeds tol, NaN if it still does at the end.
idx = find(vecnorm(X, 2, 2) > tol, 1, 'last');
if isempty(idx)
    T = 0;
elseif idx == numel(t)
    T = NaN;
else
    T = t(idx);
end
end
