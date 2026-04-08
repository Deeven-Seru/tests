#!/bin/bash
#
# Setup script for the Harvey AI Assistant on a Debian-based GCE VM.
#

set -e # Exit immediately if a command exits with a non-zero status.

echo "--- Starting Harvey AI Assistant Setup ---"

# 1. System Dependencies
echo "--- Installing system dependencies (git, python, pip)... ---"
sudo apt-get update
sudo apt-get install -y git python3 python3-pip python3-venv

# 2. Install Go (latest version)
echo "--- Installing Go ---"
GO_VERSION=$(curl -s "https://go.dev/VERSION?m=text")
echo "Latest Go version is $GO_VERSION"
wget "https://go.dev/dl/${GO_VERSION}.linux-amd64.tar.gz"
sudo rm -rf /usr/local/go
sudo tar -C /usr/local -xzf "${GO_VERSION}.linux-amd64.tar.gz"
rm "${GO_VERSION}.linux-amd64.tar.gz"
export PATH=$PATH:/usr/local/go/bin
echo 'export PATH=$PATH:/usr/local/go/bin' >> ~/.profile
go version

# 3. Install uv (Python package manager)
echo "--- Installing uv ---"
sudo pip3 install uv

echo "--- Base setup complete. ---"

# 4. Application Setup
echo "--- Setting up Python virtual environment and installing dependencies... ---"
python3 -m venv venv
source venv/bin/activate
uv pip install -r requirements.txt

echo "--- Harvey AI Assistant is ready to run! ---"

# 5. Systemd Service Setup
echo "--- Setting up systemd services... ---"
CURRENT_USER=$(whoami)
CURRENT_HOME=$(eval echo ~$CURRENT_USER)

# Update user and home directory in service files
sed -i "s|User=gemini|User=$CURRENT_USER|g" harvey-bridge.service
sed -i "s|/home/gemini|$CURRENT_HOME|g" harvey-bridge.service
sed -i "s|User=gemini|User=$CURRENT_USER|g" harvey-agent.service
sed -i "s|/home/gemini|$CURRENT_HOME|g" harvey-agent.service

# Move service files into systemd directory
sudo cp harvey-bridge.service /etc/systemd/system/harvey-bridge.service
sudo cp harvey-agent.service /etc/systemd/system/harvey-agent.service

echo ""
echo "--- ACTION REQUIRED: Create Environment File ---"
echo "You must create the environment file for the agent."
echo "Run the following command, replacing the placeholder with your real API key:"
echo ""
echo "echo \"GROQ_API_KEY=YOUR_NEW_GROQ_API_KEY_HERE\" > harvey.env"
echo ""
echo "After you have created the file, continue with the final steps below."

# Final instructions
echo "--- Final Steps ---"
echo "1. Reload the systemd daemon:"
echo "   sudo systemctl daemon-reload"
echo ""
echo "2. Enable the services to start on boot:"
echo "   sudo systemctl enable harvey-bridge.service"
echo "   sudo systemctl enable harvey-agent.service"
echo ""
echo "3. Start the services:"
echo "   sudo systemctl start harvey-bridge.service"
echo "   sudo systemctl start harvey-agent.service"
echo ""
echo "4. IMPORTANT: First Run - QR Code Scan"
echo "   The bridge service needs you to scan the QR code the first time."
echo "   View the logs to get the QR code:"
echo "   sudo journalctl -u harvey-bridge.service -f"
echo "   Scan the QR code, then restart the service: sudo systemctl restart harvey-bridge.service"
echo ""
echo "5. To check the status of the services:"
echo "   sudo systemctl status harvey-bridge.service"
echo "   sudo systemctl status harvey-agent.service"
echo ""
echo "6. To view logs:"
echo "   sudo journalctl -u harvey-bridge.service -f"
echo "   sudo journalctl -u harvey-agent.service -f"
echo ""
