classdef AudioTest < matlab.unittest.TestCase
    methods (Test)
        function theNotchRemovesItsFrequency(testCase)
            [b, a] = notch(50, 8000);
            z = exp(1i * 2*pi*50/8000);
            testCase.verifyLessThan(abs(polyval(b, z) / polyval(a, z)), 1e-10)
        end
        function theNotchLetsTheNotesThrough(testCase)
            [b, a] = notch(50, 8000);
            z = exp(1i * 2*pi*262/8000);
            testCase.verifyEqual(abs(polyval(b, z) / polyval(a, z)), 1, "AbsTol", 0.01)
        end
        function theLowPassKeepsTheSize(testCase)
            x = randn(1000, 1);
            testCase.verifySize(removeAbove(x, 8000, 600), size(x))
        end
        function cleaningImprovesTheRecording(testCase)
            data = fullfile(fileparts(mfilename("fullpath")), "..", "data");   % next to tests/
            [x, fs] = audioread(fullfile(data, "recording.wav"));
            melody = audioread(fullfile(data, "melody.wav"));
            testCase.verifyGreaterThan(snrDb(melody, cleanAudio(x, fs)), snrDb(melody, x) + 10)
        end
    end
end
