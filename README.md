# DiscordKit

Five small, standalone FiveM resources that bridge a server to Discord. Logs, chat, admin actions, player reports, and live status — all via webhooks, no Discord bot required.

Standalone — works with any framework (ESX, QBCore, qbox, vRP) or none.

## What's inside

| Resource | What it does |
|---|---|
| [`discord-connect-log`](./resources/discord-connect-log) | Player connecting / joined / disconnected → Discord embeds |
| [`discord-chat-relay`](./resources/discord-chat-relay) | In-game chat → Discord with batching to keep posts readable |
| [`discord-admin-log`](./resources/discord-admin-log) | `/akick`, `/awarn`, `/anote` admin commands + Discord logging |
| [`discord-report-system`](./resources/discord-report-system) | `/report` command for any player, with rate-limit + role mention |
| [`discord-server-status`](./resources/discord-server-status) | Single self-updating Discord embed showing live server stats |

## Preview

### discord-connect-log
![Player connecting / joined / disconnected embeds](./screenshots/01-connect-log.png)

### discord-chat-relay
![Batched chat lines as a single Discord message](./screenshots/02-chat-relay.png)

### discord-admin-log
![KICK, WARN, NOTE admin action embeds](./screenshots/03-admin-log.png)

### discord-report-system
![Player report embed with reporter, target, location, identifiers](./screenshots/04-report-system.png)

### discord-server-status
![Live self-updating server status embed](./screenshots/05-server-status.png)

## Why use it

- **No Discord bot to host or maintain** — just webhooks
- **Standalone** — no framework dependency, no shared library
- **Mix and match** — install only the resources you want
- **Rate-limit safe** — built-in queues respect Discord's 429 retry-after
- **Privacy-aware** — IP redaction by default, configurable identifier display

## Quick start

For each resource you want to install:

1. Copy the resource folder into your `resources/[local]/` directory.
2. Open its `config.lua` and paste your Discord webhook URL.
3. Add `ensure <resource-name>` to your `server.cfg`.
4. Restart the server.

See [INSTALL.md](./INSTALL.md) for the full install guide and per-resource notes.

## Compatibility

- **FXServer:** any recent build (tested on Linux/Ubuntu)
- **Frameworks:** standalone — no framework events used
- **OneSync:** required only for `discord-report-system`'s reporter location feature

## Development & testing

Each resource ships with a console-only test command (`dctest`, `chattest`, `admintest`, `reporttest`, `statusnow`) gated behind `Config.EnableTestCommand`. Set the flag to `true` in `config.lua` for development; **leave it `false` on production servers**.

## Support

- **Issues / feature requests:** [GitHub Issues](https://github.com/vel-77/discordkit/issues)
- **Discord:** <https://discord.gg/KjE2MtTf4r>

## License

MIT — see [LICENSE](./LICENSE). Free to use, modify, and redistribute.

## Author

`velis_vardanyan` on [Cfx.re forum](https://forum.cfx.re) — built and maintained as a single-author project.
