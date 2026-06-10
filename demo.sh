#!/bin/bash

# --- change inputs here ---
NOISE=$(python3 - <<'PY'
import random, math
delta_f = 80000
epsilon = 1.0
scale = delta_f / (100 * epsilon)
u = random.random() - 0.5
noise = -scale * math.copysign(1, u) * math.log(1 - 2 * abs(u))
print(int(noise))
PY
)
HUB_INPUTS="100 500 200 600 80"
BANK_A_RISK=85
BANK_B_RISK=10
# ---

echo "$NOISE"       > Aggregator/Player-Data/Input-P0-0
echo "$HUB_INPUTS"  > S/Player-Data/Input-P1-0
echo "$BANK_A_RISK" > Bank1/Player-Data/Input-P2-0
echo "$BANK_B_RISK" > Bank2/Player-Data/Input-P3-0

echo "Inputs ready: noise=$NOISE | bankA=$BANK_A_RISK | bankB=$BANK_B_RISK"
