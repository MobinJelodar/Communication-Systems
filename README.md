# Communication Systems

This repository contains my programming assignments and MATLAB simulations for the **Communication Systems** course at Sharif University of Technology (Instructed by Dr. Behroozi). The projects cover a comprehensive transition from continuous-time analog modulation to discrete-time digital baseband transmission.

## 📂 Repository Structure

### 1. HW1: System Identification & DTMF Decoding
* **System Identification:** Generated linear chirp signals and utilized cross-correlation to estimate the impulse response of unknown LTI systems (e.g., room acoustic responses).
* **DTMF Decoding:** Analyzed dual-tone multi-frequency (DTMF) signaling by computing Short-Time Fourier Transforms (STFT) and visualizing spectrograms to decode keypad sequences.

### 2. HW2: Analog Modulation (AM/FM) & FDM
* **Amplitude Modulation (AM):** Simulated AM signaling in time and frequency domains and implemented a non-coherent Envelope Detector using an RC circuit model.
* **Frequency Modulation & FDM:** Designed and evaluated a Frequency Division Multiplexing (FDM) system to successfully transmit, separate, and demodulate multiple independent voice channels simultaneously over a single medium with appropriate guard bands.

### 3. HW3: Digital Baseband Transmission & Matched Filters
* **Pulse Shaping:** Designed baseband signals for BPSK modulation and evaluated their Power Spectral Density (PSD).
* **Noise Modeling & Receiver Design:** Modeled discrete-time Additive White Gaussian Noise (AWGN) channels and analyzed noise sensitivity.
* **Matched Filter:** Implemented a Matched Filter receiver to maximize the Signal-to-Noise Ratio at the sampling instants and conducted comprehensive SQNR (Signal-to-Quantization-Noise Ratio) analysis.

## 🛠️ Tools & Technologies
* **Language/Environment:** MATLAB
* **Concepts:** Signal Processing, Analog/Digital Modulation, Frequency Division Multiplexing, Stochastic Modeling
