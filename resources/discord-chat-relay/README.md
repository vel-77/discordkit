# discord-chat-relay

Relays in-game FiveM chat to a Discord channel via webhook, with smart batching to keep Discord readable and respect rate limits.

Standalone — works with any framework or chat resource that emits the standard `chatMessage` event (default `chat`, ESX, QBCore, all framework chat resources).

## Features

- Relays every in-game chat line to Discord
- **Batching** — multiple rapid messages combine into one Discord post (configurable window)
- Markdown escaping (player names with `*` or `_` render literally)
- `@everyone` / `@here` / role mention prevention via `allowed_mentions`
- Optional embed-preview suppression (so chat URLs don't blow up with previews)
- Optional command (`/...`) and console message filtering
- Built-in queue with HTTP 429 retry handling
- Test command for verifying without real players

## Installation

1. Drop the `discord-chat-relay` folder into your `resources/[local]/` directory.
2. Open `config.lua` and paste your Discord webhook URL into `Config.WebhookURL`.
3. Add this line to `server.cfg`:

   ```cfg
   ensure discord-chat-relay
   ```

4. Restart your server.

## Configuration

| Option | Default | Description |
|---|---|---|
| `WebhookURL` | *(empty)* | Discord webhook URL — required |
| `WebhookUsername` | `FiveM Chat` | Display name shown in Discord |
| `WebhookAvatarURL` | *(empty)* | Optional image URL for the webhook avatar |
| `RelayChat` | `true` | Master on/off switch |
| `RelayCommands` | `false` | Relay messages starting with `/` |
| `RelayConsole` | `true` | Relay messages from `source == 0` (server console) |
| `BatchWindowMs` | `1500` | Collect chat lines for this many ms, then post |
| `MaxContentChars` | `1900` | Max chars per Discord post (Discord caps at 2000) |
| `SuppressLinkEmbeds` | `true` | Add SUPPRESS_EMBEDS flag — no link previews in Discord |
| `EnableTestCommand` | `false` | Enables the `chattest` console command |

## Test command

If `EnableTestCommand = true`, the resource registers a console-only command:

```
chattest <message>
```

Default message is `hello from chattest`. The command is restricted to the server console — players cannot trigger it.

**Disable this on production servers.**

## What is *not* relayed

- Empty messages
- Messages starting with `/` (unless `RelayCommands = true`)
- Messages whose source is `0` (unless `RelayConsole = true`)

## Discord → in-game (not in v0.1)

This version is one-way (game → Discord). Two-way relay (Discord → game) requires a Discord bot token and additional setup, planned for v0.2.

## Troubleshooting

| Server console says... | Cause |
|---|---|
| `WebhookURL not configured` | You didn't paste the URL into `config.lua`, or didn't restart the resource |
| `Webhook POST failed: HTTP 401` | Webhook URL is malformed or token revoked |
| `Webhook POST failed: HTTP 404` | Webhook was deleted in Discord |

## License & support

(your license / support contact / Tebex page here)
