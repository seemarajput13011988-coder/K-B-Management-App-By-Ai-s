# K&B self-hosted AI server

This folder runs the K&B-owned inference service using Ollama and the open-weight Qwen 2.5 3B model. It does **not** call OpenAI or require an OpenAI API key. K&B operates the model host and controls the model files and customer-data boundary.

## Requirements

- A Linux server or compatible Docker host controlled by K&B
- Docker Engine and Docker Compose plugin
- Enough RAM and disk for the model (plan for at least 8 GB RAM and several GB of free disk for this 3B model; GPU acceleration is optional)
- A stable HTTPS hostname/reverse proxy if the Render backend must reach this server over the internet

## 1. Create the private service token

Generate a random token on the K&B server. Keep it private; it is **not an AI-provider API key**. It only authenticates the Render backend to the K&B model gateway.

```bash
openssl rand -hex 32
```

Create a local `.env` file in this directory (do not commit it):

```dotenv
KB_AI_INTERNAL_TOKEN=paste-the-generated-random-token-here
```

## 2. Start the model and gateway

```bash
docker compose up -d
docker compose exec ollama ollama pull qwen2.5:3b
```

Check the gateway locally:

```bash
curl http://127.0.0.1:11435/healthz
```

The Ollama port 11434 is deliberately not published to the host. The gateway is bound to host loopback only. Do not expose either port directly to the public internet.

## 3. Publish a secure HTTPS route

Configure the K&B server's existing TLS reverse proxy to forward a dedicated hostname/path to `http://127.0.0.1:11435`. Keep TLS enabled and restrict access to the gateway. The gateway independently checks the `Authorization: Bearer` token, so the endpoint cannot be used without the shared service token.

## 4. Connect the Render backend

In the Render backend service environment, add:

- `KB_AI_BASE_URL`: the HTTPS base URL of the K&B gateway (no trailing slash)
- `KB_AI_MODEL`: `qwen2.5:3b`
- `KB_AI_INTERNAL_TOKEN`: the exact generated token from the K&B server's local `.env`

Save and deploy the backend. No `OPENAI_API_KEY` or third-party AI-provider credentials are needed.

## Security and scope

- The gateway accepts only authenticated `POST /api/chat` requests and a bounded JSON body.
- Customer AI receives only the active plan catalogue. It cannot read customer accounts, tickets, invoices, payment data or personal request records.
- Admin AI requires a Management Nexus admin session and receives aggregate request metrics only. It is read-only.
- Keep the token out of Git, browser code, screenshots, and customer-visible logs. Rotate it if exposed.
- The current K&B AI integration is an inference gateway, not a newly trained foundation model. K&B can later fine-tune or replace the model while keeping the same gateway contract.
- Customer Nexus uses Firebase SMS OTP, and the Firebase project has Phone Authentication enabled, the Render staging domain authorised, and India (+91) SMS allowed. A controlled real/test-number OTP verification is still required before declaring the live customer login fully tested. Firestore rules are configured in the repository, but the current deployment service account still needs Firebase Rules Admin permissions before those rules can be released.
- Customer support tickets are listed automatically after Firebase SMS OTP sign-in. The backend matches the verified phone number to one active K&B customer record; no ticket reference number or private tracking code is required. Connection requests, appointment timelines, notifications and confirmed invoices are also loaded automatically through authenticated `/api/portal/connection-requests/my`, `/api/portal/notifications/my` and `/api/portal/invoices/my` feeds; request document IDs are internal only. Management Nexus supports request status updates, appointment scheduling, conversion to a customer record, and idempotent admin payment confirmation that generates an invoice. Payment receipt itself must always be confirmed by an authorised K&B admin.
