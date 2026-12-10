%% UUM 507E HW2, Part 2: observers
% Runs the three task scripts in order. Each one also runs on its own.
% Output: part2_results/task_2_*.txt and task_2_*.png.

here = fileparts(mfilename('fullpath'));
run(fullfile(here, 'part2_1.m'))
run(fullfile(here, 'part2_2.m'))
run(fullfile(here, 'part2_3.m'))
