%[text] # A pendulum under control
%[text] A pendulum standing up falls over. A motor at the pivot, which measures the angle a hundred times a second and decides how hard to push, keeps it up.
p = parameters();
%%
%[text] ## Without control
K0 = struct("p", 0, "i", 0, "d", 0);
[t, x] = simulate([0.1 0], K0, p, 3, 0.01);
plot(t, x(:, 1))
yline(pi/2, "--")
%%
%[text] ## With a PID, and a constant wind
K = struct("p", 40, "i", 20, "d", 10);
[t, x, u] = simulate([0.1 0], K, p, 15, 0.01, 2);
plot(t, x(:, 1))
finalAngle = x(end, 1)
maxTorque = max(abs(u))

%[appendix]{"version":"1.0"}
%---
