classdef CajaC < matlab.mixin.Copyable
    properties
        contenido = 0
    end
    methods
        function c = CajaC(n)
            if nargin > 0, c.contenido = n; end
        end
    end
end
