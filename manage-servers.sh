#!/bin/bash

BACKEND_DIR="./backend"
FRONTEND_DIR="./frontend"

BACKEND_PORT=52888
FRONTEND_PORT=32888

function start_servers() {
  echo "Starting backend server..."
  (cd "$BACKEND_DIR" && nohup node server.js > backend.log 2>&1 &) 
  echo "Starting frontend server..."
  (cd "$FRONTEND_DIR" && nohup npm start > frontend.log 2>&1 &)
  echo "Servers started:"
  echo "Backend: http://localhost:$BACKEND_PORT"
  echo "Frontend: http://localhost:$FRONTEND_PORT"
}

function stop_servers() {
  echo "Stopping backend server..."
  pkill -f "node.*server.js" || echo "No backend process found."
  echo "Stopping frontend server..."
  pkill -f "react-scripts start" || echo "No frontend process found."
  echo "Servers stopped."
}

function restart_servers() {
  echo "Restarting servers..."
  stop_servers
  sleep 2
  start_servers
}

case "$1" in
  start)
    start_servers
    ;;
  stop)
    stop_servers
    ;;
  restart)
    restart_servers
    ;;
  *)
    echo "Usage: $0 {start|stop|restart}"
    ;;
esac
