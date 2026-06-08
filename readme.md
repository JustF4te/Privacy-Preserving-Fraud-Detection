# FIT 5124 - Assesment 3 (How To Run the Code)

### Compilation

To compile the program, in the root directory run

```
bash ./compile.sh
```

This will update each of the individual parties dependencies according the the most recent model.mpc file. If no changes are made, compiling is not necessary.

### Building and running containers

Our presentation has 4 simulated parties in the MPC, as well as an additional third party, eve, who listens to the network. That makes a total of 5 containers that are uniquely built and ran.

You must first build the containers. Ensure, if you change the dockerfiles, to run this command again, as running docker-compose up with the build flag will cache old layers and cause unexpected behaviours.

```
docker-compose build --no-cache
```

To run the containers use:

```
docker-compose up --build
```

### Runtime program directives

On 4 distinct terminals, run the following command:

```
docker exec -it {CONTAINER NAME} /bin/bash
```

with the respective container name that come from the docker-compose scheme (namely a4eve, a4bank1, a4bank2, a4aggregator & a4s).

In eve, run `./bash evesdrop.sh`. For the reamining parties involved in the MPC, run `bash ./Programs/start.sh` to start the runtime simulation.

On the fourth container, once you run the final bash script the output should appear and the hub should have the output from the MPC visible to the terminal. Eve should be able to see the tcpdump hex values, however this is all encrypted rubbish.

If you have any issues or want to use this further, please email ncul0003@student.monash.edu

### References

This implementation utilises the design implementation frmo VISA outlined in:

```
Arora, Sunpreet, et al, Privacy-preserving financial anomaly detection via federated learning & multi-party computation, 2024 annual computer security applications conference workshops (ACSAC workshops), IEEE, 2024
```

and uses the MP-SDPZ PACKAGE, `https://github.com/data61/MP-SPDZ`.
