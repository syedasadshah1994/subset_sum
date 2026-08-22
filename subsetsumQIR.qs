namespace QuantumSubsetSum {

    open Microsoft.Quantum.Intrinsic;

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
        value2 : Qubit[],
        value3 : Qubit[],
        value5 : Qubit[],
        value7 : Qubit[],
        value9 : Qubit[]
    ) : Unit is Adj + Ctl {

        Controlled RippleCarryAdder5([subset[0]], (carry, value2, sum, overflow));
        Controlled RippleCarryAdder5([subset[1]], (carry, value3, sum, overflow));
        Controlled RippleCarryAdder5([subset[2]], (carry, value5, sum, overflow));
        Controlled RippleCarryAdder5([subset[3]], (carry, value7, sum, overflow));
        Controlled RippleCarryAdder5([subset[4]], (carry, value9, sum, overflow));
    }

    operation OracleTargetSum(sum : Qubit[], targetSum : Int) : Unit is Adj + Ctl {

        for i in 0 .. 4 {
            if (((targetSum >>> i) &&& 1) == 0) {
                X(sum[i]);
            }
        }

        Controlled Z([sum[0], sum[1], sum[2], sum[3]], sum[4]);

        for i in 0 .. 4 {
            if (((targetSum >>> i) &&& 1) == 0) {
                X(sum[i]);
            }
        }
    }

    operation Diffusion5(subset : Qubit[]) : Unit is Adj + Ctl {

        for i in 0 .. 4 {
            H(subset[i]);
        }

        for i in 0 .. 4 {
            X(subset[i]);
        }

        Controlled Z([subset[0], subset[1], subset[2], subset[3]], subset[4]);

        for i in 0 .. 4 {
            X(subset[i]);
        }

        for i in 0 .. 4 {
            H(subset[i]);
        }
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

    function SubsetSumValue(subset : Int) : Int {
        mutable total = 0;

        if ((subset &&& 1) != 0) {
            set total += 2;
        }

        if ((subset &&& 2) != 0) {
            set total += 3;
        }

        if ((subset &&& 4) != 0) {
            set total += 5;
        }

        if ((subset &&& 8) != 0) {
            set total += 7;
        }

        if ((subset &&& 16) != 0) {
            set total += 9;
        }

        return total;
    }

    function SubsetLabel(subset : Int) : String {

        if (subset == 0) {
            return "{}";
        }

        mutable label = "{";

        if ((subset &&& 1) != 0) {
            set label += "2";
        }

        if ((subset &&& 2) != 0) {
            if (label != "{") { set label += ", "; }
            set label += "3";
        }

        if ((subset &&& 4) != 0) {
            if (label != "{") { set label += ", "; }
            set label += "5";
        }

        if ((subset &&& 8) != 0) {
            if (label != "{") { set label += ", "; }
            set label += "7";
        }

        if ((subset &&& 16) != 0) {
            if (label != "{") { set label += ", "; }
            set label += "9";
        }

        set label += "}";

        return label;
    }

    operation RunOnce(targetSum : Int, groverIterations : Int) : Int {

        use subset = Qubit[5];
        use sum = Qubit[5];
        use carry = Qubit();
        use overflow = Qubit();

        use value2 = Qubit[5];
        use value3 = Qubit[5];
        use value5 = Qubit[5];
        use value7 = Qubit[5];
        use value9 = Qubit[5];

        // value2 = 2
        X(value2[1]);

        // value3 = 3
        X(value3[0]);
        X(value3[1]);

        // value5 = 5
        X(value5[0]);
        X(value5[2]);

        // value7 = 7
        X(value7[0]);
        X(value7[1]);
        X(value7[2]);

        // value9 = 9
        X(value9[0]);
        X(value9[3]);

        for i in 0 .. 4 {
            H(subset[i]);
        }

        for r in 1 .. groverIterations {

            UT(subset, sum, carry, overflow,
               value2, value3, value5, value7, value9);

            OracleTargetSum(sum, targetSum);

            Adjoint UT(subset, sum, carry, overflow,
                       value2, value3, value5, value7, value9);

            Diffusion5(subset);
        }

        let measuredSubset = MeasureRegister(subset);

        ResetAll(subset);
        ResetAll(sum);
        Reset(carry);
        Reset(overflow);

        ResetAll(value2);
        ResetAll(value3);
        ResetAll(value5);
        ResetAll(value7);
        ResetAll(value9);

        return measuredSubset;
    }

    @EntryPoint()
@EntryPoint()
operation Main() : Result[] {

    let targetSum = 8;
    let groverIterations = 4;

    use subset = Qubit[5];
    use sum = Qubit[5];
    use carry = Qubit();
    use overflow = Qubit();

    use value2 = Qubit[5];
    use value3 = Qubit[5];
    use value5 = Qubit[5];
    use value7 = Qubit[5];
    use value9 = Qubit[5];

    X(value2[1]);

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

    for iteration in 1 .. groverIterations {

        UT(
            subset,
            sum,
            carry,
            overflow,
            value2,
            value3,
            value5,
            value7,
            value9
        );

        OracleTargetSum(sum, targetSum);

        Adjoint UT(
            subset,
            sum,
            carry,
            overflow,
            value2,
            value3,
            value5,
            value7,
            value9
        );

        Diffusion5(subset);
    }

    mutable results = [];

    for q in subset {
        set results += [M(q)];
    }

    ResetAll(subset);
    ResetAll(sum);
    Reset(carry);
    Reset(overflow);
    ResetAll(value2);
    ResetAll(value3);
    ResetAll(value5);
    ResetAll(value7);
    ResetAll(value9);

    return results;
}
}