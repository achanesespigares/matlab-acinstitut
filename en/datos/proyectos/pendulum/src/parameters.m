function p = parameters()
% PARAMETERS  The numbers of the pendulum: a light rod 1 m long with 1 kg at the tip,
% moved from the pivot by a motor that gives, at most, 5 N·m.
p.g = 9.81;     % gravity, m/s²
p.L = 1;        % length, m
p.m = 1;        % mass at the tip, kg
p.b = 0.1;      % friction at the pivot, N·m·s
p.umax = 5;     % the largest torque the motor gives, N·m
end
