function [u, integral] = pid(theta, omega, integral, K, dt, umax)
% PID  El par que pide el controlador: proporcional al ángulo (K.p), a su velocidad (K.d)
% y a lo que se ha ido acumulando (K.i). Nunca más de lo que da el motor, umax.
integral = integral + theta * dt;
u = -(K.p * theta + K.d * omega + K.i * integral);
u = max(-umax, min(umax, u));
end
