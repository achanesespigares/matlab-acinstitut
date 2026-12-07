a = area(3, 2)
b = area(4)
c = area(-1, 2)

function A = area(base, altura)
    arguments
        base (1,1) double {mustBePositive}
        altura (1,1) double {mustBePositive} = base
    end
    A = base * altura;
end
