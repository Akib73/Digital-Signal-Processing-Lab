clear all;
close all;
clc;

x=[2,3,-1,-4,5,7,-6];
h=[1,2,3,4,6];

n_x=-2:1:4;
n_h=-2:1:2;

y = conv(x, h);

n_y=(n_x(1)+n_h(1):n_x(end)+n_h(end));


subplot(3,1,1);
stem(n_x,x,'g');
xlim([-8,6]);
ylim([-8,9]);
xlabel('n');
ylabel('x[n]');
title('Signal x[n]');


subplot(3,1,2);
stem(n_h,h,'r');
xlim([-8,6]);
ylim([-1,9]);
xlabel('n');
ylabel('h[n]');
title('signal  h[n]');


subplot(3,1,3);
stem(n_y,y,'b');
xlim([-8,10]);
ylim([-40,45]);
xlabel('n');
ylabel('y[n]');
title('Convolated Signal y[n]');

 
