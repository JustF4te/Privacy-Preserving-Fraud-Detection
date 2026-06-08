FROM ubuntu:22.04
ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y \
    python3 python3-pip \
    git automake vim build-essential clang cmake libtool libssl-dev \
    libboost-dev libboost-filesystem-dev libboost-iostreams-dev libboost-thread-dev \
    libgmp-dev libntl-dev libsodium-dev \
    openssh-server tcpdump iproute2 iputils-ping netcat \
    && rm -rf /var/lib/apt/lists/*

# MP-SPDZ
WORKDIR /root
RUN git clone https://github.com/data61/MP-SPDZ.git
WORKDIR /root/MP-SPDZ

RUN echo "MY_CFLAGS += -Wno-error=unused-parameter" >> CONFIG.mine
RUN make -j$(nproc) semi-party.x mascot-party.x

COPY model.mpc /root/MP-SPDZ/Programs/Source/model.mpc
RUN ./compile.py model

ARG PARTY_ID=1
RUN echo '#!/bin/bash' > Programs/start.sh && \
    echo "./semi-party.x -N 4 -p ${PARTY_ID} -OF . -h aggregator model -v" >> Programs/start.sh && \
    chmod +x Programs/start.sh

COPY Player-Data/ /root/MP-SPDZ/Player-Data/
RUN echo "100 500 200 600 80" > /root/MP-SPDZ/Player-Data/Input-P1-0

RUN mkdir /var/run/sshd && \
    mkdir -p /root/.ssh && \
    ssh-keygen -t rsa -b 2048 -f /root/.ssh/id_rsa -N "" && \
    cp /root/.ssh/id_rsa.pub /root/.ssh/authorized_keys && \
    echo "StrictHostKeyChecking no" >> /etc/ssh/ssh_config

# Start SSH daemon and keep container alive
CMD ["/usr/sbin/sshd", "-D"]