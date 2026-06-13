% QPSK Non-Ideal Effects Simulation Using Correlator Receiver
% Implements:
% 1) Phase offset at 10 dB
% 2) Frequency offset Δf = 0.01*Rb
% 3) Eye diagram (bonus) at 5 dB and 20 dB
%
% Symbol mapping:
% 00 ->  cos(2πf0 t)
% 01 ->  sin(2πf0 t)
% 11 -> -cos(2πf0 t)
% 10 -> -sin(2πf0 t)
%
% Each symbol is recovered by correlating with cos and sin basis functions
% and plotting (I,Q) scatter points.

clear; close all; clc;

%% Parameters (per assignment specification)
Rb   = 1e3;          % bit rate = 10^3 bps
Tb   = 1/Rb;        % bit duration
Nbit = 1e4;         % number of bits
Nsym = Nbit/2;      % QPSK: 2 bits per symbol

fs   = 200*Rb;       % sampling frequency
Ts   = 1/fs;        % sampling period
Ns   = fs/Rb;       % samples per symbol (=20)

f0   = 3*Rb;        % carrier frequency (chosen >> Rb for passband)

EbN0dB1 = 10;       % for phase offset case
EbN0dB2 = 5;        % eye diagram low SNR
EbN0dB3 = 20;       % eye diagram high SNR

t = (0:Ns-1)/fs;   % time vector per symbol    % time vector per symbol

%% Generate random bits and symbols
bits = randi([0 1], Nsym, 2);

% Preallocate transmitted waveform
s = zeros(1, Nsym*Ns);

for k = 1:Nsym
    b1 = bits(k,1);
    b2 = bits(k,2);
    idx = (k-1)*Ns + (1:Ns);

    if     (b1==0 && b2==0)
        s(idx) =  cos(2*pi*f0*t);
    elseif (b1==0 && b2==1)
        s(idx) =  sin(2*pi*f0*t);
    elseif (b1==1 && b2==1)
        s(idx) = -cos(2*pi*f0*t);
    elseif (b1==1 && b2==0)
        s(idx) = -sin(2*pi*f0*t);
    end
end

%% Matched filter basis functions
phi_c = cos(2*pi*f0*t);
phi_s = sin(2*pi*f0*t);

phi_c = phi_c / norm(phi_c);   % normalize
phi_s = phi_s / norm(phi_s);

%% Helper: Correlator receiver
correlator = @(r,phi_c,phi_s) deal( ...
    sum(reshape(r, Ns, []).*phi_c.', 1), ...
    sum(reshape(r, Ns, []).*phi_s.', 1));

%% ===============================
% 1) Phase Offset (Δφ = 15°) at 10 dB
%% ===============================

delta_phi = 15*pi/180;

% Add AWGN
snr_lin = 10^(EbN0dB1/10);
noise = randn(size(s))/sqrt(2*snr_lin);
r = s + noise;

% Ideal correlator (no phase error)
[I1,Q1] = correlator(r, phi_c, phi_s);

% Phase-offset correlator
phi_c_p = cos(2*pi*f0*t + delta_phi); phi_c_p = phi_c_p / norm(phi_c_p);
phi_s_p = sin(2*pi*f0*t + delta_phi); phi_s_p = phi_s_p / norm(phi_s_p);

[I2,Q2] = correlator(r, phi_c_p, phi_s_p);

figure;
subplot(1,2,1);
plot(I1, Q1, 'b.'); grid on; axis equal;
title('Constellation (No Phase Offset)'); xlabel('I'); ylabel('Q');

subplot(1,2,2);
plot(I2, Q2, 'r.'); grid on; axis equal;
title('Constellation (15° Phase Offset)'); xlabel('I'); ylabel('Q');

%% ===============================
% 2) Frequency Offset (Δf = 0.01 Rb)
%% ===============================

delta_f = 0.01*Rb;

r_freq = zeros(size(s));
for k = 1:Nsym
    idx = (k-1)*Ns + (1:Ns);
    r_freq(idx) = s(idx).*cos(2*pi*delta_f*t) - ...
                  s(idx).*sin(2*pi*delta_f*t)*0; %#ok<NASGU>
end

% Add noise
noise = randn(size(s))/sqrt(2*snr_lin);
r_freq = s .* cos(2*pi*delta_f*(0:length(s)-1)/fs) + noise;

[I3,Q3] = correlator(r_freq, phi_c, phi_s);

figure;
plot(I3, Q3, 'k.'); grid on; axis equal;
title('Constellation with Frequency Offset Δf = 0.01 R_b');
xlabel('I'); ylabel('Q');

% Explanation (see report): frequency offset causes continuous phase rotation
% across symbols, so constellation points sweep a circle (ring).

%% ===============================
% 3) Eye Diagram (Bonus)
%% ===============================

% Number of symbols to use for eye diagram
Neye = 200;                 
Ns_eye = Neye * Ns;

% --- 5 dB ---
snr_lin = 10^(EbN0dB2/10);
noise = randn(size(s))/sqrt(2*snr_lin);
r5 = s + noise;

mf5 = filter(phi_c, 1, r5);

figure;
eyediagram(mf5(1:Ns_eye), Ns);
title('Eye Diagram (Matched Filter Output, 5 dB)');


% --- 20 dB ---
snr_lin = 10^(EbN0dB3/10);
noise = randn(size(s))/sqrt(2*snr_lin);
r20 = s + noise;

mf20 = filter(phi_c, 1, r20);

figure;
eyediagram(mf20(1:Ns_eye), Ns);
title('Eye Diagram (Matched Filter Output, 20 dB)');

% Interpretation:
% The vertical opening represents noise margin at the sampling instant.
% Larger opening (20 dB) => lower probability of symbol error.
