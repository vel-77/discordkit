local sessions = {}  -- [source] = { name, joinedAt, identifiers }

----------------------------------------------------------------------
-- Webhook send queue (rate-limit safe)
----------------------------------------------------------------------

local queue   = {}
local sending = false

local function dispatch()
    if sending then return end
    sending = true

    Citizen.CreateThread(function()
        while true do
            local payload = table.remove(queue, 1)
            if not payload then break end

            local done            = false
            local retryAfterMs    = 0

            PerformHttpRequest(Config.WebhookURL, function(status, _, headers)
                if status == 429 then
                    local retry = headers and (headers['retry-after'] or headers['Retry-After'])
                    retryAfterMs = math.ceil((tonumber(retry) or 5) * 1000)
                    table.insert(queue, 1, payload)  -- requeue at front
                elseif status ~= 200 and status ~= 204 then
                    print(('[discord-connect-log] Webhook POST failed: HTTP %s'):format(status))
                end
                done = true
            end, 'POST', payload, { ['Content-Type'] = 'application/json' })

            while not done do Citizen.Wait(50) end
            Citizen.Wait(retryAfterMs > 0 and retryAfterMs or Config.MinSendDelayMs)
        end
        sending = false
    end)
end

local function postToDiscord(embed)
    if not Config.WebhookURL or Config.WebhookURL == '' or Config.WebhookURL == 'PASTE_YOUR_WEBHOOK_URL_HERE' then
        print('[discord-connect-log] WebhookURL not configured — skipping send.')
        return
    end

    local payload = json.encode({
        username   = Config.WebhookUsername,
        avatar_url = (Config.WebhookAvatarURL ~= '' and Config.WebhookAvatarURL) or nil,
        embeds     = { embed },
    })

    queue[#queue + 1] = payload
    dispatch()
end

----------------------------------------------------------------------
-- Helpers
----------------------------------------------------------------------

local function getIdentifiers(src)
    local out = {}
    for _, id in ipairs(GetPlayerIdentifiers(src)) do
        local kind, value = id:match('([^:]+):(.+)')
        if kind and not (kind == 'ip' and Config.HideIP) then
            out[kind] = value
        end
    end
    return out
end

local function identifiersToFieldValue(ids)
    local lines = {}
    for kind, value in pairs(ids) do
        lines[#lines + 1] = ('**%s**: `%s`'):format(kind, value)
    end
    return table.concat(lines, '\n')
end

local function formatDuration(seconds)
    if seconds < 60 then return ('%ds'):format(seconds) end
    local m = math.floor(seconds / 60)
    local s = seconds % 60
    if m < 60 then return ('%dm %ds'):format(m, s) end
    local h = math.floor(m / 60)
    return ('%dh %dm'):format(h, m % 60)
end

local function isoTimestamp()
    return os.date('!%Y-%m-%dT%H:%M:%SZ')
end

----------------------------------------------------------------------
-- Event handlers
----------------------------------------------------------------------

AddEventHandler('playerConnecting', function(name)
    if not Config.LogConnecting then return end
    local src = source

    local fields = { { name = 'Name', value = name, inline = true } }
    if Config.ShowIdentifiers then
        local idText = identifiersToFieldValue(getIdentifiers(src))
        if idText ~= '' then
            fields[#fields + 1] = { name = 'Identifiers', value = idText, inline = false }
        end
    end

    postToDiscord({
        title     = 'Player Connecting',
        color     = Config.Colors.connecting,
        fields    = fields,
        timestamp = isoTimestamp(),
    })
end)

AddEventHandler('playerJoining', function()
    local src  = source
    local name = GetPlayerName(src) or 'unknown'
    local ids  = getIdentifiers(src)

    sessions[src] = { name = name, joinedAt = os.time(), identifiers = ids }

    if not Config.LogJoined then return end

    local fields = {
        { name = 'Name',           value = name,                            inline = true },
        { name = 'Players Online', value = tostring(GetNumPlayerIndices()), inline = true },
    }
    if Config.ShowIdentifiers then
        local idText = identifiersToFieldValue(ids)
        if idText ~= '' then
            fields[#fields + 1] = { name = 'Identifiers', value = idText, inline = false }
        end
    end

    postToDiscord({
        title     = 'Player Joined',
        color     = Config.Colors.joined,
        fields    = fields,
        timestamp = isoTimestamp(),
    })
end)

AddEventHandler('playerDropped', function(reason)
    local src     = source
    local session = sessions[src]
    sessions[src] = nil

    if not Config.LogDropped then return end

    local name     = (session and session.name) or GetPlayerName(src) or 'unknown'
    local duration = (session and (os.time() - session.joinedAt)) or 0

    local fields = {
        { name = 'Name',    value = name,                       inline = true },
        { name = 'Session', value = formatDuration(duration),   inline = true },
        { name = 'Reason',  value = reason or 'unknown',        inline = false },
    }
    if Config.ShowIdentifiers and session then
        local idText = identifiersToFieldValue(session.identifiers)
        if idText ~= '' then
            fields[#fields + 1] = { name = 'Identifiers', value = idText, inline = false }
        end
    end

    postToDiscord({
        title     = 'Player Disconnected',
        color     = Config.Colors.dropped,
        fields    = fields,
        timestamp = isoTimestamp(),
    })
end)

----------------------------------------------------------------------
-- Console-only test command (gated by Config.EnableTestCommand)
----------------------------------------------------------------------

if Config.EnableTestCommand then
    local function runTest(kind)
        local fakeName = 'TestPlayer'
        local fakeIds  = {
            license = 'abcdef1234567890abcdef1234567890abcdef12',
            steam   = '110000123456789',
            discord = '123456789012345678',
        }
        local fields = { { name = 'Name', value = fakeName, inline = true } }

        local title, color
        if kind == 'connecting' then
            title, color = 'Player Connecting (TEST)', Config.Colors.connecting
        elseif kind == 'dropped' then
            title, color = 'Player Disconnected (TEST)', Config.Colors.dropped
            fields[#fields + 1] = { name = 'Session', value = '12m 34s', inline = true }
            fields[#fields + 1] = { name = 'Reason',  value = 'Exiting',  inline = false }
        else
            title, color = 'Player Joined (TEST)', Config.Colors.joined
            fields[#fields + 1] = { name = 'Players Online', value = '1', inline = true }
        end

        fields[#fields + 1] = {
            name   = 'Identifiers',
            value  = identifiersToFieldValue(fakeIds),
            inline = false,
        }

        postToDiscord({
            title     = title,
            color     = color,
            fields    = fields,
            timestamp = isoTimestamp(),
            footer    = { text = 'Triggered by dctest console command' },
        })
    end

    RegisterCommand('dctest', function(src, args)
        if src ~= 0 then return end
        local kind = (args[1] or 'joined'):lower()
        runTest(kind)
        print(('[discord-connect-log] dctest fired (%s).'):format(kind))
    end, false)
end
