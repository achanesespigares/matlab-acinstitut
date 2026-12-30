function [u, integral] = pid(theta, omega, integral, K, dt, umax)
% PID  The torque the controller asks for: proportional to the angle (K.p), to its velocity (K.d)
% and to what has built up so far (K.i). Never more than what the motor gives, umax.
integral = integral + theta * dt;
u = -(K.p * theta + K.d * omega + K.i * integral);
u = max(-umax, min(umax, u));
end
