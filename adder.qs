namespace QuantumAdder {

    open Microsoft.Quantum.Intrinsic;
    open Microsoft.Quantum.Measurement;

    operation MAJ(a : Qubit, b : Qubit, c : Qubit) : Unit is Adj + Ctl {
        CNOT(c, b);
        CNOT(c, a);
        CCNOT(a, b, c);
    }

    operation UMA(a : Qubit, b : Qubit, c : Qubit) : Unit is Adj + Ctl {
        CCNOT(a, b, c);
        CNOT(c, a);
        CNOT(a, b);
    }

    operation RippleCarryAdder5(
        carry : Qubit,
        a : Qubit[],
        b : Qubit[],
        overflow : Qubit
    ) : Unit is Adj + Ctl {

        MAJ(carry, b[0], a[0]);
        MAJ(a[0], b[1], a[1]);
        MAJ(a[1], b[2], a[2]);
        MAJ(a[2], b[3], a[3]);
        MAJ(a[3], b[4], a[4]);

        CNOT(a[4], overflow);

        UMA(a[3], b[4], a[4]);
        UMA(a[2], b[3], a[3]);
        UMA(a[1], b[2], a[2]);
        UMA(a[0], b[1], a[1]);
        UMA(carry, b[0], a[0]);
    }

    operation MeasureRegister(register : Qubit[]) : Int {
        mutable value = 0;

        for i in 0 .. Length(register) - 1 {
            if (M(register[i]) == One) {
                set value += 1 <<< i;
            }
        }

        return value;
    }

    @EntryPoint()
    operation Main() : Unit {

        use a = Qubit[5];
        use b = Qubit[5];
        use carry = Qubit();
        use overflow = Qubit();

        // a = 5 = 00101
        X(a[0]);
        X(a[4]);

        // b = 7 = 00111
        X(b[0]);
        X(b[1]);
        X(b[2]);

        Message("Input prepared.");

        RippleCarryAdder5(carry, a, b, overflow);

        let result = MeasureRegister(b);

        Message($"Result = {result}");

        ResetAll(a);
        ResetAll(b);
        Reset(carry);
        Reset(overflow);
    }
}