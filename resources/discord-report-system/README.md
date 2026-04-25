# discord-report-system

In-game `/report` command for FiveM. Players report rule-breakers, you get a Discord embed with all the context — reporter, target, reason, location, identifiers — plus an optional role mention to ping admins.

Standalone — no framework dependency.

## Features

- `/report <id> <reason>` — any player can use it
- Rate-limited per reporter (configurable cooldown, default 60s)
- Reason length bounds (min/max chars)
- Optional reporter location (x/y/z) for admin teleport
- Optional Discord `@role` mention to alert admin staff
- Optional in-game chat alert to online admins
- Configurable identifier visibility (often hide reporter, always show target)
- Built-in queue with HTTP 429 retry handling
- Console test command for verification

## Installation

1. Drop the `discord-report-system` folder into `resources/[local]/`.
2. Open `config.lua` and paste your Discord webhook URL into `Config.WebhookURL`.
3. (Optional) Get the Discord role ID for your admin role and put it in `Config.MentionRoleId` so admins get pinged on every report.
4. Add to `server.cfg`:

   ```cfg
   ensure discord-report-system
   ```

5. Restart the server.

## Getting a Discord role ID

1. Discord → User Settings → **Advanced** → enable **Developer Mode**.
2. Right-click your admin role in the server settings → **Copy Role ID**.
3. Paste the numeric ID into `Config.MentionRoleId`.

## Usage in-game

```
/report 12 ramming players in spawn
```

Reporter receives: `[report] Your report has been sent. An admin will follow up.`
Online admins (with ACE perm `command.akick` by default) receive an in-game chat alert.
Discord channel receives a purple embed pinging the admin role (if configured).

## Configuration

| Option | Default | Description |
|---|---|---|
| `WebhookURL` | *(empty)* | Discord webhook URL — required |
| `WebhookUsername` | `FiveM Reports` | Display name in Discord |
| `MentionRoleId` | *(empty)* | Discord role ID to ping (leave empty for no mention) |
| `EmbedColor` | purple | Decimal color of the report embed |
| `CooldownSeconds` | `60` | Per-reporter cooldown (0 = none) |
| `MinReasonLength` | `5` | Reject reports with shorter reasons |
| `MaxReasonLength` | `500` | Truncate longer reasons with `…` |
| `AllowSelfReport` | `false` | Players reporting themselves |
| `IncludeReporterLocation` | `true` | Include x/y/z coords (requires OneSync) |
| `ShowReporterIdentifiers` | `false` | Reveal reporter identifiers in embed |
| `ShowTargetIdentifiers` | `true` | Reveal target identifiers in embed |
| `FeedbackToReporter` | *see file* | Chat msg shown to reporter |
| `NotifyOnlineAdmins` | `true` | Send in-game chat alert to online admins |
| `AdminAceCheck` | `command.akick` | ACE permission that defines "admin" for in-game alerts |
| `MinSendDelayMs` | `1500` | Min ms between webhook sends |
| `EnableTestCommand` | `false` | Enables the `reporttest` console command |

## Test command

If `EnableTestCommand = true`:

```
reporttest
```

Console-only. Fires a fake report so you can verify embed formatting + role mention.

**Disable on production servers.**

## Troubleshooting

| Symptom | Cause |
|---|---|
| `WebhookURL not configured` | URL not pasted, or resource not restarted |
| Webhook posts but role ping doesn't notify | Role ID wrong, or role not set as mentionable in Discord |
| `Reporter Location` field missing | OneSync not enabled, or reporter is mid-spawn |
| In-game admin alert not received | Admin's identifier isn't in a group with the configured ACE perm |

## License & support

(your license / support contact / Tebex page here)
