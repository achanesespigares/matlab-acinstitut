classdef Cuenta
    properties
        titular
        saldo = 0
    end
    methods
        function c = Cuenta(titular, saldo)
            c.titular = titular;
            c.saldo = saldo;
        end
        function c = ingresa(c, x)
            c.saldo = c.saldo + x;
        end
        function c = retira(c, x)
            if x > c.saldo
                error('Cuenta:sinSaldo', 'No hay saldo suficiente.');
            end
            c.saldo = c.saldo - x;
        end
    end
end
