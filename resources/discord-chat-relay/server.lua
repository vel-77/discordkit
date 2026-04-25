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
                    print(('[discord-chat-relay] Webhook POST failed: HTTP %s'):format(status))
                end
                done = true
            end, 'POST', payload, { ['Content-Type'] = 'application/json' })

            while not done do Citizen.Wait(50) end
            Citizen.Wait(retryAfterMs > 0 and retryAfterMs or 1000)
        end
        sending = false
    end)
end

local function postContent(content)
    if not Config.WebhookURL or Config.WebhookURL == '' or Config.WebhookURL == 'PASTE_YOUR_WEBHOOK_URL_HERE' then
        print('[discord-chat-relay] WebhookURL not configured — skipping send.')
        return
    end

    local body = {
        username        = Config.WebhookUsername,
        avatar_url      = (Config.WebhookAvatarURL ~= '' and Config.WebhookAvatarURL) or nil,
        content         = content,
        allowed_mentions = { parse = {} },  -- prevent @everyone / @here / role pings from chat
    }
    if Config.SuppressLinkEmbeds then
        body.flags = 4  -- SUPPRESS_EMBEDS
    end

    queue[#queue + 1] = json.encode(body)
    dispatch()
end

----------------------------------------------------------------------
-- Helpers
----------------------------------------------------------------------

-- Escape Discord markdown so player names / messages render literally.
local function escapeMd(s)
    return (s or ''):gsub('([\\`*_{}%[%]()#+%-.!|~>])', '\\%1')
end

-- Collect a buffer of chat lines, flush periodically as one Discord post.
local buffer         = {}
local flushScheduled = false

local function flushBuffer()
    if #buffer == 0 then return end

    local lines = buffer
    buffer = {}

    -- Pack lines into chunks under MaxContentChars
    local current = ''
    for _, line in ipairs(lines) do
        if #current + #line + 1 > Config.MaxContentChars then
            postContent(current)
            current = line
        else
            current = (current == '') and line or (current .. '\n' .. line)
        end
    end
    if current ~= '' then postContent(current) end
end

local function scheduleFlush()
    if flushScheduled then return end
    flushScheduled = true
    Citizen.CreateThread(function()
        Citizen.Wait(Config.BatchWindowMs)
        flushScheduled = false
        flushBuffer()
    end)
end

local function relay(srcId, name, message)
    if not Config.RelayChat then return end
    if not message or message == '' then return end
    if not Config.RelayCommands and message:sub(1, 1) == '/' then return end
    if srcId == 0 and not Config.RelayConsole then return end

    local displayName
    if name and name ~= '' then
        displayName = name
    elseif srcId == 0 then
        displayName = '[Console]'
    else
        displayName = GetPlayerName(srcId) or ('Player ' .. tostring(srcId))
    end

    local line = ('**%s**: %s'):format(escapeMd(displayName), escapeMd(message))
    buffer[#buffer + 1] = line
    scheduleFlush()
end

----------------------------------------------------------------------
-- Event handlers
----------------------------------------------------------------------

-- chatMessage(source, author, message) — fires for every in-game chat line
AddEventHandler('chatMessage', function(srcId, name, message)
    relay(srcId, name, message)
end)

----------------------------------------------------------------------
-- Console-only test command (gated by Config.EnableTestCommand)
----------------------------------------------------------------------

if Config.EnableTestCommand then
    RegisterCommand('chattest', function(src, args)
        if src ~= 0 then return end
        local msg = table.concat(args, ' ')
        if msg == '' then msg = 'hello from chattest' end
        relay(0, 'TestUser', msg)
        print(('[discord-chat-relay] chattest queued: %s'):format(msg))
    end, false)
end
