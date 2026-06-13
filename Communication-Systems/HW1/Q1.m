%% Communication Systems - Assignment 1 - task1
clear; close all; clc;

fs = 8000;              % Sampling frequency
T = 1;                  % Duration (1 second)
t = 0:1/fs:T-1/fs;      % Time vector

%% (a) Create the Probe Signal (linear chirp)
f_start = 100;
f_end = 4000;
x = chirp(t, f_start, T, f_end, 'linear');  % 1-second chirp

figure;
plot(t, x);
xlabel('Time [s]');
ylabel('Amplitude');
title('Probe Signal x[n] (Linear Chirp)');
grid on;


%% (b) Auto-correlation of the chirp
[Rxx, lags_xx] = xcorr(x, 'normalized');

figure;
plot(lags_xx, Rxx);
xlabel('Lag [samples]');
ylabel('Normalized Autocorrelation');
title('Auto-correlation of Chirp x[n]');
grid on;
disp('Observation: Strong peak at k=0 — chirps have good autocorrelation properties (sharp peak).');

%% (c) Simulate Room Response (skip if y given)
% If you already have y from file, skip this section.
% Example (uncomment if simulating):
% h = [1, zeros(1,500), 0.6, zeros(1,300), 0.3]; % Example impulse response
% w = 0.01 * randn(1, length(x) + length(h) - 1);
% y = conv(x, h) + w;

%% (d) Load the provided data
load('room_data.mat');  % or load('room_data.npz'); if using Python version
% This should give you variables x and y.
% If your x has 8000 samples and y has 10499, that’s correct.

T1 = 10499/8000;
t1 = 0:1/fs:T1-1/fs;      % Time vector
figure;
plot(t1, y);
xlabel('Time');
ylabel('Amplitude');
title('Received Signal y[n]');
grid on;
disp('Observation: y[n] is longer and contains echoes and noise.');

%% (e) Find the Impulse Response via Cross-correlation
[Ryx, lags_yx] = xcorr(y, x);

figure;
plot(lags_yx, Ryx);
xlabel('Lag [samples]');
ylabel('Cross-correlation');
title('Cross-correlation R_{yx}[k]');
grid on;

%% (e) Find the Impulse Response via Cross-correlation (verse time)

T2 = 20997/8000;
t2 = 0:1/fs:T2-1/fs;      % Time vector

[Ryx, lags_yx] = xcorr(y, x);

figure;
plot(t2, Ryx);
xlabel('Time');
ylabel('Cross-correlation');
title('Cross-correlation R_{yx}(t)');
grid on;

%% (f) Estimate the Impulse Response h[n]
% The impulse response corresponds to the portion of R_yx where lag >= 0
% (because the system response occurs after the excitation)
mid = find(lags_yx == 0);
h_est = Ryx(mid:end);

T3 = 10499/8000;
t3 = 0:1/fs:T3-1/fs;      % Time vector

figure;
plot(h_est);
xlabel('Sample Index');
ylabel('Amplitude');
title('Estimated Impulse Response h_{est}[n]');
grid on;
disp('Analysis: Distinct peaks correspond to reflections (echoes) in the room.');
figure;
plot(t3, h_est);
xlabel('Time');
ylabel('Amplitude');
title('Estimated Impulse Response h_{est}[n]');
grid on;
disp('Analysis: Distinct peaks correspond to reflections (echoes) in the room.');
