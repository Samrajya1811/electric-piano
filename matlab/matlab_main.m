clear all;
close all;
% === Setup ===
fs = 44100;               % Sampling frequency
frameDuration = 0.05;     % Duration of each frame (in seconds)
frameSamples = round(frameDuration * fs);

% Setup audio recorder
recObj = audiorecorder(fs, 16, 1); % 16-bit mono

% Setup serial connection to Arduino
arduinoPort = serialport("COM7", 9600);  % Change COM port if needed

% Create figure for plotting
hFig = figure('Name', 'Live Audio Signal', 'NumberTitle', 'off');
hPlot = plot(nan, nan); % Empty plot to update
xlabel('Time (s)');
ylabel('Amplitude');
title('Live Time-Domain Signal');
ylim([-1 1]);
grid on;

disp('Start speaking... Press any key in the command window to stop.');

% Setup timer function for live update
set(recObj, 'TimerPeriod', frameDuration, ...
            'TimerFcn', @(~,~) updatePlotAndFreq(recObj, hPlot, fs, arduinoPort));

record(recObj); % Start recording
pause;          % Wait for user input
stop(recObj);   % Stop recording
disp('Recording stopped.');

function noteName = freqToNote(freq)
    % Frequencies and note names
    freqs = [
        90;
        100;
        110
        130;
        150;
        180;
        210;
        252.63;
        257.14;
        261.82;
        266.67;
        271.70;
        276.92;
        282.35;
        306.38;
        313.04;
        320.00;
        327.27;
        334.88;
        342.86;
        351.22;
        389.19;
        400.00;
        411.43;
        423.53;
        436.36;
        450.00;
        464.52;
        533.33;
        553.85;
        576.00;
        600.00;
        626.09;
        654.55;
        685.71;
        847.06;
        900.00;
        960.00;
        1028.57;
        1107.69;
        1200.00;
        1309.09
    ];

    names = [
        "A0";
        "B0";
        "C0";
        "D0";
        "E0";
        "F0";
        "G0";
        "A1";
        "B1";
        "C1";
        "D1";
        "E1";
        "F1";
        "G1";
        "A2";
        "B2";
        "C2";
        "D2";
        "E2";
        "F2";
        "G2";
        "A3";
        "B3";
        "C3";
        "D3";
        "E3";
        "F3";
        "G3";
        "A4";
        "B4";
        "C4";
        "D4";
        "E4";
        "F4";
        "G4";
        "A5";
        "B5";
        "C5";
        "D5";
        "E5";
        "F5";
        "G5";
    ];

    % Find the closest frequency
    [~, idx] = min(abs(freqs - freq));
    noteName = names(idx);
end


function updatePlotAndFreq(recObj, hPlot, fs, arduinoPort)
    y = getaudiodata(recObj);
    N = length(y);

    % Plot recent 1 second of signal
    maxPlotTime = 1;
    if N > fs * maxPlotTime
        yPlot = y(end - fs * maxPlotTime + 1:end);
    else
        yPlot = y;
    end

    t = (0:length(yPlot)-1)/fs;
    set(hPlot, 'XData', t, 'YData', yPlot);
    drawnow;

    % Check amplitude threshold
    if max(abs(yPlot)) < 0.2
        dominantFreq = 0;
        noteName = "-";
    else
        % Calculate FFT
        if length(yPlot) > 512
            Y = abs(fft(yPlot));
            f = (0:length(Y)-1) * fs / length(Y);
            [~, idx] = max(Y(1:floor(end/2)));
            dominantFreq = f(idx);
            noteName = freqToNote(dominantFreq);
        else
            dominantFreq = 0;
            noteName = "-";
        end
    end

    % Update title
    title(sprintf('Live Signal | Dominant Freq: %.1f Hz | %s', dominantFreq, noteName));

    % Send data to Arduino
    msgToSend = sprintf('%s %.1f', noteName, dominantFreq);
    writeline(arduinoPort, msgToSend);
end

