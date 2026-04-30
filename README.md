---
title: Acme Shop Demo
emoji: 🛍️
colorFrom: green
colorTo: blue
sdk: docker
pinned: false
app_port: 7860
---

# Acme Shop Demo

OAuth 2.0 demonstration integrator for SpeakSecure.

This is a minimal e-commerce demo that integrates with the SpeakSecure
voice authentication API via the standard OAuth 2.0 authorization code flow.

## Configuration

This deployment requires the following environment variables:

- `SPEAKSECURE_BASE_URL` — Base URL of the SpeakSecure API (e.g. `https://NotDeadTed-speak-secure.hf.space`)
- `REDIRECT_URI` — OAuth callback URL (e.g. `https://NotDeadTed-acme-shop.hf.space/callback`)
- `SPEAKSECURE_API_KEY` — API key issued by SpeakSecure for this integrator (set as Hugging Face Spaces secret)
- `ACME_SHOP_PORT` — Port to bind the FastAPI server (default: 7860)

## How it works

1. User clicks "Sign in with SpeakSecure" on the Acme home page
2. Browser is redirected to SpeakSecure /authorize with state token
3. User completes voice verification on SpeakSecure
4. Browser is redirected back to /callback with auth code
5. Acme exchanges the code via POST /token (server-to-server, with API key)
6. Acme creates a session and shows the user dashboard