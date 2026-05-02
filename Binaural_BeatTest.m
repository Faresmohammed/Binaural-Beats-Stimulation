%% Binaural Beat Stimulation for Neurocognitive and Motor Modulation
% This script implements the generation of binaural beat auditory stimuli
% for controlled experimental paradigms. The stimulation is designed to
% modulate neural oscillatory activity associated with cognitive processing
% and motor function, with applications in neurorehabilitation research,
% particularly in post-stroke populations, as well as in healthy cohorts.
%
% The paradigm supports precise control of beat frequency, stimulus duration,
% and playback conditions, enabling reproducible and synchronized integration
% with electrophysiological recordings (e.g., EEG).
%
% Author: Fares Al-Shargie
% Date: 16-Apr-2026

clear; clc; close all;

%% ========== CONFIGURATION ==========
% sampling frquency, keep it high
fs = 44100;  % CD-quality audio 

% carrier frequency: Optimal carrier frequency selection (less than 300 Hz)
CARRIER_BASE = 200;  % Hz - Lower frequency for better beat perception
                     % Research shows 200-250 Hz optimal for binaural beats

%% ========== USER INPUTS WITH VALIDATION ==========
fprintf('=== Rutgers Research-Grade Binaural Beat Generator ===\n\n');

%  Frequency band selection based on EEG neuroscience studies
fprintf('Frequency Bands:\n');
fprintf('  Delta:   0.5-4   Hz (Deep sleep, healing)\n');
fprintf('  Theta:   4-8     Hz (Meditation, creativity)\n');
fprintf('  Alpha:   8-13    Hz (Relaxation, focus)\n');
fprintf('  Beta:    13-30   Hz (Active thinking, alertness)\n'); % our previous vigilance and stress studies (16 Hz validated)
fprintf('  Gamma:   30-50   Hz (Peak awareness, cognition)\n\n');

% Get beat frequency with validation
while true
    beat_freq = input('Enter binaural beat frequency (0.5–50 Hz): '); % change the frequency to match your research hypothesis
    if beat_freq >= 0.5 && beat_freq <= 50
        break;
    else
        fprintf('ERROR: Frequency must be 0.5-50 Hz. Try again.\n');
    end
end

% Get duration with validation (change the duration here)
while true
    duration = input('Enter duration in seconds (10-600): ');
    if duration >= 10 && duration <= 600
        break;
    else
        fprintf('ERROR: Duration must be 10-600 seconds. Try again.\n');
    end
end

% More stimulus options (can be used for control or other studies)
fprintf('\nStimulus Options:\n');
fprintf('  1 = Binaural beat (different freq each ear)\n');
fprintf('  2 = Monaural beat (same beat both ears - control)\n');
fprintf('  3 = Pure tone (single freq both ears - control)\n');
fprintf('  4 = Isochronic tone (pulsed tone - alternative)\n');

while true
    choice = input('Enter choice (1-4): ');
    if ismember(choice, 1:4)
        break;
    else
        fprintf('ERROR: Enter 1, 2, 3, or 4.\n');
    end
end

%% ========== SIGNAL GENERATION ==========
% Time vector
t = 0 : 1/fs : duration;
n_samples = length(t);

%  Carrier frequency optimization
% Use slightly different base for left/right to avoid artifacts
f_left  = CARRIER_BASE;
f_right = CARRIER_BASE + beat_freq;

% Amplitude normalization to prevent clipping
A = 0.7;  % Leave headroom for mixing/processing

% Generate base carrier signals
y_left  = A * sin(2 * pi * f_left * t);
y_right = A * sin(2 * pi * f_right * t);

%% ========== Professional Fade In/Out ==========
% Prevents clicks/pops at start and end
fade_duration = 0.1;  % 100ms fade (research standard)
fade_samples = round(fs * fade_duration);

% Cosine-squared fade (smoother than linear)
fade_in  = sin(linspace(0, pi/2, fade_samples)).^2;
fade_out = cos(linspace(0, pi/2, fade_samples)).^2;

% Apply fades
y_left(1:fade_samples) = y_left(1:fade_samples) .* fade_in;
y_left(end-fade_samples+1:end) = y_left(end-fade_samples+1:end) .* fade_out;

y_right(1:fade_samples) = y_right(1:fade_samples) .* fade_in;
y_right(end-fade_samples+1:end) = y_right(end-fade_samples+1:end) .* fade_out;

%% ==========  Multiple Stimulus Types ==========
switch choice
    case 1  % Binaural beat
        fprintf('\n>>> Generating BINAURAL BEAT\n');
        signal = [y_left; y_right];
        stim_type = 'Binaural';
        
    case 2  % Monaural beat (research control)
        fprintf('\n>>> Generating MONAURAL BEAT (control condition)\n');
        % Mix both frequencies in each ear
        y_mono = A * (sin(2*pi*f_left*t) + sin(2*pi*f_right*t)) / 2;
        % Apply same fades
        y_mono(1:fade_samples) = y_mono(1:fade_samples) .* fade_in;
        y_mono(end-fade_samples+1:end) = y_mono(end-fade_samples+1:end) .* fade_out;
        signal = [y_mono; y_mono];
        stim_type = 'Monaural';
        
    case 3  % Pure tone (control)
        fprintf('\n>>> Generating PURE TONE (control condition)\n');
        signal = [y_left; y_left];
        stim_type = 'Pure_Tone';
        
    case 4  % Isochronic tone
        fprintf('\n>>> Generating ISOCHRONIC TONE\n');
        %  Isochronic tones (alternative to binaural)
        % Pulsed tone at beat frequency - doesn't require headphones
        pulse_train = 0.5 * (1 + square(2*pi*beat_freq*t, 50));  % 50% duty cycle
        y_iso = A * sin(2*pi*CARRIER_BASE*t) .* pulse_train;
        % Apply fades
        y_iso(1:fade_samples) = y_iso(1:fade_samples) .* fade_in;
        y_iso(end-fade_samples+1:end) = y_iso(end-fade_samples+1:end) .* fade_out;
        signal = [y_iso; y_iso];
        stim_type = 'Isochronic';
end

%% ==========  Audio Quality Check ==========
% Ensure no clipping
max_amp = max(abs(signal(:)));
if max_amp > 0.95
    fprintf('WARNING: Signal amplitude too high (%.2f), normalizing...\n', max_amp);
    signal = signal * 0.9 / max_amp;
end

%% ==========  Detailed Stimulus Report ==========
fprintf('\n========== STIMULUS PARAMETERS ==========\n');
fprintf('Type:              %s\n', stim_type);
fprintf('Beat Frequency:    %.2f Hz (', beat_freq);

% Classify frequency band
if beat_freq < 4
    fprintf('Delta)\n');
elseif beat_freq < 8
    fprintf('Theta)\n');
elseif beat_freq < 13
    fprintf('Alpha)\n');
elseif beat_freq < 30
    fprintf('Beta)\n');
else
    fprintf('Gamma)\n');
end

fprintf('Carrier (Left):    %.1f Hz\n', f_left);
if choice == 1
    fprintf('Carrier (Right):   %.1f Hz\n', f_right);
end
fprintf('Duration:          %.2f seconds\n', duration);
fprintf('Sampling Rate:     %d Hz\n', fs);
fprintf('Total Samples:     %d\n', n_samples);
fprintf('Peak Amplitude:    %.3f\n', max_amp);
fprintf('=========================================\n\n');

%% ==========  Visualization (Optional) ==========
fprintf('Generating waveform visualization...\n');

% figure('Position', [100 100 1200 600]);

% Plot first 1 second
% plot_duration = min(1, duration);
% plot_samples = round(fs * plot_duration);
% 
% subplot(2,1,1);
% plot(t(1:plot_samples)*1000, signal(1,1:plot_samples), 'b', 'LineWidth', 1);
% hold on;
% plot(t(1:plot_samples)*1000, signal(2,1:plot_samples), 'r', 'LineWidth', 1);
% xlabel('Time (ms)', 'FontSize', 12);
% ylabel('Amplitude', 'FontSize', 12);
% title(sprintf('%s Waveform - First %.1f Second', stim_type, plot_duration), ...
%       'FontSize', 14, 'FontWeight', 'bold');
% legend('Left Channel', 'Right Channel');
% grid on;
% 
% % Frequency spectrum
% subplot(2,1,2);
% % Use left channel for spectrum
% Y = fft(signal(1,:));
% P2 = abs(Y/n_samples);
% P1 = P2(1:n_samples/2+1);
% P1(2:end-1) = 2*P1(2:end-1);
% f = fs*(0:(n_samples/2))/n_samples;

% % Plot only relevant frequency range
% freq_range = f <= 1000;
% plot(f(freq_range), P1(freq_range), 'LineWidth', 1.5);
% xlabel('Frequency (Hz)', 'FontSize', 12);
% ylabel('Magnitude', 'FontSize', 12);
% title('Frequency Spectrum', 'FontSize', 14, 'FontWeight', 'bold');
% grid on;
% xlim([0 500]);

%% ==========  Safe Audio Playback ==========
fprintf('\nPreparing audio playback...\n');

% Create audio player with error handling
try
    player = audioplayer(signal', fs);
    
    fprintf('\n>>> READY TO PLAY <<<\n');
    fprintf('Press any key to start playback...\n');
    pause;
    
    fprintf('Playing %s (%.1f sec)...\n', stim_type, duration);
    playblocking(player);
    fprintf('Playback complete.\n');
    
catch ME
    fprintf('ERROR during playback: %s\n', ME.message);
end

%% ==========  Auto-save with metadata ==========
fprintf('\nSaving audio file...\n');

% Generate filename with parameters
timestamp = datestr(now, 'yyyymmdd_HHMMSS');
filename = sprintf('%s_%dHz_%dsec_%s.wav', ...
                   stim_type, round(beat_freq), round(duration), timestamp);

% Write audio file (transpose for correct format)
audiowrite(filename, signal', fs);

%  Save metadata file
metadata_file = strrep(filename, '.wav', '_metadata.txt');
fid = fopen(metadata_file, 'w');
fprintf(fid, 'Binaural Beat Stimulus Metadata\n');
fprintf(fid, '================================\n');
fprintf(fid, 'Generated: %s\n', datestr(now));
fprintf(fid, 'Type: %s\n', stim_type);
fprintf(fid, 'Beat Frequency: %.2f Hz\n', beat_freq);
fprintf(fid, 'Carrier Left: %.1f Hz\n', f_left);
if choice == 1
    fprintf(fid, 'Carrier Right: %.1f Hz\n', f_right);
end
fprintf(fid, 'Duration: %.2f seconds\n', duration);
fprintf(fid, 'Sampling Rate: %d Hz\n', fs);
fprintf(fid, 'Fade Duration: %.3f seconds\n', fade_duration);
fprintf(fid, 'Peak Amplitude: %.3f\n', max_amp);
fclose(fid);

fprintf('\n✓ Audio saved: %s\n', filename);
fprintf('✓ Metadata saved: %s\n', metadata_file);


%% ==========  Research Recommendations ==========
fprintf('\n========== RESEARCH NOTES ==========\n');
fprintf('For experimental use:\n');
fprintf('• Use high-quality headphones (closed-back preferred)\n');
fprintf('• Ensure equal volume in both ears (calibration recommended)\n');
fprintf('• Minimum session: 5-10 minutes for effect\n');
fprintf('• Include control conditions (pure tone, monaural)\n');
fprintf('• Consider counterbalancing stimulus order\n');
fprintf('• Document listening environment (noise level)\n');
fprintf('• Use within-subjects design when possible\n');
fprintf('====================================\n');

fprintf('\nScript completed successfully.\n');