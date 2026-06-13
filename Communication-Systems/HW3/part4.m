%% Communication Systems - Computer Assignment 3
%% PART 4: BER COMPARISON
%% Sharif University of Technology - Department of Electrical Engineering

clear all; close all; clc;

%% System Parameters
Rb = 1e3;           % Bit rate (bps)
Tb = 1/Rb;          % Bit duration (s)
fs = 20*Rb;         % Sampling frequency (Hz)
Ts = 1/fs;          % Sampling period (s)
L = 20;             % Samples per symbol

fprintf('=== PART 4: BER COMPARISON ===\n');
fprintf('System Parameters:\n');
fprintf('Bit rate (Rb): %d bps\n', Rb);
fprintf('Sampling frequency (fs): %d Hz\n', fs);
fprintf('Samples per symbol (L): %d\n', L);

%% Simulation Parameters
EbN0_range = 0:1:12;        % Eb/N0 range in dB
Ne_min = 200;               % Minimum number of errors
Nmax = 1e6;                 % Maximum number of bits
target_ber = 1e-3;          % Target BER for power penalty calculation

fprintf('\nSimulation Parameters:\n');
fprintf('Eb/N0 range: %d to %d dB\n', min(EbN0_range), max(EbN0_range));
fprintf('Minimum errors per point: %d\n', Ne_min);
fprintf('Maximum bits per point: %.0e\n', Nmax);
fprintf('Target BER: %.0e\n', target_ber);

%% Noise variance calculation function
calculate_noise_variance = @(EbN0_dB, k) 1 / (2 * k * 10^(EbN0_dB/10));



%% 4.2 Theoretical BER Functions

% Theoretical BPSK BER
ber_theory_bpsk = @(EbN0_dB) qfunc(sqrt(2 * 10.^(EbN0_dB/10)));

% Theoretical QPSK BER (same as BPSK for Gray coding)
ber_theory_qpsk = @(EbN0_dB) qfunc(sqrt(2 * 10.^(EbN0_dB/10)));

% Theoretical 16-QAM BER (approximation for Gray coding)
ber_theory_16qam = @(EbN0_dB) (3/4) * qfunc(sqrt((4/5) * 10.^(EbN0_dB/10)));

%% 4.3 Run BER Simulations

fprintf('\n--- Running BER Simulations ---\n');

n_points = length(EbN0_range);
ber_sim_bpsk = zeros(1, n_points);
ber_sim_qpsk = zeros(1, n_points);
ber_sim_16qam = zeros(1, n_points);
bits_used_bpsk = zeros(1, n_points);
bits_used_qpsk = zeros(1, n_points);
bits_used_16qam = zeros(1, n_points);

% BPSK Simulation
fprintf('Simulating BPSK...\n');
for i = 1:n_points
    EbN0_dB = EbN0_range(i);
    [ber_sim_bpsk(i), bits_used_bpsk(i)] = simulate_bpsk(EbN0_dB, Ne_min, Nmax);
    fprintf('  Eb/N0 = %2d dB: BER = %.2e (%d bits)\n', ...
            EbN0_dB, ber_sim_bpsk(i), bits_used_bpsk(i));
end

% QPSK Simulation
fprintf('Simulating QPSK...\n');
for i = 1:n_points
    EbN0_dB = EbN0_range(i);
    [ber_sim_qpsk(i), bits_used_qpsk(i)] = simulate_qpsk(EbN0_dB, Ne_min, Nmax);
    fprintf('  Eb/N0 = %2d dB: BER = %.2e (%d bits)\n', ...
            EbN0_dB, ber_sim_qpsk(i), bits_used_qpsk(i));
end

% 16-QAM Simulation
fprintf('Simulating 16-QAM...\n');
for i = 1:n_points
    EbN0_dB = EbN0_range(i);
    [ber_sim_16qam(i), bits_used_16qam(i)] = simulate_16qam(EbN0_dB, Ne_min, Nmax);
    fprintf('  Eb/N0 = %2d dB: BER = %.2e (%d bits)\n', ...
            EbN0_dB, ber_sim_16qam(i), bits_used_16qam(i));
end

%% 4.4 Calculate Theoretical BER

ber_theo_bpsk = ber_theory_bpsk(EbN0_range);
ber_theo_qpsk = ber_theory_qpsk(EbN0_range);
ber_theo_16qam = ber_theory_16qam(EbN0_range);

%% 4.5 Plot BER Curves

figure(1);

% Simulation results
semilogy(EbN0_range, ber_sim_bpsk, 'ro-', 'LineWidth', 2, 'MarkerSize', 8, ...
         'DisplayName', 'BPSK (Simulation)');
hold on;
semilogy(EbN0_range, ber_sim_qpsk, 'bs-', 'LineWidth', 2, 'MarkerSize', 8, ...
         'DisplayName', 'QPSK (Simulation)');
semilogy(EbN0_range, ber_sim_16qam, 'g^-', 'LineWidth', 2, 'MarkerSize', 8, ...
         'DisplayName', '16-QAM (Simulation)');

% Theoretical results
semilogy(EbN0_range, ber_theo_bpsk, 'r--', 'LineWidth', 2, ...
         'DisplayName', 'BPSK (Theory)');
semilogy(EbN0_range, ber_theo_qpsk, 'b--', 'LineWidth', 2, ...
         'DisplayName', 'QPSK (Theory)');
semilogy(EbN0_range, ber_theo_16qam, 'g--', 'LineWidth', 2, ...
         'DisplayName', '16-QAM (Theory)');

% Target BER line
yline(target_ber, 'k:', 'LineWidth', 2, 'DisplayName', sprintf('Target BER = %.0e', target_ber));

title('BER Performance Comparison');
xlabel('Eb/N₀ (dB)');
ylabel('Bit Error Rate (BER)');
grid on;
legend('Location', 'southwest');
ylim([1e-5 1e0]);

%% 4.6 Theory vs Experiment Analysis

fprintf('\n--- Theory vs Experiment Analysis ---\n');


% Plot comparison
figure(2);

subplot(1,3,1);
semilogy(EbN0_range, ber_sim_bpsk, 'ro-', 'LineWidth', 2, 'DisplayName', 'Simulation');
hold on;
semilogy(EbN0_range, ber_theo_bpsk, 'r--', 'LineWidth', 2, 'DisplayName', 'Theory');
title(sprintf('BPSK (MSE = %.4f)', mse_bpsk));
xlabel('Eb/N₀ (dB)');
ylabel('BER');
legend('Location', 'southwest');
grid on;

subplot(1,3,2);
semilogy(EbN0_range, ber_sim_qpsk, 'bs-', 'LineWidth', 2, 'DisplayName', 'Simulation');
hold on;
semilogy(EbN0_range, ber_theo_qpsk, 'b--', 'LineWidth', 2, 'DisplayName', 'Theory');
title(sprintf('QPSK (MSE = %.4f)', mse_qpsk));
xlabel('Eb/N₀ (dB)');
ylabel('BER');
legend('Location', 'southwest');
grid on;

subplot(1,3,3);
semilogy(EbN0_range, ber_sim_16qam, 'g^-', 'LineWidth', 2, 'DisplayName', 'Simulation');
hold on;
semilogy(EbN0_range, ber_theo_16qam, 'g--', 'LineWidth', 2, 'DisplayName', 'Theory');
title(sprintf('16-QAM (MSE = %.4f)', mse_16qam));
xlabel('Eb/N₀ (dB)');
ylabel('BER');
legend('Location', 'southwest');
grid on;

sgtitle('Theory vs Simulation Comparison');

%% 4.7 Power Penalty Analysis

fprintf('\n--- Power Penalty Analysis ---\n');

ber_sim_bpsk = cummin(ber_sim_bpsk);
ber_sim_qpsk = cummin(ber_sim_qpsk);
ber_sim_16qam = cummin(ber_sim_16qam);

% Find required Eb/N0 for target BER
% Interpolate to find exact values
% --- BPSK ---
[ber_u_bpsk, idx_bpsk] = unique(ber_sim_bpsk, 'stable');
EbN0_u_bpsk = EbN0_range(idx_bpsk);

EbN0_req_bpsk = interp1(ber_u_bpsk, EbN0_u_bpsk, target_ber, 'linear', 'extrap');
% --- QPSK ---
[ber_u_qpsk, idx_qpsk] = unique(ber_sim_qpsk, 'stable');
EbN0_u_qpsk = EbN0_range(idx_qpsk);

EbN0_req_qpsk = interp1(ber_u_qpsk, EbN0_u_qpsk, target_ber, 'linear', 'extrap');

% --- 16-QAM ---
[ber_u_16qam, idx_16qam] = unique(ber_sim_16qam, 'stable');
EbN0_u_16qam = EbN0_range(idx_16qam);

EbN0_req_16qam = interp1(ber_u_16qam, EbN0_u_16qam, target_ber, 'linear', 'extrap');

% Calculate power penalties relative to BPSK
penalty_qpsk = EbN0_req_qpsk - EbN0_req_bpsk;
penalty_16qam = EbN0_req_16qam - EbN0_req_bpsk;

fprintf('Required Eb/N₀ for BER = %.0e:\n', target_ber);
fprintf('BPSK:   %.2f dB\n', EbN0_req_bpsk);
fprintf('QPSK:   %.2f dB\n', EbN0_req_qpsk);
fprintf('16-QAM: %.2f dB\n', EbN0_req_16qam);

fprintf('\nPower Penalty relative to BPSK:\n');
fprintf('QPSK:   %.2f dB\n', penalty_qpsk);
fprintf('16-QAM: %.2f dB\n', penalty_16qam);

% Theoretical power penalties
EbN0_theo_bpsk = interp1(ber_theo_bpsk, EbN0_range, target_ber, 'linear', 'extrap');
EbN0_theo_qpsk = interp1(ber_theo_qpsk, EbN0_range, target_ber, 'linear', 'extrap');
EbN0_theo_16qam = interp1(ber_theo_16qam, EbN0_range, target_ber, 'linear', 'extrap');

penalty_theo_qpsk = EbN0_theo_qpsk - EbN0_theo_bpsk;
penalty_theo_16qam = EbN0_theo_16qam - EbN0_theo_bpsk;

fprintf('\nTheoretical Power Penalty:\n');
fprintf('QPSK:   %.2f dB\n', penalty_theo_qpsk);
fprintf('16-QAM: %.2f dB\n', penalty_theo_16qam);



%% 4.1 BER Simulation Functions

% BPSK Modulation and Demodulation
function [ber, num_bits] = simulate_bpsk(EbN0_dB, Ne_min, Nmax)
    k = 1; % bits per symbol for BPSK
    sigma2 = 1 / (2 * k * 10^(EbN0_dB/10));
    
    num_errors = 0;
    num_bits = 0;
    
    while num_errors < Ne_min && num_bits < Nmax
        % Generate random bits
        batch_size = min(1000, Nmax - num_bits);
        data_bits = randi([0 1], 1, batch_size);
        
        % BPSK modulation: 0 -> -1, 1 -> +1
        tx_symbols = 2*data_bits - 1;
        
        % Add AWGN
        noise = sqrt(sigma2) * randn(1, batch_size);
        rx_symbols = tx_symbols + noise;
        
        % BPSK demodulation (hard decision)
        rx_bits = rx_symbols > 0;
        
        % Count errors
        errors = sum(data_bits ~= rx_bits);
        num_errors = num_errors + errors;
        num_bits = num_bits + batch_size;
    end
    
    ber = num_errors / num_bits;
end

% QPSK Modulation and Demodulation with Gray coding
function [ber, num_bits] = simulate_qpsk(EbN0_dB, Ne_min, Nmax)
    k = 2; % bits per symbol for QPSK
    sigma2 = 1 / (2 * k * 10^(EbN0_dB/10));
    
    % Gray coding mapping for QPSK
    % 00 -> 1+1j, 01 -> -1+1j, 11 -> -1-1j, 10 -> 1-1j
    gray_map = [1+1j, -1+1j, 1-1j, -1-1j] / sqrt(2); % Normalized
    
    num_errors = 0;
    num_bits = 0;
    
    while num_errors < Ne_min && num_bits < Nmax
        % Generate random bits (even number for QPSK)
        batch_size = min(1000, Nmax - num_bits);
        if mod(batch_size, 2) == 1
            batch_size = batch_size - 1;
        end
        
        data_bits = randi([0 1], 1, batch_size);
        
        % Group bits into symbols (2 bits per symbol)
        data_symbols = reshape(data_bits, 2, batch_size/2);
        
        % Gray coding: convert bit pairs to symbol indices
        symbol_indices = data_symbols(1,:)*2 + data_symbols(2,:) + 1;
        tx_symbols = gray_map(symbol_indices);
        
        % Add AWGN (complex noise)
        noise_i = sqrt(sigma2/2) * randn(1, length(tx_symbols));
        noise_q = sqrt(sigma2/2) * randn(1, length(tx_symbols));
        noise = noise_i + 1j*noise_q;
        rx_symbols = tx_symbols + noise;
        
        % QPSK demodulation (minimum distance)
        rx_bits = zeros(1, batch_size);
        for i = 1:length(rx_symbols)
            distances = abs(rx_symbols(i) - gray_map);
            [~, min_idx] = min(distances);
            
            % Convert back to bits using Gray coding
            switch min_idx
                case 1 % 00
                    rx_bits(2*i-1:2*i) = [0 0];
                case 2 % 01
                    rx_bits(2*i-1:2*i) = [0 1];
                case 3 % 10
                    rx_bits(2*i-1:2*i) = [1 0];
                case 4 % 11
                    rx_bits(2*i-1:2*i) = [1 1];
            end
        end
        
        % Count errors
        errors = sum(data_bits ~= rx_bits);
        num_errors = num_errors + errors;
        num_bits = num_bits + batch_size;
    end
    
    ber = num_errors / num_bits;
end

% 16-QAM Modulation and Demodulation with Gray coding
function [ber, num_bits] = simulate_16qam(EbN0_dB, Ne_min, Nmax)
    k = 4; % bits per symbol for 16-QAM
    sigma2 = 1 / (2 * k * 10^(EbN0_dB/10));
    
    % 16-QAM constellation with Gray coding
    % Normalized to unit average power
    qam_constellation = [-3-3j, -3-1j, -3+3j, -3+1j, ...
                        -1-3j, -1-1j, -1+3j, -1+1j, ...
                         3-3j,  3-1j,  3+3j,  3+1j, ...
                         1-3j,  1-1j,  1+3j,  1+1j] / sqrt(10);
    
    % Gray coding bit mapping
    gray_bits = [0 0 0 0; 0 0 0 1; 0 0 1 1; 0 0 1 0; ...
                 0 1 0 0; 0 1 0 1; 0 1 1 1; 0 1 1 0; ...
                 1 1 0 0; 1 1 0 1; 1 1 1 1; 1 1 1 0; ...
                 1 0 0 0; 1 0 0 1; 1 0 1 1; 1 0 1 0];
    
    num_errors = 0;
    num_bits = 0;
    
    while num_errors < Ne_min && num_bits < Nmax
        % Generate random bits (multiple of 4 for 16-QAM)
        batch_size = min(1000, Nmax - num_bits);
        batch_size = batch_size - mod(batch_size, 4);
        
        data_bits = randi([0 1], 1, batch_size);
        
        % Group bits into symbols (4 bits per symbol)
        data_symbols = reshape(data_bits, 4, batch_size/4);
        
        % Map to constellation points
        tx_symbols = zeros(1, batch_size/4);
        for i = 1:batch_size/4
            bit_pattern = data_symbols(:, i)';
            % Find matching Gray code
            for j = 1:16
                if isequal(bit_pattern, gray_bits(j, :))
                    tx_symbols(i) = qam_constellation(j);
                    break;
                end
            end
        end
        
        % Add AWGN (complex noise)
        noise_i = sqrt(sigma2/2) * randn(1, length(tx_symbols));
        noise_q = sqrt(sigma2/2) * randn(1, length(tx_symbols));
        noise = noise_i + 1j*noise_q;
        rx_symbols = tx_symbols + noise;
        
        % 16-QAM demodulation (minimum distance)
        rx_bits = zeros(1, batch_size);
        for i = 1:length(rx_symbols)
            distances = abs(rx_symbols(i) - qam_constellation);
            [~, min_idx] = min(distances);
            rx_bits(4*i-3:4*i) = gray_bits(min_idx, :);
        end
        
        % Count errors
        errors = sum(data_bits ~= rx_bits);
        num_errors = num_errors + errors;
        num_bits = num_bits + batch_size;
    end
    
    ber = num_errors / num_bits;
end