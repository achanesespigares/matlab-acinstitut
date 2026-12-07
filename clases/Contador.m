classdef Contador < handle
    properties
        n = 0
    end
    methods
        function suma(c)
            c.n = c.n + 1;
        end
    end
end
