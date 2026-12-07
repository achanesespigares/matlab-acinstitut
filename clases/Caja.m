classdef Caja
    properties
        contenido = 0
    end
    methods
        function c = Caja(n)
            if nargin > 0, c.contenido = n; end
        end
        function c = meter(c, n)
            c.contenido = c.contenido + n;
        end
    end
end
