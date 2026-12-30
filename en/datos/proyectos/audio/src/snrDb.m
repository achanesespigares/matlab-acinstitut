function s = snrDb(clean, dirty)
% SNRDB  Signal-to-noise ratio, in decibels: how much the signal weighs compared with what doesn't belong.
%   For every 10 dB more, the noise weighs ten times less.
noise = dirty - clean;
s = 10 * log10(sum(clean.^2) / sum(noise.^2));
end
