#!/bin/bash

# --- change inputs here to test different scenarios ---
NOISE=$(python3 - <<'PY'
import random, math

# Differential Privacy (Laplace mechanism) -- Dwork (2006)
# Global sensitivity: max change in S when one risk score changes by 1 unit
# At max weight w=100: S changes by 80000 per unit of rA, 40000 per unit of rB
delta_f = 80000
epsilon = 1.0
scale = delta_f / (100 * epsilon)  # divide by 100 because S' = S + 100*n

# Laplace sample using inverse CDF (no numpy needed)
u = random.random() - 0.5
noise = -scale * math.copysign(1, u) * math.log(1 - 2 * abs(u))
print(int(noise))
PY
)
HUB_INPUTS="100 500 200 600 80"   # tx_A_normal tx_A_abnormal tx_B_normal tx_B_abnormal tx_weight
BANK_A_RISK=85
BANK_B_RISK=10
# ---

# write inputs to volume-mounted paths (no rebuild needed to change inputs)
echo "$NOISE"       > Aggregator/Player-Data/Input-P0-0
echo "$HUB_INPUTS"  > S/Player-Data/Input-P1-0
echo "$BANK_A_RISK" > Bank1/Player-Data/Input-P2-0
echo "$BANK_B_RISK" > Bank2/Player-Data/Input-P3-0

echo "Inputs set: noise=$NOISE | hub=$HUB_INPUTS | bankA=$BANK_A_RISK | bankB=$BANK_B_RISK"
echo ""

# check containers are running
if ! docker ps --format '{{.Names}}' 2>/dev/null | grep -q a4s; then
    echo "Containers not running. Start them first:"
    echo "  First time:  docker compose build   (takes ~30 min, builds MP-SPDZ from source)"
    echo "  Then:        docker compose up -d"
    exit 1
fi

echo "Running MPC..."
docker exec -d a4aggregator bash -c "cd /root/MP-SPDZ && ./Programs/start.sh > /tmp/out.txt 2>&1"
docker exec -d a4bank1      bash -c "cd /root/MP-SPDZ && ./Programs/start.sh > /tmp/out.txt 2>&1"
docker exec -d a4bank2      bash -c "cd /root/MP-SPDZ && ./Programs/start.sh > /tmp/out.txt 2>&1"
sleep 0.3
docker exec    a4s           bash -c "cd /root/MP-SPDZ && ./Programs/start.sh 2>&1"
