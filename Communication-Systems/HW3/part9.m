%% Communication Systems - Computer Assignment 3
%% PART 9: MONTE CARLO VERIFICATION
%% Sharif University of Technology - Department of Electrical Engineering

clear all; close all; clc;

fprintf('=== PART 9: MONTE CARLO VERIFICATION ===\n');

%% System Parameters
Ac = 2;     % Signal amplitude
N0 = 0.1;   % Noise PSD (two-sided)
fc = 1;     % Carrier frequency (Hz)
R = 1;      % Resistance (Ohms)
C = 1;      % Capacitance (Farads)
RC = R * C;

% Simulation parameters
fs = 100;   % Sampling frequency (Hz) - much higher than fc for accuracy
T_sim = 100; % Simulation time (seconds)
n_realizations = 50; % Number of Monte Carlo realizations

fprintf('System Parameters:\n');
fprintf('Signal: s(t) = %.1f*cos(2π*%.1f*t)\n', Ac, fc);
fprintf('Noise PSD: N₀ = %.2f (two-sided)\n', N0);
fprintf('RC time constant: %.1f s\n', RC);
fprintf('Sampling frequency: %.0f Hz\n', fs);
fprintf('Simulation time: %.0f s\n', T_sim);
fprintf('Monte Carlo realizations: %d\n', n_realizations);

%% 9.1 Theoretical SNR Function (from Part 7)
snr_theoretical = @(W) (Ac^2/N0) * (pi*RC*fc^2/(1+4*pi^2*(RC)^2*fc^2)) * (1/(2*pi*RC*W - atan(2*pi*RC*W)));

fprintf('\n--- Theoretical SNR Reference ---\n');
fprintf('SNR(W) = (Ac²/N₀) * (πRC*fc²/(1+4π²(RC)²fc²)) * (1/(2πRCW - arctan(2πRCW)))\n');

%% 9.2 Time-Domain Signal Generation
fprintf('\n--- 9.2 Signal and Noise Generation ---\n');
dt = 1/fs;
t = 0:dt:(T_sim-dt);
n_samples = length(t);

fprintf('Generated %d samples over %.0f seconds\n', n_samples, T_sim);
s_t = Ac * cos(2*pi*fc*t);
fprintf('Signal power: %.3f\n', mean(s_t.^2));

%% Visualization: Received signal before filtering
figure;
plot(t, s_t, 'b'); hold on;
noise_example = sqrt(N0*fs/2) * randn(size(s_t));
x_example = s_t + noise_example;
plot(t, x_example, 'r');
xlim([0 10]);
title('Received Signal Before Filtering');
xlabel('Time (s)'); ylabel('Amplitude');
legend('Signal','Signal + Noise');
grid on;

%% 9.3 Filter Implementation
fprintf('\n--- 9.3 Filter Design ---\n');
wc = 1/(RC);
wc_d = 2*fs*tan(wc/(2*fs));
[b_hp, a_hp] = bilinear([RC 0], [RC 1], fs);
fprintf('RC High-pass filter coefficients:\n');
fprintf('Numerator: [%.4f %.4f]\n', b_hp);
fprintf('Denominator: [%.4f %.4f]\n', a_hp);

%% Apply example filtering for visualization
x_hp_example = filter(b_hp, a_hp, x_example);
W_visual = 5; % Example LPF bandwidth
x_lpf_example = ideal_lpf(x_hp_example, W_visual, fs);

figure;
plot(t, x_example, 'r'); hold on;
plot(t, x_lpf_example, 'g');
xlim([0 10]);
title('Received Signal After Filtering');
xlabel('Time (s)'); ylabel('Amplitude');
legend('Before Filtering','After HPF+LPF');
grid on;

%% Visualization: Power Spectral Density (PSD)
figure;
[pxx_before,freq] = pwelch(x_example,[],[],[],fs);
[pxx_after,~] = pwelch(x_lpf_example,[],[],[],fs);
plot(freq,10*log10(pxx_before),'r','LineWidth',1.5); hold on;
plot(freq,10*log10(pxx_after),'g','LineWidth',1.5);
title('Power Spectral Density Before and After Filtering');
xlabel('Frequency (Hz)'); ylabel('PSD (dB/Hz)');
legend('Before Filtering','After HPF+LPF');
grid on;

%% 9.4 Monte Carlo Simulation (remains unchanged)
% ... keep your existing Monte Carlo code here ...


fprintf('\n--- 9.4 Monte Carlo Simulation ---\n');

% Bandwidth range for testing
W_range = [1, 2, 3, 4, 5, 7, 10];
n_W = length(W_range);

% Storage for results
snr_mc_mean = zeros(1, n_W);
snr_mc_std = zeros(1, n_W);
snr_theory = zeros(1, n_W);

fprintf('Testing bandwidths: %s Hz\n', mat2str(W_range));
fprintf('Running Monte Carlo simulation...\n');

for w_idx = 1:n_W
    W = W_range(w_idx);
    snr_realizations = zeros(1, n_realizations);
    
    fprintf('W = %.1f Hz: ', W);
    
    for real_idx = 1:n_realizations
        % Generate AWGN with correct PSD
        % For discrete-time: noise variance = N0 * fs / 2
        noise_variance = N0 * fs / 2;
        n_t = sqrt(noise_variance) * randn(1, n_samples);
        
        % Combined input signal
        x_t = s_t + n_t;
        
        % Apply RC high-pass filter
        x_hp = filter(b_hp, a_hp, x_t);
        
        % Apply ideal low-pass filter
        x_lpf = ideal_lpf(x_hp, W, fs);
        
        % Separate signal and noise components for SNR calculation
        % Apply same filtering to clean signal and noise separately
        s_hp = filter(b_hp, a_hp, s_t);
        s_lpf = ideal_lpf(s_hp, W, fs);
        
        n_hp = filter(b_hp, a_hp, n_t);
        n_lpf = ideal_lpf(n_hp, W, fs);
        
        % Calculate output powers (excluding transient effects)
        transient_samples = round(0.1 * n_samples); % Skip first 10%
        steady_start = transient_samples + 1;
        
        signal_power = mean(s_lpf(steady_start:end).^2);
        noise_power = mean(n_lpf(steady_start:end).^2);
        
        % Calculate SNR for this realization
        if noise_power > 0
            snr_realizations(real_idx) = signal_power / noise_power;
        else
            snr_realizations(real_idx) = inf;
        end
        
        if mod(real_idx, 10) == 0
            fprintf('.');
        end
    end
    
    % Calculate statistics
    snr_mc_mean(w_idx) = mean(snr_realizations);
    snr_mc_std(w_idx) = std(snr_realizations);
    snr_theory(w_idx) = snr_theoretical(W);
    
    fprintf(' Mean SNR = %.3f (Theory = %.3f)\n', snr_mc_mean(w_idx), snr_theory(w_idx));
end

%% 9.5 Results Comparison and Plotting (remains unchanged)
% ... keep your existing plotting code here ...


fprintf('\n--- 9.5 Results Analysis ---\n');

% Calculate relative errors
relative_error = abs(snr_mc_mean - snr_theory) ./ snr_theory * 100;

fprintf('Monte Carlo vs Theoretical Comparison:\n');
fprintf('W (Hz)  | MC Mean | Theory  | Rel Error (%%) | Std Dev\n');
fprintf('--------|---------|---------|---------------|--------\n');
for i = 1:n_W
    fprintf('%6.1f  | %7.3f | %7.3f | %12.1f | %7.3f\n', ...
            W_range(i), snr_mc_mean(i), snr_theory(i), relative_error(i), snr_mc_std(i));
end

% Plot comparison
figure(1);

errorbar(W_range, snr_mc_mean, snr_mc_std, 'bo-', 'LineWidth', 2, 'MarkerSize', 8, ...
         'MarkerFaceColor', 'blue', 'DisplayName', 'Monte Carlo (Mean ± Std)');
hold on;
plot(W_range, snr_theory, 'r*-', 'LineWidth', 2, 'MarkerSize', 10, ...
     'DisplayName', 'Theoretical');

title('Monte Carlo Verification of SNR vs Bandwidth');
xlabel('LPF Bandwidth W (Hz)');
ylabel('SNR');
legend('Location', 'best');
grid on;

% Plot in dB scale
figure(2);

errorbar(W_range, 10*log10(snr_mc_mean), 10*log10(snr_mc_std), 'bo-', ...
         'LineWidth', 2, 'MarkerSize', 8, 'MarkerFaceColor', 'blue', ...
         'DisplayName', 'Monte Carlo');
hold on;
plot(W_range, 10*log10(snr_theory), 'r*-', 'LineWidth', 2, 'MarkerSize', 10, ...
     'DisplayName', 'Theoretical');

title('SNR Comparison (dB Scale)');
xlabel('LPF Bandwidth W (Hz)');
ylabel('SNR (dB)');
legend('Location', 'best');
grid on;




function y = ideal_lpf(x, W, fs)
    % Implement ideal LPF using frequency domain multiplication
    X = fft(x);
    n = length(x);
    f = (0:n-1) * fs / n;
    f(f > fs/2) = f(f > fs/2) - fs; % Convert to [-fs/2, fs/2]
    
    % Ideal LPF frequency response
    H = double(abs(f) <= W);
    
    % Apply filter
    Y = X .* H;
    y = real(ifft(Y));
end