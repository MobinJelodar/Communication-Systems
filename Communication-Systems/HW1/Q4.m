%% (a) Create the continuous-time signal x(t)
fs_high = 50000;           % very high sampling frequency (Hz)
T_high = 1 / fs_high;      % sampling period
t = 0:T_high:1-T_high;     % 1-second duration
f0 = 300;                  % tone frequency (Hz)

x = cos(2*pi*f0*t);        % continuous-time signal approximation

% Compute magnitude spectrum
Nfft = length(x);
X = fftshift(fft(x));
f = linspace(-fs_high/2, fs_high/2, Nfft);

% Plot magnitude spectrum
figure;
plot(f, abs(X)/max(abs(X)), 'LineWidth', 1.2);
xlim([-5000 5000]);
xlabel('Frequency (Hz)');
ylabel('|X(f)| (normalized)');
title('(a) Magnitude Spectrum of x(t)');
grid on;

figure;
plot(t, x, 'LineWidth', 1.2);
xlabel('Time (s)');
ylabel('x(t)');
title('the high sampled signal');
grid on;

%% (b) Good Sampling (fs = 1000 Hz)
fs1 = 1000;                           % new sampling frequency
T1 = 1 / fs1;
sample_step = fs_high / fs1;          % 50000/1000 = 50
x1 = x(1:sample_step:end);            % take every 50th point
n = 0:length(x1)-1;                   % discrete-time index


%% (c) Spectrum of Sampled Signal
Nfft1 = length(x1);
X1 = fftshift(fft(x1));
f1 = linspace(-fs1/2, fs1/2, Nfft1);

% Plot magnitude spectrum
figure;
plot(f1, abs(X1)/max(abs(X1)), 'LineWidth', 1.2);
xlim([-500 500]);
xlabel('Frequency (Hz)');
ylabel('|X_1(f)| (normalized)');
title('(c) Magnitude Spectrum of Sampled Signal x_1[n]');
grid on;

% Display key observations
disp('Peaks should appear at ±300 Hz — matching the original signal frequency.');

%% (d) Bad Sampling (Aliasing Case) - fs = 400 Hz
fs2 = 400;                           % new sampling frequency (Hz)
T2 = 1 / fs2;
sample_step2 = fs_high / fs2;        % 50000/400 = 125
x2 = x(1:sample_step2:end);          % take every 125th point
n2 = 0:length(x2)-1;                 % discrete-time index


%% (e) Spectrum of Badly Sampled Signal (Aliasing)
Nfft2 = length(x2);
X2 = fftshift(fft(x2));
f2 = linspace(-fs2/2, fs2/2, Nfft2);

% Plot magnitude spectrum
figure;
plot(f2, abs(X2)/max(abs(X2)), 'LineWidth', 1.2);
xlim([-200 200]);
xlabel('Frequency (Hz)');
ylabel('|X_2(f)| (normalized)');
title('(e) Magnitude Spectrum of Aliased Signal x_2[n]');
grid on;

% Display key observation
disp('Due to aliasing, peaks will appear at ±100 Hz instead of ±300 Hz.');

%% DTMF Signal Analysis: Time-Domain + Spectrogram
clear; clc; close all;

% --- Load DTMF file ---
[dtmf_signal, fs] = audioread('dtmf_sequence.wav');
if size(dtmf_signal, 2) > 1
    dtmf_signal = dtmf_signal(:,1); % Use one channel if stereo
end
dtmf_signal = dtmf_signal / max(abs(dtmf_signal)); % Normalize

% --- Plot the time-domain waveform ---
t = (0:length(dtmf_signal)-1) / fs;

figure('Name','DTMF Signal Analysis','NumberTitle','off','Position',[100 100 800 600]);
subplot(2,1,1)
plot(t, dtmf_signal, 'b');
xlabel('Time (s)');
ylabel('Amplitude');
title('DTMF Signal in Time Domain');
grid on;
xlim([0 max(t)]);

% --- Compute and plot the spectrogram ---
window_length = round(0.05 * fs);   % 50 ms window
overlap = round(0.025 * fs);        % 50% overlap
nfft = 4096;                        % high frequency resolution

[S,F,T] = spectrogram(dtmf_signal, hamming(window_length), overlap, nfft, fs);
P = 10*log10(abs(S).^2 + eps);      % Power in dB

subplot(2,1,2)
imagesc(T, F, P);
axis xy;
ylim([600 1800]);                   % DTMF frequency band
xlabel('Time (s)');
ylabel('Frequency (Hz)');
title('Spectrogram of DTMF Signal');
colormap(jet);
colorbar;

% Dynamic color scaling for visibility
minLevel = max(P(:)) - 40;
caxis([minLevel max(P(:))]);

% --- Overlay DTMF reference grid ---
hold on;
DTMF_rows = [697 770 852 941];
DTMF_cols = [1209 1336 1477 1633];
for f = [DTMF_rows DTMF_cols]
    yline(f, '--w', 'LineWidth', 0.7, 'Alpha', 0.4);
end
hold off;

