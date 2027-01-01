classdef PendulumTest < matlab.unittest.TestCase
    properties
        p = parameters()
    end
    methods (Test)
        function withoutControlItFalls(testCase)
            K = struct("p", 0, "i", 0, "d", 0);
            [~, x] = simulate([0.1 0], K, testCase.p, 3, 0.01);
            testCase.verifyGreaterThan(abs(x(end, 1)), pi/2)
        end
        function thePDHoldsItUp(testCase)
            K = struct("p", 40, "i", 0, "d", 10);
            [~, x] = simulate([0.1 0], K, testCase.p, 5, 0.01);
            testCase.verifyLessThan(abs(x(end, 1)), 1e-3)
        end
        function theMotorStaysWithinItsLimit(testCase)
            K = struct("p", 40, "i", 20, "d", 10);
            [~, ~, u] = simulate([0.4 0], K, testCase.p, 5, 0.01);
            testCase.verifyLessThanOrEqual(max(abs(u)), testCase.p.umax)
        end
        function thePIDRemovesTheWindError(testCase)
            K = struct("p", 40, "i", 20, "d", 10);
            [~, x] = simulate([0 0], K, testCase.p, 15, 0.01, 2);
            testCase.verifyLessThan(abs(x(end, 1)), 1e-3)
        end
    end
end
