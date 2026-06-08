% clear all the previous data 
clear; clc;
%set up the window 
fig = figure('Name', 'Real Time Tremor Acquisition', 'NumberTitle', 'off', 'Color', 'w');
device = serialport("COM6", 115200); % get the reading from Arduino Nano 33BLE 
flush(device);% clean the device 

fs = 100;    % Sampling frequency from Arduino delay(10)
N = 1000;   % Total samples to collect (10 seconds)
all_data = zeros(N, 4); % store the data using array data structure 

% Setup average acceleration plot 
subplot(2,1,1);
% Set the colour and the width of the line 
graph_line = animatedline('Color', 'r', 'LineWidth', 1.5);
% the title of the graph 
grid on; title('Live average acceleration-time graph  )');
xlabel('Time (s)'); ylabel('Acceleration (m/s^2)'); % labeling x and y axes 
ylim auto; % Adjusted to change the y  axis automatically  

% Data Acquisition 
disp('Recording 10 seconds of data...');
for i = 1:N % the amount of time it needs to record
    line = readline(device); %gets the data from the USB 
    % remove the lables like x y z from the data and give numeric value
    % only
    clean_line = replace(line, ["x:", "y:", "z:", "Average:"], "");
    % slpit the values and make it numeric 
    values = str2double(split(clean_line, ',')); 
% checks at least 4 values recieved and then make sure there is no Nan
% value 
    if length(values) >= 4 && ~any(isnan(values))
        % stores the value of average acceleration in array 
        all_data(i, :) = values(1:4); 
        % time domain signal that takes data from sensor and plot the point
        % 
        addpoints(graph_line, i/fs, values(4));
        %refreshes the sample in every 20 sample
        if mod(i, 20) == 0, drawnow limitrate; end
    end 
end 
disp('Recording Complete. Analysing Frequency');

 %using FFT(Fast Fourier Transform)
% extract the all data average acceleration  (Column 4)
signal = all_data(:, 4); 

% Remove any remaining DC offset (Centering the wave at 0)
signal_centered = signal - mean(signal);

% 3. Run the FFT
Y = fft(signal_centered);
L = N;

% 4. Calculate magnitude and the frequency axis
P2 = abs(Y/L);  % Calculate how strong each frequency is
P1 = P2(1:floor(L/2)+1);    % Positive half of the spectrum
P1(2:end-1) = 2*P1(2:end-1);% Adjust for single-sided energy
f = fs * (0:(L/2)) / L;     % Map points to Hz

% 5. Plot the Frequency Spectrum
subplot(2,1,2);
% setup the colour and the width of the line
plot(f, P1, 'LineWidth', 2, 'Color', 'b');
% title for the graph 
grid on; title('Frequency Spectrum (FFT)');
% label x and y axes 
xlabel('Frequency (Hz)'); ylabel('Amplitude');
xlim ([0,20]); % Focus on human tremor range (0-20Hz)

yLimits = ylim;
% draw a shaded rectangle form in the range of tremor frequency (4 to 7 Hz)
patch([4 7 7 4], [0 0 yLimits(2) yLimits(2)], [1 0.9 0.9], 'EdgeColor', 'none', 'FaceAlpha', 0.5);


% stop adding new plot on the top of new graph
hold off;
clear device;
disp('Analysis Finished.');