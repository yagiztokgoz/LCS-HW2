function show_eigs(label, lambda)
%SHOW_EIGS  Print eigenvalues on one line, conjugate pairs as a +/- b j.
lambda = sort(lambda(:), 'ComparisonMethod', 'real');
parts = {};
for i = 1:numel(lambda)
    re = real(lambda(i)); im = imag(lambda(i));
    if abs(im) < 1e-9
        parts{end+1} = sprintf('%.4f', re); %#ok<AGROW>
    elseif im > 0
        parts{end+1} = sprintf('%.4f ± %.4fj', re, im); %#ok<AGROW>
    end
end
fprintf('  %-28s %s\n', label, strjoin(parts, ',   '));
end
