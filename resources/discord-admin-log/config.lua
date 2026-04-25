Config = {}

-- Paste your Discord webhook URL between the quotes.
-- Treat this as a secret. Do NOT commit it to a public repo.
Config.WebhookURL = 'PASTE_YOUR_WEBHOOK_URL_HERE'

-- Display name and avatar for the webhook in Discord.
Config.WebhookUsername  = 'FiveM Admin Log'
Config.WebhookAvatarURL = ''  -- optional URL to an image

-- Default reasons used when admin omits them
Config.DefaultKickReason = 'No reason provided'
Config.DefaultWarnReason = 'No reason provided'

-- Whether to include identifiers (license, steam, ...) in embeds
Config.ShowAdminIdentifiers  = false   -- usually noise — admins are known
Config.ShowTargetIdentifiers = true    -- usually wanted — for ban-evasion tracking

-- Embed colors (decimal)
Config.Colors = {
    kick = 15548997,  -- red
    warn = 15844367,  -- yellow
    note = 3447003,   -- blue
}

-- Minimum delay between webhook sends (ms). Discord allows ~30 / 60s per channel.
Config.MinSendDelayMs = 1500

-- Console-only test command: `admintest [kick|warn|note]`
-- Set to false on production servers.
Config.EnableTestCommand = false
