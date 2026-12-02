# Deploy and Host 9Router (AI Coding Router, OpenRouter Alternative) on Railway

9Router is an open-source, self-hosted router for AI coding tools. Claude Code, Codex, Cursor, Cline and other tools talk to one endpoint, and 9Router sends each request to the providers and API keys you connect, falling back to the next one when a quota or rate limit runs out. It is a self-hosted alternative to OpenRouter and LiteLLM.

![The 9Router dashboard: providers and API keys](https://raw.githubusercontent.com/decolua/9router/5ae63d22847e07042e235b40e1d926b65e509013/images/9router.png)

## About Hosting 9Router

This template runs the official 9Router image as one service, with its SQLite database on a Railway volume.

Out of the box, 9Router's dashboard password is `123456`. This template sets a generated password on the first boot, signs API keys with a generated secret, and the `/v1` API only answers to keys you issue. Your provider logins and keys stay on your own instance, and a stranger can't use them or claim it.

After deploying:

1. Open the 9Router service's public URL.
2. Log in with `INITIAL_PASSWORD` from the service's Variables tab.
3. Connect a provider under Providers: paste an API key or sign in to an account.
4. Create an API key under Endpoint, and point your tools at `https://<your domain>/v1`.

A GitHub Action checks for new 9Router versions every day and smoke-tests each one before it reaches you. Railway then shows an update notice in your project, and you apply it when it suits you. Your volume is kept.

## Common Use Cases

- Give Claude Code, Codex, Cursor or Cline one endpoint for every model you use
- Fall back between providers and accounts when a quota or rate limit runs out
- Use Claude models from tools that speak the OpenAI API, and the other way round
- Hand out separate, revocable API keys to your own machines or team
- Track requests and token use per key, provider and model

## Dependencies for 9Router Hosting

- One service with a volume; 9Router keeps everything in SQLite
- At least one model provider: an API key, an account login, or any OpenAI- or Anthropic-compatible API

### Deployment Dependencies

- 9Router: https://github.com/decolua/9router
- 9Router docs: https://github.com/decolua/9router/tree/master/docs
- Template source: https://github.com/railhost/9router-railway

### Implementation Details

The volume is mounted at `/data`. It holds the database, its backups, and the secrets 9Router generates on the first boot to sign sessions and API keys, so keep the volume.

Desktop-only features (system tray, MITM certificate installer, tunnels, writing settings into locally installed tools) only work from `localhost` and stay off on a server. Set up your tools with the URL and key from the dashboard.

## Why Deploy 9Router on Railway?

Railway is a singular platform to deploy your infrastructure stack. Railway will host your infrastructure so you don't have to deal with configuration, while allowing you to vertically and horizontally scale it.

By deploying 9Router on Railway, you are one step closer to supporting a complete full-stack application with minimal burden. Host your servers, databases, AI agents, and more on Railway.
