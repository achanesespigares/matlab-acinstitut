v = [3 5 7];
try
    x = v(5);
catch e
    id = e.identifier
    msg = e.message
end
disp("El programa sigue")
