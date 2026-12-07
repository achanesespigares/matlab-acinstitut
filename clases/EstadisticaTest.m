classdef EstadisticaTest < matlab.unittest.TestCase
    methods (Test)
        function enteros(prueba)
            prueba.verifyEqual(Estadistica.media([2 4 6]), 4)
        end
        function decimales(prueba)
            prueba.verifyEqual(Estadistica.media([0.1 0.2 0.3]), 0.2, "AbsTol", 1e-12)
        end
        function vacio(prueba)
            prueba.verifyError(@() Estadistica.media([]), "Estadistica:vacio")
        end
    end
end
