temps = [14 19 11 23 17];
[alto, bajo] = extremos(temps)
solo = extremos(temps)

function [alto, bajo] = extremos(v)
    alto = max(v);
    bajo = min(v);
end
