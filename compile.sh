#!/bin/bash

# --- change inputs here to test different scenarios ---
NOISE=$(python3 - <<'PY'
import numpy as np

# Differential Privacy (Laplace mechanism) -- Dwork (2006)
# Global sensitivity: max change in S when one risk score changes by 1 unit
# At max weight w=100: S changes by 80000 per unit of rA, 40000 per unit of rB
delta_f = 80000
epsilon = 1.0
scale = delta_f / (100 * epsilon)  # divide by 100 because S' = S + 100*n
print(int(np.random.laplace(loc=0, scale=scale)))
PY
)
HUB_INPUTS="100 500 200 600 80"   # tx_A_normal tx_A_abnormal tx_B_normal tx_B_abnormal tx_weight
BANK_A_RISK=85
BANK_B_RISK=10
# ---

# clean party data
rm -rf Aggregator/Player-Data/* Bank1/Player-Data/* Bank2/Player-Data/* S/Player-Data/*

# sync model.mpc into each party source folder
mkdir -p Aggregator/Programs/Source Bank1/Programs/Source Bank2/Programs/Source S/Programs/Source
cp ./model.mpc Aggregator/Programs/Source/model.mpc
cp ./model.mpc Bank1/Programs/Source/model.mpc
cp ./model.mpc Bank2/Programs/Source/model.mpc
cp ./model.mpc S/Programs/Source/model.mpc

# generate SSL certs and distribute
./MP-SPDZ/Scripts/setup-ssl.sh 4
cp Player-Data/*.pem Player-Data/*.0 Aggregator/Player-Data/
cp Player-Data/*.pem Player-Data/*.0 Bank1/Player-Data/
cp Player-Data/*.pem Player-Data/*.0 Bank2/Player-Data/
cp Player-Data/*.pem Player-Data/*.0 S/Player-Data/
cp Player-Data/P0.key Aggregator/Player-Data/
cp Player-Data/P1.key S/Player-Data/
cp Player-Data/P2.key Bank1/Player-Data/
cp Player-Data/P3.key Bank2/Player-Data/

# write input files
echo "$NOISE" > Aggregator/Player-Data/Input-P0-0
echo "$HUB_INPUTS" > S/Player-Data/Input-P1-0
echo "$BANK_A_RISK" > Bank1/Player-Data/Input-P2-0
echo "$BANK_B_RISK" > Bank2/Player-Data/Input-P3-0

echo ""
echo "done - build once: docker-compose build --no-cache"
echo "to run: docker-compose up -d, then exec into each container and run ./Programs/start.sh"
echo "to change inputs: edit Party/Player-Data/Input-Px-0 on the host, no rebuild needed"
