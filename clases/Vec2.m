classdef Vec2
    properties
        x
        y
    end
    methods
        function v = Vec2(x, y)
            v.x = x;
            v.y = y;
        end
        function w = plus(a, b)
            w = Vec2(a.x + b.x, a.y + b.y);
        end
        function n = norm(v)
            n = sqrt(v.x^2 + v.y^2);
        end
    end
end
