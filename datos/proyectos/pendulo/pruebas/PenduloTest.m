classdef PenduloTest < matlab.unittest.TestCase
    properties
        p = parametros()
    end
    methods (Test)
        function sinControlSeCae(prueba)
            K = struct("p", 0, "i", 0, "d", 0);
            [~, x] = simula([0.1 0], K, prueba.p, 3, 0.01);
            prueba.verifyGreaterThan(abs(x(end, 1)), pi/2)
        end
        function elPDLoSostiene(prueba)
            K = struct("p", 40, "i", 0, "d", 10);
            [~, x] = simula([0.1 0], K, prueba.p, 5, 0.01);
            prueba.verifyLessThan(abs(x(end, 1)), 1e-3)
        end
        function elMotorNoPasaDeSuLimite(prueba)
            K = struct("p", 40, "i", 20, "d", 10);
            [~, ~, u] = simula([0.4 0], K, prueba.p, 5, 0.01);
            prueba.verifyLessThanOrEqual(max(abs(u)), prueba.p.umax)
        end
        function elPIDQuitaElErrorDelViento(prueba)
            K = struct("p", 40, "i", 20, "d", 10);
            [~, x] = simula([0 0], K, prueba.p, 15, 0.01, 2);
            prueba.verifyLessThan(abs(x(end, 1)), 1e-3)
        end
    end
end
