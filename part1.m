%% UUM 507E HW2, Part 1: state feedback
% Runs the three task scripts in order. Each one also runs on its own.
% Output: part1_results/task_1_*.txt and task_1_*.png.

here = fileparts(mfilename('fullpath'));
run(fullfile(here, 'part1_1.m'))
run(fullfile(here, 'part1_2.m'))
run(fullfile(here, 'part1_3.m'))
