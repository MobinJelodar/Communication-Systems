%% Communication Systems Assignment
% Simulating a Muffling Channel on Speech Signal

clear; close all; clc;

%% (a) Load Original Signal
[x, fs] = audioread('my_voice.wav');  % Load your own voice recording
x = x(:,1);  % If stereo, take one channel

% Time vector
t = (0:length(x)-1)/fs;

% Plot the clean speech signal
figure;
plot(t, x);
xlabel('Time [s]');
ylabel('Amplitude');
title('Original Clean Speech x[n]');
grid on;
fprintf('Sampling frequency: %.1f Hz\n', fs);
fprintf('Duration: %.2f seconds\n', length(x)/fs);

%% (b) The Muffling Channel
%h = 0.1*[1, 0.95, 0.9, 0.85, 0.8, 0.75, 0.70, 0.65, 0.6, 0.55, 0.5, 0.45, 0.4, 0.35, 0.3, 0.25, 0.20, 0.15, 0.10, 0.05];   % FIR filter coefficients
h = [0.6, 0.3, 0.1];
% Frequency response
[H, f] = freqz(h, 1, 1024, fs);

% Plot magnitude response
figure;
plot(f, abs(H), 'LineWidth', 1.5);
xlabel('Frequency [Hz]');
ylabel('|H(f)|');
title('Magnitude Response of the Muffling Channel');
grid on;

disp('Observation: This filter is a low-pass (smoothing) filter — it attenuates high frequencies.');


%% Compute PSDs using Welch’s method and plot together

window = hamming(1024);   % window length
noverlap = 512;           % overlap between segments
nfft = 2048;              % FFT points

% Original signal
[Px, f] = pwelch(x, window, noverlap, nfft, fs);

% Filtered (muffled) signal
y = conv(x, h, 'same');   % Convolution with the muffling channel
[Py, ~] = pwelch(y, window, noverlap, nfft, fs);

% --- Plot both PSDs on the same figure ---
figure;
plot(f, 10*log10(Px), 'b', 'LineWidth', 1.5); hold on;
plot(f, 10*log10(Py), 'r', 'LineWidth', 1.5);
xlabel('Frequency (Hz)');
ylabel('Power Spectral Density (dB/Hz)');
title('Power Spectral Density: Original vs. Filtered Signal');
legend('Original Signal', 'Filtered Signal');
grid on;
xlim([0 fs/2]);   % show only up to Nyquist frequency

%% (c) Create Distorted Signal and Compare in One Plot

% Assume x = original signal, y = muffled signal, t = time vector

figure;
plot(t, x, 'b', 'LineWidth', 1.2); hold on;
plot(t, y, 'r', 'LineWidth', 1.2);
xlabel('Time [s]');
ylabel('Amplitude');
title('Original vs. Muffled Signal');
legend('Original Signal', 'Muffled Signal');
grid on;
xlim([0 max(t)]);



%% (d) Compare Spectrograms
window = hamming(512);
noverlap = 256;
nfft = 1024;

figure;
subplot(2,1,1);
spectrogram(x, window, noverlap, nfft, fs, 'yaxis');
title('Spectrogram of Original Speech x[n]');
colormap jet;

subplot(2,1,2);
spectrogram(y, window, noverlap, nfft, fs, 'yaxis');
title('Spectrogram of Muffled Speech y[n]');
colormap jet;

disp('Observation: The muffled signal shows weaker high-frequency content — energy concentrated in lower bands.');

%% Parameters
Nfft = 4096;              % frequency sampling for analysis
n_freqs = 1025;           % number of frequency points from 0 to fs/2 (inclusive)
f_vec = linspace(0, fs/2, n_freqs);   % frequencies [Hz] from 0 to Nyquist

%% (1) Compute H(f) on f_vec
% Use freqz to evaluate H at the requested frequencies
[H_f, f_resp] = freqz(h, 1, n_freqs, fs);  % returns complex H at f_resp

% quick sanity: ensure f_resp == f_vec (they are)
% plot magnitude of H
figure;
plot(f_resp, abs(H_f), 'LineWidth', 1.2);
xlabel('Frequency (Hz)'); ylabel('|H(f)|');
title('Magnitude of Muffling Channel H(f)');
grid on;

%% (2) Create regularized desired inverse response
% According to instructions: G_desired(f) = 1.0 / (H(f) + 0.1)
% (adding 0.1 to complex H stabilizes inversion)
G_desired_complex = 1 ./ (H_f +0.1);

% We'll fit the *magnitude* of G_desired with an FIR using firls.
G_desired_mag = abs(G_desired_complex);

% Plot G_desired magnitude (in dB) for inspection
figure;
plot(f_resp, G_desired_mag, 'LineWidth', 1.2);
xlabel('Frequency (Hz)'); ylabel('Magnitude');
title('Desired (Regularized) Inverse Magnitude |G_{desired}(f)|');
grid on;
ylim([-1 4]);  % adjust so we can see behavior; may clip extremes

%% (3) Design FIR Equalizer G(f) so that |H(f)G(f)| ≈ 1

% (a) Define frequency sampling points for approximation
numBands = 100;                 % frequency resolution
f_sample = linspace(0, fs/2, numBands);     % frequency points in Hz
[H_sample, ~] = freqz(h, 1, f_sample, fs);  % frequency response of muffling filter

% (b) Desired inverse magnitude (regularized)
epsilon = 0.05;                             % prevents division by zero
G_desired_mag = abs(1 ./ (H_sample + epsilon));  
G_desired_mag = G_desired_mag / max(G_desired_mag);  % normalize magnitude

% (c) Prepare normalized frequencies for firls
F = f_sample / (fs/2);   % normalized to [0, 1]
M = G_desired_mag;       % target magnitude response

% firls requires even-length F, adjust if necessary
if mod(length(F), 2) ~= 0
    F(end) = [];
    M(end) = [];
end

% (d) Design FIR equalizer using least-squares method
order = 50;                              % number of taps - higher = better inversion
b_eq = firls(order, F, M);                % unweighted least-squares FIR
b_eq = b_eq .* (1/0.415);

% (e) Verify the magnitude responses
[Geq, f_geq] = freqz(b_eq, 1, 2048, fs);  % equalizer response
[Hf, ~] = freqz(h, 1, 2048, fs);          % channel response


figure;

subplot(2,1,1);
plot(f_geq, abs(Geq), 'LineWidth', 1.3);
xlabel('Frequency (Hz)');
ylabel('Magnitude ');
title('Equalizer Magnitude Response |G(f)|');
grid on;

subplot(2,1,2);
plot(f_geq, abs(Hf .* Geq), 'LineWidth', 1.3);
xlabel('Frequency (Hz)');
ylabel('Combined Magnitude |H(f)G(f)|');
title('Combined Response (Should Be ≈ 1 Flat)');
ylim([0 1.5]);
grid on;


%% (5) Apply equalizer to muffled signal y
% Use conv with 'same' mode to keep same length as original
xrec = conv(y, b_eq, 'same');

%% (6) Spectrogram comparison: x (original), y (muffled), xrec (recovered)
window = hamming(512);
noverlap = 256;
nfft = 1024;

figure;
subplot(3,1,1);
spectrogram(x, window, noverlap, nfft, fs, 'yaxis');
title('Original x[n]');
colormap jet;

subplot(3,1,2);
spectrogram(y, window, noverlap, nfft, fs, 'yaxis');
title('Muffled y[n]');
colormap jet;

subplot(3,1,3);
spectrogram(xrec, window, noverlap, nfft, fs, 'yaxis');
title('Recovered x_{rec}[n] (after equalizer)');
colormap jet;

%% (7) PSD check (optional)
[Px, fpx] = pwelch(x, hamming(1024), 512, 2048, fs);
[Py, fpy] = pwelch(y, hamming(1024), 512, 2048, fs);
[Pr, fpr] = pwelch(xrec, hamming(1024), 512, 2048, fs);

figure;
plot(fpx, 10*log10(Px), 'b', 'DisplayName','Original');
hold on;
plot(fpy, 10*log10(Py), 'r', 'DisplayName','Muffled');
plot(fpr, 10*log10(Pr), 'g', 'DisplayName','Recovered');
xlabel('Frequency (Hz)');
ylabel('PSD (dB/Hz)');
title('PSD Comparison');
legend; grid on; xlim([0 fs/2]);

%% (8) Listen (optional)
% soundsc(x, fs); pause(length(x)/fs + 0.5);
% soundsc(y, fs); pause(length(y)/fs + 0.5);
% soundsc(xrec, fs);

%% (9) Quick comments printed
disp('Design complete.');
disp('Check the spectrograms: the recovered signal should show more high-frequency energy than the muffled one.');
disp('Possible side-effects to inspect: amplified noise at frequencies where H was small, and ringing/artifacts due to the FIR inverse (linear-phase).');
