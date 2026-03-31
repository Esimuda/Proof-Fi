pragma circom 2.0.0;

include "C:/Users/HomePC/Desktop/zk-credit-lending/node_modules/circomlib/circuits/comparators.circom";

template CreditScoreProof() {
    signal input score;
    signal input threshold;
    signal output isEligible;

    component gte = GreaterEqThan(8);
    gte.in[0] <== score;
    gte.in[1] <== threshold;

    isEligible <== gte.out;
}

component main { public [threshold] } = CreditScoreProof();