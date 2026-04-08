import os
import requests
from flask import Flask, request, jsonify
from groq import Groq

app = Flask(__name__)

# --- Configuration ---
# The port the agent will run on.
AGENT_PORT = 8770
# The URL for the WhatsApp bridge's send API.
WHATSAPP_BRIDGE_URL = "http://localhost:8080/api/send"
# Your Groq API key, loaded from an environment variable.
GROQ_API_KEY = os.environ.get("GROQ_API_KEY")

# --- Groq AI Client ---
# Initialize the Groq client.
# Ensure the GROQ_API_KEY environment variable is set on your server.
if not GROQ_API_KEY:
    raise ValueError("GROQ_API_KEY environment variable not set!")
groq_client = Groq(api_key=GROQ_API_KEY)

@app.route('/webhook', methods=['POST'])
def handle_webhook():
    """
    This endpoint receives messages from the WhatsApp bridge.
    """
    data = request.json
    print(f"Received webhook data: {data}")

    # Extract message details from the incoming webhook payload.
    # The exact structure depends on the whatsapp-mcp webhook format.
    # We'll assume a format of {'sender': '...', 'content': '...', 'chatJID': '...'}
    message_content = data.get('content')
    sender_id = data.get('chatJID') # Using chatJID to reply to the correct chat

    if not message_content or not sender_id:
        print("Webhook received without content or sender_id. Ignoring.")
        return jsonify({'status': 'ignored', 'reason': 'Missing content or sender_id'}), 200

    print(f"Processing message: '{message_content}' from {sender_id}")

    try:
        # --- Call Groq AI for a response ---
        chat_completion = groq_client.chat.completions.create(
            messages=[
                {
                    "role": "system",
                    "content": "You are Harvey, a helpful personal assistant."
                },
                {
                    "role": "user",
                    "content": message_content,
                }
            ],
            model="llama3-8b-8192",
        )
        ai_reply = chat_completion.choices[0].message.content
        print(f"AI Reply: {ai_reply}")

        # --- Send the AI's reply back via the WhatsApp bridge ---
        send_reply(sender_id, ai_reply)

    except Exception as e:
        print(f"An error occurred: {e}")
        # Optionally, send an error message back to the user
        # send_reply(sender_id, "Sorry, I encountered an error.")

    return jsonify({'status': 'processed'}), 200

def send_reply(recipient, message):
    """
    Sends a message back to the user via the WhatsApp bridge's API.
    """
    payload = {
        "recipient": recipient,
        "message": message
    }
    print(f"Sending reply to {recipient}: '{message}'")
    try:
        response = requests.post(WHATSAPP_BRIDGE_URL, json=payload)
        response.raise_for_status()
        print("Reply sent successfully.")
    except requests.exceptions.RequestException as e:
        print(f"Error sending reply: {e}")

if __name__ == '__main__':
    print(f"Harvey AI Assistant starting on port {AGENT_PORT}...")
    app.run(host='0.0.0.0', port=AGENT_PORT)
