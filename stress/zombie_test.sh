#!/bin/bash

# Create five short-lived child processes.
# Keep their parent alive for 30 seconds.

for i in {1..5}; do
    sleep 1 &
done

exec sleep 30
