# MongoDB Docker with Replica Set (Retryable Writes Support)

This setup runs MongoDB 7 as a **single-node replica set**, enabling **retryable writes** out of the box. Both `retryWrites=true` and `retryWrites=false` in your connection string will work without errors.

## Quick Start

```bash
# Build and start
docker compose up -d

# Check logs
docker compose logs -f

# Verify replica set status
docker exec mongodb-replica mongosh --quiet --eval 'rs.status()'
```

## Connection Strings

**With authentication (default):**

```
mongodb://admin:password@localhost:27017/mydb?retryWrites=true&replicaSet=rs0
mongodb://admin:password@localhost:27017/mydb?retryWrites=false&replicaSet=rs0
```

**Without authentication** (if you remove the auth env vars):

```
mongodb://localhost:27017/mydb?retryWrites=true&replicaSet=rs0
```

## Configuration

### Customize replica set name

Edit `docker-compose.yml` and change `MONGO_REPLICA_SET_NAME` (default: `rs0`).

### Disable authentication

Remove the `MONGO_INITDB_ROOT_USERNAME` and `MONGO_INITDB_ROOT_PASSWORD` environment variables from `docker-compose.yml`.

### Use a different MongoDB version

Change the `FROM mongo:7` line in the `Dockerfile` to your desired version (e.g., `mongo:6`, `mongo:8`).

## How It Works

1. The container starts MongoDB in standalone mode.
2. The init script (`init-replica.sh`) runs automatically via the official MongoDB image's `docker-entrypoint-initdb.d` mechanism.
3. It calls `rs.initiate()` to convert the standalone into a single-node replica set.
4. The replica set elects itself as primary — no additional containers needed.

This satisfies MongoDB's requirement that retryable writes only work on replica sets.
