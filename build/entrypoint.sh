#!/bin/bash

echo "Starting custom initialization..."

# Mount network shares if share is provided
if [ -n "$CIFS_SHARE" ]; then
    echo "Mounting CIFS share..."
    mkdir -p /mnt/netbackup

    MOUNT_OPTS="username=$CIFS_USERNAME,password=$CIFS_PASSWORD,vers=3.0"
    if [ -n "$CIFS_DOMAIN" ]; then
        MOUNT_OPTS="$MOUNT_OPTS,domain=$CIFS_DOMAIN"
    fi
    MOUNT_OPTS="$MOUNT_OPTS,uid=1000,gid=1000,file_mode=0777,dir_mode=0777,noperm"

    echo "Attempting CIFS mount with options: $MOUNT_OPTS"
    mount -v -t cifs "$CIFS_SHARE" /mnt/netbackup -o "$MOUNT_OPTS"
    if [ $? -eq 0 ]; then
        echo "CIFS share mounted successfully"
    else
        echo "Warning: Failed to mount CIFS share"
        dmesg | tail -n 5  # Print recent kernel messages for debugging
    fi
fi

if [ -n "$NFS_SHARE" ]; then
    echo "Mounting NFS share..."
    mkdir -p /mnt/netbackup
    mount -t nfs -o rw,hard,intr,rsize=8192,wsize=8192,timeo=14 "$NFS_SHARE" /mnt/netbackup
    if [ $? -eq 0 ]; then
        echo "NFS share mounted successfully"
    else
        echo "Warning: Failed to mount NFS share"
    fi
fi

# Create certificate storage directories
mkdir -p /mnt/netbackup/certificates/home-cloud 2>/dev/null
mkdir -p /data/certs 2>/dev/null
mkdir -p /data/acme-config 2>/dev/null

# Set up acme.sh account if needed
if [ -n "$ACME_EMAIL" ]; then
    echo "Registering acme.sh account..."
    acme.sh --register-account --accountemail "$ACME_EMAIL" 2>/dev/null || true
fi

# Call the original Cronicle entrypoint with all arguments
# The original entrypoint expects "manager" or "worker" as the first argument
exec /docker-entrypoint.sh "$@"
