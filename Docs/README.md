# Acme Shop Demo

OAuth 2.0 demonstration integrator for [SpeakSecure](https://github.com/muradsafarov/SpeakSecureFinalVersion).

This is a minimal "third-party e-commerce site" used to show how a real
integrator would consume the SpeakSecure voice authentication API via
the standard OAuth 2.0 authorization code flow defined in
[RFC 6749](https://datatracker.ietf.org/doc/html/rfc6749).

## What it demonstrates

- A fully separate FastAPI application (its own codebase, its own
  deployment, its own domain) integrating with SpeakSecure entirely
  through HTTP
- The standard OAuth 2.0 authorization code flow, with CSRF protection
  via the `state` parameter
- A server-to-server token exchange authenticated by an API key that
  never reaches the browser
- The integrator pattern that any future real third-party application
  could follow to add "Sign in with SpeakSecure" without touching the
  SpeakSecure codebase

## Live deployment

| Service | URL |
|---|---|
| Acme Shop | https://NotDeadTed-acme-shop.hf.space |
| SpeakSecure (the IdP) | https://NotDeadTed-speak-secure.hf.space |

Open the Acme Shop URL above and click "Sign in with SpeakSecure" to
exercise the cross-domain OAuth flow end to end.

## Project structure

```
AcmeShopDemo/
|-- app.py             FastAPI application (home, login, callback, dashboard, logout)
|-- config.py          Configuration loaded from environment variables
|-- requirements.txt   Python dependencies
|-- Dockerfile         Container build instructions for Hugging Face Spaces
|-- README.md          README rendered by Hugging Face (with Spaces YAML metadata)
|-- Templates/         Jinja2 HTML templates
|   |-- index.html
|   |-- dashboard.html
|-- Docs/
|   |-- README.md      This file (GitHub project description)
```

## Local development

### Prerequisites

- Python 3.11 or newer
- A running SpeakSecure instance (locally on port 8000, or the deployed
  HF Space)
- An API key issued by SpeakSecure for this Acme Shop, with origins
  and redirect URIs that include the local development URLs

### Setup

```bash
cd AcmeShopDemo
python -m venv .venv
source .venv/bin/activate   # On Windows: .venv\Scripts\activate
pip install -r requirements.txt
```

### Configuration

Create a `.env` file (it is already gitignored) with your local API key:

```
SPEAKSECURE_BASE_URL=http://localhost:8000
ACME_SHOP_BASE_URL=http://localhost:8001
SPEAKSECURE_API_KEY=ss_live_your_key_here
```

Or export them as environment variables before running.

### Run

```bash
python app.py
```

The application will be available at http://localhost:8001.

## How the OAuth flow works

1. User visits Acme Shop and clicks "Sign in with SpeakSecure"
2. Acme generates a random `state` token (CSRF protection) and
   redirects the browser to SpeakSecure's `/api/v1/authorize` endpoint,
   passing `client_id`, `redirect_uri`, and `state`
3. SpeakSecure validates the parameters, then renders the voice
   verification page; user records themselves speaking the digit
   challenge
4. On success, SpeakSecure redirects the browser back to
   `{ACME_SHOP_BASE_URL}/callback?code=...&state=...`
5. Acme verifies the state matches its cookie (CSRF check), then
   exchanges the code via a server-to-server `POST /api/v1/token` call
   authenticated with the API key
6. SpeakSecure returns the verified `user_id` and a flag indicating
   whether the code was valid
7. Acme creates a session cookie and redirects to `/dashboard`

The whole integration is fewer than 60 lines of Python in `app.py`,
which is the point: the integrator's side of the contract should be
small enough to be obvious.

## Deployment to Hugging Face Spaces

The repository is set up to build directly as a Docker Space. The
following environment variables must be configured in the Space
settings under "Variables and secrets":

| Name | Type | Example |
|---|---|---|
| `SPEAKSECURE_BASE_URL` | Variable | `https://NotDeadTed-speak-secure.hf.space` |
| `ACME_SHOP_BASE_URL` | Variable | `https://NotDeadTed-acme-shop.hf.space` |
| `SPEAKSECURE_API_KEY` | Secret | `ss_live_xxxxxxxxxxxx` |

The API key must have been issued by SpeakSecure with origins and
redirect URIs that include the deployed Acme Shop URL.

## License

MIT.