classdef Estadistica
    methods (Static)
        function m = media(v)
            if isempty(v)
                error("Estadistica:vacio", "No hay media de un vector vacío.")
            end
            m = sum(v) / numel(v);
        end
    end
end
