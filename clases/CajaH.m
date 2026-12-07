classdef CajaH < handle
    properties
        contenido = 0
    end
    methods
        function c = CajaH(n)
            if nargin > 0, c.contenido = n; end
        end
        function meter(c, n)
            c.contenido = c.contenido + n;
        end
    end
end
