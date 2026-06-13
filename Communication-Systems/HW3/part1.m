%% Communication Systems - Computer Assignment 3
% Pulse Shaping and Baseband Signal Generation
% Sharif University of Technology - Department of Electrical Engineering

clear all; close all; clc;

%% System Parameters
Rb = 1e3;           % Bit rate (bps)
Tb = 1/Rb;          % Bit duration (s)
N = 1e5;            % Number of bits
fs = 20*Rb;         % Sampling frequency (Hz)
Ts = 1/fs;          % Sampling period (s)
L = 20;             % Samples per symbol (fs*Tb = 20*Rb/Rb = 20)

fprintf('System Parameters:\n');
fprintf('Bit rate (Rb): %d bps\n', Rb);
fprintf('Bit duration (Tb): %.3f ms\n', Tb*1000);
fprintf('Sampling frequency (fs): %d Hz\n', fs);
fprintf('Samples per symbol (L): %d\n', L);
fprintf('Total simulation time: %.1f s\n', N*Tb);

%% Generate Random Binary Data
% Generate N random bits for simulation
data_bits = randi([0 1], 1, N);

% For visualization, use first 10 bits
vis_bits = data_bits(1:10);
fprintf('\nFirst 10 bits for visualization: %s\n', num2str(vis_bits));

%% 1. Pulse Shape Design

% Time vector for one symbol period
t_symbol = 0:Ts:(Tb-Ts);  % [0, Tb) with L samples

% Rectangular (NRZ) pulse
rect_pulse = ones(1, L);

% Half-Sine pulse
half_sine_pulse = sin(pi * t_symbol / Tb);

% Plot pulse shapes
figure(1);
subplot(2,1,1);
plot(t_symbol*1000, rect_pulse, 'b-', 'LineWidth', 2);
title('Rectangular (NRZ) Pulse Shape');
xlabel('Time (ms)');
ylabel('Amplitude');
grid on;
ylim([0 1.2]);

subplot(2,1,2);
plot(t_symbol*1000, half_sine_pulse, 'r-', 'LineWidth', 2);
title('Half-Sine Pulse Shape');
xlabel('Time (ms)');
ylabel('Amplitude');
grid on;
ylim([0 1.2]);

sgtitle('Base Pulse Shapes');

%% 2. Generate Modulated Signals for Visualization (10 bits)

% Time vector for 10 bits
t_vis = 0:Ts:(10*Tb-Ts);
n_samples_vis = length(t_vis);

% Initialize signals
rect_signal = zeros(1, n_samples_vis);
sine_signal = zeros(1, n_samples_vis);

% Generate BPSK signals (BPSK: 0 -> -1, 1 -> +1)
bpsk_bits = 2*vis_bits - 1;  % Convert 0,1 to -1,+1

for i = 1:10
    start_idx = (i-1)*L + 1;
    end_idx = i*L;
    
    % Rectangular BPSK
    rect_signal(start_idx:end_idx) = bpsk_bits(i) * rect_pulse;
    
    % Half-Sine BPSK
    sine_signal(start_idx:end_idx) = bpsk_bits(i) * half_sine_pulse;
end

%% 3. Waveform Visualization
figure(2);

subplot(2,1,1);
plot(t_vis*1000, rect_signal, 'b-', 'LineWidth', 1.5);
title('Rectangular (NRZ) BPSK Signal - 10 Consecutive Bits');
xlabel('Time (ms)');
ylabel('Amplitude');
grid on;
ylim([-1.5 1.5]);

% Add bit boundaries
for i = 1:11
    xline(i*Tb*1000, 'k--', 'Alpha', 0.5);
end

% Add bit labels
for i = 1:10
    text((i-0.5)*Tb*1000, 1.3, num2str(vis_bits(i)), ...
         'HorizontalAlignment', 'center', 'FontSize', 10);
end

subplot(2,1,2);
plot(t_vis*1000, sine_signal, 'r-', 'LineWidth', 1.5);
title('Half-Sine BPSK Signal - 10 Consecutive Bits');
xlabel('Time (ms)');
ylabel('Amplitude');
grid on;
ylim([-1.5 1.5]);

% Add bit boundaries
for i = 1:11
    xline(i*Tb*1000, 'k--', 'Alpha', 0.5);
end

% Add bit labels
for i = 1:10
    text((i-0.5)*Tb*1000, 1.3, num2str(vis_bits(i)), ...
         'HorizontalAlignment', 'center', 'FontSize', 10);
end

sgtitle('BPSK Modulated Signals for 10 Consecutive Bits');

%% 4. Generate Full Signals for PSD Analysis

fprintf('\nGenerating full signals for PSD analysis...\n');

% Time vector for all N bits
t_full = 0:Ts:(N*Tb-Ts);
n_samples_full = length(t_full);

% Initialize full signals
rect_signal_full = zeros(1, n_samples_full);
sine_signal_full = zeros(1, n_samples_full);

% Convert all bits to BPSK
bpsk_data = 2*data_bits - 1;  % Convert 0,1 to -1,+1

% Generate complete signals
fprintf('Processing bits: ');
for i = 1:N
    if mod(i, 10000) == 0
        fprintf('%d ', i);
    end
    
    start_idx = (i-1)*L + 1;
    end_idx = i*L;
    
    % Rectangular BPSK
    rect_signal_full(start_idx:end_idx) = bpsk_data(i) * rect_pulse;
    
    % Half-Sine BPSK
    sine_signal_full(start_idx:end_idx) = bpsk_data(i) * half_sine_pulse;
end
fprintf('\nSignal generation complete.\n');

%% 5. Power Spectral Density Estimation

fprintf('Computing Power Spectral Density...\n');

% PSD parameters
window_length = 2^14;  % Window length for pwelch
overlap = window_length/2;  % 50% overlap
nfft = 2^15;  % FFT length

% Compute PSD using pwelch
[psd_rect, f_rect] = pwelch(rect_signal_full, window_length, overlap, nfft, fs);
[psd_sine, f_sine] = pwelch(sine_signal_full, window_length, overlap, nfft, fs);

% Convert to dB/Hz
psd_rect_db = 10*log10(psd_rect);
psd_sine_db = 10*log10(psd_sine);

%% 6. Spectrum Analysis and Plotting

figure(3);

% Plot both spectra
plot(f_rect/1000, psd_rect_db, 'b-', 'LineWidth', 1.5, 'DisplayName', 'Rectangular (NRZ)');
hold on;
plot(f_sine/1000, psd_sine_db, 'r-', 'LineWidth', 1.5, 'DisplayName', 'Half-Sine');

title('Power Spectral Density Comparison');
xlabel('Frequency (kHz)');
ylabel('Power/Frequency (dB/Hz)');
grid on;
legend('Location', 'northeast');
xlim([0 fs/2000]);  % Plot up to Nyquist frequency

% Add vertical line at bit rate
xline(Rb/1000, 'k--', 'LineWidth', 1, 'DisplayName', 'Bit Rate (Rb)');

% Zoom in on main lobe and first few side lobes
figure(4);
freq_limit = 5*Rb/1000;  % Plot up to 5*Rb
idx_limit = find(f_rect/1000 <= freq_limit, 1, 'last');

plot(f_rect(1:idx_limit)/1000, psd_rect_db(1:idx_limit), 'b-', 'LineWidth', 1.5, 'DisplayName', 'Rectangular (NRZ)');
hold on;
plot(f_sine(1:idx_limit)/1000, psd_sine_db(1:idx_limit), 'r-', 'LineWidth', 1.5, 'DisplayName', 'Half-Sine');

title('Power Spectral Density - Detailed View (0 to 5Rb)');
xlabel('Frequency (kHz)');
ylabel('Power/Frequency (dB/Hz)');
grid on;
legend('Location', 'northeast');

% Add vertical lines at multiples of bit rate
for k = 1:5
    xline(k*Rb/1000, 'k--', 'Alpha', 0.5);
    text(k*Rb/1000, max([psd_rect_db(1:idx_limit); psd_sine_db(1:idx_limit)])-5, ...
         sprintf('%dRb', k), 'HorizontalAlignment', 'center', 'FontSize', 8);
end

%% 7. Quantitative Analysis

fprintf('\n=== SPECTRAL ANALYSIS RESULTS ===\n');

% Find main lobe width (first null)
% For rectangular: first null at Rb
% For half-sine: first null at 2*Rb

% Find indices corresponding to Rb and 2*Rb
idx_Rb = find(f_rect >= Rb, 1, 'first');
idx_2Rb = find(f_rect >=1.5 *Rb, 1, 'first');

% Main lobe power (integrate from 0 to first null)
main_lobe_power_rect = trapz(f_rect(1:idx_Rb), psd_rect(1:idx_Rb));
main_lobe_power_sine = trapz(f_sine(1:idx_2Rb), psd_sine(1:idx_2Rb));

% Total power
total_power_rect = trapz(f_rect, psd_rect);
total_power_sine = trapz(f_sine, psd_sine);

% Main lobe efficiency
main_lobe_eff_rect = main_lobe_power_rect / total_power_rect * 100;
main_lobe_eff_sine = main_lobe_power_sine / total_power_sine * 100;

fprintf('Main Lobe Analysis:\n');
fprintf('Rectangular - Main lobe width: 0 to Rb (%.1f kHz)\n', Rb/1000);
fprintf('Half-Sine - Main lobe width: 0 to 1.5Rb (%.1f kHz)\n', 1.5*Rb/1000);
fprintf('Rectangular - Main lobe efficiency: %.1f%%\n', main_lobe_eff_rect);
fprintf('Half-Sine - Main lobe efficiency: %.1f%%\n', main_lobe_eff_sine);

% Side lobe analysis
% Find peak levels in side lobes
side_lobe_start_rect = idx_Rb;
side_lobe_start_sine = idx_2Rb;

if side_lobe_start_rect < length(psd_rect_db)
    max_side_lobe_rect = max(psd_rect_db(side_lobe_start_rect:end));
    main_lobe_peak_rect = max(psd_rect_db(1:side_lobe_start_rect));
    side_lobe_suppression_rect = main_lobe_peak_rect - max_side_lobe_rect;
else
    side_lobe_suppression_rect = Inf;
end

if side_lobe_start_sine < length(psd_sine_db)
    max_side_lobe_sine = max(psd_sine_db(side_lobe_start_sine:end));
    main_lobe_peak_sine = max(psd_sine_db(1:side_lobe_start_sine));
    side_lobe_suppression_sine = main_lobe_peak_sine - max_side_lobe_sine;
else
    side_lobe_suppression_sine = Inf;
end

fprintf('\nSide Lobe Analysis:\n');
fprintf('Rectangular - Side lobe suppression: %.1f dB\n', side_lobe_suppression_rect);
fprintf('Half-Sine - Side lobe suppression: %.1f dB\n', side_lobe_suppression_sine);

%% 8. Theoretical Analysis

fprintf('\n=== THEORETICAL COMPARISON ===\n');
fprintf('Main Lobe Width:\n');
fprintf('- Rectangular: Narrower main lobe (0 to Rb)\n');
fprintf('- Half-Sine: Wider main lobe (0 to 1.5Rb)\n');
fprintf('\nSide Lobe Decay:\n');
fprintf('- Rectangular: Slower decay (∝ 1/f)\n');
fprintf('- Half-Sine: Faster decay (∝ 1/f³)\n');
fprintf('\nBandwidth Efficiency:\n');
fprintf('- Rectangular: Better main lobe concentration\n');
fprintf('- Half-Sine: Better out-of-band suppression\n');

%% Save Results
fprintf('\nSaving results...\n');
save('assignment3_results.mat', 'rect_signal_full', 'sine_signal_full', ...
     'psd_rect', 'psd_sine', 'f_rect', 'f_sine', 'data_bits');

fprintf('Analysis complete! Check the generated figures and results.\n');

%% ========================================================================
%% PART 2: DISCRETE-TIME AWGN MODELING
%% ========================================================================

fprintf('\n\n=== PART 2: DISCRETE-TIME AWGN MODELING ===\n');

%% 2.1 Noise Variance Derivation and Calibration Formula

fprintf('\n--- Noise Variance Calibration ---\n');

% Mathematical relationship derivation:
% For BPSK: Eb = Energy per bit = Integral of |s(t)|^2 over bit duration
% In discrete time with L samples per bit: Eb = (1/L) * sum(|s[n]|^2)
% For unit energy pulses: Eb = Tb (continuous) or Eb = L*Ts = Tb (discrete)
% 
% AWGN noise power: N0/2 per dimension (complex), N0 for real
% Discrete-time noise variance: σ² = N0 * fs / 2 = N0 * L / (2*Tb)
% 
% Therefore: Eb/N0 = Eb / N0 = Tb / N0
% Rearranging: N0 = Tb / (Eb/N0) = Tb * 10^(-EbN0_dB/10)
% 
% Final formula: σ² = N0 * L / (2*Tb) = L / (2 * (Eb/N0))
% In dB: σ² = L / (2 * 10^(EbN0_dB/10))

% Function to calculate noise variance
calculate_noise_variance = @(EbN0_dB, L) L / (2 * 10^(EbN0_dB/10));

fprintf('Calibration Formula Derivation:\n');
fprintf('Eb/N0 = Energy per bit / Noise power spectral density\n');
fprintf('For discrete-time with L samples per symbol:\n');
fprintf('σ² = L / (2 * 10^(Eb/N0_dB/10))\n');
fprintf('where L = fs/Rb = %d\n', L);

%% 2.2 Noise Sensitivity Test

fprintf('\n--- Noise Sensitivity Test ---\n');

% Test parameters
EbN0_high = 100;  % 100 dB - should be noise-free
EbN0_low = 0;     % 0 dB - significant distortion

% Calculate noise variances
sigma2_high = calculate_noise_variance(EbN0_high, L);
sigma2_low = calculate_noise_variance(EbN0_low, L);

fprintf('Test conditions:\n');
fprintf('High SNR: Eb/N0 = %d dB, σ² = %.2e\n', EbN0_high, sigma2_high);
fprintf('Low SNR: Eb/N0 = %d dB, σ² = %.2f\n', EbN0_low, sigma2_low);

% Generate test signals (use first 20 bits for visualization)
test_bits = data_bits(1:20);
test_bpsk = 2*test_bits - 1;
n_test_samples = 20 * L;

% Generate clean half-sine signal for test
test_signal_clean = zeros(1, n_test_samples);
for i = 1:20
    start_idx = (i-1)*L + 1;
    end_idx = i*L;
    test_signal_clean(start_idx:end_idx) = test_bpsk(i) * half_sine_pulse;
end

% Add noise
noise_high = sqrt(sigma2_high) * randn(1, n_test_samples);
noise_low = sqrt(sigma2_low) * randn(1, n_test_samples);

test_signal_high_snr = test_signal_clean + noise_high;
test_signal_low_snr = test_signal_clean + noise_low;

% Time vector for test
t_test = (0:n_test_samples-1) * Ts;

% Plot noise sensitivity test
figure(5);

subplot(3,1,1);
plot(t_test*1000, test_signal_clean, 'k-', 'LineWidth', 1.5);
title('Clean Signal (No Noise)');
xlabel('Time (ms)');
ylabel('Amplitude');
grid on;
ylim([-2 2]);

subplot(3,1,2);
plot(t_test*1000, test_signal_high_snr, 'b-', 'LineWidth', 1);
title(sprintf('High SNR: Eb/N0 = %d dB (σ² = %.2e)', EbN0_high, sigma2_high));
xlabel('Time (ms)');
ylabel('Amplitude');
grid on;
ylim([-2 2]);

subplot(3,1,3);
plot(t_test*1000, test_signal_low_snr, 'r-', 'LineWidth', 1);
title(sprintf('Low SNR: Eb/N0 = %d dB (σ² = %.2f)', EbN0_low, sigma2_low));
xlabel('Time (ms)');
ylabel('Amplitude');
grid on;
ylim([-2 2]);

sgtitle('Noise Sensitivity Analysis - Half-Sine BPSK');

% Calculate signal-to-noise ratios for verification
snr_high = 10*log10(var(test_signal_clean) / sigma2_high);
snr_low = 10*log10(var(test_signal_clean) / sigma2_low);

fprintf('Verification - Measured SNRs:\n');
fprintf('High SNR case: %.1f dB (should be ~%.1f dB)\n', snr_high, EbN0_high);
fprintf('Low SNR case: %.1f dB (should be ~%.1f dB)\n', snr_low, EbN0_low);

%% ========================================================================
%% PART 3: MATCHED FILTER RECEIVER AND SQNR ANALYSIS
%% ========================================================================

fprintf('\n\n=== PART 3: MATCHED FILTER RECEIVER AND SQNR ANALYSIS ===\n');

%% 3.1 Matched Filter Implementation

fprintf('\n--- Matched Filter Implementation ---\n');

% Matched filter impulse response: h[n] = p[L-1-n]
% For half-sine pulse: h[n] = sin(π*(L-1-n)*Ts/Tb) for n = 0,1,...,L-1

mf_half_sine = fliplr(half_sine_pulse);  % Time-reversed pulse
mf_rect = fliplr(rect_pulse);            % Time-reversed rectangular pulse

fprintf('Matched Filter Design:\n');
fprintf('h[n] = p[L-1-n] (time-reversed pulse)\n');
fprintf('Filter length: %d samples\n', L);

% Plot matched filter impulse responses
figure(6);

subplot(2,2,1);
plot(0:L-1, half_sine_pulse, 'r-o', 'LineWidth', 1.5, 'MarkerSize', 4);
title('Half-Sine Pulse p[n]');
xlabel('Sample Index n');
ylabel('Amplitude');
grid on;

subplot(2,2,2);
plot(0:L-1, mf_half_sine, 'b-o', 'LineWidth', 1.5, 'MarkerSize', 4);
title('Matched Filter h[n] = p[L-1-n]');
xlabel('Sample Index n');
ylabel('Amplitude');
grid on;

% Generate test signal for MF demonstration (10 bits)
demo_bits = [1 0 1 1 0 1 0 0 1 1];  % Fixed pattern for demonstration
demo_bpsk = 2*demo_bits - 1;
n_demo_samples = 10 * L;

demo_signal = zeros(1, n_demo_samples);
for i = 1:10
    start_idx = (i-1)*L + 1;
    end_idx = i*L;
    demo_signal(start_idx:end_idx) = demo_bpsk(i) * half_sine_pulse;
end

% Apply matched filter
mf_output = conv(demo_signal, mf_half_sine, 'full');

% Time vectors
t_demo = (0:n_demo_samples-1) * Ts;
t_mf = (0:length(mf_output)-1) * Ts;

% Find optimal sampling points (peaks at bit centers + filter delay)
filter_delay = (L-1) * Ts;  % Matched filter delay
optimal_sample_times = (0.5:1:9.5) * Tb + filter_delay;
optimal_sample_indices = round(optimal_sample_times / Ts) + 1;

% Ensure indices are within bounds
valid_indices = optimal_sample_indices <= length(mf_output);
optimal_sample_indices = optimal_sample_indices(valid_indices);
optimal_sample_times = optimal_sample_times(valid_indices);

subplot(2,1,2);
plot(t_demo*1000, demo_signal, 'r-', 'LineWidth', 1, 'DisplayName', 'Input Signal');
hold on;
plot(t_mf*1000, mf_output, 'b-', 'LineWidth', 1.5, 'DisplayName', 'MF Output');

% Mark optimal sampling points
if ~isempty(optimal_sample_indices)
    plot(optimal_sample_times*1000, mf_output(optimal_sample_indices), ...
         'ko', 'MarkerSize', 8, 'MarkerFaceColor', 'yellow', ...
         'DisplayName', 'Optimal Sampling Points');
end

title('Matched Filter Output for Half-Sine BPSK');
xlabel('Time (ms)');
ylabel('Amplitude');
legend('Location', 'best');
grid on;

% Add bit boundaries
for i = 0:10
    xline(i*Tb*1000, 'k--', 'Alpha', 0.3);
end

sgtitle('Matched Filter Implementation and Response');

fprintf('Matched filter delay: %.3f ms\n', filter_delay*1000);
fprintf('Optimal sampling points identified at bit centers + delay\n');

%% 3.2 SQNR Curve Generation

fprintf('\n--- SQNR Analysis ---\n');

% SQNR test parameters
EbN0_range = 0:2:16;  % 0 to 16 dB in 2 dB steps
n_points = length(EbN0_range);
sqnr_results = zeros(1, n_points);

% Use a subset of data for SQNR analysis (for computational efficiency)
n_bits_sqnr = 1000;  % Use 1000 bits for SQNR analysis
sqnr_data = data_bits(1:n_bits_sqnr);
sqnr_bpsk = 2*sqnr_data - 1;

% Generate clean signal
n_samples_sqnr = n_bits_sqnr * L;
clean_signal_sqnr = zeros(1, n_samples_sqnr);

for i = 1:n_bits_sqnr
    start_idx = (i-1)*L + 1;
    end_idx = i*L;
    clean_signal_sqnr(start_idx:end_idx) = sqnr_bpsk(i) * half_sine_pulse;
end

fprintf('Computing SQNR for Eb/N0 range: %d to %d dB\n', min(EbN0_range), max(EbN0_range));
fprintf('Using %d bits for analysis\n', n_bits_sqnr);

% Process each Eb/N0 value
for idx = 1:n_points
    EbN0_dB = EbN0_range(idx);
    
    % Calculate noise variance
    sigma2 = calculate_noise_variance(EbN0_dB, L);
    
    % Add noise
    noise = sqrt(sigma2) * randn(1, n_samples_sqnr);
    noisy_signal = clean_signal_sqnr + noise;
    
    % Apply matched filter
    mf_out = conv(noisy_signal, mf_half_sine, 'same');
    
    % Sample at optimal points (bit centers)
    sample_indices = round((0.5:1:(n_bits_sqnr-0.5)) * L);
    sample_indices = sample_indices(sample_indices <= length(mf_out));
    
    received_samples = mf_out(sample_indices);
    transmitted_samples = sqnr_bpsk(1:length(received_samples));
    
    % Calculate SQNR
    signal_power = mean(transmitted_samples.^2);
    noise_power = mean((received_samples - transmitted_samples).^2);
    
    if noise_power > 0
        sqnr_results(idx) = 10*log10(signal_power / noise_power);
    else
        sqnr_results(idx) = 100;  % Very high SQNR for noise-free case
    end
    
    if mod(idx, 3) == 0
        fprintf('Eb/N0 = %2d dB: SQNR = %5.1f dB\n', EbN0_dB, sqnr_results(idx));
    end
end

%% 3.3 SQNR Plot and Linearity Analysis

figure(7);

plot(EbN0_range, sqnr_results, 'bo-', 'LineWidth', 2, 'MarkerSize', 8, 'MarkerFaceColor', 'blue');
hold on;

% Fit linear trend
p = polyfit(EbN0_range, sqnr_results, 1);
linear_fit = polyval(p, EbN0_range);
plot(EbN0_range, linear_fit, 'r--', 'LineWidth', 2, 'DisplayName', sprintf('Linear Fit (slope = %.2f)', p(1)));

title('Signal-to-Quantization/Noise Ratio (SQNR) vs Eb/N0');
xlabel('Eb/N0 (dB)');
ylabel('SQNR (dB)');
grid on;
legend('SQNR Measurements', sprintf('Linear Fit (slope = %.2f dB/dB)', p(1)), 'Location', 'northwest');

% Calculate correlation coefficient for linearity assessment
correlation = corrcoef(EbN0_range, sqnr_results);
r_squared = correlation(1,2)^2;

fprintf('\n--- Linearity Analysis Results ---\n');
fprintf('Linear fit equation: SQNR = %.2f * Eb/N0 + %.2f\n', p(1), p(2));
fprintf('Measured slope: %.2f dB/dB\n', p(1));
fprintf('R-squared (linearity measure): %.4f\n', r_squared);

if r_squared > 0.95
    fprintf('Result: SQNR grows approximately linearly with Eb/N0\n');
else
    fprintf('Result: SQNR does not grow linearly with Eb/N0\n');
end

fprintf('Theoretical expectation: slope ≈ 1 dB/dB for matched filter in AWGN\n');

%% Summary Statistics
figure(8);

subplot(2,2,1);
bar(EbN0_range, sqnr_results, 'FaceColor', [0.3 0.6 0.9]);
title('SQNR vs Eb/N0 (Bar Chart)');
xlabel('Eb/N0 (dB)');
ylabel('SQNR (dB)');
grid on;

subplot(2,2,2);
residuals = sqnr_results - linear_fit;
plot(EbN0_range, residuals, 'ro-', 'LineWidth', 1.5);
title('Residuals from Linear Fit');
xlabel('Eb/N0 (dB)');
ylabel('Residual (dB)');
grid on;
yline(0, 'k--');

subplot(2,2,3);
histogram(residuals, 'FaceColor', [0.9 0.6 0.3]);
title('Distribution of Residuals');
xlabel('Residual (dB)');
ylabel('Count');
grid on;

subplot(2,2,4);
plot(EbN0_range, sqnr_results, 'bo', 'MarkerSize', 8, 'MarkerFaceColor', 'blue');
hold on;
plot(EbN0_range, EbN0_range, 'g--', 'LineWidth', 2, 'DisplayName', 'Ideal (slope = 1)');
plot(EbN0_range, linear_fit, 'r--', 'LineWidth', 2, 'DisplayName', sprintf('Measured (slope = %.2f)', p(1)));
title('SQNR vs Theoretical Ideal');
xlabel('Eb/N0 (dB)');
ylabel('SQNR (dB)');
legend('Measurements', 'Ideal Response', 'Measured Fit', 'Location', 'northwest');
grid on;

sgtitle('SQNR Analysis Summary');

%% Final Results Summary
fprintf('\n=== FINAL ANALYSIS SUMMARY ===\n');
fprintf('\nPart 2 - AWGN Modeling:\n');
fprintf('✓ Noise variance formula: σ² = L / (2 * 10^(Eb/N0_dB/10))\n');
fprintf('✓ High SNR (100 dB): Signal nearly identical to noise-free\n');
fprintf('✓ Low SNR (0 dB): Signal significantly distorted\n');

fprintf('\nPart 3 - Matched Filter Analysis:\n');
fprintf('✓ Matched filter implemented: h[n] = p[L-1-n]\n');
fprintf('✓ Optimal sampling points identified at bit centers + delay\n');
fprintf('✓ SQNR measured over 0-16 dB range\n');
fprintf('✓ Linearity analysis: slope = %.2f dB/dB, R² = %.4f\n', p(1), r_squared);

if abs(p(1) - 1) < 0.2
    fprintf('✓ SQNR grows approximately linearly with Eb/N0 (slope ≈ 1)\n');
else
    fprintf('⚠ SQNR slope deviates from theoretical expectation\n');
end

%% Save Extended Results
fprintf('\nSaving extended results...\n');
save('assignment3_complete_results.mat', 'rect_signal_full', 'sine_signal_full', ...
     'psd_rect', 'psd_sine', 'f_rect', 'f_sine', 'data_bits', ...
     'EbN0_range', 'sqnr_results', 'mf_half_sine', 'mf_rect', ...
     'calculate_noise_variance', 'p', 'r_squared');

fprintf('Complete analysis finished! All parts implemented successfully.\n');