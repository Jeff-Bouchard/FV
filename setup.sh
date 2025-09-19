#!/bin/bash

# Emercoin FV UI - Full Bash Installer & Launcher
# Uses backend port 52888, frontend port 32888

set -e
function fail() { echo "Error: $1"; exit 1; }

echo "Emercoin FV UI Unified Installer & Launcher"
echo "--------------------------------------------"

# Prerequisite checks
command -v node >/dev/null 2>&1 || fail "Node.js not found. Please install: https://nodejs.org/"
command -v npm >/dev/null 2>&1 || fail "npm not found. Please install Node.js: https://nodejs.org/"
command -v curl >/dev/null 2>&1 || fail "curl not found. Please install curl."

# Backend setup
echo "[1/4] Setting up backend..."
cd backend || fail "Missing backend directory"
if [ ! -f "fv.php" ]; then
  echo "Downloading fv.php from official Emercoin/FV repo..."
  curl -L -O https://raw.githubusercontent.com/emercoin/FV/master/fv.php || fail "Failed to download fv.php"
else
  echo "fv.php found in backend/. Skipping download."
fi
echo "Installing backend dependencies..."
npm install

# Patch backend/server.js to use port 52888
if grep -q "app.listen(" server.js; then
  sed -i 's/app.listen.*$/app.listen(52888, () => console.log("Backend running on :52888"));/' server.js
fi

cd ..

# Frontend setup
echo "[2/4] Setting up frontend..."
cd frontend || fail "Missing frontend directory"
echo "Installing frontend dependencies..."
npm install

# Patch frontend/package.json to use port 32888
if ! grep -q 'PORT=32888' package.json; then
  sed -i '/"start"/ s/react-scripts start/PORT=32888 react-scripts start/' package.json
fi

# Patch frontend/src/App.js to use correct backend port
if grep -q 'fetch(' src/App.js; then
  sed -i 's|fetch\s*(["'\''"]/validate["'\''"]|fetch("http://localhost:52888/validate"|' src/App.js
fi

cd ..

# Start servers in background and open browser tab
echo "[3/4] Starting backend and frontend on custom ports..."
# Start backend
(cd backend && node server.js &) 
sleep 3
# Start frontend
(cd frontend && npm start &) 
sleep 5

FRONTEND_URL="http://localhost:32888"
echo "[4/4] Launching Emercoin FV UI at $FRONTEND_URL"
if command -v xdg-open >/dev/null; then
  xdg-open "$FRONTEND_URL"
elif command -v open >/dev/null; then
  open "$FRONTEND_URL"
else
  echo "Please open $FRONTEND_URL in a browser."
fi

echo "Setup complete. To stop servers, use: killall node"

