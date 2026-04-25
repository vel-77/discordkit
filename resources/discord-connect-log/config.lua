Config = {}

-- Paste your Discord webhook URL between the quotes.
-- Treat this as a secret. Do NOT commit it to a public repo.
Config.WebhookURL = 'PASTE_YOUR_WEBHOOK_URL_HERE'

-- The username and avatar that appear next to the embed in Discord.
Config.WebhookUsername  = 'FiveM Server'
Config.WebhookAvatarURL = ''  -- optional URL to an image

-- Which events to log
Config.LogConnecting = true   -- player handshake started (before they fully load in)
Config.LogJoined     = true   -- player fully joined the server
Config.LogDropped    = true   -- player disconnected

-- Show player identifiers (license, steam, discord, fivem, ip) inside embeds
Config.ShowIdentifiers = true
Config.HideIP          = true   -- redact IP even when ShowIdentifiers is true

-- Embed colors (decimal — Discord wants ints, not hex strings)
Config.Colors = {
    connecting = 16753920,  -- orange
    joined     = 5763719,   -- green
    dropped    = 15548997,  -- red
}

-- Minimum delay between webhook sends in milliseconds.
-- Discord allows roughly 30 messages per 60 seconds per channel; 1500ms is safe.
-- Lower this only if you understand the rate limits.
Config.MinSendDelayMs = 1500

-- Enable the `dctest` console command for verifying embed formatting.
-- Set to false on production servers.
Config.EnableTestCommand = false
