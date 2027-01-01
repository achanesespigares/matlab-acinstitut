function [b, a] = notch(f0, fs, r)
% NOTCH  Coefficients of a filter that removes the frequency f0 (Hz) and lets the others through.
%   r, between 0 and 1, says how narrow the notch is: the closer to 1, the narrower.
arguments
    f0 (1,1) double {mustBePositive}
    fs (1,1) double {mustBePositive}
    r (1,1) double {mustBeInRange(r, 0, 1, "exclude-upper")} = 0.99
end
w0 = 2*pi*f0/fs;
b = [1, -2*cos(w0), 1];
a = [1, -2*r*cos(w0), r^2];
end
