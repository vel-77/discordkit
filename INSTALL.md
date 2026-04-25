# Installing DiscordKit

This guide walks through installing one or more DiscordKit resources on your FiveM server.

## Prerequisites

- A running FiveM server (Windows or Linux).
- Access to a Discord server where you can create webhooks.
- Your server's `server.cfg` open for editing.

## 1. Create Discord webhooks

For each DiscordKit resource you plan to install, you need one Discord webhook:

1. In Discord, right-click the channel you want logs in → **Edit Channel**.
2. Open **Integrations** → **Webhooks** → **New Webhook**.
3. Give it a name (e.g. `FiveM Server`).
4. Click **Copy Webhook URL** and save it somewhere safe.

You can use one webhook (one channel) for all resources, or one per resource (recommended — keeps logs organized by type).

## 2. Drop in the resources

Copy whichever resource folders you want from `resources/` into your server's `resources/[local]/` directory:

```
your-server-data/
└── resources/
    └── [local]/
        ├── discord-connect-log/
        ├── discord-chat-relay/
        └── ...
```

The `[local]` brackets are a FiveM convention for grouping non-default resources — they're not magic, just folder organization.

## 3. Configure each resource

For each installed resource, open its `config.lua` and:

1. Paste your webhook URL into `Config.WebhookURL`.
2. (Optional) Adjust other settings — see the resource's own README for the full options table.
3. Save the file.

## 4. Add to `server.cfg`

For each resource, add an `ensure` line to your `server.cfg`:

```cfg
ensure discord-connect-log
ensure discord-chat-relay
ensure discord-admin-log
ensure discord-report-system
ensure discord-server-status
```

### Admin permissions (only for `discord-admin-log`)

`discord-admin-log` provides `/akick`, `/awarn`, and `/anote` commands gated by ACE permissions. Add these lines to grant the `admin` group access:

```cfg
add_ace group.admin command.akick allow
add_ace group.admin command.awarn allow
add_ace group.admin command.anote allow

# Replace the license hash with your real identifier
add_principal identifier.license:YOUR_LICENSE_HASH group.admin
```

To find your license identifier: connect to your server in-game, then in the server console type `getplayeridentifiers <your_id>` and copy the `license:...` value.

## 5. Restart the server

Restart the server (or use `refresh` + `start <resource-name>` in the console for hot-loading). Each resource will print `Started resource <name>` in the console once running.

## 6. Verify

For each resource, you should see activity in your Discord channel within a few seconds (e.g., the server-status embed appears immediately; connect-log fires when a player joins).

## Per-resource details

Every resource has its own `README.md` with the full config options, troubleshooting table, and any resource-specific notes:

- [`discord-connect-log/README.md`](./resources/discord-connect-log/README.md)
- [`discord-chat-relay/README.md`](./resources/discord-chat-relay/README.md)
- [`discord-admin-log/README.md`](./resources/discord-admin-log/README.md)
- [`discord-report-system/README.md`](./resources/discord-report-system/README.md)
- [`discord-server-status/README.md`](./resources/discord-server-status/README.md)

## Common pitfalls

| Symptom | Likely cause |
|---|---|
| `WebhookURL not configured — skipping send` | Forgot to paste the URL, or didn't restart the resource after editing |
| Resource appears in console but nothing in Discord | Webhook URL is wrong (HTTP 401/404 in console) |
| No `Started resource ...` line | Resource folder isn't in a path FiveM scans, or `ensure` line missing |
| `access denied` on `/akick` | Your identifier isn't in `group.admin` — re-check `add_principal` |

## Updating

To update a resource: stop the server (or `stop <resource-name>`), replace the folder with the new version, then start the server / `start <resource-name>` again. Your `config.lua` won't be overwritten if you replace files individually — but back it up before any update just in case.
