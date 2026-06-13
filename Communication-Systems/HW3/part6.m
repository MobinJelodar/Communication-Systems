%% Communication Systems - Computer Assignment 3
%% PART 6: SYSTEM FREQUENCY RESPONSE ANALYSIS
%% Sharif University of Technology - Department of Electrical Engineering

clear all; close all; clc;

fprintf('=== PART 6: SYSTEM FREQUENCY RESPONSE ANALYSIS ===\n');

%% System Parameters
R = 1;      % Resistance (Ohms)
C = 1;      % Capacitance (Farads)  
W = 5;      % LPF bandwidth (Hz)
Ac = 2;     % Signal amplitude
N0 = 0.1;   % Noise PSD
fc = 1;     % Carrier frequency (Hz)

fprintf('System Parameters:\n');
fprintf('R = %.1f Ohm, C = %.1f F\n', R, C);
fprintf('LPF bandwidth W = %.1f Hz\n', W);
fprintf('Signal: r(t) = %.1f*cos(2π*%.1f*t)\n', Ac, fc);
fprintf('Noise PSD: N₀ = %.2f\n', N0);

%% 6.1 Transfer Function Derivation

fprintf('\n--- 6.1 Transfer Function Analysis ---\n');

% RC High-pass filter transfer function
% H_RC(f) = j2πfRC / (1 + j2πfRC)
% |H_RC(f)|² = (2πfRC)² / (1 + (2πfRC)²)

% Ideal Low-pass filter transfer function
% H_LPF(f) = 1 for |f| ≤ W, 0 for |f| > W

% Combined transfer function magnitude squared
% |V(f)|² = |H_RC(f)|² * |H_LPF(f)|²

fprintf('Transfer Function Components:\n');
fprintf('RC High-pass: H_RC(f) = j2πfRC / (1 + j2πfRC)\n');
fprintf('Ideal LPF:    H_LPF(f) = rect(f/2W)\n');
fprintf('Combined:     V(f) = H_RC(f) * H_LPF(f)\n');
fprintf('Magnitude²:   |V(f)|² = (2πfRC)² / (1 + (2πfRC)²) for |f| ≤ W\n');

%% 6.2 Plot Transfer Function

% Frequency range for plotting
f = linspace(-10, 10, 2000);
RC = R * C;

% RC high-pass magnitude squared
H_RC_mag_sq = (2*pi*f*RC).^2 ./ (1 + (2*pi*f*RC).^2);

% Ideal LPF response
H_LPF = double(abs(f) <= W);

% Combined response magnitude squared
V_mag_sq = H_RC_mag_sq .* H_LPF;

% Combined response magnitude
V_mag = sqrt(V_mag_sq);

figure(1);

subplot(2,2,1);
plot(f, sqrt(H_RC_mag_sq), 'b-', 'LineWidth', 2);
title('RC High-Pass Filter |H_{RC}(f)|');
xlabel('Frequency (Hz)');
ylabel('Magnitude');
grid on;
xlim([-10 10]);

subplot(2,2,2);
plot(f, H_LPF, 'r-', 'LineWidth', 2);
title('Ideal Low-Pass Filter |H_{LPF}(f)|');
xlabel('Frequency (Hz)');
ylabel('Magnitude');
grid on;
xlim([-10 10]);
ylim([0 1.2]);

subplot(2,2,3);
plot(f, V_mag, 'g-', 'LineWidth', 2);
title('Combined System |V(f)|');
xlabel('Frequency (Hz)');
ylabel('Magnitude');
grid on;
xlim([-10 10]);

subplot(2,2,4);
plot(f, 20*log10(V_mag + eps), 'k-', 'LineWidth', 2);
title('Combined System |V(f)| (dB)');
xlabel('Frequency (Hz)');
ylabel('Magnitude (dB)');
grid on;
xlim([-10 10]);

sgtitle(sprintf('System Transfer Functions (R=C=%.1f, W=%.1f Hz)', R, W));

% Identify effective passband
% Find -3dB points
V_max = max(V_mag);
V_3dB = V_max / sqrt(2);

% Find frequencies where |V(f)| = V_3dB
f_positive = f(f > 0 & f <= W);
V_positive = V_mag(f > 0 & f <= W);

if any(V_positive >= V_3dB)
    f_low = interp1(V_positive, f_positive, V_3dB, 'linear', 'extrap');
    f_high = W; % Limited by LPF
    
    fprintf('\nEffective Passband Analysis:\n');
    fprintf('Maximum gain: %.3f at f = %.2f Hz\n', V_max, f_positive(V_positive == max(V_positive)));
    fprintf('-3dB bandwidth: %.2f Hz to %.2f Hz\n', f_low, f_high);
    fprintf('Effective bandwidth: %.2f Hz\n', f_high - f_low);
else
    fprintf('\nSystem has significant attenuation across the band\n');
end

