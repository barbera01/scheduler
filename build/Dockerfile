# Use official Cronicle-Edge image as base
FROM cronicle/edge:latest

# Switch to root user to install additional packages
USER root

# Install additional dependencies for acme.sh and network shares
RUN apk add --no-cache \
    bash \
    curl \
    openssl \
    socat \
    git \
    wget \
    cifs-utils \
    nfs-utils \
    jq \
    bind-tools \
    openssh-client

# Install acme.sh
RUN git clone https://github.com/acmesh-official/acme.sh.git /root/acme.sh && \
    cd /root/acme.sh && \
    ./acme.sh --install \
        --home /opt/acme.sh \
        --config-home /data/acme-config \
        --cert-home /data/certs \
        --accountemail "your-email@example.com" && \
    ln -s /opt/acme.sh/acme.sh /usr/local/bin/acme.sh

# Create additional directories for certificates and credentials
RUN mkdir -p /data/certs /data/acme-config /mnt/netbackup && \
    chmod 755 /usr/local/bin/acme.sh && \
    chmod -R 777 /data/certs /data/acme-config /mnt/netbackup

# Copy custom entrypoint that extends the original
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# Keep the original port
EXPOSE 3012

# Volume for certificate data
VOLUME ["/data/certs", "/data/acme-config", "/mnt/netbackup"]

# Use custom entrypoint that calls the original
ENTRYPOINT ["/entrypoint.sh"]
