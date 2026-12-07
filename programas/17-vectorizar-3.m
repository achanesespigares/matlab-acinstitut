movs = [100 -30 -20 50 -10];
saldo = zeros(size(movs));
saldo(1) = movs(1);
for k = 2:numel(movs)
    saldo(k) = saldo(k - 1) + movs(k);
end
saldo
s2 = cumsum(movs)
cambios = diff(s2)
