clear; close all; clc;
% --- Custom sinc function ---
sinc = @(x) sin(pi*x)./(pi*x + eps); % Added eps to avoid division by zero

%% Load Noisy Audio File

% Read the audio file
[x_sn, Fs] = audioread('2.wav');

% If stereo, convert to mono
if size(x_sn, 2) > 1
    x_sn = mean(x_sn, 2);
end

x_sn = x_sn(:)';  % Ensure it's a row vector

NN = length(x_sn);  % Number of samples
n = 1:NN;           % Samples (n)
Ts = 1/Fs;          % Sampling Time

% Normalize the signal to prevent clipping
x_sn = x_sn / max(abs(x_sn));

% Plot the input Signal
figure
plot(n, x_sn)        
grid on
xlabel('Samples (n)')
ylabel('Amplitude')
title('Input Noisy Audio Signal')
h1 = findobj(gcf,'type','line');
set(h1,'linewidth',2)

%% Analyzing the Spectrum of the Input Signal

X_k = fft(x_sn);    % Finding spectrum of the input signal

Mag_X_k_double_sided = abs(X_k)/NN; % Calculating Spectrum Magnitude 

Mag_X_k_single_sided = Mag_X_k_double_sided(1:floor(NN/2));   % compute the single-sided spectrum
Mag_X_k_single_sided(2:end) = 2*Mag_X_k_single_sided(2:end);  % Ignoring the DC component

freq = Fs*(0:(length(Mag_X_k_single_sided)-1))/NN;  % Frequency axis

% Plotting Magnitude Spectrum of the Single-Sided Spectrum
figure
plot(freq, Mag_X_k_single_sided)
grid on
title('Single-Sided Spectrum of the Noisy Audio Signal')
xlabel('Frequency (Hz)')
ylabel('Magnitude of X(k)')

% Find dominant frequencies to help choose cutoff frequency
[~, sorted_idx] = sort(Mag_X_k_single_sided(2:end), 'descend');
dominant_idx = sorted_idx(1:min(5, length(sorted_idx))); % Get top 5 frequencies
dominant_freqs = freq(dominant_idx + 1);
fprintf('Dominant frequencies in signal: ');
fprintf('%.1f Hz ', dominant_freqs);
fprintf('\n');

%% Design Simple Low-Pass Filter (No Toolbox Required)

% Set cutoff frequency - you can adjust this manually
if isempty(dominant_freqs)
    fc = 4000; % Default cutoff
elseif max(dominant_freqs) < 4000
    fc = max(dominant_freqs) * 1.2;
else
    fc = 4000;
end
fprintf('Using cutoff frequency: %.1f Hz\n', fc);

%% FIXED METHOD 1: Better Moving Average Filter with Volume Control

% Use moderate window size for voice preservation
M = 25;  % Balanced window size

% Apply moving average filter
b_ma = ones(1, M)/M;
y_ma_filtered = filter(b_ma, 1, x_sn);

% VOLUME CONTROL - Moderate scaling
volume_scale_ma = 1.8; % Reduced scaling
y_ma = y_ma_filtered * volume_scale_ma;

% Check if signal is too quiet and boost if needed
rms_ma = sqrt(mean(y_ma.^2));
if rms_ma < 0.05  % If too quiet, boost more
    y_ma = y_ma * 2;
    fprintf('MA signal boosted - was too quiet\n');
end

% Normalize to prevent clipping
y_ma = y_ma / max(abs(y_ma));

% Plot MA filtered results
figure
subplot(2,1,1)
plot(n, x_sn)
grid on
xlabel('Samples (n)')
ylabel('Amplitude')
title('Original Noisy Audio Signal')
xlim([1, min(5000, NN)])

subplot(2,1,2)
plot(n, y_ma, 'r')
grid on
xlabel('Samples (n)')
ylabel('Amplitude')
title('Moving Average Filtered Audio - Volume Corrected')
xlim([1, min(5000, NN)])
h1 = findobj(gcf,'type','line');
set(h1,'linewidth',2)

%% FIXED METHOD 2: Better IIR Filter with Volume Control

% Single stage IIR with better parameters
alpha = 0.15;  % Balanced smoothing
b_iir = alpha;
a_iir = [1, -(1-alpha)];

% Apply IIR filter
y_iir_filtered = filter(b_iir, a_iir, x_sn);

% VOLUME CONTROL - Moderate scaling
volume_scale_iir = 1.8;
y_iir1 = y_iir_filtered * volume_scale_iir;

% Check if signal is too quiet
rms_iir = sqrt(mean(y_iir1.^2));
if rms_iir < 0.05
    y_iir1 = y_iir1 * 2;
    fprintf('IIR signal boosted - was too quiet\n');
end

% Normalize to prevent clipping
y_iir1 = y_iir1 / max(abs(y_iir1));

% Plot IIR filtered result
figure
subplot(2,1,1)
plot(n, x_sn)
grid on
xlabel('Samples (n)')
ylabel('Amplitude')
title('Original Noisy Audio Signal')
xlim([1, min(5000, NN)])

subplot(2,1,2)
plot(n, y_iir1, 'r')
grid on
xlabel('Samples (n)')
ylabel('Amplitude')
title('IIR Filtered Audio - Volume Corrected')
xlim([1, min(5000, NN)])
h1 = findobj(gcf,'type','line');
set(h1,'linewidth',2)

%% FIXED METHOD 3: Better FIR Filter Design with Volume Control

% Design a proper low-pass FIR filter for voice
filter_order = 80; % Reduced order for less aggressive filtering
normalized_cutoff = fc/(Fs/2);

% Generate sinc function
t = -filter_order/2:filter_order/2;
t(t==0) = eps; % Avoid division by zero
h = 2 * normalized_cutoff * sinc(2 * normalized_cutoff * t);

% Apply Hamming window (more gentle than Blackman)
window = 0.54 - 0.46 * cos(2 * pi * (0:filter_order) / filter_order);
h_windowed = h .* window;

% Normalize coefficients
b_fir = h_windowed / sum(h_windowed);
a_fir = 1;

% Apply FIR filter
y_fir_filtered = filter(b_fir, a_fir, x_sn);

% VOLUME CONTROL - Moderate scaling
volume_scale_fir = 2.0;
y_fir = y_fir_filtered * volume_scale_fir;

% Check if signal is too quiet
rms_fir = sqrt(mean(y_fir.^2));
if rms_fir < 0.05
    y_fir = y_fir * 2.5;
    fprintf('FIR signal boosted - was too quiet\n');
end

% Normalize to prevent clipping
y_fir = y_fir / max(abs(y_fir));

% Plot FIR filtered result
figure
subplot(2,1,1)
plot(n, x_sn)
grid on
xlabel('Samples (n)')
ylabel('Amplitude')
title('Original Noisy Audio Signal')
xlim([1, min(5000, NN)])

subplot(2,1,2)
plot(n, y_fir, 'r')
grid on
xlabel('Samples (n)')
ylabel('Amplitude')
title('FIR Filtered Audio - Volume Corrected')
xlim([1, min(5000, NN)])
h1 = findobj(gcf,'type','line');
set(h1,'linewidth',2)

%% Compare Spectra of All Fixed Filtered Signals

% Calculate spectra
Y_k_MA = fft(y_ma);
Y_k_IIR1 = fft(y_iir1);
Y_k_FIR = fft(y_fir);

Mag_Y_MA = abs(Y_k_MA(1:floor(NN/2)))/NN;
Mag_Y_IIR1 = abs(Y_k_IIR1(1:floor(NN/2)))/NN;
Mag_Y_FIR = abs(Y_k_FIR(1:floor(NN/2)))/NN;

Mag_Y_MA(2:end) = 2*Mag_Y_MA(2:end);
Mag_Y_IIR1(2:end) = 2*Mag_Y_IIR1(2:end);
Mag_Y_FIR(2:end) = 2*Mag_Y_FIR(2:end);

figure
subplot(4,1,1)
semilogy(freq, Mag_X_k_single_sided)
grid on
title('Original Noisy Signal Spectrum')
xlabel('Frequency (Hz)')
ylabel('Magnitude')
xlim([0, Fs/2])

subplot(4,1,2)
semilogy(freq, Mag_Y_MA, 'r')
grid on
title('Fixed MA Filtered Spectrum')
xlabel('Frequency (Hz)')
ylabel('Magnitude')
xlim([0, Fs/2])

subplot(4,1,3)
semilogy(freq, Mag_Y_IIR1, 'g')
grid on
title('Fixed IIR Filtered Spectrum')
xlabel('Frequency (Hz)')
ylabel('Magnitude')
xlim([0, Fs/2])

subplot(4,1,4)
semilogy(freq, Mag_Y_FIR, 'm')
grid on
title('Fixed FIR Filtered Spectrum')
xlabel('Frequency (Hz)')
ylabel('Magnitude')
xlim([0, Fs/2])

%% Generate Clear Audio Files with Fixed Methods

fprintf('\n--- Generating FIXED Clear Audio Files ---\n');

% Check final RMS values before saving
rms_final_ma = sqrt(mean(y_ma.^2));
rms_final_iir = sqrt(mean(y_iir1.^2));
rms_final_fir = sqrt(mean(y_fir.^2));

fprintf('Final RMS values - MA: %.4f, IIR: %.4f, FIR: %.4f\n', ...
        rms_final_ma, rms_final_iir, rms_final_fir);

% Save Fixed Moving Average filtered
audiowrite('clear_audio_FixedMA.wav', y_ma, Fs);
fprintf('? clear_audio_FixedMA.wav\n');

% Save Fixed IIR filtered
audiowrite('clear_audio_FixedIIR.wav', y_iir1, Fs);
fprintf('? clear_audio_FixedIIR.wav\n');

% Save Fixed FIR filtered
audiowrite('clear_audio_FixedFIR.wav', y_fir, Fs);
fprintf('? clear_audio_FixedFIR.wav\n');

% Save the best one (check which has best RMS)
[rms_values, best_idx] = max([rms_final_ma, rms_final_iir, rms_final_fir]);
best_signals = {y_ma, y_iir1, y_fir};
best_names = {'MA', 'IIR', 'FIR'};
y_best = best_signals{best_idx};

audiowrite('clear_audio_best_fixed.wav', y_best, Fs);
fprintf('? clear_audio_best_fixed.wav (Best: %s)\n', best_names{best_idx});

%% Volume and Quality Analysis

% Calculate RMS (Root Mean Square) values to compare loudness
rms_original = sqrt(mean(x_sn.^2));

fprintf('\n=== VOLUME/LOUDNESS COMPARISON ===\n');
fprintf('Original signal RMS: %.4f\n', rms_original);
fprintf('Fixed MA RMS:       %.4f (%.1f%% change)\n', rms_final_ma, (rms_final_ma/rms_original-1)*100);
fprintf('Fixed IIR RMS:      %.4f (%.1f%% change)\n', rms_final_iir, (rms_final_iir/rms_original-1)*100);
fprintf('Fixed FIR RMS:      %.4f (%.1f%% change)\n', rms_final_fir, (rms_final_fir/rms_original-1)*100);

%% Test Audio Playback (Optional)
fprintf('\n=== TESTING AUDIO PLAYBACK ===\n');
fprintf('Testing FIR filtered audio (5 seconds)...\n');

% Play a short segment to test
test_duration = min(5, length(y_fir)/Fs);
test_samples = round(test_duration * Fs);
sound(y_fir(1:test_samples), Fs);
pause(test_duration + 1);

fprintf('Audio playback test completed.\n');

%% Display Summary

fprintf('\n=== FIXED PROCESSING COMPLETED ===\n');
fprintf('Sampling rate: %.1f Hz\n', Fs);
fprintf('Duration: %.2f seconds\n', NN/Fs);
fprintf('Cutoff frequency: %.1f Hz\n', fc);
fprintf('All audio files should now have audible sound!\n');

fprintf('\n=== FIXES APPLIED ===\n');
fprintf('1. Reduced filter aggressiveness\n');
fprintf('2. Better volume scaling control\n');
fprintf('3. Automatic volume boosting for quiet signals\n');
fprintf('4. Simpler filter designs\n');
fprintf('5. RMS monitoring to ensure audible output\n');

fprintf('\n=== GENERATED FILES ===\n');
fprintf('clear_audio_FixedMA.wav - Fixed Moving Average\n');
fprintf('clear_audio_FixedIIR.wav - Fixed IIR Filter\n');
fprintf('clear_audio_FixedFIR.wav - Fixed FIR Filter\n');
fprintf('clear_audio_best_fixed.wav - Best result\n');

fprintf('\n=== TROUBLESHOOTING ===\n');
fprintf('If any file is still quiet, check:\n');
fprintf('1. Volume scaling values (lines 85, 120, 159)\n');
fprintf('2. Increase volume_scale_xxx variables if needed\n');
fprintf('3. Check your speaker/headphone volume\n');