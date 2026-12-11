# 9Router on Railway

Run [9Router](https://github.com/decolua/9router), the self-hosted router for AI coding tools, on Railway. Point Claude Code, Codex, Cursor, Cline and other coding tools at one endpoint, and 9Router sends each request to the providers and API keys you connect, falling back to the next one when a quota or rate limit runs out. A self-hosted alternative to OpenRouter and LiteLLM for coding agents.

[![Deploy on Railway](https://railway.com/button.svg)](https://railway.com/deploy/9router-or-ai-coding-router-claude-code-?utm_medium=integration&utm_source=template&utm_campaign=9router)

## What you get

- The official 9Router image, pinned to a tested release.
- One service with a volume. Providers, provider logins, API keys, usage logs and settings live in SQLite on the volume, so redeploys keep them.
- Locked from the first boot. The dashboard needs a generated password; 9Router's public default password (`123456`) never works. The `/v1` API answers only to API keys you issue, and those keys are signed with a generated secret instead of 9Router's public default.
- Your provider logins and keys stay on your own instance. Nothing is shared with other deployments, and 9Router's cloud sync stays off unless you turn it on.
- Daily checks for new 9Router versions. Each one is smoke-tested before it reaches you.

## After deploying

1. Open the 9Router service's public URL. The first boot takes a minute.
2. Log in with `INITIAL_PASSWORD` from the service's **Variables** tab.
3. Connect a provider under **Providers**: paste an API key (Anthropic, OpenAI, Gemini, OpenRouter, DeepSeek and many more), sign in to a subscription account, or add any OpenAI- or Anthropic-compatible API.
4. Create an API key under **Endpoint**.
5. Point your tools at `https://<your domain>/v1` with that key.

```bash
curl https://<your domain>/v1/chat/completions \
  -H "Authorization: Bearer <your 9Router key>" \
  -H "Content-Type: application/json" \
  -d '{"model":"<provider>/<model>","messages":[{"role":"user","content":"Hello"}]}'
```

Group models into **Combos** to fall back from one provider to the next.

## Variables

| Variable | Default | Purpose |
|---|---|---|
| `INITIAL_PASSWORD` | generated | Dashboard password. Used until you change it under **Profile** |
| `API_KEY_SECRET` | generated | Signs the API keys 9Router issues. Keep it: changing it breaks every key you have handed out |
| `BASE_URL` | `https://${{RAILWAY_PUBLIC_DOMAIN}}` | Public URL, used in dashboard links and SSO callbacks. Update it if you add your own domain |

The template sets these in the Dockerfile: `PORT=8080`, `DATA_DIR=/data`, `NODE_ENV=production` and `AUTH_COOKIE_SECURE=true` (login cookies only travel over HTTPS). Public networking should point at port `8080`. 9Router reads a few more [environment variables](https://github.com/decolua/9router/blob/master/.env.example), such as `HTTPS_PROXY` for outbound provider calls; most of its settings live in the dashboard.

## Storage

The volume is mounted at `/data`. It holds the SQLite database (`db/data.sqlite`) and its backups, and the secrets 9Router generates on the first boot: `jwt-secret` signs dashboard sessions, and `machine-id` and `auth/cli-secret` go into API keys. Keep the volume; without it every API key and provider login is gone.

## What this template leaves out

Features meant for a desktop install don't apply on a server: the system tray, the MITM certificate installer, Cloudflare and Tailscale tunnels, and the buttons that write settings into coding tools installed on the same machine. 9Router allows those only from `localhost`, so they stay off here. Set up your tools by hand with the URL and key from the dashboard.

The optional Headroom token saver runs as a separate service and is not included.

## Updates

A GitHub Action checks 9Router's version tags once a day. When there is a new one, it builds the template on it and runs the smoke test (`scripts/smoke-test.sh`). Only versions that pass are merged. Failures open an issue instead.

When a bump lands, Railway shows an **update available** notice in your project. Updates are opt-in: apply them when it suits you. Your volume is kept.

## Local testing

`scripts/smoke-test.sh` builds the image and starts it from `docker-compose.yml` next to a stand-in for an OpenAI-compatible provider (`scripts/fake-openai.py`). It checks that the server runs as an unprivileged user with its database on the volume, that the dashboard and the API refuse requests without a login or key, that the default password `123456` is refused and the generated one works, that login and API keys are required by default, that an API key issued in the dashboard routes a chat to a connected provider, and that logins, keys and providers survive a restart.

## License

The files in this repository are MIT licensed. 9Router is released under the [MIT License](https://github.com/decolua/9router/blob/master/LICENSE). This template runs the image unmodified.
