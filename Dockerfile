FROM mongo:7

# Generate keyfile for replica set internal authentication
RUN mkdir -p /data && \
    openssl rand -base64 756 > /data/keyfile && \
    chmod 400 /data/keyfile && \
    chown mongodb:mongodb /data/keyfile

# Patch the original entrypoint to keep --replSet during init phase
# so rs.initiate() can run in init scripts
RUN sed -i 's/if \[ \"\$MONGO_INITDB_ROOT_USERNAME\" \] \&\& \[ \"\$MONGO_INITDB_ROOT_PASSWORD\" \]; then$/if false; then # patched: keep --replSet/' /usr/local/bin/docker-entrypoint.sh

# Copy the replica set initialization script
COPY init-replica.sh /docker-entrypoint-initdb.d/
RUN chmod +x /docker-entrypoint-initdb.d/init-replica.sh