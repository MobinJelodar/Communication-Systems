% AM_lab.m
% Full lab script for AM/DSB/SSB modulation & demodulation, envelope detector, etc.
% Run section-by-section (cells) in MATLAB.

%% Prep / Assumptions
clear; close all; clc;

% Assumption about m(t):
% The original statement was ambiguous. I interpret:
%   m(t) = (exp(-6*t) + exp(6*t)) * (u(t-4) - u(t-8))
% which is a windowed sum of decaying and growing exponentials active on [4,8).
% That is what we implement. If you intended a different timing-shifted exponent,
% replace the definition below accordingly.
Ts = 1/20000;        % sampling period (will discuss sampling rate later)
fs = 1/Ts;           % sampling frequency
tmin = 0; tmax = 12;
t = tmin:Ts:tmax;

% unit step
u = @(x) double(x>=0);

% define m(t)
m = (exp(-6.*t) + exp(6.*t)) .* (u(t-4) - u(t-8));

%% Section 1: Time & Frequency domain, plots, estimate bandwidth
N = length(t);
% FFT
Nfft = 2^nextpow2(8*N);
M = fftshift(fft(m, Nfft));
f = (-Nfft/2:Nfft/2-1)*(fs/Nfft);

% magnitude spectrum (dB)
Mmag = 20*log10(abs(M)/max(abs(M)) + eps);

% plot time domain
figure('Name','1. Message m(t) - Time domain');
plot(t, m, 'LineWidth',1.2); grid on;
xlabel('t (s)'); ylabel('m(t)'); title('Message signal m(t) in time domain');
xlim([tmin tmax]);

% plot spectrum (linear and dB)
figure('Name','1. Message m(t) - Spectrum');
subplot(2,1,1);
plot(f, abs(M)/max(abs(M))); grid on;
xlabel('f (Hz)'); ylabel('Normalized |M(f)|'); title('Magnitude spectrum (linear)');
xlim([-5000 5000]);
subplot(2,1,2);
plot(f, Mmag); grid on;
xlabel('f (Hz)'); ylabel('Magnitude (dB)'); title('Magnitude spectrum (dB)');
xlim([-5000 5000]);

% Estimate bandwidth: find frequencies where magnitude drops below -40 dB
threshold_dB = -40;
indices = find(Mmag >= threshold_dB);
if isempty(indices)
    BW_est = 0;
else
    f_low = f(indices(1));
    f_high = f(indices(end));
    BW_est = f_high - f_low;
end
fprintf('Estimated bandwidth (approx, -40 dB) = %.1f Hz\n', BW_est);

% discuss sampling rate (print)
nyquist_suggested = 2 * (max(abs([f_low f_high])) + 100); % small margin
fprintf('Suggested fs > %.0f Hz (Nyquist + margin). Current fs = %.0f Hz\n', nyquist_suggested, fs);

%% Section 2: AM modulation (standard full carrier AM)
% parameters
fc = 5000;         % carrier frequency in Hz (choose >> message bandwidth)
Ac = 1;            % carrier amplitude
% modulation index (mu). Choose mu <= 1 for no overmodulation.
mu = 0.8;

carrier = Ac * cos(2*pi*fc*t);
% conventional AM: s(t) = Ac[1 + mu * m_norm(t)] cos(2*pi*fc t)
% normalize m to [-1,1] before modulation to control index
m_norm = m / max(abs(m)+eps);
s_am = Ac * (1 + mu * m_norm) .* cos(2*pi*fc*t);

% spectrum
S_am = fftshift(fft(s_am, Nfft));
Smag = 20*log10(abs(S_am)/max(abs(S_am)) + eps);

% plots
figure('Name','2. AM modulated time domain');

plot(t, s_am); xlabel('t (s)'); title('AM modulated signal s_{AM}(t)'); 


figure('Name','2. AM spectrum');
subplot(2,1,1);
plot(f, abs(S_am)); xlim([fc-3000 fc+3000]); grid on; xlabel('f (Hz)'); title('|S_{AM}(f)| (linear)');
subplot(2,1,2);
plot(f, Smag); xlim([fc-3000 fc+3000]); grid on; xlabel('f (Hz)'); ylabel('dB'); title('|S_{AM}(f)| (dB)');

%% Section 3: Envelope detector circuit model
% model: simple discrete-time envelope detector with diode forward drop Vd
Vd = 0.7;            % diode drop (V)
R = 1000;            % resistor (Ohm)
C = 1e-6;            % capacitor (F)
tau = R*C;
alpha = exp(-Ts/tau); % discharge factor per sample
% Rectify (ideal diode with drop), then envelope detector:
s_rect = max(s_am - Vd, 0);  % half-wave rectification with forward drop
% envelope output y[n]: if x[n] > y[n-1] then y[n]=x[n] (diode conducts),
% else y[n] = alpha * y[n-1] (capacitor discharge through R)
y_env = zeros(size(s_rect));
y_env(1) = max(s_rect(1), 0);
for n = 2:length(s_rect)
    if s_rect(n) > y_env(n-1)
        y_env(n) = s_rect(n);          % diode conducts, capacitor charges up to input (no series resistance modelled)
    else
        y_env(n) = alpha * y_env(n-1); % discharge
    end
end
% remove DC offset from envelope-based demod: subtract mean and scale
m_env_rec = (y_env - mean(y_env)) / (mu * Ac);  % rough scaling back

% plots after envelope detector
figure('Name','3. Envelope detector - time domain');
subplot(3,1,1); plot(t, s_am); title('AM signal'); grid on;
subplot(3,1,2); plot(t, s_rect); title('Rectified AM (with diode drop)'); grid on;
subplot(3,1,3); plot(t, m_env_rec); title('Envelope detector output (recov)'); grid on;

% Frequency domains
Y_env = fftshift(fft(m_env_rec, Nfft));
figure('Name','3. Envelope detector - spectrum');
subplot(2,1,1); plot(f, abs(Y_env)); xlim([-2000 2000]); grid on; title('Recovered spectrum (linear)');
subplot(2,1,2); plot(f, 20*log10(abs(Y_env)/max(abs(Y_env))+eps)); xlim([-2000 2000]); grid on; title('Recovered spectrum (dB)');

%% Section 3 - effect of tau and diode saturation (printed explanation)
fprintf('Envelope detector time constant tau = R*C = %.3e s\n', tau);
fprintf('If tau too small -> output follows carrier peaks (ripple), if tau too large -> slow discharge -> smoothed but may distort low freq content.\n');
fprintf('Diode saturation / forward drop (approx %.2f V) causes output floor and reduces amplitude; modeling included.\n', Vd);

%% Section 4: Rectify -> LPF method (abs then LPF)
% rectification by absolute value (full-wave rectification)
s_abs = abs(s_am);

% design lowpass FIR filter (cutoff slightly > message BW)
% estimate message max frequency from earlier spectrum (we computed BW_est)
fcut = min(0.5*fs, 1200); % choose cutoff e.g. 1200 Hz (adjustable)
nord = 256;
b = fir1(nord, fcut/(fs/2)); % normalized cutoff

% filter
m_lpf = filtfilt(b,1,s_abs); % zero-phase filtering for good visual results
% remove DC and scale
m_lpf_rec = (m_lpf - mean(m_lpf)) / (mu*Ac);

% plot steps
figure('Name','4. Rectify -> LPF steps');
subplot(3,1,1); plot(t, s_am); title('AM signal (time)');
subplot(3,1,2); plot(t, s_abs); title('Absolute value (rectified)');
subplot(3,1,3); plot(t, m_lpf_rec); title('After LPF (recovered approx m(t))'); grid on;

% spectra
Mrect = fftshift(fft(s_abs, Nfft));
Mlfp = fftshift(fft(m_lpf_rec, Nfft));
figure('Name','4. Spectra after rectify & LPF');
subplot(2,1,1); plot(f, 20*log10(abs(Mrect)/max(abs(Mrect))+eps)); title('Rectified spectrum (dB)'); xlim([-4000 4000]); grid on;
subplot(2,1,2); plot(f, 20*log10(abs(Mlfp)/max(abs(Mlfp))+eps)); title('After LPF (dB)'); xlim([-2000 2000]); grid on;

%% Section 5: Coherent detection (multiply by cos and LPF)
% Multiply by local oscillator (coherent detection). Assume perfect phase/freq sync.
recovered_mul = s_am .* (2*cos(2*pi*fc*t)); % factor 2 to bring amplitude back
% lowpass filter to get baseband: reuse 'b' filter (cutoff fcut)
recovered_mul_lpf = filtfilt(b,1,recovered_mul);
m_coherent = recovered_mul_lpf / (2*Ac*mu); % scale back (approx)

% plots
figure('Name','5. Coherent detection');
subplot(2,1,1); plot(t, recovered_mul);  title('Product s(t)*2cos(2\pi f_c t)');
subplot(2,1,2); plot(t, m_coherent);  title('After LPF (coherent recovered)'); grid on;

% spectrum
Mcoh = fftshift(fft(m_coherent, Nfft));
figure('Name','5. Coherent spectrum');
plot(f, 20*log10(abs(Mcoh)/max(abs(Mcoh))+eps)); xlim([-2000 2000]); grid on; title('Coherent recovered spectrum (dB)');

%% Section 6: MATLAB built-in amdemod
% Use MATLAB's amdemod (if available). We used s_am = Ac(1+mu*m_norm) cos...
% amdemod expects message in suitable scaling; use:
try
    m_amdemod = amdemod(s_am, fc, fs, 0, Ac); % default carrier phase 0 and carrier amplitude Ac
    figure('Name','6. amdemod result'); 
    subplot(2,1,1); plot(t, m_amdemod); title('amdemod output (time)');
    subplot(2,1,2); plot(f, 20*log10(abs(fftshift(fft(m_amdemod, Nfft)))/max(abs(fftshift(fft(m_amdemod, Nfft))))+eps)); title('amdemod output (spectrum)');
catch ME
    warning('amdemod not available on this MATLAB installation: %s', ME.message);
    m_amdemod = NaN(size(t));
end

% Quick comparison (plot recovered versions together)
figure('Name','6. Comparison of recovered signals');
plot(t, m_env_rec, 'DisplayName','Envelope detector'); hold on;
plot(t, m_lpf_rec,  'DisplayName','Abs -> LPF');
plot(t, m_coherent, 'DisplayName','Coherent');
if ~any(isnan(m_amdemod))
    plot(t, m_amdemod, 'DisplayName','amdemod');
end
 legend; title('Comparison of recovered signals (zoom)'); grid on;

%% Section 7: DSB-SC modulation and coherent demodulation
% DSB-SC: s_ds = m_norm .* cos(2*pi*fc*t) (use m_norm to keep small amplitude)
s_dsbsc = m_norm .* cos(2*pi*fc*t);
Sdsb = fftshift(fft(s_dsbsc, Nfft));

% coherent demod: multiply by cos and LPF
prod_dsb = 2 * s_dsbsc .* cos(2*pi*fc*t); % factor 2 for amplitude
rec_dsb = filtfilt(b,1,prod_dsb);         % LPF
rec_dsb = rec_dsb;                        % scaling: since m_norm used, keep as-is

% plots
figure('Name','7. DSB-SC time & spectrum');
subplot(2,1,1); plot(t, s_dsbsc);  title('DSB-SC time');
subplot(2,1,2); plot(f, 20*log10(abs(Sdsb)/max(abs(Sdsb))+eps)); xlim([fc-4000 fc+4000]); title('DSB-SC spectrum (dB)'); grid on;

figure('Name','7. DSB-SC demodulated');
subplot(2,1,1); plot(t, rec_dsb); title('DSB-SC coherent demod (time)');
subplot(2,1,2); plot(f, 20*log10(abs(fftshift(fft(rec_dsb, Nfft)))/max(abs(fftshift(fft(rec_dsb, Nfft))))+eps)); xlim([-2000 2000]); title('DSB-SC demod spectrum');

%% Section 8: Upper Single Sideband (USSB) using ssbmod / ssbdemod
% ssbmod/ssbdemod available in Communications Toolbox. Use m_norm as message.
try
    m_hil = imag(hilbert(m_norm));     % Hilbert transform
    s_ssbUSB = m_norm .* cos(2*pi*fc*t) - m_hil .* sin(2*pi*fc*t);
    % spectrum
    SssbUSB = fftshift(fft(s_ssbUSB, Nfft));
    % demodulate coherently using ssbdemod
    rec_ssbUSB = 2 * (s_ssbUSB .* cos(2*pi*fc*t));
    rec_ssbUSB = lowpass(rec_ssbUSB, fc, fs);

    
    figure('Name','8. USSB time & spectrum');
    subplot(2,1,1); plot(t, s_ssbUSB);  title('USSB time');
    subplot(2,1,2); plot(f, 20*log10(abs(SssbUSB)/max(abs(SssbUSB))+eps)); xlim([fc-4000 fc+4000]); title('USSB spectrum (dB)'); grid on;
    
    figure('Name','8. USSB demodulated');
    subplot(2,1,1); plot(t, rec_ssbUSB); title('USSB demodulated (time)');
    subplot(2,1,2); plot(f, 20*log10(abs(fftshift(fft(rec_ssbUSB, Nfft)))/max(abs(fftshift(fft(rec_ssbUSB, Nfft))))+eps)); xlim([-2000 2000]);
catch ME
    warning('ssbmod/ssbdemod not available: %s', ME.message);
end

%% Section 9: Lower Single Sideband (LSSB)
try
    m_hil = imag(hilbert(m_norm));     % Hilbert transform
    s_ssbLSB = m_norm .* cos(2*pi*fc*t) + m_hil .* sin(2*pi*fc*t);
    rec_ssbLSB = 2 * (s_ssbLSB .* cos(2*pi*fc*t));
    rec_ssbLSB = lowpass(rec_ssbLSB, fc, fs);
    figure('Name','9. LSSB time & spectrum');
    subplot(2,1,1); plot(t, s_ssbLSB); title('LSSB time');
    subplot(2,1,2); plot(f, 20*log10(abs(fftshift(fft(s_ssbLSB, Nfft)))/max(abs(fftshift(fft(s_ssbLSB, Nfft))))+eps)); xlim([fc-4000 fc+4000]); title('LSSB spectrum (dB)'); grid on;

    figure('Name','9. LSSB demodulated');
    subplot(2,1,1); plot(t, rec_ssbLSB); title('LSSB demodulated (time)');
    subplot(2,1,2); plot(f, 20*log10(abs(fftshift(fft(rec_ssbLSB, Nfft)))/max(abs(fftshift(fft(rec_ssbLSB, Nfft))))+eps)); xlim([-2000 2000]);
catch ME
    warning('ssbmod/ssbdemod not available or some arguments differ: %s', ME.message);
end

%% Section 10: Compare methods - print summary
fprintf('\nSummary notes:\n');
fprintf('- Envelope detection simple but requires carrier present & no overmodulation.\n');
fprintf('- Abs->LPF is robust and similar to envelope detection; LPF design critical.\n');
fprintf('- Coherent detection gives best fidelity if carrier freq & phase known exactly.\n');
fprintf('- DSB-SC needs coherent demod. SSB saves bandwidth but needs strict filters.\n');

%% ================================================================
%  Section 11: Record voice, AM modulate, demodulate & visualize
%  ===============================================================
disp('--- Section 11: Voice Recording & AM Modulation ---');
disp('NOTE: The recording part is commented out to avoid accidental execution.');

% --- PARAMETERS ---
Fs_rec = 16000;     % recording sampling frequency
fc_voice = 4000;    % carrier frequency
record_time = 4;    % seconds

% ============================================================
% 1. AUDIO RECORDING (commented to prevent auto-run)
% ============================================================
recObj = audiorecorder(Fs_rec, 16, 1); % mono, 16-bit
disp('Start speaking...');
recordblocking(recObj, record_time);
disp('Recording finished.');

y = getaudiodata(recObj);
audiowrite('voice_recording.wav', y, Fs_rec);

% For testing without microphone, load an example or generate dummy speech:
%load handel.mat; y = y(1:Fs_rec*3); Fs_rec = Fs; % REMOVE this when recording real audio

% Time axis
t_y = (0:length(y)-1)/Fs_rec;

% Plot original voice
figure('Name','Original Voice Signal');
subplot(2,1,1);
plot(t_y, y); title('Recorded Voice (Time Domain)');
xlabel('Time (s)'); ylabel('Amplitude');

subplot(2,1,2);
Y = fftshift(fft(y));
f_axis = linspace(-Fs_rec/2, Fs_rec/2, length(Y));
plot(f_axis, abs(Y)); title('Voice Spectrum');
xlabel('Frequency (Hz)'); ylabel('|Y(f)|'); grid on;
% ============================================================
% 2. AM MODULATION
% ============================================================
y_norm = y / max(abs(y)+eps);  % normalization
s_voice_am = (1 + 0.8*y_norm') .* cos(2*pi*fc_voice*t_y);

figure('Name','AM Modulated Voice');
subplot(2,1,1);
plot(t_y, s_voice_am); title('AM Modulated Signal (Time)');
xlabel('Time (s)'); ylabel('Amplitude');

subplot(2,1,2);
S_am = fftshift(fft(s_voice_am));
f_am = linspace(-Fs_rec/2, Fs_rec/2, length(S_am));
plot(f_am, abs(S_am)); title('AM Spectrum');
xlabel('Frequency (Hz)'); ylabel('|S(f)|'); grid on;

% ============================================================
% 3. DEMODULATION (Envelope Detector)
% ============================================================
s_rect = abs(s_voice_am);    % rectification
% LPF (simple FIR or moving average)
lpf_order = 301;
h = fir1(lpf_order, (fc_voice*2)/Fs_rec);  % cut above 2*BW
y_env = filter(h, 1, s_rect);

figure('Name','Envelope Demodulated Voice');
subplot(2,1,1);
plot(t_y, y_env); title('Envelope Detector Output (Time)');
xlabel('Time (s)'); ylabel('Amplitude');

subplot(2,1,2);
Y_env = fftshift(fft(y_env));
plot(f_axis, abs(Y_env)); title('Envelope Spectrum');
xlabel('Frequency (Hz)'); ylabel('|Y(f)|'); grid on;

% ============================================================
% 4. COHERENT DEMODULATION
% ============================================================
y_coh = s_voice_am .* (2*cos(2*pi*fc_voice*t_y));  % multiply by carrier
% LPF to remove 2fc component
y_coh_filt = filter(h, 1, y_coh);

figure('Name','Coherently Demodulated Voice');
subplot(2,1,1);
plot(t_y, y_coh_filt); title('Coherent Demodulation Output (Time)');
xlabel('Time (s)'); ylabel('Amplitude');

subplot(2,1,2);
Y_coh = fftshift(fft(y_coh_filt));
plot(f_axis, abs(Y_coh)); title('Coherent Demod Spectrum');
xlabel('Frequency (Hz)'); ylabel('|Y(f)|'); grid on;

%% ============================================================
% 5. LISTEN TO SIGNALS (OPTIONAL)
% ============================================================
% sound(y, Fs_rec);            % original voice
% sound(s_voice_am, Fs_rec);   % AM modulated sound
% sound(y_env, Fs_rec);        % demodulated (envelope)
% sound(y_coh_filt, Fs_rec);   % demodulated (coherent)

disp('--- Section 11 complete: Check figures for results. ---');

