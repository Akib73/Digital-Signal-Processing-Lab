prompt='Enter Number:';
n= input(prompt);
for i=1:10
    t=n*i;
    disp([num2str(n) , '*', num2str(i),'=',num2str(t)]);
end
