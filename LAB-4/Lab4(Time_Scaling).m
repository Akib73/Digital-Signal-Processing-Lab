clear;
close all;
clc;

% Original signal
signal = [-3, 2, 4, 1, 2, 0, 4, -5, 7];
n1 = -3:5;

% Scaled signal
scaled_signal = [];
n2 = [];

for i = 1:length(n1)
    temp = 2 * n1(i);
    pos = find(n1== temp);
    if ~isempty(pos)
        n2 = [n2, temp];
        scaled_signal = [scaled_signal, signal(pos)];
    end
end

n2 = n2/ 2;

% Plot original signal
subplot(2,1,1);
stem(n1, signal, 'm', 'linewidth', 2); % magenta color
title('Original Discrete-Time Signal');
xlabel('n');
ylabel('Amplitude');
grid on;
xlim([-4, 6]);
ylim([-6, 8]);

% Plot scaled signal
subplot(2,1,2);
stem(n2, scaled_signal, 'c', 'linewidth', 2); % cyan color
title('Time-Scaled Signal: x(2n)');
xlabel('n');
ylabel('Amplitude');
grid on;
xlim([-4, 6]);
ylim([-6, 8]);