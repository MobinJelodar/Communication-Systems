% fm_simulation.m
% Complete simulation for the FM modulation and demodulation project.
% Save figures as PNG files with names used in the LaTeX report.

clear; close all; clc;

%% PARAMETERS
fs = 10000;           % sampling frequency (Hz)
Ts = 1/fs;
t_end = 12;           % simulation duration (seconds) - long enough to show segments
t = 0:Ts:t_end;
fc = 500;             % carrier frequency (Hz)
fDelta = 60;          % frequency sensitivity (Hz)
% derivative approximation uses central difference as requested

%% 1) Build x(t)
x = zeros(size(t));
% x(t) = 4u(t) - 7u(t-4) + 3u(t-5) - 3u(t-8)
x = 4*(t>=0) - 7*(t>=4) + 3*(t>=5) - 3*(t>=8);

% quick analytical check of piecewise values:
% 0<=t<4: 4
% 4<=t<5: 4-7 = -3
% 5<=t<8: 4-7+3 = 0
% t>=8: 4-7+3-3 = -3

%% 1) Integral of x(t) via cumtrapz
x_int = cumtrapz(t, x);   % integral from t=0

%% Plot x(t) and integral
figure;
plot(t, x, 'LineWidth', 1);
xlabel('Time (s)'); ylabel('x(t)');
title('Baseband x(t)');
xlim([0 10]);
grid on;
saveas(gcf, 'x_t.png');

figure;
plot(t, x_int, 'LineWidth', 1);
xlabel('Time (s)'); ylabel('Integral of x(t)');
title('Integral of x(t) (cumtrapz)');
xlim([0 10]);
grid on;
saveas(gcf, 'x_t_integral.png');

%% 2) Manual FM modulation (no fmmod)
phi = 2*pi*fc.*t + 2*pi*fDelta.*x_int;   % instantaneous phase
xc_manual = cos(phi);


figure;
plot(t(), xc_manual());
xlabel('Time (s)'); ylabel('xc(t)');
title('Manual FM modulated signal (short time segment)');
grid on;
saveas(gcf, 'xc_manual.png');

%% 3) Using fmmod (if available)
% MATLAB's fmmod syntax: y = fmmod(x, Fc, Fs, freqdev) where freqdev is frequency deviation in Hz.
% Here we want carrier cos(2*pi*fc*t + 2*pi*fDelta*int x dt)
% Provide message x(t) but note fmmod expects message waveform m(t) and freqdev = fDelta.
use_fmmod = exist('fmmod','file')==2;
if use_fmmod
    % fmmod expects baseband message as time series, fc and fs in Hz and frequency deviation
    xc_fmmod = fmmod(x, fc, fs, fDelta);
    figure;
    plot(t(), xc_fmmod());
    xlabel('Time (s)'); ylabel('xc_{fmmod}(t)');
    title('FM modulated by fmmod (short time segment)');
    grid on;
    saveas(gcf, 'xc_fmmod.png');
else
    warning('fmmod not found on path. Skipping fmmod comparison.');
    xc_fmmod = [];
    % save an empty placeholder figure
    figure;
    saveas(gcf,'xc_fmmod.png');
end

%% 4) Spectra of original and modulated signals
% Compute FFT parameters
nfft = 2^18; % large zero padding for good frequency resolution
N = length(t);
X = fft(x, nfft);
fvec = (0:nfft-1)*(fs/nfft);
Xmag = abs(X)/N;
Xmag_db = 20*log10(Xmag+eps);

% For modulated signal use manual version
XC = fft(xc_manual, nfft);
XCmag = abs(XC)/N;
XCmag_db = 20*log10(XCmag+eps);

% Plot baseband spectrum (only up to fs/2)
figure;
plot(fvec(1:nfft/2), Xmag_db(1:nfft/2));
xlabel('Frequency (Hz)'); ylabel('Magnitude (dB)');
title('Spectrum of x(t)');
xlim([0 2000]);
grid on;
saveas(gcf, 'spectrum_x.png');

figure;
plot(fvec(1:nfft/2), XCmag_db(1:nfft/2));
xlabel('Frequency (Hz)'); ylabel('Magnitude (dB)');
title('Spectrum of FM modulated signal x_c(t)');
xlim([0 5000]);
grid on;
saveas(gcf, 'spectrum_xc.png');

%% Estimate message bandwidth f_m from spectrum
% Find the peak magnitude and find highest frequency where magnitude > peak - 40 dB
peak_db = max(Xmag_db(1:nfft/2));
threshold_db = peak_db - 40;  % -40 dB threshold
indices = find(Xmag_db(1:nfft/2) >= threshold_db);
if isempty(indices)
    f_m_est = 0;
else
    f_m_est = fvec(indices(end));   % highest frequency above threshold
end

%% 5) Carson's rule, modulation index beta
% Peak deviation
x_peak = max(abs(x));  % should be 4 for this x(t)
Delta_f_peak = fDelta * x_peak;
beta = Delta_f_peak / max(1e-12, f_m_est); % avoid division by zero

% Carson bandwidth
BW_carson = 2*(Delta_f_peak + f_m_est);

% Print numeric results
fprintf('=== Modulation parameters ===\n');
fprintf('Max |x(t)| = %g\n', x_peak);
fprintf('Peak frequency deviation Delta_f = %g Hz\n', Delta_f_peak);
fprintf('Estimated f_m from FFT (-40 dB cutoff) = %g Hz\n', f_m_est);
fprintf('Modulation index beta = Delta_f / f_m = %g\n', beta);
fprintf('Carson''s approximate bandwidth = %g Hz\n', BW_carson);

%% 6) Frequency detector: derivative -> abs -> LPF
% Use central difference derivative approximation:
dxdt = zeros(size(x));
% for interior points:
dxdt(2:end-1) = (xc_manual(3:end) - xc_manual(1:end-2)) / (2*Ts);
% end-points: use forward/backward difference
dxdt(1) = (xc_manual(2) - xc_manual(1)) / Ts;
dxdt(end) = (xc_manual(end) - xc_manual(end-1)) / Ts;

% absolute value
env = abs(dxdt);

% Design LPF: cutoff f_lp = 1.5 * f_m_est (with lower bound)
if f_m_est <= 0
    f_lp = 30; % fallback small cutoff (Hz)
else
    f_lp = min(0.4*fs, 1.5*f_m_est); % ensure < Nyquist
end

% Butterworth lowpass design: choose order to get decent attenuation at fc
% Want strong attenuation at fc ~ 500 Hz. If f_lp << fc, even order 6 will do.
lp_order = 6;
Wn = f_lp/(fs/2);
[b_lp,a_lp] = butter(lp_order, Wn, 'low');

yd = filtfilt(b_lp, a_lp, env);  % zero-phase filter to avoid delay

% The derivative produced -(sin(phi))*omega_i. After abs and LPF, yd approximates k*(f_c + fDelta*x(t))
% so we estimate x_hat by scaling and subtracting DC term f_c.
% Estimate DC (mean) corresponding to f_c effect:
% find mean of yd over a time segment where x(t)=0 (e.g., 6 to 7s)
idx_zero_window = find(t>=6 & t<=7);
mean_when_x_zero = mean(yd(idx_zero_window));
% now subtract and scale: scale factor determined by linear least squares
% Use a portion of the signal to compute linear fit: yd = a*(f_c + fDelta * x) + noise
A = [ones(length(t(:)),1)*fDelta.*x(:) + ones(length(t(:)),1)*fc]; % not useful directly
% Instead perform linear fit: yd = a0 + a1 * x
Xmat = [ones(length(t(:)),1), x(:)];
params = (Xmat'*Xmat)\(Xmat'*yd(:));
a0 = params(1); a1 = params(2);
x_hat = (yd - a0)/a1;

% Plot demodulated vs original
figure;
plot(t, x, 'LineWidth', 1.0); hold on;
plot(t, x_hat, 'LineWidth', 1.0);
xlabel('Time (s)'); ylabel('Amplitude');
legend('Original x(t)', 'Recovered x_{detector}(t)');
title('Comparison: original and detector-recovered signal');
xlim([0 10]); grid on;
saveas(gcf, 'detected_vs_original.png');

%% 7) Compare with fmdemod if available
if exist('fmdemod','file')==2 && use_fmmod
    % fmdemod syntax: y = fmdemod(y, Fc, Fs, freqdev)
    % When using fmdemod, the message will be recovered scaled, so we normalize.
    dem_fmdemod = fmdemod(xc_fmmod, fc, fs, fDelta);
    % align length
    dem_fmdemod = dem_fmdemod(:)';
    % plot comparison (short segment)
    figure;
    plot(t, x, 'LineWidth', 1); hold on;
    plot(t, dem_fmdemod, 'LineWidth', 1);
    xlabel('Time (s)'); ylabel('Amplitude');
    legend('Original x(t)', 'Recovered via fmdemod');
    title('Comparison: original and fmdemod recovered');
    xlim([0 10]); grid on;
    saveas(gcf, 'fmdemod_vs_original.png');
else
    warning('fmdemod or fmmod not found: skipping fmdemod comparison.');
    % save placeholder
    figure; text(0.1,0.5,'fmdemod not available');
    saveas(gcf,'fmdemod_vs_original.png');
end

%% Save figure for detector result (already saved)
% Also save the envelope / derivative / LPF signals for inspection
figure; plot(t, dxdt); xlabel('t (s)'); title('Derivative of xc(t)');  grid on;
saveas(gcf,'dxdt.png');
figure; plot(t, env); xlabel('t (s)'); title('Absolute of derivative (envelope)');  grid on;
saveas(gcf,'env.png');
figure; plot(t, yd); xlabel('t (s)'); title('LPF output yd');  grid on;
saveas(gcf,'yd.png');

%% Print additional diagnostics
fprintf('\n=== Demodulator LPF settings ===\n');
fprintf('Estimated f_m = %g Hz\n', f_m_est);
fprintf('LPF cutoff used f_lp = %g Hz (order %d)\n', f_lp, lp_order);
fprintf('Linear fit params: a0 (offset) = %g, a1 (gain on x) = %g\n', a0, a1);

fprintf('\nSaved figures: x_t.png, x_t_integral.png, xc_manual.png, xc_fmmod.png, spectrum_x.png, spectrum_xc.png,\n');
fprintf('detected_vs_original.png, fmdemod_vs_original.png, dxdt.png, env.png, yd.png\n');

%% End of script
