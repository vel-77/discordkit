# discord-server-status

A single, self-updating Discord embed that shows your FiveM server's live status — players, uptime, resource count — without spamming the channel. Uses Discord's webhook message-edit API.

Pin the message in your staff channel. It updates itself.

## Features

- One embed, edited in place — never spams new messages
- Live data: status, player count, uptime, resource count, host name
- Persistent: the message ID is saved to `state.json` so updates survive resource restarts
- Auto-recovers if the message is deleted in Discord (posts a new one, saves new ID)
- Marks the embed as **Offline** when the resource stops gracefully
- Console test command for forcing immediate updates

## Installation

1. Drop the `discord-server-status` folder into `resources/[local]/`.
2. Open `config.lua` and paste your Discord webhook URL into `Config.WebhookURL`.
3. Add to `server.cfg`:

   ```cfg
   ensure discord-server-status
   ```

4. Restart the server. Within ~2 seconds, a new embed appears in your Discord channel and starts auto-updating every minute.

## Configuration

| Option | Default | Description |
|---|---|---|
| `WebhookURL` | *(empty)* | Discord webhook URL — required |
| `WebhookUsername` | `FiveM Server Status` | Display name in Discord |
| `WebhookAvatarURL` | *(empty)* | Optional image URL |
| `UpdateIntervalSeconds` | `60` | How often to edit the message (don't go below 5) |
| `HostNameOverride` | *(empty)* | Embed title (defaults to `sv_hostname`) |
| `ShowResourceCount` | `true` | Include `Resources: N` field |
| `Colors.online` | green | Embed color when online |
| `Colors.offline` | gray | Embed color when offline |
| `EnableTestCommand` | `false` | Enables the `statusnow` console command |

## Test command

If `EnableTestCommand = true`:

```
statusnow
```

Forces an immediate edit. Useful for verifying changes to config without waiting for the next interval.

**Disable on production servers.**

## How the persistence works

On first start, the resource posts a new message and saves its ID to `state.json` inside the resource folder. On subsequent starts (or restarts), it reads that ID and edits the existing message instead of posting a new one. If the message has been deleted in Discord (HTTP 404), the resource transparently posts a new one and overwrites the saved ID.

To force a fresh message, just delete `state.json` and restart the resource.

## Limitations

- **Offline mark is best-effort.** When the resource stops gracefully (e.g., `stop discord-server-status`), it sends one final edit setting status to "Offline". If the server is killed hard (crash, kill -9), no offline edit happens and the embed will show stale "Online" until the resource starts again.
- **Resource performance metrics are not included.** FiveM doesn't expose per-resource tick time as a public API. If you need that level of detail, txAdmin's web panel is the right tool.

## Troubleshooting

| Server console says... | Cause |
|---|---|
| `WebhookURL not configured` | URL not pasted, or resource not restarted |
| `Failed to post initial message: HTTP 401` | Webhook URL is wrong or token revoked |
| `Edit failed: HTTP 404` | Message was deleted; resource will post a new one on next interval |
| Embed shows stale data | Update interval may be too long, or host network is rate-limited |

## License & support

(your license / support contact / Tebex page here)
