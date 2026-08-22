namespace QuantumSubsetSum {

    open Microsoft.Quantum.Intrinsic;
    open Std.Diagnostics;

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

    operation UT(
        subset : Qubit[],
        sum : Qubit[],
        carry : Qubit,
        overflow : Qubit,
        value1 : Qubit[],
        value3 : Qubit[],
        value5 : Qubit[],
        value7 : Qubit[],
        value9 : Qubit[]
    ) : Unit is Adj + Ctl {

        Controlled RippleCarryAdder5([subset[0]], (carry, value1, sum, overflow));
        Controlled RippleCarryAdder5([subset[1]], (carry, value3, sum, overflow));
        Controlled RippleCarryAdder5([subset[2]], (carry, value5, sum, overflow));
        Controlled RippleCarryAdder5([subset[3]], (carry, value7, sum, overflow));
        Controlled RippleCarryAdder5([subset[4]], (carry, value9, sum, overflow));
    }

    @EntryPoint()
    operation Main() : Unit {

        let inputArray = [1, 3, 5, 7, 9];
        let targetSum = 10;

        Message($"Input array = {inputArray}");
        Message($"Target sum = {targetSum}");

        use subset = Qubit[5];
        use sum = Qubit[5];
        use carry = Qubit();
        use overflow = Qubit();

        use value1 = Qubit[5];
        use value3 = Qubit[5];
        use value5 = Qubit[5];
        use value7 = Qubit[5];
        use value9 = Qubit[5];

        X(value1[1]);

        X(value3[0]);
        X(value3[1]);

        X(value5[0]);
        X(value5[2]);

        X(value7[0]);
        X(value7[1]);
        X(value7[2]);

        X(value9[0]);
        X(value9[3]);

        for i in 0 .. 4 {
            H(subset[i]);
        }

        UT(subset, sum, carry, overflow,
           value1, value3, value5, value7, value9);

        // readable order:
        // subset[4] subset[3] subset[2] subset[1] subset[0]
        // sum[4]    sum[3]    sum[2]    sum[1]    sum[0]

        let readableRegister = [
            subset[4], subset[3], subset[2], subset[1], subset[0],
            sum[4], sum[3], sum[2], sum[1], sum[0]
        ];

        Message("Dumping readable register: subset + sum");
        DumpRegister(readableRegister);

        ResetAll(subset);
        ResetAll(sum);
        Reset(carry);
        Reset(overflow);

        ResetAll(value1);
        ResetAll(value3);
        ResetAll(value5);
        ResetAll(value7);
        ResetAll(value9);
    }
}