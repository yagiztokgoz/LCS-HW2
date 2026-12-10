function n = sensor_noise(S, p)
%SENSOR_NOISE  Repeatable sensor noise for p sensors, one row per time step.
%   Zero-mean Gaussian, standard deviation S.noise_std, seed S.noise_seed.
rng(S.noise_seed);
n = S.noise_std * randn(numel(S.t), p);
end
