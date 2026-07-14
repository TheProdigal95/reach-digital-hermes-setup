# Reach Digital Hermes Setup

This is the **single public entry point** for a Reach Digital teammate’s Mac.

The launcher contains no client work, credentials, browser cookies, memories, or private profile content. It authenticates the teammate with GitHub, verifies access to the private Reach repositories, and then hands off to the private bootstrap.

## Give Hermes one link and one command

Link:

`https://github.com/TheProdigal95/reach-digital-hermes-setup`

Paste this as one message into Hermes:

> Set up my complete Reach Digital workspace from https://github.com/TheProdigal95/reach-digital-hermes-setup. Read the README and installer, run the installer, and keep going until the private bootstrap and setup checks finish. Stop only when you need me to complete my own GitHub, API-key, OAuth, ClickUp, or browser login.

Hermes will run this installer:

Open Terminal and paste:

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/TheProdigal95/reach-digital-hermes-setup/main/install.sh)"
```

The script may open or prompt for:

1. Homebrew installation if the Mac does not have it.
2. GitHub login (`gh auth login`).
3. Reach strategist name and ClickUp user ID.
4. Per-user API/OAuth/browser authentication after installation.

The teammate’s GitHub account must already have access to these private repositories:

- `TheProdigal95/vault`
- `TheProdigal95/hermes-profile`
- `TheProdigal95/printing-press`

## What the launcher installs

- The private Reach Digital Hermes profile and 19 Reach skills
- The current private creative-strategy vault
- Reach’s Node tools and dependencies
- `motion-pp-cli` and `clickup-pp-cli` from private `printing-press`
- Portable Hermes terminal environment and vault working directory
- ClickUp/Slack/Palmier MCP definitions, with per-user authentication boundaries
- Camofox and the local tooling covered by the private setup script

## What it never contains

- API keys or OAuth tokens
- ClickUp/Motion credentials
- GitHub credentials
- Chat history, memories, or sessions
- Browser cookies or authenticated browser profiles
- A different strategist’s identity
- Client/vault content

## Updating later

Re-run the same one-line command. The launcher fast-forwards clean private checkouts and refreshes the Reach profile. It refuses to overwrite dirty local repositories.

## Maintainer verification

```bash
bash -n install.sh
python3 scripts/verify.py
```
