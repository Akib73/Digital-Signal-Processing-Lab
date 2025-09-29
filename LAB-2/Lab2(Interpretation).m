clear all;
close all;

clc;

t=(-1:0.1:1);

unitstep = t>=0;
impulse= t==0;
ramp=t.*unitstep;
subplot(4,2,1);
plot(t,unitstep,'g','LineWidth', 1.5);
xlabel('Time (s)');
ylabel('Amplitude');
title('Unit step (for Continuous Time unit)');

unitstep1= t>=0;

subplot(4,2,2);
stem(t,unitstep1,'b', 'filled', 'MarkerSize',4);
xlabel('Time (s)');
ylabel('Amplitude');
title('Unit step (For Discrete Time Unit)');


subplot(4,2,3);
plot(t,impulse,'g','LineWidth', 1.5);
xlabel('Time (s)');
ylabel('Amplitude');
title('Impluse (For Continuous Time unit');

subplot(4,2,4);
stem(t,impulse,'b', 'filled', 'MarkerSize',4);
xlabel('Time (s)');
ylabel('Amplitude');
title('impulse (For Discreate Time unit )');

subplot(4,2,5);
plot(t,ramp,'g','LineWidth', 1.5);
xlabel('Time (s)');
ylabel('Amplitude');
title('ramp (For Continuous Time unit)')

subplot(4,2,6);
stem(t,ramp,'b', 'filled', 'MarkerSize',4);
xlabel('Time (s)');
ylabel('Amplitude');
title('ramp (For Discrete Time unit)');

f = 50;                       
t_continuous = 0:0.00001:0.01; 
t_discrete = 0:0.001:0.01;     

y_continuous = 20 * sin(30 * pi * f * t_continuous);

y_discrete = 20 * sin(30 * pi * f * t_discrete);

subplot(4, 2, 7);
plot(t_continuous, y_continuous, 'g', 'LineWidth', 1.5);
xlabel('Time (s)');
ylabel('Amplitude');
title('Continuous Signal: f(t) = 20 sin(30*pi*f*t)');

subplot(4,2,8);
stem(t_discrete, y_discrete, 'b', 'filled', 'MarkerSize',4);
xlabel('Time (s)');
ylabel('Amplitude');
title('Discrete Signal: f(t) = 20 sin(30*pi*f*t)');




