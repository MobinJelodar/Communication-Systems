%% Communication Systems - Computer Assignment 3
%% PART 8: EFFECT OF CUT-OFF FREQUENCY MISMATCH
%% Sharif University of Technology - Department of Electrical Engineering

clear all; close all; clc;

fprintf('=== PART 8: EFFECT OF CUT-OFF FREQUENCY MISMATCH ===\n');

%% System Parameters
Ac = 2;     % Signal amplitude
N0 = 0.1;   % Noise PSD
fc = 1;     % Carrier frequency (Hz)
R = 1;      % Resistance (Ohms)
C = 1;      % Capacitance (Farads)
RC = R * C;

fprintf('System Parameters:\n');
fprintf('Signal amplitude: Ac = %.1f\n', Ac);
fprintf('Noise PSD: N₀ = %.2f\n', N0);
fprintf('Carrier frequency: fc = %.1f Hz\n', fc);
fprintf('RC time constant: %.1f s\n', RC);

%% 8.1 SNR Calculation for W = fc

fprintf('\n--- 8.1 SNR Analysis for W = fc ---\n');

% SNR function from Part 7
snr_function = @(W) (Ac^2/N0) * (pi*RC*fc^2/(1+4*pi^2*(RC)^2*fc^2)) * ...
                    (1/(2*pi*RC*W - atan(2*pi*RC*W)));
% Case 1: W = fc
W_equal_fc = fc;
SNR_W_equal_fc = snr_function(W_equal_fc);

fprintf('Case 1: W = fc = %.1f Hz\n', W_equal_fc);
fprintf('SNR = %.4f (%.2f dB)\n', SNR_W_equal_fc, 10*log10(SNR_W_equal_fc));

% Case 2: W → ∞ (theoretical limit)
% For W → ∞, arctan(2πRCW) → π/2
% SNR_inf = (Ac²/N₀) * (πRC*fc²/(1+4π²(RC)²fc²)) * (2πRCW - π/2)
% As W → ∞, this grows without bound, but practically we need to consider
% the physical limitations. Let's use a very large W for comparison.

W_large = 1000; % Practically infinite compared to fc
SNR_W_large = snr_function(W_large);

fprintf('Case 2: W = %.0f Hz (≈ ∞)\n', W_large);
fprintf('SNR = %.4f (%.2f dB)\n', SNR_W_large, 10*log10(SNR_W_large));

% Signal Power Loss Calculation
% The signal power loss is the difference in SNR between W = fc and W → ∞
signal_power_loss_linear = SNR_W_large - SNR_W_equal_fc;
signal_power_loss_dB = 10*log10(SNR_W_large) - 10*log10(SNR_W_equal_fc);

fprintf('\nSignal Power Loss Analysis:\n');
fprintf('SNR difference (linear): %.4f\n', signal_power_loss_linear);
fprintf('Signal power loss: %.2f dB\n', signal_power_loss_dB);

% More accurate calculation using the theoretical limit
% For large W, SNR ≈ (Ac²/N₀) * (πRC*fc²/(1+4π²(RC)²fc²)) * 2πRCW
% The ratio SNR(∞)/SNR(fc) can be calculated more precisely

A_factor = Ac^2/N0;
B_factor = pi*RC*fc^2/(1+4*pi^2*(RC)^2*fc^2);

% For W = fc
C_fc = 2*pi*RC*fc - atan(2*pi*RC*fc);
SNR_fc_exact = A_factor * B_factor * C_fc;

% For W → ∞, we can use the asymptotic expansion
% arctan(x) ≈ π/2 - 1/x for large x
% So C(W) ≈ 2πRCW - π/2 for large W

fprintf('\nExact Calculations:\n');
fprintf('For W = fc: C(fc) = 2πRC*fc - arctan(2πRC*fc) = %.4f\n', C_fc);
fprintf('arctan(2πRC*fc) = arctan(%.2f) = %.4f\n', 2*pi*RC*fc, atan(2*pi*RC*fc));

%% 8.2 Power Spectral Density Analysis

fprintf('\n--- 8.2 Output Noise PSD Analysis ---\n');

% System parameters for PSD analysis
W_psd = 10;  % Hz
RC_psd = 1;  % s

fprintf('PSD Analysis Parameters:\n');
fprintf('LPF bandwidth: W = %.1f Hz\n', W_psd);
fprintf('RC time constant: %.1f s\n', RC_psd);

% Frequency range for PSD plotting
f = linspace(-15, 15, 3000);

% Input noise PSD (white noise)
S_input = N0/2 * ones(size(f)); % Two-sided PSD

% RC high-pass filter transfer function magnitude squared
H_RC_mag_sq = (2*pi*f*RC_psd).^2 ./ (1 + (2*pi*f*RC_psd).^2);

% Ideal LPF transfer function
H_LPF = double(abs(f) <= W_psd);

% Combined system transfer function magnitude squared
H_total_mag_sq = H_RC_mag_sq .* H_LPF;

% Output noise PSD
S_output = S_input .* H_total_mag_sq;

% Plot the noise PSD
figure(1);

subplot(2,2,1);
plot(f, S_input, 'b-', 'LineWidth', 2);
title('Input Noise PSD');
xlabel('Frequency (Hz)');
ylabel('S_{input}(f)');
grid on;
xlim([-15 15]);
ylim([0 max(S_input)*1.1]);

subplot(2,2,2);
plot(f, sqrt(H_RC_mag_sq), 'r-', 'LineWidth', 2);
title('RC High-Pass Filter |H_{RC}(f)|');
xlabel('Frequency (Hz)');
ylabel('|H_{RC}(f)|');
grid on;
xlim([-15 15]);

subplot(2,2,3);
plot(f, H_LPF, 'g-', 'LineWidth', 2);
title('Ideal Low-Pass Filter |H_{LPF}(f)|');
xlabel('Frequency (Hz)');
ylabel('|H_{LPF}(f)|');
grid on;
xlim([-15 15]);
ylim([0 1.2]);

subplot(2,2,4);
plot(f, S_output, 'k-', 'LineWidth', 2);
title('Output Noise PSD');
xlabel('Frequency (Hz)');
ylabel('S_{output}(f)');
grid on;
xlim([-15 15]);

sgtitle(sprintf('Noise PSD Analysis (W = %.1f Hz, RC = %.1f s)', W_psd, RC_psd));

%% 8.3 Noise Spectrum Shape Analysis

fprintf('\nNoise Spectrum Shape Analysis:\n');

% The output noise PSD has the shape:
% S_output(f) = (N₀/2) * (2πfRC)² / (1 + (2πfRC)²) for |f| ≤ W
% This is zero for |f| > W

% Key characteristics:
% 1. Zero at f = 0 (high-pass characteristic)
% 2. Increases as f² for small f
% 3. Approaches N₀/2 for large f (within the passband)
% 4. Sharp cutoff at f = ±W

% Calculate some key values
f_test_points = [0, 0.1, 0.5, 1, 2, 5, W_psd];
S_test_values = zeros(size(f_test_points));

for i = 1:length(f_test_points)
    f_val = f_test_points(i);
    if abs(f_val) <= W_psd
        S_test_values(i) = (N0/2) * (2*pi*f_val*RC_psd)^2 / (1 + (2*pi*f_val*RC_psd)^2);
    else
        S_test_values(i) = 0;
    end
end

fprintf('Output noise PSD at key frequencies:\n');
for i = 1:length(f_test_points)
    fprintf('f = %4.1f Hz: S_output = %.4f\n', f_test_points(i), S_test_values(i));
end

% Asymptotic behavior
fprintf('\nAsymptotic Behavior:\n');
fprintf('For f → 0: S_output(f) ≈ (N₀/2) * (2πfRC)² (quadratic rise)\n');
fprintf('For f → ∞: S_output(f) → N₀/2 (approaches white noise level)\n');
fprintf('Sharp cutoff at f = ±W due to ideal LPF\n');

%% 8.4 Total Noise Power Calculation

fprintf('\n--- 8.4 Total Output Noise Power ---\n');

% Calculate total noise power by integrating the PSD
% P_noise = ∫ S_output(f) df from -∞ to +∞
% Due to symmetry: P_noise = 2 * ∫₀^W S_output(f) df

% Analytical integration:
% ∫₀^W (N₀/2) * (2πfRC)² / (1 + (2πfRC)²) df
% Let u = 2πfRC, then du = 2πRC df, so df = du/(2πRC)
% ∫₀^(2πWRC) (N₀/2) * u² / (1 + u²) * du/(2πRC)
% = (N₀/2) / (2πRC) * ∫₀^(2πWRC) u² / (1 + u²) du
% = (N₀/2) / (2πRC) * [u - arctan(u)]₀^(2πWRC)
% = (N₀/2) / (2πRC) * [2πWRC - arctan(2πWRC)]

u_limit = 2*pi*W_psd*RC_psd;
integral_result = u_limit - atan(u_limit);
P_noise_analytical = 2 * (N0/2) / (2*pi*RC_psd) * integral_result;

% Numerical integration for verification
df = f(2) - f(1);
P_noise_numerical = sum(S_output) * df;

fprintf('Total Output Noise Power:\n');
fprintf('Analytical: P_noise = %.6f\n', P_noise_analytical);
fprintf('Numerical:  P_noise = %.6f\n', P_noise_numerical);
fprintf('Relative error: %.2f%%\n', abs(P_noise_analytical - P_noise_numerical)/P_noise_analytical * 100);

% Compare with white noise case (no filtering)
P_noise_white = N0 * W_psd; % White noise power in bandwidth W
fprintf('\nComparison with white noise:\n');
fprintf('White noise power (N₀*W): %.6f\n', P_noise_white);
fprintf('Filtered noise power: %.6f\n', P_noise_analytical);
fprintf('Noise reduction factor: %.2f (%.1f dB)\n', ...
        P_noise_white/P_noise_analytical, 10*log10(P_noise_white/P_noise_analytical));

%% 8.5 Detailed Shape Analysis

figure(2);

% Plot on linear and log scales to show different aspects
subplot(2,2,1);
plot(f, S_output, 'b-', 'LineWidth', 2);
title('Output Noise PSD (Linear Scale)');
xlabel('Frequency (Hz)');
ylabel('S_{output}(f)');
grid on;
xlim([-12 12]);

subplot(2,2,2);
semilogy(f(f>0), S_output(f>0), 'r-', 'LineWidth', 2);
title('Output Noise PSD (Log Scale, Positive f)');
xlabel('Frequency (Hz)');
ylabel('S_{output}(f) (log)');
grid on;
xlim([0.01 12]);

subplot(2,2,3);
% Show the high-pass characteristic more clearly
f_zoom = linspace(0, 2, 1000);
S_zoom = (N0/2) * (2*pi*f_zoom*RC_psd).^2 ./ (1 + (2*pi*f_zoom*RC_psd).^2);
S_zoom(f_zoom > W_psd) = 0;

plot(f_zoom, S_zoom, 'g-', 'LineWidth', 2);
hold on;
plot(f_zoom, (N0/2) * (2*pi*f_zoom*RC_psd).^2, 'g--', 'LineWidth', 1, 'DisplayName', 'f² asymptote');
title('Low Frequency Behavior');
xlabel('Frequency (Hz)');
ylabel('S_{output}(f)');
legend('Actual PSD', 'f² asymptote', 'Location', 'best');
grid on;

subplot(2,2,4);
% Show the approach to white noise level
f_high = linspace(1, W_psd, 1000);
S_high = (N0/2) * (2*pi*f_high*RC_psd).^2 ./ (1 + (2*pi*f_high*RC_psd).^2);

plot(f_high, S_high, 'm-', 'LineWidth', 2);
hold on;
yline(N0/2, 'k--', 'LineWidth', 1, 'DisplayName', 'White noise level');
title('High Frequency Behavior');
xlabel('Frequency (Hz)');
ylabel('S_{output}(f)');
legend('Filtered PSD', 'White noise level', 'Location', 'best');
grid on;

sgtitle('Detailed Noise Spectrum Shape Analysis');

%% Summary
fprintf('\n=== PART 8 SUMMARY ===\n');
fprintf('✓ SNR Analysis for W = fc:\n');
fprintf('  - SNR(W=fc) = %.2f dB\n', 10*log10(SNR_W_equal_fc));
fprintf('  - Signal power loss compared to W→∞: %.1f dB\n', signal_power_loss_dB);

fprintf('✓ Output Noise PSD Characteristics:\n');
fprintf('  - Zero at DC (high-pass effect)\n');
fprintf('  - Quadratic rise for low frequencies (∝ f²)\n');
fprintf('  - Approaches white noise level for high frequencies\n');
fprintf('  - Sharp cutoff at f = ±W (ideal LPF effect)\n');

fprintf('✓ Total noise power: %.4f (%.1f dB below white noise)\n', ...
        P_noise_analytical, 10*log10(P_noise_white/P_noise_analytical));

%% Save Results
save('part8_cutoff_results.mat', 'W_equal_fc', 'SNR_W_equal_fc', 'signal_power_loss_dB', ...
     'f', 'S_output', 'P_noise_analytical', 'W_psd', 'RC_psd');

fprintf('\nPart 8 analysis complete! Results saved to part8_cutoff_results.mat\n');