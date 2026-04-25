Config = {}

-- Paste your Discord webhook URL between the quotes.
-- Treat this as a secret. Do NOT commit it to a public repo.
Config.WebhookURL = 'PASTE_YOUR_WEBHOOK_URL_HERE'

-- Display name and avatar for the webhook in Discord.
Config.WebhookUsername  = 'FiveM Reports'
Config.WebhookAvatarURL = ''  -- optional URL to an image

-- Discord role to mention when a report is filed (so admins get a ping).
-- To get a role ID: Discord Settings → Advanced → Developer Mode → right-click role → Copy Role ID.
-- Leave empty for no mention.
Config.MentionRoleId = ''

-- Color of the report embed (decimal). Default is purple.
Config.EmbedColor = 10181046

-- Rate-limiting per reporter (in seconds). 0 = no cooldown.
Config.CooldownSeconds = 60

-- Reason length bounds
Config.MinReasonLength = 5
Config.MaxReasonLength = 500

-- Allow players to report themselves? (Almost always false — set true only for testing.)
Config.AllowSelfReport = false

-- Include reporter's in-world coordinates so admins can teleport.
-- Requires OneSync enabled on the server (most production servers have it).
Config.IncludeReporterLocation = true

-- Identifier display
Config.ShowReporterIdentifiers = false  -- usually omitted to give reporters a sense of privacy
Config.ShowTargetIdentifiers   = true

-- Message shown to the reporter after submitting
Config.FeedbackToReporter = 'Your report has been sent. An admin will follow up.'

-- Also send an in-game chat alert to any online admin (uses ACE permission below).
-- Useful so admins on duty see reports immediately.
Config.NotifyOnlineAdmins = true
Config.AdminAceCheck      = 'command.akick'  -- whoever has this ACE perm is treated as "admin"

-- Minimum delay between webhook sends (ms). Discord allows ~30 / 60s per channel.
Config.MinSendDelayMs = 1500

-- Console-only test command: `reporttest`
-- Set to false on production servers.
Config.EnableTestCommand = false
