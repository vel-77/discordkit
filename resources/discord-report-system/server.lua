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
                    print(('[discord-report-system] Webhook POST failed: HTTP %s'):format(status))
                end
                done = true
            end, 'POST', payload, { ['Content-Type'] = 'application/json' })

            while not done do Citizen.Wait(50) end
            Citizen.Wait(retryAfterMs > 0 and retryAfterMs or Config.MinSendDelayMs)
        end
        sending = false
    end)
end

local function postToDiscord(content, embed)
    if not Config.WebhookURL or Config.WebhookURL == '' or Config.WebhookURL == 'PASTE_YOUR_WEBHOOK_URL_HERE' then
        print('[discord-report-system] WebhookURL not configured — skipping send.')
        return
    end

    local body = {
        username   = Config.WebhookUsername,
        avatar_url = (Config.WebhookAvatarURL ~= '' and Config.WebhookAvatarURL) or nil,
        embeds     = { embed },
    }
    if content and content ~= '' then
        body.content          = content
        body.allowed_mentions = (Config.MentionRoleId ~= '')
            and { roles = { Config.MentionRoleId } }
            or  { parse = {} }
    end

    queue[#queue + 1] = json.encode(body)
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

local function getLicense(src)
    for _, id in ipairs(GetPlayerIdentifiers(src)) do
        if id:sub(1, 8) == 'license:' then return id end
    end
    return nil
end

local function notify(src, msg)
    if src == 0 then
        print(msg)
    else
        TriggerClientEvent('chat:addMessage', src, { color = { 100, 200, 255 }, args = { '[report]', msg } })
    end
end

local function alertAdmin(adminSrc, line)
    TriggerClientEvent('chat:addMessage', adminSrc, {
        color = { 0, 200, 200 },
        args  = { '[REPORT]', line },
    })
end

----------------------------------------------------------------------
-- Core: send a report
----------------------------------------------------------------------

local function sendReport(reporter, target, reason, location)
    local fields = {
        { name = 'Reporter', value = ('%s `id %d`'):format(reporter.name, reporter.source), inline = true },
        { name = 'Target',   value = ('%s `id %d`'):format(target.name,   target.source),   inline = true },
        { name = 'Reason',   value = reason,                                                inline = false },
    }
    if location then
        fields[#fields + 1] = { name = 'Reporter Location', value = location, inline = false }
    end
    if Config.ShowReporterIdentifiers then
        local v = identifiersToFieldValue(reporter.identifiers)
        if v then fields[#fields + 1] = { name = 'Reporter Identifiers', value = v, inline = false } end
    end
    if Config.ShowTargetIdentifiers then
        local v = identifiersToFieldValue(target.identifiers)
        if v then fields[#fields + 1] = { name = 'Target Identifiers', value = v, inline = false } end
    end

    local content = (Config.MentionRoleId ~= '') and ('<@&%s>'):format(Config.MentionRoleId) or nil

    postToDiscord(content, {
        title     = 'Player Report',
        color     = Config.EmbedColor,
        fields    = fields,
        timestamp = isoTimestamp(),
    })
end

----------------------------------------------------------------------
-- /report command (any player)
----------------------------------------------------------------------

local cooldowns = {}  -- [reporterLicense] = lastReportTimestamp

RegisterCommand('report', function(src, args)
    if src == 0 then
        print('/report is for in-game players only. Use `reporttest` instead.')
        return
    end

    local targetId = tonumber(args[1])
    if not targetId then
        notify(src, 'Usage: /report <id> <reason...>')
        return
    end
    table.remove(args, 1)
    local reason = table.concat(args, ' ')

    if #reason < Config.MinReasonLength then
        notify(src, ('Reason must be at least %d characters.'):format(Config.MinReasonLength))
        return
    end
    if #reason > Config.MaxReasonLength then
        reason = reason:sub(1, Config.MaxReasonLength) .. '…'
    end

    local targetName = GetPlayerName(targetId)
    if not targetName then
        notify(src, ('No player online with id %d.'):format(targetId))
        return
    end
    if targetId == src and not Config.AllowSelfReport then
        notify(src, "You can't report yourself.")
        return
    end

    -- Rate limit
    local license = getLicense(src)
    if license and Config.CooldownSeconds > 0 then
        local last = cooldowns[license]
        if last and (os.time() - last) < Config.CooldownSeconds then
            local remaining = Config.CooldownSeconds - (os.time() - last)
            notify(src, ('Please wait %d more seconds before reporting again.'):format(remaining))
            return
        end
    end

    -- Build reporter / target / location
    local reporter = {
        name        = GetPlayerName(src),
        source      = src,
        identifiers = getIdentifiers(src),
    }
    local target = {
        name        = targetName,
        source      = targetId,
        identifiers = getIdentifiers(targetId),
    }

    local location
    if Config.IncludeReporterLocation then
        local ped = GetPlayerPed(src)
        if ped and ped > 0 then
            local coords = GetEntityCoords(ped)
            if coords and (coords.x ~= 0.0 or coords.y ~= 0.0 or coords.z ~= 0.0) then
                location = ('x: %.1f, y: %.1f, z: %.1f'):format(coords.x, coords.y, coords.z)
            end
        end
    end

    sendReport(reporter, target, reason, location)

    if license then cooldowns[license] = os.time() end

    notify(src, Config.FeedbackToReporter)

    if Config.NotifyOnlineAdmins then
        local line = ('%s reported %s: %s'):format(reporter.name, target.name, reason)
        for _, pid in ipairs(GetPlayers()) do
            local pidNum = tonumber(pid)
            if pidNum and pidNum ~= src and IsPlayerAceAllowed(pid, Config.AdminAceCheck) then
                alertAdmin(pidNum, line)
            end
        end
    end
end, false)  -- not restricted: anyone can use /report

----------------------------------------------------------------------
-- Console-only test command (gated by Config.EnableTestCommand)
----------------------------------------------------------------------

if Config.EnableTestCommand then
    RegisterCommand('reporttest', function(src)
        if src ~= 0 then return end
        local fakeReporter = {
            name        = 'ReporterPlayer',
            source      = 4,
            identifiers = { license = 'reporterlicense111111', steam = '110000222222222' },
        }
        local fakeTarget = {
            name        = 'AccusedPlayer',
            source      = 9,
            identifiers = { license = 'targetlicense222222222', steam = '110000333333333' },
        }
        sendReport(
            fakeReporter,
            fakeTarget,
            'Repeatedly ramming other players with vehicle in spawn area.',
            'x: 215.6, y: -810.3, z: 31.0'
        )
        print('[discord-report-system] reporttest fired.')
    end, false)
end
