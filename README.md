# Harvey AI Assistant

This project sets up a personal AI assistant named "Harvey" that responds to your WhatsApp messages using the Groq AI service.

The entire assistant is designed to run on a free, always-on virtual machine from Google Cloud.

---

## Deployment Instructions

Follow these steps carefully to deploy your assistant.

### Step 1: Create a Google Cloud VM

1.  Go to the Google Cloud Console and navigate to **Compute Engine** -> **VM instances**.
2.  Click **"Create Instance"**.
3.  **Name:** Give your instance a name, like `harvey-assistant-vm`.
4.  **Region and Zone:** Choose a region that includes the `e2-micro` instance in the free tier (e.g., `us-west1`, `us-central1`, or `us-east1`).
5.  **Machine configuration:**
    *   Series: **E2**
    *   Machine type: **e2-micro** (This is part of the Google Cloud Free Tier).
6.  **Boot disk:** Choose **Debian 11** or **Debian 12**.
7.  **Firewall:** Select **"Allow HTTP traffic"** and **"Allow HTTPS traffic"**.
8.  Click **"Create"**.

Once the instance is created, click the **"SSH"** button to open a terminal connection to your new VM. All the following commands should be run in this SSH terminal.

### Step 2: Clone the Project

In the SSH terminal of your new VM, run the following command to clone this project:

```bash
git clone https://github.com/your-username/harvey-ai-assistant.git
cd harvey-ai-assistant
```
*(Note: You will need to create a GitHub repository and push the `harvey-ai-assistant` directory I have created for you to that repository. Then, replace `your-username` with your actual GitHub username.)*

### Step 3: Run the Setup Script

The setup script will install all necessary dependencies and configure the services.

```bash
chmod +x setup.sh
./setup.sh
```

The script will guide you through the process. At the end, it will print out the final steps required.

### Step 4: Final Configuration and Service Start

As instructed by the `setup.sh` script, you will need to:

1.  **Create the environment file:**
    ```bash
    echo "GROQ_API_KEY=YOUR_NEW_GROQ_API_KEY_HERE" > harvey.env
    ```
    (Replace the placeholder with your actual, new Groq API key).

2.  **Reload systemd and start the services:**
    ```bash
    sudo systemctl daemon-reload
    sudo systemctl enable harvey-bridge.service
    sudo systemctl enable harvey-agent.service
    sudo systemctl start harvey-bridge.service
    ```

3.  **Perform the First-Time QR Code Scan:**
    The WhatsApp bridge needs to be linked to your account. View the service's logs to get the QR code to scan.
    ```bash
    sudo journalctl -u harvey-bridge.service -f
    ```
    Scan the QR code displayed in the logs with your WhatsApp mobile app. Once scanned, the bridge is authenticated. You can stop viewing the logs with `Ctrl+C`. The session will be saved for future restarts.

4.  **Start the Agent Service:**
    ```bash
    sudo systemctl start harvey-agent.service
    ```

### Step 5: Verify Everything is Running

You can check the status of your services at any time:

```bash
sudo systemctl status harvey-bridge.service
sudo systemctl status harvey-agent.service
```

And you can view their live logs to see them in action:

```bash
# Logs for the WhatsApp bridge (shows connection status, etc.)
sudo journalctl -u harvey-bridge.service -f

# Logs for the Harvey agent (shows incoming messages and AI responses)
sudo journalctl -u harvey-agent.service -f
```

Your Harvey AI assistant should now be running and will automatically respond to WhatsApp messages.
