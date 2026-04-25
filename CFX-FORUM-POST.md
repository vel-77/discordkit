# Cfx Forum Release Post — Draft

This is a draft of the post to make on `forum.cfx.re` under **Server Development → Releases**. Adjust details, add screenshots, and post when ready.

---

## Title

```
[Release] DiscordKit — 5 standalone Discord webhook resources (free, MIT)
```

## Body

> **DiscordKit** is a bundle of 5 small, focused FiveM server resources that bridge your server to Discord via webhooks. No Discord bot, no shared library, no framework lock-in. Install whatever you need, ignore the rest.
>
> Free under MIT. GitHub: <https://github.com/vel-77/discordkit> *(replace once published)*

### What's in the bundle

| Resource | Purpose |
| --- | --- |
| `discord-connect-log` | Posts player connecting / joined / disconnected events to Discord with identifiers, session duration, and configurable IP redaction. |
| `discord-chat-relay` | Relays in-game chat to Discord with smart batching — multiple rapid messages collapse into a single Discord post. Markdown escaping, mention prevention, link-embed suppression. |
| `discord-admin-log` | Provides `/akick`, `/awarn`, `/anote` ACE-gated admin commands with rich Discord embed logging. Lightweight admin tool that pairs with any framework or works on its own. |
| `discord-report-system` | `/report <id> <reason>` command for any player. Rate-limited per reporter, includes location coords (OneSync), pings a Discord admin role, and alerts online admins in-game. |
| `discord-server-status` | Posts ONE Discord embed with live status (players, uptime, resources) and **edits it in place** every minute via Discord's message-edit API. Pin it once and it stays current. |

### Highlights

- **Standalone** — no framework dependency, each resource is self-contained
- **Rate-limit safe** — built-in queue respects Discord's 30-msg/min limit + handles HTTP 429 retry-after
- **Privacy-aware** — IP redaction by default, identifier visibility configurable per-resource
- **Test commands** included for verifying without real players (gated behind a config flag, off by default in production)
- **No DRM, no escrow, no asset pack** — plain Lua you can read and modify

### Screenshots

*(Drag and drop these from `screenshots/` in the repo, or from your local copy, into the Cfx forum editor — it'll upload them automatically.)*

**`discord-connect-log`** — Player connecting / joined / disconnected
![01-connect-log.png]

**`discord-chat-relay`** — Multiple in-game chat lines batched into one Discord post
![02-chat-relay.png]

**`discord-admin-log`** — KICK / WARN / NOTE admin embeds
![03-admin-log.png]

**`discord-report-system`** — Player report with reporter, target, location, identifiers
![04-report-system.png]

**`discord-server-status`** — Single self-updating status embed (note "40 seconds ago" label, proving the message-edit API works)
![05-server-status.png]

### Installation

See the [INSTALL.md](https://github.com/vel-77/discordkit/blob/main/INSTALL.md) in the repo for the full guide. Short version: drop folder into `resources/[local]/`, paste webhook URL into `config.lua`, add `ensure <name>` to `server.cfg`.

### Compatibility

- **FXServer:** any recent build, Windows or Linux
- **Frameworks:** ESX, QBCore, qbox, vRP, standalone — no framework events used
- **OneSync:** required only for `discord-report-system`'s reporter-location feature

### Support

- **Discord:** <https://discord.gg/KjE2MtTf4r>
- **GitHub Issues:** <https://github.com/vel-77/discordkit/issues>
- **Forum thread:** here, replies welcome

This is a v0.1 release. Please report issues / feature requests on the GitHub repo, in the Discord, or in this thread.

A paid v2 with extra features (Discord-side commands, ban storage, multi-channel routing, themed embeds) is planned once the free version stabilizes — the free version stays MIT and free forever.

### Code preview

*(Optional — paste a small snippet showing how clean / readable the code is, e.g. the chat relay event handler. Cfx forum reviewers like to see real code in release posts.)*

---

## Posting checklist

- [ ] GitHub repo published and accessible
- [ ] Replace placeholder URLs (`vel-77/discordkit`) with the real repo URL
- [x] Screenshots ready in `screenshots/` (drag-and-drop the 5 PNGs into the editor)
- [x] Discord support invite link added (https://discord.gg/KjE2MtTf4r)
- [ ] Tagged: `release`, `standalone`, `discord`, `webhook`, `free`
- [ ] Pin the thread to your profile or share in Cfx Discord #releases-promotion if it exists
