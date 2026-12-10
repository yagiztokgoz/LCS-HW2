function r = tail_rms(t, X)
%TAIL_RMS  RMS of each column of X over 30 s <= t <= 60 s (noise RMS).
r = rms(X(t >= 30 & t <= 60, :), 1);
end
