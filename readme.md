# FIT5124 - Assessment 3: Privacy-Preserving Financial Fraud Detection

This project implements a privacy-preserving fraud detection system using three layers of privacy:

- **ZKP (Zero-Knowledge Proofs):** Each bank proves their risk score was computed honestly from private transaction features, without revealing the raw data.
- **MPC (Multi-Party Computation):** Four parties jointly compute a fraud signal without any party learning another's private inputs.
- **DP (Differential Privacy):** Laplace noise is added to the output to prevent inference attacks.

---

## System Overview

There are 5 Docker containers, each representing a different party:

| Container | Party | Role |
|---|---|---|
| a4aggregator | P0 | Generates and injects Laplace noise |
| a4s | P1 / Hub | Provides transaction data and weight, receives the result |
| a4bank1 | P2 / Bank A | Provides its own risk score privately |
| a4bank2 | P3 / Bank B | Provides its own risk score privately |
| a4eve | Eve | Passive eavesdropper on the network bridge |

The fraud signal is computed as:

```
clean_signal = update_A + update_B

where:
  update_A = 10000 * tx_A_normal + 100 * rA * (tx_A_abnormal - tx_A_normal)
  update_B = 10000 * tx_B_normal + (100 * rB + w * rA) * (tx_B_abnormal - tx_B_normal)

Fraud Alert = 1  if  clean_signal > 7,750,000
```

The noisy signal displayed in the output is `clean_signal + 100 * noise`. Fraud is always decided on the clean signal. The bank risk scores are never revealed to any party.

---

## Prerequisites

- Docker Desktop (must be running)
- Python 3 (for noise generation in compile.sh)
- Node.js and npm (for ZKP verification only)

Install snarkjs for ZKP:

```bash
npm install -g snarkjs
```

---

## First Time Setup

Build the Docker images. This compiles MP-SPDZ from source inside the containers, so it takes around 30 minutes. You only need to do this once.

```bash
docker-compose build --no-cache
```

Start the containers in the background:

```bash
docker-compose up -d
```

The containers stay running until you stop them. You do not need to rebuild unless you change a Dockerfile.

---

## Running the Demo (Quick Way)

This runs the entire MPC pipeline in a single command. It writes all inputs, starts all 4 MPC parties internally and prints the fraud result.

```bash
bash compile.sh
```

Expected output:

```
=========================================
  FRAUD DETECTION RESULT
=========================================
  Combined Risk Signal: 9540400
  Fraud Alert:          1

  (1 = fraud confirmed, 0 = no fraud)
  Bank risk scores remain PRIVATE.
=========================================
```

---

## Understanding the Inputs

All inputs are set at the top of `compile.sh` (and `demo.sh` for the multi-terminal version):

```bash
BANK_A_RISK=85                        # Bank A risk score (0-100)
BANK_B_RISK=10                        # Bank B risk score (0-100)
HUB_INPUTS="100 500 200 600 80"       # see breakdown below
```

The 5 values in `HUB_INPUTS` are:

| Position | Variable | Description |
|---|---|---|
| 1 | tx_A_normal | Bank A customer's normal transaction count |
| 2 | tx_A_abnormal | Bank A customer's abnormal transaction count |
| 3 | tx_B_normal | Bank B customer's normal transaction count |
| 4 | tx_B_abnormal | Bank B customer's abnormal transaction count |
| 5 | tx_weight (w) | Transaction link weight between the two banks (0-100) |

The transaction weight `w` controls how much Bank A's risk carries over into Bank B's signal. Setting it to 0 means no link between the two banks. Setting it to 100 means maximum carry-over.

The noise is auto-generated each run using the Laplace mechanism (sensitivity = 80,000, epsilon = 1.0). You do not need to set it manually.

---

## Running the Demo (Multi-Terminal Way)

This version shows all 4 MPC parties running live in separate terminals. Terminals 1, 2 and 3 will sit and wait. Nothing happens until terminal 4 (Hub) joins. The fraud result only appears once all parties communicate, which proves the computation is genuinely distributed.

**Step 1** - set the inputs (edit BANK_A_RISK, BANK_B_RISK and tx_weight in demo.sh first):

```bash
bash demo.sh
```

**Step 2** - open 4 terminals and run one command in each. Run terminal 4 last.

```bash
# Terminal 1 - Aggregator
docker exec -it a4aggregator ./Programs/start.sh

# Terminal 2 - Bank A
docker exec -it a4bank1 ./Programs/start.sh

# Terminal 3 - Bank B
docker exec -it a4bank2 ./Programs/start.sh

# Terminal 4 - Hub (run this last, fraud result appears here)
docker exec -it a4s ./Programs/start.sh
```

---

## ZKP Verification

Before running the MPC, you can verify that each bank's risk score was honestly computed from their private transaction features using a Groth16 ZKP circuit.

The risk score is computed from 5 binary transaction flags:

```
risk = 40 * large_payment
     + 25 * failed_attempts
     + 20 * new_device
     + 10 * unusual_location
     +  5 * high_frequency
```

To change the ZKP inputs, edit `zkp/bankA_input.json` and `zkp/bankB_input.json`. Make sure the resulting risk score matches `BANK_A_RISK` and `BANK_B_RISK` in compile.sh.

To generate and verify the proofs:

```bash
bash zkp/run_zkp.sh 85 10
```

The two arguments are the expected risk scores for Bank A and Bank B. If the proofs verify and match:

```
ZKP verification passed.
Bank A proved risk score: 85
Bank B proved risk score: 10
```

---

## Eve (Eavesdropper Demo)

Eve listens on the Docker bridge network and captures all traffic between the parties. Run this in a separate terminal before or during the MPC:

```bash
docker exec -it a4eve bash evesdrop.sh
```

Eve will print raw hex from tcpdump. All communication is encrypted, so she cannot read any inputs or outputs, only meaningless ciphertext.

---

## Stopping the Containers

```bash
docker-compose down
```

---

## Contact

For any issues:

ncul0003@student.monash.edu

tjha0002@student.monash.edu

mbat0033@student.monash.edu

---

## References

**System design** : the overall privacy-preserving fraud detection architecture this implementation is based on:
Arora, Sunpreet, et al. "Privacy-preserving financial anomaly detection via federated learning & multi-party computation." 2024 Annual Computer Security Applications Conference Workshops (ACSAC Workshops). IEEE, 2024.

**Risk propagation** : the risk carry mechanism between linked bank accounts across institutions:
van Egmond, M. B., Dunning, V., van den Berg, S., Rooijakkers, T., Sangers, A., Poppe, T. and Veldsink, J. "Privacy-preserving Anti-Money Laundering using Secure Multi-Party Computation." Cryptology ePrint Archive, Paper 2024/065, 2024. https://eprint.iacr.org/2024/065

**Differential Privacy** : the Laplace mechanism used to add noise to the output signal:
Dwork, C. "Differential Privacy." Automata, Languages and Programming. Lecture Notes in Computer Science, vol. 4052, Springer, 2006, pp. 1–12.

**MPC engine:**
MP-SPDZ: https://github.com/data61/MP-SPDZ
