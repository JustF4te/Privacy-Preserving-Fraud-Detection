pragma circom 2.1.6;

template RiskScore() {
    signal input large_payment;
    signal input failed_attempts;
    signal input new_device;
    signal input unusual_location;
    signal input high_frequency;

    signal output risk;

    risk <== 40 * large_payment
          + 25 * failed_attempts
          + 20 * new_device
          + 10 * unusual_location
          + 5 * high_frequency;
}

component main = RiskScore();
