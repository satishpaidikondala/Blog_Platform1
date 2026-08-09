#!/bin/bash

# Exit immediately if a command exits with a non-zero status
set -e

# Run backend build, frontend install, and root install in parallel
(
  cd backend || exit 1
  mvn clean package -DskipTests -T 1C
) &
backend_pid=$!

(
  cd frontend || exit 1
  npm install -f
) &
frontend_pid=$!

(
  npm install -f
) &
root_pid=$!

# Wait for all processes and handle failures
wait $backend_pid || { echo "❌ Backend setup failed"; exit 1; }
wait $frontend_pid || { echo "❌ Frontend setup failed"; exit 1; }
wait $root_pid || { echo "❌ Root npm install failed"; exit 1; }

echo "Backend, frontend, and root setup completed successfully!"
