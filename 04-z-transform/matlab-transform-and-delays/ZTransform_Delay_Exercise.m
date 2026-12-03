% Z-Transform and One-Sample Delay Assignment
% Part 1: X(z), one-sample delay
% Part 2: H(z) = 0.5 + 0.5*z^(-1)
% Part 2 change: H(z) = 0.8 + 0.2*z^(-1)
%
% Run the full script in MATLAB. PNG figures are saved into the images folder.
% No Symbolic Math Toolbox is required.

clear; clc; close all;

% Store images next to this script even if MATLAB's current folder differs.
scriptFolder = fileparts(mfilename('fullpath'));
if isempty(scriptFolder)
    scriptFolder = pwd;
end
imageFolder = fullfile(scriptFolder, 'images');
if ~exist(imageFolder, 'dir')
    mkdir(imageFolder);
end

%% Part 1: Original signal and one-sample delay
x = [1 2 1];
n = 0:length(x)-1;

% A delay shifts all existing samples one index to the right.
xDelayed = [0 x];
nDelayed = 0:length(xDelayed)-1;

figure('Name', 'Part 1 - Original and Delayed Signals', 'Color', 'w');
subplot(2,1,1);
stem(n, x, 'filled');
title('Original Signal x[n]');
xlabel('Sample n'); ylabel('Amplitude');
grid on;

subplot(2,1,2);
stem(nDelayed, xDelayed, 'filled');
title('One-Sample Delay x[n-1]');
xlabel('Sample n'); ylabel('Amplitude');
grid on;

saveas(gcf, fullfile(imageFolder, 'part1_original_and_delayed.png'));

disp('Original samples x[n]:');
disp(x);
disp('One-sample delayed samples x[n-1]:');
disp(xDelayed);

%% Part 2: Averaging system H(z) = 0.5 + 0.5*z^(-1)
b = [0.5 0.5];
a = 1;

% Append one zero to display the final sample caused by the delay.
xInput = [x 0];
y = filter(b, a, xInput);
nOutput = 0:length(y)-1;

figure('Name', 'Part 2 - Equal-Weight System', 'Color', 'w');
subplot(2,1,1);
stem(nOutput, xInput, 'filled');
title('Input x[n]');
xlabel('Sample n'); ylabel('Amplitude');
grid on;

subplot(2,1,2);
stem(nOutput, y, 'filled');
title('Output y[n] - H(z) = 0.5 + 0.5z^{-1}');
xlabel('Sample n'); ylabel('Amplitude');
grid on;

saveas(gcf, fullfile(imageFolder, 'part2_equal_weights.png'));

disp('Output samples for b = [0.5 0.5]:');
disp(y);

%% Part 2, Task 6: Change H(z) to 0.8 + 0.2*z^(-1)
b = [0.8 0.2];
yModified = filter(b, a, xInput);

figure('Name', 'Part 2 - Modified System', 'Color', 'w');
subplot(2,1,1);
stem(nOutput, xInput, 'filled');
title('Input x[n]');
xlabel('Sample n'); ylabel('Amplitude');
grid on;

subplot(2,1,2);
stem(nOutput, yModified, 'filled');
title('Output y[n] - H(z) = 0.8 + 0.2z^{-1}');
xlabel('Sample n'); ylabel('Amplitude');
grid on;

saveas(gcf, fullfile(imageFolder, 'part2_modified_weights.png'));

disp('Output samples for b = [0.8 0.2]:');
disp(yModified);

%% Show both outputs numerically for comparison
disp('    n       x[n]    x[n-1]   y (0.5/0.5)   y (0.8/0.2)');
for k = 1:length(nOutput)
    fprintf('    %d       %.1f      %.1f        %.1f           %.1f\n', ...
        nOutput(k), xInput(k), xDelayed(k), y(k), yModified(k));
end
