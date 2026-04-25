# discord-connect-log

Sends player **connecting**, **joined**, and **disconnected** events from your FiveM server to a Discord webhook as formatted embeds.

Standalone — works with any framework (ESX, QBCore, qbox, vRP, standalone).

## Features

- Three color-coded embed types (connecting / joined / dropped)
- Player identifiers (license, steam, discord, fivem, ip) with optional IP redaction
- Session duration on disconnect
- Built-in send queue with Discord rate-limit (HTTP 429) handling
- Per-event toggles
- Test command for verifying embed formatting

## Installation

1. Drop the `discord-connect-log` folder into your `resources/[local]/` directory (or any resources path you use).
2. Open `config.lua` and paste your Discord webhook URL into `Config.WebhookURL`.
3. Add this line to your `server.cfg`:

   ```cfg
   ensure discord-connect-log
   ```

4. Start (or restart) your server. You should see `Started resource discord-connect-log` in the boot logs.

## Creating a Discord webhook

1. In Discord: right-click a channel → **Edit Channel** → **Integrations** → **Webhooks** → **New Webhook**
2. Name it (e.g. `FiveM Logs`)
3. Click **Copy Webhook URL** and paste it into `config.lua`

## Configuration

All options live in `config.lua`:

| Option | Default | Description |
|---|---|---|
| `WebhookURL` | *(empty)* | Discord webhook URL — required |
| `WebhookUsername` | `FiveM Server` | Display name shown in Discord |
| `WebhookAvatarURL` | *(empty)* | Optional image URL for the webhook avatar |
| `LogConnecting` | `true` | Send embed when player starts connecting |
| `LogJoined` | `true` | Send embed when player fully joins |
| `LogDropped` | `true` | Send embed when player disconnects |
| `ShowIdentifiers` | `true` | Include player identifiers in embeds |
| `HideIP` | `true` | Redact `ip:` identifier even when `ShowIdentifiers` is on |
| `Colors.*` | *(see file)* | Embed colors as decimal integers |
| `MinSendDelayMs` | `1500` | Minimum ms between webhook sends (rate-limit safety) |
| `EnableTestCommand` | `false` | Enables the `dctest` console command |

## Test command

If `Config.EnableTestCommand = true`, the resource registers a console-only command:

```
dctest [connecting|joined|dropped]
```

Default subcommand is `joined`. The command is restricted to the server console — players cannot trigger it.

**Disable this on production servers.**

## Rate limits

Discord allows ~30 webhook messages per 60 seconds per channel. The default `MinSendDelayMs = 1500` keeps you under this with headroom. If a 429 (Too Many Requests) does occur, the message is requeued and re-sent after the `Retry-After` interval Discord returns.

## Troubleshooting

| Server console says... | Cause |
|---|---|
| `WebhookURL not configured` | You didn't paste the URL into `config.lua`, or didn't restart the resource |
| `Webhook POST failed: HTTP 401` | Webhook URL is malformed or token revoked |
| `Webhook POST failed: HTTP 404` | Webhook was deleted in Discord |
| `Webhook POST failed: HTTP 400` | Embed payload is malformed (bug — please report) |

## License & support

(your license / support contact / Tebex page here)
