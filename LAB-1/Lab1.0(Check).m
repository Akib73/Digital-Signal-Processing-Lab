prompt='Enter limit:';
n=input(prompt);
fprintf('Even numbers are:')
for i=1:n
    if mod (i,2)==0
        fprintf('%d ',i)
    else 
        continue 
    end
end
