%% Communication Systems - Computer Assignment 3
%% PART 3: MATCHED FILTER RECEIVER AND SQNR ANALYSIS
%% Sharif University of Technology - Department of Electrical Engineering

clear all; close all; clc;

%% System Parameters (same as previous parts)
Rb = 1e3;           % Bit rate (bps)
Tb = 1/Rb;          % Bit duration (s)
N = 1e5;            % Number of bits
fs = 20*Rb;         % Sampling frequency (Hz)
Ts = 1/fs;          % Sampling period (s)
L = 20;             % Samples per symbol

fprintf('=== PART 3: MATCHED FILTER RECEIVER AND SQNR ANALYSIS ===\n');
fprintf('System Parameters:\n');
fprintf('Bit rate (Rb): %d bps\n', Rb);
fprintf('Sampling frequency (fs): %d Hz\n', fs);
fprintf('Samples per symbol (L): %d\n', L);

%% Load or Generate Required Data and Pulse Shapes

% Generate random binary data
data_bits = randi([0 1], 1, N);

% Time vector for one symbol period
t_symbol = 0:Ts:(Tb-Ts);  % [0, Tb) with L samples

% Define pulse shapes
half_sine_pulse = sin(pi * t_symbol / Tb);
rect_pulse = ones(1, L);

% Noise variance calculation function (from Part 2)
calculate_noise_variance = @(EbN0_dB, L) L / (2 * 10^(EbN0_dB/10));

%% 3.1 Matched Filter Implementation

fprintf('\n--- 3.1 Matched Filter Implementation ---\n');

% Matched Filter Design Theory:
% For optimal detection in AWGN, the matched filter impulse response is:
% h(t) = k * p*(T-t) where p*(t) is complex conjugate of pulse p(t)
% For real pulses: h(t) = k * p(T-t) (time-reversed)
% In discrete time: h[n] = k * p[L-1-n] for n = 0,1,...,L-1

% Design matched filters
mf_half_sine = fliplr(half_sine_pulse);  % h[n] = p[L-1-n]
mf_rect = fliplr(rect_pulse);            % h[n] = p[L-1-n]

fprintf('Matched Filter Design:\n');
fprintf('Impulse response: h[n] = p[L-1-n] (time-reversed pulse)\n');
fprintf('Filter length: %d samples\n', L);
fprintf('Filter delay: %d samples = %.3f ms\n', L-1, (L-1)*Ts*1000);

% Visualize pulse shapes and their matched filters
figure(1);

subplot(2,2,1);
stem(0:L-1, half_sine_pulse, 'r', 'LineWidth', 1.5, 'MarkerSize', 6);
title('Half-Sine Pulse p[n]');
xlabel('Sample Index n');
ylabel('Amplitude');
grid on;
ylim([0 1.1]);

subplot(2,2,2);
stem(0:L-1, mf_half_sine, 'b', 'LineWidth', 1.5, 'MarkerSize', 6);
title('Half-Sine Matched Filter h[n]');
xlabel('Sample Index n');
ylabel('Amplitude');
grid on;
ylim([0 1.1]);

subplot(2,2,3);
stem(0:L-1, rect_pulse, 'r', 'LineWidth', 1.5, 'MarkerSize', 6);
title('Rectangular Pulse p[n]');
xlabel('Sample Index n');
ylabel('Amplitude');
grid on;
ylim([0 1.1]);

subplot(2,2,4);
stem(0:L-1, mf_rect, 'b', 'LineWidth', 1.5, 'MarkerSize', 6);
title('Rectangular Matched Filter h[n]');
xlabel('Sample Index n');
ylabel('Amplitude');
grid on;
ylim([0 1.1]);

sgtitle('Pulse Shapes and Their Matched Filters');

%% Demonstrate Matched Filter Response

fprintf('\n--- Matched Filter Response Demonstration ---\n');

% Create demonstration signal with known bit pattern
demo_bits = [1 0 1 1 0 1 0 0 1 1];  % 10-bit test pattern
demo_bpsk = 2*demo_bits - 1;        % Convert to BPSK: 0→-1, 1→+1
n_demo_bits = length(demo_bits);
n_demo_samples = n_demo_bits * L;

fprintf('Demo pattern: %s\n', num2str(demo_bits));
fprintf('BPSK values: %s\n', num2str(demo_bpsk));

% Generate demonstration signals
demo_signal_sine = zeros(1, n_demo_samples);
demo_signal_rect = zeros(1, n_demo_samples);

for i = 1:n_demo_bits
    start_idx = (i-1)*L + 1;
    end_idx = i*L;
    demo_signal_sine(start_idx:end_idx) = demo_bpsk(i) * half_sine_pulse;
    demo_signal_rect(start_idx:end_idx) = demo_bpsk(i) * rect_pulse;
end

% Apply matched filters
mf_output_sine = conv(demo_signal_sine, mf_half_sine, 'full');
mf_output_rect = conv(demo_signal_rect, mf_rect, 'full');

% Time vectors
t_demo = (0:n_demo_samples-1) * Ts;
t_mf_sine = (0:length(mf_output_sine)-1) * Ts;
t_mf_rect = (0:length(mf_output_rect)-1) * Ts;

% Calculate optimal sampling points
% Peak occurs at bit center + filter delay
filter_delay = (L-1) * Ts;
optimal_times = ((0:n_demo_bits-1) ) * Tb + filter_delay;
optimal_indices_sine = round(optimal_times / Ts) ;
optimal_indices_rect = round(optimal_times / Ts) + 1;

% Ensure indices are within bounds
valid_sine = optimal_indices_sine <= length(mf_output_sine);
valid_rect = optimal_indices_rect <= length(mf_output_rect);
optimal_indices_sine = optimal_indices_sine(valid_sine);
optimal_indices_rect = optimal_indices_rect(valid_rect);
optimal_times_sine = optimal_times(valid_sine);
optimal_times_rect = optimal_times(valid_rect);

%% Plot Matched Filter Outputs

figure(2);

% Half-Sine case
subplot(2,1,1);
plot(t_demo*1000, demo_signal_sine, 'r-', 'LineWidth', 1.5, 'DisplayName', 'Input Signal');
hold on;
plot(t_mf_sine*1000, mf_output_sine, 'b-', 'LineWidth', 2, 'DisplayName', 'MF Output');

% Mark optimal sampling points
if ~isempty(optimal_indices_sine)
    plot(optimal_times_sine*1000, mf_output_sine(optimal_indices_sine), ...
         'ko', 'MarkerSize', 10, 'MarkerFaceColor', 'yellow', ...
         'DisplayName', 'Optimal Sampling Points');
    
    % Display sampled values
    sampled_values_sine = mf_output_sine(optimal_indices_sine);
    for i = 1:length(sampled_values_sine)
        text(optimal_times_sine(i)*1000, sampled_values_sine(i) + 2, ...
             sprintf('%.1f', sampled_values_sine(i)), ...
             'HorizontalAlignment', 'center', 'FontSize', 8, ...
             'BackgroundColor', 'white');
    end
end

title('Half-Sine BPSK: Matched Filter Output and Optimal Sampling');
xlabel('Time (ms)');
ylabel('Amplitude');
legend('Location', 'best');
grid on;

% Add bit boundaries
for i = 0:n_demo_bits
    xline(i*Tb*1000, 'k--', 'Alpha', 0.3);
end

% Rectangular case
subplot(2,1,2);
plot(t_demo*1000, demo_signal_rect, 'r-', 'LineWidth', 1.5, 'DisplayName', 'Input Signal');
hold on;
plot(t_mf_rect*1000, mf_output_rect, 'b-', 'LineWidth', 2, 'DisplayName', 'MF Output');

% Mark optimal sampling points
if ~isempty(optimal_indices_rect)
    plot(optimal_times_rect*1000, mf_output_rect(optimal_indices_rect), ...
         'ko', 'MarkerSize', 10, 'MarkerFaceColor', 'yellow', ...
         'DisplayName', 'Optimal Sampling Points');
    
    % Display sampled values
    sampled_values_rect = mf_output_rect(optimal_indices_rect);
    for i = 1:length(sampled_values_rect)
        text(optimal_times_rect(i)*1000, sampled_values_rect(i) + 2, ...
             sprintf('%.1f', sampled_values_rect(i)), ...
             'HorizontalAlignment', 'center', 'FontSize', 8, ...
             'BackgroundColor', 'white');
    end
end

title('Rectangular BPSK: Matched Filter Output and Optimal Sampling');
xlabel('Time (ms)');
ylabel('Amplitude');
legend('Location', 'best');
grid on;

% Add bit boundaries
for i = 0:n_demo_bits
    xline(i*Tb*1000, 'k--', 'Alpha', 0.3);
end

sgtitle('Matched Filter Implementation and Peak Detection');

fprintf('Optimal sampling delay: %.3f ms\n', filter_delay*1000);
fprintf('Peak values correspond to transmitted bit amplitudes (±1)\n');

%% 3.2 SQNR Curve Generation

fprintf('\n--- 3.2 SQNR Analysis ---\n');

% SQNR analysis parameters
EbN0_range = 0:2:16;  % 0 to 16 dB in 2 dB steps
n_EbN0_points = length(EbN0_range);
sqnr_sine = zeros(1, n_EbN0_points);
sqnr_rect = zeros(1, n_EbN0_points);

% Use subset of data for SQNR analysis (computational efficiency)
n_bits_sqnr = 1000;  % 1000 bits for statistical accuracy
sqnr_data = data_bits(1:n_bits_sqnr);
sqnr_bpsk = 2*sqnr_data - 1;  % Convert to BPSK
n_samples_sqnr = n_bits_sqnr * L;

fprintf('SQNR Analysis Parameters:\n');
fprintf('Eb/N₀ range: %d to %d dB (step: %d dB)\n', ...
        min(EbN0_range), max(EbN0_range), EbN0_range(2)-EbN0_range(1));
fprintf('Analysis length: %d bits (%d samples)\n', n_bits_sqnr, n_samples_sqnr);

% Generate clean signals for SQNR analysis
clean_signal_sine = zeros(1, n_samples_sqnr);
clean_signal_rect = zeros(1, n_samples_sqnr);

for i = 1:n_bits_sqnr
    start_idx = (i-1)*L + 1;
    end_idx = i*L;
    clean_signal_sine(start_idx:end_idx) = sqnr_bpsk(i) * half_sine_pulse;
    clean_signal_rect(start_idx:end_idx) = sqnr_bpsk(i) * rect_pulse;
end

% Process each Eb/N0 value
fprintf('\nProcessing SQNR calculations:\n');
for idx = 1:n_EbN0_points
    EbN0_dB = EbN0_range(idx);
    
    % Calculate noise variance
    sigma2 = calculate_noise_variance(EbN0_dB, L);
    
    % Generate noise
    rng(100 + idx); % Different seed for each SNR point
    noise = sqrt(sigma2) * randn(1, n_samples_sqnr);
    
    % Add noise to signals
    noisy_signal_sine = clean_signal_sine + noise;
    noisy_signal_rect = clean_signal_rect + noise;
    
    % Apply matched filters
    mf_out_sine = conv(noisy_signal_sine, mf_half_sine, 'same');
    mf_out_rect = conv(noisy_signal_rect, mf_rect, 'same');
    
    % Optimal sampling (at bit centers)
    sample_indices = round(((0:n_bits_sqnr-1) + 0.5) * L);
    sample_indices = sample_indices(sample_indices <= length(mf_out_sine));
    
    % Extract samples
    received_sine = mf_out_sine(sample_indices);
    received_rect = mf_out_rect(sample_indices);
    transmitted = sqnr_bpsk(1:length(sample_indices));
    
    % Calculate SQNR for both pulse shapes
    % SQNR = 10*log10(Signal Power / Quantization Noise Power)
    signal_power = mean(transmitted.^2);
    
    quant_noise_power_sine = mean((received_sine - transmitted).^2);
    quant_noise_power_rect = mean((received_rect - transmitted).^2);
    
    if quant_noise_power_sine > 0
        sqnr_sine(idx) = 10*log10(signal_power / quant_noise_power_sine);
    else
        sqnr_sine(idx) = 100;  % Very high SQNR for noise-free case
    end
    
    if quant_noise_power_rect > 0
        sqnr_rect(idx) = 10*log10(signal_power / quant_noise_power_rect);
    else
        sqnr_rect(idx) = 100;  % Very high SQNR for noise-free case
    end
    
    fprintf('Eb/N₀ = %2d dB: SQNR_sine = %5.1f dB, SQNR_rect = %5.1f dB\n', ...
            EbN0_dB, sqnr_sine(idx), sqnr_rect(idx));
end

%% 3.3 SQNR Plot and Linearity Analysis

fprintf('\n--- 3.3 Linearity Analysis ---\n');

% Plot SQNR curves
figure(3);

plot(EbN0_range, sqnr_sine, 'ro-', 'LineWidth', 2, 'MarkerSize', 8, ...
     'MarkerFaceColor', 'red', 'DisplayName', 'Half-Sine');
hold on;
plot(EbN0_range, sqnr_rect, 'bs-', 'LineWidth', 2, 'MarkerSize', 8, ...
     'MarkerFaceColor', 'blue', 'DisplayName', 'Rectangular');

% Fit linear trends
p_sine = polyfit(EbN0_range, sqnr_sine, 1);
p_rect = polyfit(EbN0_range, sqnr_rect, 1);

linear_fit_sine = polyval(p_sine, EbN0_range);
linear_fit_rect = polyval(p_rect, EbN0_range);

plot(EbN0_range, linear_fit_sine, 'r--', 'LineWidth', 2, ...
     'DisplayName', sprintf('Half-Sine Linear Fit (slope = %.2f)', p_sine(1)));
plot(EbN0_range, linear_fit_rect, 'b--', 'LineWidth', 2, ...
     'DisplayName', sprintf('Rectangular Linear Fit (slope = %.2f)', p_rect(1)));

% Add ideal slope reference
plot(EbN0_range, EbN0_range, 'k:', 'LineWidth', 2, ...
     'DisplayName', 'Ideal (slope = 1.0)');

title('Signal-to-Quantization/Noise Ratio (SQNR) vs Eb/N₀');
xlabel('Eb/N₀ (dB)');
ylabel('SQNR (dB)');
grid on;
legend('Location', 'northwest');
xlim([min(EbN0_range)-1, max(EbN0_range)+1]);

% Calculate correlation coefficients for linearity assessment
corr_sine = corrcoef(EbN0_range, sqnr_sine);
corr_rect = corrcoef(EbN0_range, sqnr_rect);
r2_sine = corr_sine(1,2)^2;
r2_rect = corr_rect(1,2)^2;

fprintf('Linear Fit Results:\n');
fprintf('Half-Sine Pulse:\n');
fprintf('  Equation: SQNR = %.2f * Eb/N₀ + %.2f\n', p_sine(1), p_sine(2));
fprintf('  Slope: %.2f dB/dB\n', p_sine(1));
fprintf('  R-squared: %.4f\n', r2_sine);

fprintf('Rectangular Pulse:\n');
fprintf('  Equation: SQNR = %.2f * Eb/N₀ + %.2f\n', p_rect(1), p_rect(2));
fprintf('  Slope: %.2f dB/dB\n', p_rect(1));
fprintf('  R-squared: %.4f\n', r2_rect);

% Linearity assessment
fprintf('\nLinearity Assessment:\n');
if r2_sine > 0.95
    fprintf('✓ Half-Sine: SQNR grows approximately linearly with Eb/N₀\n');
else
    fprintf('✗ Half-Sine: SQNR does not grow linearly with Eb/N₀\n');
end

if r2_rect > 0.95
    fprintf('✓ Rectangular: SQNR grows approximately linearly with Eb/N₀\n');
else
    fprintf('✗ Rectangular: SQNR does not grow linearly with Eb/N₀\n');
end

fprintf('\nTheoretical Expectation:\n');
fprintf('For matched filter in AWGN: slope ≈ 1.0 dB/dB\n');
fprintf('Measured slopes: Half-Sine = %.2f, Rectangular = %.2f\n', p_sine(1), p_rect(1));

%% Detailed Analysis Plots

figure(4);

% Residual analysis
subplot(2,2,1);
residuals_sine = sqnr_sine - linear_fit_sine;
residuals_rect = sqnr_rect - linear_fit_rect;

plot(EbN0_range, residuals_sine, 'ro-', 'LineWidth', 1.5, 'DisplayName', 'Half-Sine');
hold on;
plot(EbN0_range, residuals_rect, 'bs-', 'LineWidth', 1.5, 'DisplayName', 'Rectangular');
yline(0, 'k--', 'LineWidth', 1);
title('Residuals from Linear Fit');
xlabel('Eb/N₀ (dB)');
ylabel('Residual (dB)');
legend('Location', 'best');
grid on;

% SQNR comparison bar chart
subplot(2,2,2);
x_pos = 1:length(EbN0_range);
bar_width = 0.35;
bar(x_pos - bar_width/2, sqnr_sine, bar_width, 'FaceColor', [1 0.6 0.6], 'DisplayName', 'Half-Sine');
hold on;
bar(x_pos + bar_width/2, sqnr_rect, bar_width, 'FaceColor', [0.6 0.6 1], 'DisplayName', 'Rectangular');
set(gca, 'XTick', x_pos, 'XTickLabel', EbN0_range);
title('SQNR Comparison');
xlabel('Eb/N₀ (dB)');
ylabel('SQNR (dB)');
legend('Location', 'northwest');
grid on;

% Slope comparison
subplot(2,2,3);
slopes = [p_sine(1), p_rect(1), 1.0];  % Measured slopes + ideal
slope_labels = {'Half-Sine', 'Rectangular', 'Ideal'};
colors = [1 0.6 0.6; 0.6 0.6 1; 0.6 0.6 0.6];
bar(slopes, 'FaceColor', 'flat', 'CData', colors);
set(gca, 'XTickLabel', slope_labels);
title('Measured vs Ideal Slope');
ylabel('Slope (dB/dB)');
yline(1.0, 'k--', 'LineWidth', 2, 'DisplayName', 'Ideal');
grid on;

% R-squared comparison
subplot(2,2,4);
r_squared_values = [r2_sine, r2_rect];
r_squared_labels = {'Half-Sine', 'Rectangular'};
bar(r_squared_values, 'FaceColor', [0.8 0.8 0.8]);
set(gca, 'XTickLabel', r_squared_labels);
title('Linearity Quality (R²)');
ylabel('R-squared');
yline(0.95, 'r--', 'LineWidth', 2, 'DisplayName', 'Good Linearity Threshold');
ylim([0.9 1.0]);
grid on;

sgtitle('Detailed SQNR Analysis');

%% Performance Summary

fprintf('\n=== PART 3 PERFORMANCE SUMMARY ===\n');

% Calculate average SQNR performance
avg_sqnr_sine = mean(sqnr_sine);
avg_sqnr_rect = mean(sqnr_rect);

fprintf('Average SQNR Performance:\n');
fprintf('Half-Sine: %.1f dB\n', avg_sqnr_sine);
fprintf('Rectangular: %.1f dB\n', avg_sqnr_rect);

if avg_sqnr_sine > avg_sqnr_rect
    fprintf('→ Half-Sine pulse provides better average SQNR\n');
else
    fprintf('→ Rectangular pulse provides better average SQNR\n');
end

% Slope deviation from ideal
slope_error_sine = abs(p_sine(1) - 1.0);
slope_error_rect = abs(p_rect(1) - 1.0);

fprintf('\nSlope Accuracy:\n');
fprintf('Half-Sine deviation from ideal: %.3f dB/dB\n', slope_error_sine);
fprintf('Rectangular deviation from ideal: %.3f dB/dB\n', slope_error_rect);

if slope_error_sine < slope_error_rect
    fprintf('→ Half-Sine shows better linearity\n');
else
    fprintf('→ Rectangular shows better linearity\n');
end

%% Final Summary

fprintf('\n=== PART 3 FINAL SUMMARY ===\n');
fprintf('✓ Matched Filter Implementation:\n');
fprintf('  - Impulse response: h[n] = p[L-1-n]\n');
fprintf('  - Filter delay: %d samples (%.3f ms)\n', L-1, (L-1)*Ts*1000);
fprintf('  - Optimal sampling at bit centers + delay\n');

fprintf('✓ SQNR Analysis Results:\n');
fprintf('  - Range tested: %d to %d dB\n', min(EbN0_range), max(EbN0_range));
fprintf('  - Half-Sine slope: %.2f dB/dB (R² = %.4f)\n', p_sine(1), r2_sine);
fprintf('  - Rectangular slope: %.2f dB/dB (R² = %.4f)\n', p_rect(1), r2_rect);

fprintf('✓ Linearity Verification:\n');
if min(r2_sine, r2_rect) > 0.95
    fprintf('  - Both pulse shapes show good linearity\n');
else
    fprintf('  - Linearity varies between pulse shapes\n');
end

fprintf('  - Theoretical expectation: slope ≈ 1.0 dB/dB\n');
fprintf('  - Closest to theory: ');
if slope_error_sine < slope_error_rect
    fprintf('Half-Sine (error = %.3f)\n', slope_error_sine);
else
    fprintf('Rectangular (error = %.3f)\n', slope_error_rect);
end

%% Save Results
save('part3_matched_filter_results.mat', 'EbN0_range', 'sqnr_sine', 'sqnr_rect', ...
     'mf_half_sine', 'mf_rect', 'p_sine', 'p_rect', 'r2_sine', 'r2_rect', ...
     'demo_signal_sine', 'mf_output_sine', 'optimal_times_sine');

fprintf('\nPart 3 analysis complete! Results saved to part3_matched_filter_results.mat\n');