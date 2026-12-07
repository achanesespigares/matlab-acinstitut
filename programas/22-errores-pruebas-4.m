media = @(v) sum(v) / numel(v);
assert(media([2 4 6]) == 4)
assert(abs(media([0.1 0.2 0.3]) - 0.2) < 1e-12)
m = media([])
assert(m == 0, "media([]) da %g, no 0", m)
