%% Communication Systems Assignment - task2
% Spectral Analysis of a Corrupted Speech Signal

clear; close all; clc;

%% (a) Load and Plot
% Load the WAV file
[y, fs] = audioread('corrupted_speech.wav');   % y[n] is the signal, fs is sampling rate

% Time vector for plotting
t = (0:length(y)-1)/fs;

% Plot in time domain
figure;
plot(t, y);
xlabel('Time [s]');
ylabel('Amplitude');
title('Corrupted Speech Signal y[n]');
grid on;

fprintf('Sampling frequency fs = %.1f Hz\n', fs);
fprintf('Signal duration = %.2f seconds\n', length(y)/fs);

%% (b) Spectral Analysis - Power Spectral Density (PSD)
% Using Welch's method for smoother PSD estimate
[PSD, f] = pwelch(y, hamming(1024), 512, 1024, fs, 'onesided');

% Convert to dB/Hz
PSD_dB = 10*log10(PSD);

% Plot PSD
figure;
plot(f, PSD_dB);
xlabel('Frequency [Hz]');
ylabel('Power Spectral Density [dB/Hz]');
title('Power Spectral Density of y[n]');
grid on;
xlim([0 fs/2]);


%%
f_notch = 6000;       % notch center frequency
bw = 100;             % bandwidth of notch (Hz) — adjust if needed

% Design the notch (bandstop) filter
notchFilt = designfilt('bandstopiir', ...
    'FilterOrder', 4, ...
    'HalfPowerFrequency1', f_notch - bw/2, ...
    'HalfPowerFrequency2', f_notch + bw/2, ...
    'DesignMethod', 'butter', ...
    'SampleRate', fs);

% Apply the filter
y_notched = filtfilt(notchFilt, y);

% Plot frequency response of notch filter
figure;
freqz(notchFilt, 1024, fs);
title('Frequency Response of 6 kHz Notch Filter');

%% (e) Filter 2: Design and Apply Low-Pass FIR Filter (cutoff at 2 kHz)
f_cut = 2000;      % cutoff frequency
lpFilt = designfilt('lowpassfir', ...
    'PassbandFrequency', f_cut, ...
    'StopbandFrequency', f_cut + 500, ...
    'PassbandRipple', 0.5, ...
    'StopbandAttenuation', 60, ...
    'DesignMethod', 'equiripple', ...
    'SampleRate', fs);

% Apply LPF to the notched signal
z = filtfilt(lpFilt, y_notched);

% Plot LPF response
figure;
freqz(lpFilt, 1024, fs);
title('Frequency Response of 2 kHz Low-Pass FIR Filter');

%% (f) Verification (PSD comparison)
% Compute PSDs using Welch’s method
[PSD_y, f] = pwelch(y, hamming(1024), 512, 1024, fs);
[PSD_z, ~] = pwelch(z, hamming(1024), 512, 1024, fs);

% Convert to dB/Hz
PSD_y_dB = 10*log10(PSD_y);
PSD_z_dB = 10*log10(PSD_z);

% Plot PSDs side by side
figure;
plot(f, PSD_y_dB, 'r', 'DisplayName', 'Original y[n]');
hold on;
plot(f, PSD_z_dB, 'b', 'DisplayName', 'Filtered z[n]');
xlabel('Frequency [Hz]');
ylabel('Power Spectral Density [dB/Hz]');
title('PSD Comparison Before and After Filtering');
legend;
grid on;
xlim([0 fs/2]);

%% (g) Verification (Spectrogram)
window = hamming(512);
noverlap = 256;
nfft = 1024;

figure;
subplot(2,1,1);
spectrogram(y, window, noverlap, nfft, fs, 'yaxis');
title('Spectrogram of Original Noisy Speech');
colormap jet;

subplot(2,1,2);
spectrogram(z, window, noverlap, nfft, fs, 'yaxis');
title('Spectrogram of Cleaned Speech');
colormap jet;


%% (h) Listen (optional)
% Uncomment the following lines to listen if audio is available:
% sound(y, fs);    % Original noisy signal
% pause(length(y)/fs + 1);
 sound(z, fs);    % Cleaned signal

disp('Filtering complete. Check PSD and spectrogram plots for improvement.');
disp('You should see that the 6 kHz whine and high-frequency hiss are greatly reduced.');
