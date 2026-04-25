----------------------------------------------------------------------
-- Persistent state (Discord message ID survives resource restarts)
----------------------------------------------------------------------

local resourceName = GetCurrentResourceName()

local function loadState()
    local data = LoadResourceFile(resourceName, 'state.json')
    if not data or data == '' then return {} end
    return json.decode(data) or {}
end

local function saveState(state)
    SaveResourceFile(resourceName, 'state.json', json.encode(state), -1)
end

local state     = loadState()
local startTime = os.time()

----------------------------------------------------------------------
-- Helpers
----------------------------------------------------------------------

local function isoTimestamp()
    return os.date('!%Y-%m-%dT%H:%M:%SZ')
end

local function isWebhookConfigured()
    return Config.WebhookURL and Config.WebhookURL ~= '' and Config.WebhookURL ~= 'PASTE_YOUR_WEBHOOK_URL_HERE'
end

local function buildPayload(isOffline)
    local players    = GetNumPlayerIndices()
    local maxPlayers = GetConvarInt('sv_maxclients', 32)
    local uptime     = os.time() - startTime
    local hours      = math.floor(uptime / 3600)
    local mins       = math.floor((uptime % 3600) / 60)
    local hostName   = (Config.HostNameOverride ~= '' and Config.HostNameOverride)
                       or GetConvar('sv_hostname', 'FiveM Server')

    local statusText, color
    if isOffline then
        statusText, color = 'Offline', Config.Colors.offline
    else
        statusText, color = 'Online',  Config.Colors.online
    end

    local fields = {
        { name = 'Status',  value = statusText,                                 inline = true },
        { name = 'Players', value = ('%d / %d'):format(players, maxPlayers),    inline = true },
        { name = 'Uptime',  value = ('%dh %dm'):format(hours, mins),            inline = true },
    }
    if Config.ShowResourceCount then
        fields[#fields + 1] = { name = 'Resources', value = tostring(GetNumResources()), inline = true }
    end

    -- Discord renders <t:unix:R> as relative time ("just now", "2 minutes ago")
    fields[#fields + 1] = {
        name   = 'Last Updated',
        value  = ('<t:%d:R>'):format(os.time()),
        inline = false,
    }

    return json.encode({
        username   = Config.WebhookUsername,
        avatar_url = (Config.WebhookAvatarURL ~= '' and Config.WebhookAvatarURL) or nil,
        embeds     = {{
            title     = hostName,
            color     = color,
            fields    = fields,
            timestamp = isoTimestamp(),
        }},
    })
end

----------------------------------------------------------------------
-- Discord HTTP: post new message OR edit existing one
----------------------------------------------------------------------

local function postNewMessage(payload, callback)
    local url = Config.WebhookURL .. '?wait=true'
    PerformHttpRequest(url, function(status, body)
        if status == 200 and body then
            local ok, msg = pcall(json.decode, body)
            if ok and msg and msg.id then
                callback(msg.id)
                return
            end
        end
        print(('[discord-server-status] Failed to post initial message: HTTP %s'):format(status))
        callback(nil)
    end, 'POST', payload, { ['Content-Type'] = 'application/json' })
end

local function editMessage(messageId, payload, onMissing)
    local url = Config.WebhookURL .. '/messages/' .. messageId
    PerformHttpRequest(url, function(status)
        if status == 404 and onMissing then
            onMissing()
        elseif status ~= 200 then
            print(('[discord-server-status] Edit failed: HTTP %s'):format(status))
        end
    end, 'PATCH', payload, { ['Content-Type'] = 'application/json' })
end

local function postOrEdit(isOffline)
    if not isWebhookConfigured() then
        print('[discord-server-status] WebhookURL not configured — skipping.')
        return
    end

    local payload = buildPayload(isOffline)

    if state.messageId then
        editMessage(state.messageId, payload, function()
            -- Message was deleted in Discord; post a new one and overwrite the ID
            postNewMessage(payload, function(id)
                if id then
                    state.messageId = id
                    saveState(state)
                end
            end)
        end)
    else
        postNewMessage(payload, function(id)
            if id then
                state.messageId = id
                saveState(state)
            end
        end)
    end
end

----------------------------------------------------------------------
-- Main update loop
----------------------------------------------------------------------

Citizen.CreateThread(function()
    Citizen.Wait(2000)  -- let other resources finish booting before first read
    while true do
        postOrEdit(false)
        Citizen.Wait(Config.UpdateIntervalSeconds * 1000)
    end
end)

-- Best-effort offline mark when the resource stops gracefully.
-- (Async HTTP may not complete if the server is killed hard.)
AddEventHandler('onResourceStop', function(resName)
    if resName == resourceName then
        postOrEdit(true)
    end
end)

----------------------------------------------------------------------
-- Console-only test command (gated by Config.EnableTestCommand)
----------------------------------------------------------------------

if Config.EnableTestCommand then
    RegisterCommand('statusnow', function(src)
        if src ~= 0 then return end
        postOrEdit(false)
        print('[discord-server-status] Forced status update.')
    end, false)
end
