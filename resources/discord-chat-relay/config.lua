Config = {}

-- Paste your Discord webhook URL between the quotes.
-- Treat this as a secret. Do NOT commit it to a public repo.
Config.WebhookURL = 'PASTE_YOUR_WEBHOOK_URL_HERE'

-- Display name and avatar for the webhook in Discord.
Config.WebhookUsername  = 'FiveM Chat'
Config.WebhookAvatarURL = ''  -- optional URL to an image

-- Master switch
Config.RelayChat = true

-- Whether to relay messages that start with `/` (commands).
-- Most servers leave this off — command attempts add noise.
Config.RelayCommands = false

-- Whether to relay messages from the server console (source == 0).
Config.RelayConsole = true

-- Batching: collect chat lines for this many ms and send as one Discord message.
-- Lower = more "real-time", higher = fewer Discord posts.
Config.BatchWindowMs = 1500

-- Per-message hard char limit (Discord caps content at 2000).
-- Long batches will be split across multiple posts as needed.
Config.MaxContentChars = 1900

-- Suppress Discord embed previews when chat contains URLs.
Config.SuppressLinkEmbeds = true

-- Console-only test command: `chattest <message>`
-- Set to false on production servers.
Config.EnableTestCommand = false
