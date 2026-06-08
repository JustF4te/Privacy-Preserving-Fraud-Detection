#!/bin/bash

# EACH TIME YOU CHANGE MODEL, REBUILD COMPILE SCRIPT TO HAVE CONTAINERIZED ENVIRONMENT CORRECT
# basically if needs be run /MP-SPDZ/compile.py model 
# then replace the Programs files in each players directory

# TODO NEED TO SOMEONE NOT INCLUDE CACHING OF PROGRAM LAYERS SUCH TAHT EACH TIME IT BUILDS IT RECOMPILES
# OTHERWISE IT WILL NOT UPDATE IN CONTAINERIZED ENV. RIGHT NOW TO SEE THE EFFECTS OF CHANGING THE MODEL REQUIRES 
# A FULL DOCKER-COMPOSE BUIlD --NO-CACHE

rm -rf Aggregator/Player-Data/* 
rm -rf Bank1/Player-Data/*
rm -rf Bank2/Player-Data/*
rm -rf S/Player-Data/*

rm -rf Aggregator/Programs/*
rm -rf Bank1/Programs/*
rm -rf Bank2/Programs/*
rm -rf S/Programs/*

# cp ./model ./MP-SPDZ/Programs/Source/model.mpc
cp ./model.mpc ./MP-SPDZ/Programs/Source/model.mpc
cd MP-SPDZ
./compile.py model
cd ..

# Copy model.mpc source into each party's Programs/Source folder
# so the Dockerfile can COPY it in during docker build
mkdir -p Aggregator/Programs/Source
mkdir -p Bank1/Programs/Source
mkdir -p Bank2/Programs/Source
mkdir -p S/Programs/Source
cp ./model.mpc Aggregator/Programs/Source/model.mpc
cp ./model.mpc Bank1/Programs/Source/model.mpc
cp ./model.mpc Bank2/Programs/Source/model.mpc
cp ./model.mpc S/Programs/Source/model.mpc

./MP-SPDZ/Scripts/setup-ssl.sh 4
# then copy these into respective folders

cp Player-Data/*.pem Player-Data/*.0 Aggregator/Player-Data/
cp Player-Data/*.pem Player-Data/*.0 Bank1/Player-Data/
cp Player-Data/*.pem Player-Data/*.0 Bank2/Player-Data/
cp Player-Data/*.pem Player-Data/*.0 S/Player-Data/

# 2. Distribute the private keys (.key) ONLY to their rightful owners
cp Player-Data/P0.key Aggregator/Player-Data/
cp Player-Data/P1.key S/Player-Data/
cp Player-Data/P2.key Bank1/Player-Data/
cp Player-Data/P3.key Bank2/Player-Data/

folders=("Aggregator" "S" "Bank1" "Bank2")

# Loop through the array using the index as the Player ID (-p)
for p in "${!folders[@]}"; do
    dir="${folders[$p]}"
    
    # echo '#!/bin/bash' > "$dir/Programs/start.sh"
    # echo "../semi-party.x -N 4 -p $p -h aggregator model -v" >> "$dir/Programs/start.sh"
    echo '#!/bin/bash' > "$dir/Programs/start.sh"
    echo "./semi-party.x -N 4 -p $p -OF . -h aggregator model -v" >> "$dir/Programs/start.sh"
    
    # Make the newly created script executable
    chmod +x "$dir/Programs/start.sh"
done

# Aggregator: DP noise (fixed value for demo)
echo "1231412" > Aggregator/Player-Data/Input-P0-0
# Hub: tx_A_normal tx_A_abnormal tx_B_normal tx_B_abnormal tx_weight
echo "100 500 200 600 80" > S/Player-Data/Input-P1-0
# Banks: continuous risk scores 0-100
echo "85" > Bank1/Player-Data/Input-P2-0
echo "10" > Bank2/Player-Data/Input-P3-0

echo ""
echo "Input Scenario: RISK PROPAGATION DEMO"
echo "  Bank A (sender) risk:   85/100  high risk"
echo "  Bank B (receiver) risk: 10/100  looks clean on its own"
echo "  Transaction weight:     80/100  strong money link between accounts"
echo ""
echo "  effective_B = 100*10 + 80*85 = 1000 + 6800 = 7800"
echo "  update_A = 10000*100 + 100*85*400 = 4400000"
echo "  update_B = 10000*200 + 7800*400 = 5120000"
echo "  clean_signal = 9520000"
echo "  Fraud threshold: 7750000"
echo "  Expected result: FRAUD ALERT (9520000 > 7750000)"
echo ""
echo "  Without propagation Bank B would score 10 and clean_signal = 6800000 = no alert"
echo "  Risk propagation catches what the old model misses"