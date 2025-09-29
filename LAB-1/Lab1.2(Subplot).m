clear all;
close all;
clc;
x=0:0.1:pi;
y1=x;
y2=sin(x);
y3=cos(x);
y4=tan(x);

subplot(2,2,1)
plot(x,y1,'b');
title('Subplot of y1');

subplot(2,2,2)
plot(x,y2,'g');
title('Subplot of y2');

subplot(2,2,3)
plot(x,y3,'r');
title('Subplot of y3');

subplot(2,2,4)
plot(x,y4,'y');
title('Subplot of y4');

