%% Communication Systems - Computer Assignment 3
%% PART 7: SNR DERIVATION AND FUNCTIONAL PLOTTING
%% Sharif University of Technology - Department of Electrical Engineering

clear all; close all; clc;

fprintf('=== PART 7: SNR DERIVATION AND FUNCTIONAL PLOTTING ===\n');

%% System Parameters
Ac = 2;     % Signal amplitude
N0 = 0.1;   % Noise PSD
fc = 1;     % Carrier frequency (Hz)
R = 1;      % Resistance (Ohms)
C = 1;      % Capacitance (Farads)

fprintf('System Parameters:\n');
fprintf('Signal amplitude: Ac = %.1f\n', Ac);
fprintf('Noise PSD: N₀ = %.2f\n', N0);
fprintf('Carrier frequency: fc = %.1f Hz\n', fc);
fprintf('RC = %.1f\n', R*C);

%% 7.1 SNR Expression Analysis

fprintf('\n--- 7.1 Theoretical SNR Expression ---\n');

% Given theoretical SNR expression:
% SNR = (A²/N₀) * (πRC*fc²/(1+4π²(RC)²fc²)) * (1/(2πRCW - arctan(2πRCW)))

fprintf('Theoretical SNR Expression:\n');
fprintf('SNR = (Ac²/N₀) * (πRC*fc²/(1+4π²(RC)²fc²)) * (1/(2πRCW - arctan(2πRCW)))\n');

% Define SNR function
RC = R * C;
snr_function = @(W) (Ac^2/N0) * (pi*RC*fc^2/(1+4*pi^2*(RC)^2*fc^2)) * ...
                    (1/(2*pi*RC*W - atan(2*pi*RC*W)));

fprintf('\nWith given parameters:\n');
fprintf('Signal factor: Ac²/N₀ = %.1f\n', Ac^2/N0);
fprintf('RC factor: πRC*fc²/(1+4π²(RC)²fc²) = %.4f\n', ...
        pi*RC*fc^2/(1+4*pi^2*(RC)^2*fc^2));

%% 7.2 Plot SNR vs Bandwidth

fprintf('\n--- 7.2 SNR vs Bandwidth Analysis ---\n');

% Bandwidth range (W > fc as specified)
W_range = linspace(fc + 0.1, 20, 1000);
SNR_values = arrayfun(snr_function, W_range);

% Find optimal bandwidth
[SNR_max, max_idx] = max(SNR_values);
W_optimal = W_range(max_idx);

figure(1);

subplot(2,1,1);
plot(W_range, SNR_values, 'b-', 'LineWidth', 2);

title('Output SNR vs LPF Bandwidth W');
xlabel('Bandwidth W (Hz)');
ylabel('SNR');
grid on;
legend('SNR(W)', sprintf('Optimal: W=%.2f Hz', W_optimal), 'Location', 'best');

% Plot in dB
subplot(2,1,2);
plot(W_range, 10*log10(SNR_values), 'b-', 'LineWidth', 2);
hold on;
plot(W_optimal, 10*log10(SNR_max), 'ro', 'MarkerSize', 10, 'MarkerFaceColor', 'red');
title('Output SNR vs LPF Bandwidth W (dB scale)');
xlabel('Bandwidth W (Hz)');
ylabel('SNR (dB)');
grid on;
legend('SNR(W)', sprintf('Optimal: W=%.2f Hz', W_optimal), 'Location', 'best');

sgtitle(sprintf('SNR Analysis (Ac=%.1f, N₀=%.2f, fc=%.1f Hz)', Ac, N0, fc));

fprintf('Optimal Bandwidth Analysis:\n');
fprintf('Optimal bandwidth: W_opt = %.2f Hz\n', W_optimal);
fprintf('Maximum SNR: %.2f (%.1f dB)\n', SNR_max, 10*log10(SNR_max));




