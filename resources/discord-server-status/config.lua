Config = {}

-- Paste your Discord webhook URL between the quotes.
-- Treat this as a secret. Do NOT commit it to a public repo.
Config.WebhookURL = 'PASTE_YOUR_WEBHOOK_URL_HERE'

-- Display name and avatar for the webhook in Discord.
Config.WebhookUsername  = 'FiveM Server Status'
Config.WebhookAvatarURL = ''  -- optional URL to an image

-- How often to update the status message (seconds). Default 60.
-- Discord allows ~30 edits/minute per channel — don't go below 5.
Config.UpdateIntervalSeconds = 60

-- Override the title shown in the embed (otherwise reads sv_hostname).
Config.HostNameOverride = ''

-- Show the count of loaded resources
Config.ShowResourceCount = true

-- Embed colors for online / offline (decimal)
Config.Colors = {
    online  = 5763719,   -- green
    offline = 9807270,   -- gray
}

-- Console-only test command: `statusnow` (forces an immediate update)
-- Set to false on production servers.
Config.EnableTestCommand = false
