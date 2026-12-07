classdef Rectangulo
    properties
        ancho (1,1) double {mustBePositive} = 1
        alto (1,1) double {mustBePositive} = 1
    end
    properties (Dependent)
        area
    end
    methods
        function r = Rectangulo(ancho, alto)
            r.ancho = ancho;
            r.alto = alto;
        end
        function a = get.area(r)
            a = r.ancho * r.alto;
        end
    end
end
