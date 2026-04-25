# discord-admin-log

Lightweight admin commands (`kick`, `warn`, `note`) that log every action to a Discord webhook with rich formatting.

Standalone — no framework dependency. Pairs cleanly with any admin script you already use, or stands on its own for servers that just need basic admin tools + good logging.

## Features

- `/akick <id> [reason]` — drops a player and logs to Discord
- `/awarn <id> [reason]` — sends an in-chat warning to the player and logs
- `/anote <id> <text>` — admin note about a player, logs only (no in-game effect)
- ACE-permission gated — only authorized admins can run the commands
- Discord embeds include admin name, target name, target identifiers, reason
- Optional admin / target identifier display
- Built-in queue with HTTP 429 retry handling
- Console test command for verification

## Installation

1. Drop the `discord-admin-log` folder into your `resources/[local]/` directory.
2. Open `config.lua` and paste your Discord webhook URL into `Config.WebhookURL`.
3. Add to `server.cfg`:

   ```cfg
   ensure discord-admin-log

   # Grant admin permissions
   add_ace group.admin command.akick allow
   add_ace group.admin command.awarn allow
   add_ace group.admin command.anote allow

   # Add yourself (and other admins) to the admin group by identifier
   add_principal identifier.license:YOUR_LICENSE_HASH group.admin
   ```

   Replace `YOUR_LICENSE_HASH` with your FiveM license identifier (find it via `getplayeridentifiers <id>` in the server console while you're connected).

4. Restart the server.

## Configuration

| Option | Default | Description |
|---|---|---|
| `WebhookURL` | *(empty)* | Discord webhook URL — required |
| `WebhookUsername` | `FiveM Admin Log` | Display name shown in Discord |
| `WebhookAvatarURL` | *(empty)* | Optional image URL for the webhook avatar |
| `DefaultKickReason` | `No reason provided` | Used when `/akick` omits reason |
| `DefaultWarnReason` | `No reason provided` | Used when `/awarn` omits reason |
| `ShowAdminIdentifiers` | `false` | Include admin's identifiers in embed (usually noise) |
| `ShowTargetIdentifiers` | `true` | Include target's identifiers (useful for ban evasion tracking) |
| `Colors.kick` | red | Embed color for kick |
| `Colors.warn` | yellow | Embed color for warn |
| `Colors.note` | blue | Embed color for note |
| `MinSendDelayMs` | `1500` | Min ms between webhook sends |
| `EnableTestCommand` | `false` | Enables the `admintest` console command |

## Test command

If `EnableTestCommand = true`:

```
admintest [kick|warn|note]
```

Default subcommand is `kick`. Console-only — players cannot trigger it.

**Disable on production servers.**

## Notes

- This script only **logs** kicks/warns/notes that go through its own commands. It does not intercept native `DropPlayer` calls or events from other admin scripts. If you use a separate admin framework, those actions won't appear here.
- Bans are intentionally **not** included — they require persistent storage that competes poorly with full admin frameworks. Use a dedicated ban system for that, and treat this script as the lightweight everyday-action complement.

## Troubleshooting

| Server console says... | Cause |
|---|---|
| `WebhookURL not configured` | You didn't paste the URL into `config.lua` or didn't restart the resource |
| `Webhook POST failed: HTTP 401/404` | Webhook URL wrong or webhook deleted |
| Command runs but does nothing visible | Player not online, or you don't have the ACE permission |
| `access denied` when running `/akick` | Your identifier isn't in `group.admin` — re-check `add_principal` line |

## License & support

(your license / support contact / Tebex page here)
