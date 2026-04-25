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

            local done         = false
            local retryAfterMs = 0

            PerformHttpRequest(Config.WebhookURL, function(status, _, headers)
                if status == 429 then
                    local retry = headers and (headers['retry-after'] or headers['Retry-After'])
                    retryAfterMs = math.ceil((tonumber(retry) or 5) * 1000)
                    table.insert(queue, 1, payload)
                elseif status ~= 200 and status ~= 204 then
                    print(('[discord-admin-log] Webhook POST failed: HTTP %s'):format(status))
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
        print('[discord-admin-log] WebhookURL not configured — skipping send.')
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
    if not src or src == 0 then return {} end
    local out = {}
    for _, id in ipairs(GetPlayerIdentifiers(src)) do
        local kind, value = id:match('([^:]+):(.+)')
        if kind and kind ~= 'ip' then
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
    if #lines == 0 then return nil end
    return table.concat(lines, '\n')
end

local function isoTimestamp()
    return os.date('!%Y-%m-%dT%H:%M:%SZ')
end

local function getAdminInfo(src)
    if src == 0 then
        return { name = '[Console]', identifiers = {} }
    end
    return {
        name        = GetPlayerName(src) or ('Player ' .. tostring(src)),
        identifiers = getIdentifiers(src),
    }
end

local function getTargetInfo(targetId)
    if not targetId then return nil end
    local name = GetPlayerName(targetId)
    if not name then return nil end  -- player not online
    return {
        name        = name,
        source      = targetId,
        identifiers = getIdentifiers(targetId),
    }
end

local function logAction(action, admin, target, reason)
    local color = Config.Colors[action:lower()] or Config.Colors.note

    local fields = {
        { name = 'Admin', value = admin.name, inline = true },
    }
    if target then
        fields[#fields + 1] = {
            name   = 'Target',
            value  = ('%s `id %d`'):format(target.name, target.source),
            inline = true,
        }
    end
    if reason and reason ~= '' then
        fields[#fields + 1] = { name = 'Reason', value = reason, inline = false }
    end

    if Config.ShowAdminIdentifiers then
        local v = identifiersToFieldValue(admin.identifiers)
        if v then fields[#fields + 1] = { name = 'Admin Identifiers', value = v, inline = false } end
    end
    if Config.ShowTargetIdentifiers and target then
        local v = identifiersToFieldValue(target.identifiers)
        if v then fields[#fields + 1] = { name = 'Target Identifiers', value = v, inline = false } end
    end

    postToDiscord({
        title     = ('Admin Action: %s'):format(action),
        color     = color,
        fields    = fields,
        timestamp = isoTimestamp(),
    })
end

local function notify(src, msg)
    if src == 0 then print(msg) else
        TriggerClientEvent('chat:addMessage', src, { color = { 200, 50, 50 }, args = { '[admin]', msg } })
    end
end

----------------------------------------------------------------------
-- Commands
----------------------------------------------------------------------

-- /akick <id> [reason...]
RegisterCommand('akick', function(src, args)
    local targetId = tonumber(args[1])
    if not targetId then
        notify(src, 'Usage: /akick <id> [reason...]')
        return
    end
    table.remove(args, 1)
    local reason = table.concat(args, ' ')
    if reason == '' then reason = Config.DefaultKickReason end

    local admin  = getAdminInfo(src)
    local target = getTargetInfo(targetId)
    if not target then
        notify(src, ('No player online with source %d'):format(targetId))
        return
    end

    logAction('KICK', admin, target, reason)
    DropPlayer(targetId, ('Kicked by %s: %s'):format(admin.name, reason))
    notify(src, ('Kicked %s (id %d).'):format(target.name, targetId))
end, true)  -- restricted: requires ACE permission `command.akick`

-- /awarn <id> [reason...]
RegisterCommand('awarn', function(src, args)
    local targetId = tonumber(args[1])
    if not targetId then
        notify(src, 'Usage: /awarn <id> [reason...]')
        return
    end
    table.remove(args, 1)
    local reason = table.concat(args, ' ')
    if reason == '' then reason = Config.DefaultWarnReason end

    local admin  = getAdminInfo(src)
    local target = getTargetInfo(targetId)
    if not target then
        notify(src, ('No player online with source %d'):format(targetId))
        return
    end

    logAction('WARN', admin, target, reason)
    TriggerClientEvent('chat:addMessage', targetId, {
        color = { 220, 180, 0 },
        args  = { '[WARNING]', ('%s: %s'):format(admin.name, reason) },
    })
    notify(src, ('Warned %s (id %d).'):format(target.name, targetId))
end, true)

-- /anote <id> <text...>
-- Logs an admin note about a player. No in-game effect on target.
RegisterCommand('anote', function(src, args)
    local targetId = tonumber(args[1])
    if not targetId then
        notify(src, 'Usage: /anote <id> <text...>')
        return
    end
    table.remove(args, 1)
    local text = table.concat(args, ' ')
    if text == '' then
        notify(src, 'Note text is required.')
        return
    end

    local admin  = getAdminInfo(src)
    local target = getTargetInfo(targetId)
    if not target then
        notify(src, ('No player online with source %d (note will still log).'):format(targetId))
        target = { name = 'Offline', source = targetId, identifiers = {} }
    end

    logAction('NOTE', admin, target, text)
    notify(src, ('Note logged for %s (id %d).'):format(target.name, targetId))
end, true)

----------------------------------------------------------------------
-- Console-only test command (gated by Config.EnableTestCommand)
----------------------------------------------------------------------

if Config.EnableTestCommand then
    local function fakeAdmin()  return { name = 'AdminUser', identifiers = { license = 'fakeadminlicense1234567890' } } end
    local function fakeTarget() return { name = 'TargetPlayer', source = 7, identifiers = { license = 'faketargetlicense09876543', steam = '110000111111111' } } end

    RegisterCommand('admintest', function(src, args)
        if src ~= 0 then return end
        local kind = (args[1] or 'kick'):lower():upper()
        if kind ~= 'KICK' and kind ~= 'WARN' and kind ~= 'NOTE' then
            print('Usage: admintest [kick|warn|note]')
            return
        end
        local reason = (kind == 'NOTE') and 'Caught using exploit yesterday — keep an eye on them.'
                                          or 'Reason for the test action goes here.'
        logAction(kind, fakeAdmin(), fakeTarget(), reason)
        print(('[discord-admin-log] admintest fired (%s).'):format(kind))
    end, false)
end
