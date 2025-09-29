clear all;
close all;

clc;

n=(-4:1:5);
x=[7,2,5,0,9,-6,4,3,-4,11];

subplot(3,1,1);
stem(n,x);
title('Original Signal x[n]');
xlabel('Time Index n');
ylabel('Amplitude');
xlim([-6,9]);
ylim([-8,13]);

grid on;

grid minor;

n1=n+2;
subplot(3,1,2);
stem(n1,x);
title('Right Shift Signal x[n+2]');
xlabel('Time Index n');
ylabel('Amplitude');
xlim([-6,9]);
ylim([-8,13]);
grid on;

grid minor;

n2=n-3;
subplot(3,1,3);

stem(n2,x);
title('Left Shift Signal x[n-3]');
xlabel('Time Index n');
ylabel('Amplitude');

xlim([-8,9]);
ylim([-8,13]);
grid on;

grid minor;