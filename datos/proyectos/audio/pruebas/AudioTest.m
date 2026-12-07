classdef AudioTest < matlab.unittest.TestCase
    methods (Test)
        function laRanuraQuitaSuFrecuencia(prueba)
            [b, a] = ranura(50, 8000);
            z = exp(1i * 2*pi*50/8000);
            prueba.verifyLessThan(abs(polyval(b, z) / polyval(a, z)), 1e-10)
        end
        function laRanuraDejaLasNotas(prueba)
            [b, a] = ranura(50, 8000);
            z = exp(1i * 2*pi*262/8000);
            prueba.verifyEqual(abs(polyval(b, z) / polyval(a, z)), 1, "AbsTol", 0.01)
        end
        function elPasaBajosNoCambiaElTamanio(prueba)
            x = randn(1000, 1);
            prueba.verifySize(pasaBajos(x, 8000, 600), size(x))
        end
        function limpiarMejoraLaGrabacion(prueba)
            datos = fullfile(fileparts(mfilename("fullpath")), "..", "datos");   % junto a pruebas/
            [x, fs] = audioread(fullfile(datos, "grabacion.wav"));
            melodia = audioread(fullfile(datos, "melodia.wav"));
            prueba.verifyGreaterThan(snrDb(melodia, limpiaAudio(x, fs)), snrDb(melodia, x) + 10)
        end
    end
end
