#!/bin/bash
set -e

REPLICA_SET_NAME="${MONGO_REPLICA_SET_NAME:-rs0}"

echo ">>> Waiting for MongoDB (temp) to accept replica set commands..."
for i in $(seq 1 30); do
  if mongosh --quiet --eval "rs.status().ok" > /dev/null 2>&1; then
    IS_INITIATED=$(mongosh --quiet --eval "rs.status().ok" 2>/dev/null || echo "0")
    if [ "$IS_INITIATED" = "1" ]; then
      echo ">>> Replica set already initiated."
      exit 0
    fi
    break
  fi
  sleep 1
done

echo ">>> Initiating replica set '$REPLICA_SET_NAME' with member: 127.0.0.1:27017"
mongosh --quiet --eval "
  rs.initiate({
    _id: '$REPLICA_SET_NAME',
    version: 1,
    members: [{ _id: 0, host: '127.0.0.1:27017' }]
  })
"

echo ">>> Waiting for primary election..."
for i in $(seq 1 30); do
  STATUS=$(mongosh --quiet --eval "rs.status().members[0].stateStr" 2>/dev/null)
  if [ "$STATUS" = "PRIMARY" ]; then
    echo ">>> Primary elected successfully."
    break
  fi
  sleep 1
done

echo ">>> Replica set initialization complete."