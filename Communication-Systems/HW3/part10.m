%% Communication Systems - Computer Assignment 3
%% PART 10: EQUIVALENT NOISE BANDWIDTH (BONUS)
%% Sharif University of Technology - Department of Electrical Engineering

clear all; close all; clc;

fprintf('=== PART 10: EQUIVALENT NOISE BANDWIDTH (BONUS) ===\n');

%% System Parameters
R = 1;      % Resistance (Ohms)
C = 1;      % Capacitance (Farads)
W = 10;     % LPF bandwidth (Hz)
N0 = 0.1;   % Noise PSD

RC = R * C;

fprintf('System Parameters:\n');
fprintf('RC time constant: %.1f s\n', RC);
fprintf('LPF bandwidth: W = %.1f Hz\n', W);
fprintf('Noise PSD: N₀ = %.2f\n', N0);

%% 10.1 Equivalent Noise Bandwidth Definition

fprintf('\n--- 10.1 Equivalent Noise Bandwidth Theory ---\n');

fprintf('Definition:\n');
fprintf('Beq = (1/|H(0)|²) * ∫_{-∞}^{∞} |H(f)|² df\n');
fprintf('where H(f) is the system transfer function\n');
fprintf('\nFor noise analysis:\n');
fprintf('Beq is the bandwidth of an ideal rectangular filter that\n');
fprintf('passes the same noise power as the actual system\n');

%% 10.2 Mathematical Derivation for RC + LPF System

fprintf('\n--- 10.2 Mathematical Derivation ---\n');

% Combined system transfer function:
% H(f) = H_RC(f) * H_LPF(f)
% H_RC(f) = j2πfRC / (1 + j2πfRC)
% H_LPF(f) = rect(f/2W) = 1 for |f| ≤ W, 0 otherwise

% |H(f)|² = |H_RC(f)|² * |H_LPF(f)|²
% |H_RC(f)|² = (2πfRC)² / (1 + (2πfRC)²)
% |H_LPF(f)|² = 1 for |f| ≤ W, 0 otherwise

fprintf('System transfer function:\n');
fprintf('|H(f)|² = (2πfRC)² / (1 + (2πfRC)²) for |f| ≤ W\n');
fprintf('|H(f)|² = 0 for |f| > W\n');

% For the RC high-pass filter, H(0) = 0, so the standard definition
% doesn't apply directly. We need to use the noise bandwidth definition:
% 
% Total noise power = ∫_{-∞}^{∞} S_n(f) |H(f)|² df
% For white noise S_n(f) = N₀/2
% 
% Equivalent bandwidth is defined such that:
% P_noise = (N₀/2) * 2 * Beq = N₀ * Beq
% 
% Therefore: Beq = (1/N₀) * ∫_{-∞}^{∞} (N₀/2) |H(f)|² df = (1/2) * ∫_{-∞}^{∞} |H(f)|² df

fprintf('\nFor high-pass systems (H(0) = 0):\n');
fprintf('Beq = (1/2) * ∫_{-∞}^{∞} |H(f)|² df\n');
fprintf('Due to symmetry: Beq = ∫_{0}^{∞} |H(f)|² df\n');

%% 10.3 Analytical Calculation

fprintf('\n--- 10.3 Analytical Calculation ---\n');

% Beq = ∫₀^W (2πfRC)² / (1 + (2πfRC)²) df
% 
% Let u = 2πfRC, then du = 2πRC df, so df = du/(2πRC)
% When f = 0, u = 0
% When f = W, u = 2πWRC
% 
% Beq = ∫₀^(2πWRC) u² / (1 + u²) * du/(2πRC)
%     = (1/(2πRC)) * ∫₀^(2πWRC) u² / (1 + u²) du
% 
% The integral ∫ u² / (1 + u²) du = u - arctan(u) + C
% 
% Therefore:
% Beq = (1/(2πRC)) * [u - arctan(u)]₀^(2πWRC)
%     = (1/(2πRC)) * [2πWRC - arctan(2πWRC)]
%     = W - (1/(2πRC)) * arctan(2πWRC)

u_limit = 2*pi*W*RC;
Beq_analytical = W - (1/(2*pi*RC)) * atan(u_limit);

fprintf('Analytical derivation:\n');
fprintf('∫₀^W (2πfRC)² / (1 + (2πfRC)²) df\n');
fprintf('= (1/(2πRC)) * [2πWRC - arctan(2πWRC)]\n');
fprintf('= W - (1/(2πRC)) * arctan(2πWRC)\n');
fprintf('\nWith W = %.1f Hz, RC = %.1f s:\n', W, RC);
fprintf('2πWRC = %.3f\n', u_limit);
fprintf('arctan(2πWRC) = %.3f\n', atan(u_limit));
fprintf('Beq = %.1f - %.3f = %.3f Hz\n', W, atan(u_limit)/(2*pi*RC), Beq_analytical);

%% 10.4 Numerical Verification

fprintf('\n--- 10.4 Numerical Verification ---\n');

% Numerical integration
f = linspace(0, W, 10000);
df = f(2) - f(1);

% Transfer function magnitude squared
H_mag_sq = (2*pi*f*RC).^2 ./ (1 + (2*pi*f*RC).^2);
H_mag_sq(1) = 0; % Handle f=0 case

% Numerical integration
Beq_numerical = sum(H_mag_sq) * df;

fprintf('Numerical verification:\n');
fprintf('Integration points: %d\n', length(f));
fprintf('Frequency step: %.6f Hz\n', df);
fprintf('Beq (numerical): %.6f Hz\n', Beq_numerical);
fprintf('Beq (analytical): %.6f Hz\n', Beq_analytical);
fprintf('Relative error: %.3f%%\n', abs(Beq_numerical - Beq_analytical)/Beq_analytical * 100);

%% 10.5 Comparison with Different System Configurations

fprintf('\n--- 10.5 System Configuration Comparison ---\n');

% Test different W values
W_test = [1, 2, 5, 10, 20, 50];
Beq_test = zeros(size(W_test));

for i = 1:length(W_test)
    W_val = W_test(i);
    u_val = 2*pi*W_val*RC;
    Beq_test(i) = W_val - (1/(2*pi*RC)) * atan(u_val);
end

fprintf('Equivalent bandwidth vs LPF bandwidth:\n');
fprintf('W (Hz)  | Beq (Hz) | Ratio (Beq/W) | Reduction\n');
fprintf('--------|----------|---------------|----------\n');
for i = 1:length(W_test)
    ratio = Beq_test(i) / W_test(i);
    reduction = (1 - ratio) * 100;
    fprintf('%7.1f | %8.3f | %13.3f | %8.1f%%\n', ...
            W_test(i), Beq_test(i), ratio, reduction);
end

% Plot the relationship
figure(1);

subplot(2,2,1);
plot(W_test, Beq_test, 'bo-', 'LineWidth', 2, 'MarkerSize', 8, 'MarkerFaceColor', 'blue');
hold on;
plot(W_test, W_test, 'r--', 'LineWidth', 2, 'DisplayName', 'Beq = W (ideal)');
title('Equivalent Bandwidth vs LPF Bandwidth');
xlabel('LPF Bandwidth W (Hz)');
ylabel('Equivalent Bandwidth Beq (Hz)');
legend('Actual Beq', 'Ideal case', 'Location', 'best');
grid on;

subplot(2,2,2);
plot(W_test, Beq_test./W_test, 'go-', 'LineWidth', 2, 'MarkerSize', 8, 'MarkerFaceColor', 'green');
title('Bandwidth Efficiency (Beq/W)');
xlabel('LPF Bandwidth W (Hz)');
ylabel('Beq/W Ratio');
grid on;
ylim([0 1]);

% Show the transfer function for visualization
f_plot = linspace(0, 20, 2000);
H_plot = (2*pi*f_plot*RC).^2 ./ (1 + (2*pi*f_plot*RC).^2);
H_plot(f_plot > W) = 0; % Apply LPF

subplot(2,2,3);
plot(f_plot, H_plot, 'b-', 'LineWidth', 2);
hold on;
% Show equivalent rectangular filter
Beq_height = max(H_plot);
rectangle('Position', [0, 0, Beq_analytical, Beq_height], ...
          'EdgeColor', 'r', 'LineWidth', 2, 'LineStyle', '--');
title(sprintf('Transfer Function and Equivalent Filter (W=%.1f Hz)', W));
xlabel('Frequency (Hz)');
ylabel('|H(f)|²');
legend('Actual |H(f)|²', 'Equivalent rectangular', 'Location', 'best');
grid on;

subplot(2,2,4);
% Show noise power comparison
f_noise = linspace(0, W, 1000);
H_noise = (2*pi*f_noise*RC).^2 ./ (1 + (2*pi*f_noise*RC).^2);
noise_power_actual = (N0/2) * 2 * trapz(f_noise, H_noise); % Factor of 2 for two-sided
noise_power_equiv = N0 * Beq_analytical;

bar([1, 2], [noise_power_actual, noise_power_equiv], 'FaceColor', [0.7 0.7 0.9]);
set(gca, 'XTickLabel', {'Actual System', 'Equivalent Filter'});
title('Noise Power Comparison');
ylabel('Noise Power');
grid on;

% Add value labels
text(1, noise_power_actual + 0.001, sprintf('%.4f', noise_power_actual), ...
     'HorizontalAlignment', 'center');
text(2, noise_power_equiv + 0.001, sprintf('%.4f', noise_power_equiv), ...
     'HorizontalAlignment', 'center');

sgtitle('Equivalent Noise Bandwidth Analysis');

%% 10.6 Effect of RC Time Constant

fprintf('\n--- 10.6 Effect of RC Time Constant ---\n');

RC_values = [0.1, 0.5, 1, 2, 5];
W_fixed = 10; % Fixed LPF bandwidth

fprintf('Effect of RC time constant (W = %.1f Hz fixed):\n', W_fixed);
fprintf('RC (s) | Beq (Hz) | Efficiency | Corner freq (Hz)\n');
fprintf('-------|----------|------------|------------------\n');

Beq_RC = zeros(size(RC_values));
for i = 1:length(RC_values)
    RC_val = RC_values(i);
    u_val = 2*pi*W_fixed*RC_val;
    Beq_RC(i) = W_fixed - (1/(2*pi*RC_val)) * atan(u_val);
    efficiency = Beq_RC(i) / W_fixed;
    corner_freq = 1/(2*pi*RC_val); % -3dB frequency of RC filter
    
    fprintf('%6.1f | %8.3f | %10.3f | %16.2f\n', ...
            RC_val, Beq_RC(i), efficiency, corner_freq);
end

figure(2);

subplot(1,2,1);
plot(RC_values, Beq_RC, 'mo-', 'LineWidth', 2, 'MarkerSize', 8, 'MarkerFaceColor', 'magenta');
title(sprintf('Beq vs RC Time Constant (W = %.1f Hz)', W_fixed));
xlabel('RC Time Constant (s)');
ylabel('Equivalent Bandwidth (Hz)');
grid on;

subplot(1,2,2);
plot(RC_values, Beq_RC/W_fixed, 'co-', 'LineWidth', 2, 'MarkerSize', 8, 'MarkerFaceColor', 'cyan');
title('Bandwidth Efficiency vs RC');
xlabel('RC Time Constant (s)');
ylabel('Beq/W Ratio');
grid on;

%% 10.7 Conceptual Analysis: Butterworth Filter Comparison

fprintf('\n--- 10.7 Butterworth Filter Comparison ---\n');

fprintf('Conceptual Analysis:\n');
fprintf('Current system: RC high-pass (1st order) + Ideal LPF\n');
fprintf('Alternative: 2nd-order Butterworth high-pass + Ideal LPF\n');
fprintf('\nExpected changes with Butterworth filter:\n');

% Butterworth filter has steeper roll-off
fprintf('1. Steeper roll-off: Better stopband rejection\n');
fprintf('2. Flatter passband: More uniform frequency response\n');
fprintf('3. Different noise bandwidth: Typically smaller Beq\n');
fprintf('4. Phase response: Different group delay characteristics\n');

% Qualitative comparison
fprintf('\nNoise Power Comparison:\n');
fprintf('- RC filter: Gradual roll-off, more noise at low frequencies\n');
fprintf('- Butterworth: Sharper cutoff, less low-frequency noise\n');
fprintf('- Expected result: Lower output noise power with Butterworth\n');

% Theoretical Butterworth 2nd-order high-pass
% |H(f)|² = (f/fc)^4 / (1 + (f/fc)^4) where fc is cutoff frequency
fc_butterworth = 1/(2*pi*RC); % Same cutoff as RC filter

f_comp = linspace(0.01, 10, 1000);
H_RC_comp = (f_comp/(fc_butterworth)).^2 ./ (1 + (f_comp/(fc_butterworth)).^2);
H_Butterworth_comp = (f_comp/fc_butterworth).^4 ./ (1 + (f_comp/fc_butterworth).^4);

figure(3);

subplot(1,2,1);
loglog(f_comp, H_RC_comp, 'b-', 'LineWidth', 2, 'DisplayName', 'RC (1st order)');
hold on;
loglog(f_comp, H_Butterworth_comp, 'r-', 'LineWidth', 2, 'DisplayName', 'Butterworth (2nd order)');
xline(fc_butterworth, 'k--', 'LineWidth', 1, 'DisplayName', 'Cutoff frequency');
title('High-Pass Filter Comparison');
xlabel('Frequency (Hz)');
ylabel('|H(f)|²');
legend('Location', 'best');
grid on;

subplot(1,2,2);
semilogx(f_comp, 10*log10(H_RC_comp), 'b-', 'LineWidth', 2, 'DisplayName', 'RC');
hold on;
semilogx(f_comp, 10*log10(H_Butterworth_comp), 'r-', 'LineWidth', 2, 'DisplayName', 'Butterworth');
xline(fc_butterworth, 'k--', 'LineWidth', 1);
title('Magnitude Response (dB)');
xlabel('Frequency (Hz)');
ylabel('Magnitude (dB)');
legend('Location', 'best');
grid on;

% Estimate Butterworth equivalent bandwidth (numerical)
H_Butterworth_limited = H_Butterworth_comp;
H_Butterworth_limited(f_comp > W) = 0; % Apply same LPF
Beq_Butterworth = trapz(f_comp, H_Butterworth_limited);

fprintf('\nQuantitative Comparison (W = %.1f Hz):\n', W);
fprintf('RC filter Beq: %.3f Hz\n', Beq_analytical);
fprintf('Butterworth Beq (estimated): %.3f Hz\n', Beq_Butterworth);
fprintf('Noise reduction with Butterworth: %.1f%%\n', ...
        (1 - Beq_Butterworth/Beq_analytical) * 100);

%% Summary
fprintf('\n=== PART 10 SUMMARY ===\n');
fprintf('✓ Equivalent Noise Bandwidth Calculation:\n');
fprintf('  - Analytical formula: Beq = W - (1/(2πRC)) * arctan(2πWRC)\n');
fprintf('  - For W = %.1f Hz, RC = %.1f s: Beq = %.3f Hz\n', W, RC, Beq_analytical);
fprintf('  - Bandwidth efficiency: %.1f%% (%.1f%% reduction from ideal)\n', ...
        Beq_analytical/W*100, (1-Beq_analytical/W)*100);

fprintf('✓ System Analysis:\n');
fprintf('  - RC high-pass reduces effective bandwidth due to low-frequency attenuation\n');
fprintf('  - Larger RC → smaller Beq (more low-frequency rejection)\n');
fprintf('  - Equivalent rectangular filter concept validated numerically\n');

fprintf('✓ Butterworth Comparison:\n');
fprintf('  - 2nd-order Butterworth would provide ~%.1f%% noise reduction\n', ...
        (1 - Beq_Butterworth/Beq_analytical) * 100);
fprintf('  - Steeper roll-off reduces low-frequency noise contribution\n');
fprintf('  - Trade-off: complexity vs performance\n');

%% Save Results
save('part10_bandwidth_results.mat', 'Beq_analytical', 'Beq_numerical', ...
     'W_test', 'Beq_test', 'RC_values', 'Beq_RC', 'Beq_Butterworth');

fprintf('\nPart 10 analysis complete! Results saved to part10_bandwidth_results.mat\n');