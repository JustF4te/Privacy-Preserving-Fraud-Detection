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

COPY /Eve/evesdrop.sh /root

WORKDIR /root


# tcpdump -i any -n -X portrange 5000-5100

RUN mkdir /var/run/sshd && \
    mkdir -p /root/.ssh && \
    ssh-keygen -t rsa -b 2048 -f /root/.ssh/id_rsa -N "" && \
    cp /root/.ssh/id_rsa.pub /root/.ssh/authorized_keys && \
    echo "StrictHostKeyChecking no" >> /etc/ssh/ssh_config

# Fix 1: Generate the missing host keys so sshd doesn't exit with code 255
RUN ssh-keygen -A

# Fix 2: Start SSH daemon on port 2222 so it doesn't collide with service 's'
CMD ["/usr/sbin/sshd", "-D", "-p", "2222"]