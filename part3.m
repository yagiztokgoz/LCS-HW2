%% UUM 507E HW2, Part 3: observer feedback
% Runs the three task scripts in order. Each one also runs on its own.
% Output: part3_results/task_3_*.txt and task_3_*.png.

here = fileparts(mfilename('fullpath'));
run(fullfile(here, 'part3_1.m'))
run(fullfile(here, 'part3_2.m'))
run(fullfile(here, 'part3_3.m'))
