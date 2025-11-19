-- hMe by Hyveyyy
-- hMe by Hyveyyy
local lastUse = {} 

local function onCooldown(src)
  local now = GetGameTimer()
  local last = lastUse[src] or 0
  if (now - last) < (Config.CooldownMs or 1500) then
    return true
  end
  lastUse[src] = now
  return false
end

local function withOptionalName(src, msg)
  if Config.IncludePlayerName then
    local name = GetPlayerName(src) or ("Player@" .. tostring(src))
    return (name .. " " .. msg)
  end
  return msg
end

local function buildMeMessage(src, rawText)
  if not rawText or rawText == "" then return nil end

  local prefix = Config.Prefix or ""
  local progressive = Config.Progressive or ""
  local core

  if prefix ~= "" and progressive ~= "" then
    core = string.format("%s %s %s", prefix, progressive, rawText)
  elseif prefix ~= "" then
    core = string.format("%s %s", prefix, rawText)
  else
    core = rawText
  end

  return withOptionalName(src, core)
end

-- =========================
-- /me command
-- =========================
RegisterCommand(Config.Commands.me or "me", function(source, args)
  if source <= 0 then return end
  if onCooldown(source) then return end

  local text = table.concat(args or {}, " ")
  if text == "" then return end

  local msg = buildMeMessage(source, text)
  if not msg then return end

  TriggerClientEvent('hMe:showOverheadTimed', -1, source, msg, Config.DurationMs or 5000)
end, false)

-- =========================
-- Emoji commands (/happy /sad /angry /wtf etc.)
-- =========================
for command, emoji in pairs(Config.Emojis or {}) do
    RegisterCommand(command, function(source)
        if source <= 0 then return end
        if onCooldown(source) then return end
        
        local msg = withOptionalName(source, emoji)
        TriggerClientEvent('hMe:showOverheadTimed', -1, source, msg, Config.DurationMs or 3000)
    end, false)
end

RegisterNetEvent('hMe:setTheme', function(themeName)
  local src = source
  local themes = Config.TextThemes or {}
  local defaultTheme = Config.TextTheme or "default"

  if not themeName or not themes[themeName] then
    TriggerClientEvent('hMe:updateTheme', src, src, defaultTheme)
    return
  end
  TriggerClientEvent('hMe:updateTheme', -1, src, themeName)
end)

RegisterNetEvent('hMe:registerChatSuggestions', function()
  local src = source
  if not Config.EnableChatSuggestion then return end


  local meCmd = Config.Commands.me or "me"
  TriggerClientEvent('chat:addSuggestion', src, "/" .. meCmd, "Action locale visible au-dessus du joueur", {
    { name = "message", help = "Texte de l'action (/me)" }
  })


  if Config.Emojis then
    for command, emoji in pairs(Config.Emojis) do
      TriggerClientEvent('chat:addSuggestion', src, "/" .. command, "Emoji: " .. emoji, {})
    end
  end


  if Config.Idle and Config.Idle.Enabled and Config.Idle.Actions then
    for key, def in pairs(Config.Idle.Actions) do
      if def.command and def.command ~= "" then
        TriggerClientEvent('chat:addSuggestion', src, "/" .. def.command, def.description or ("Action idle: " .. key), {})
      end
    end
  end


  local themes = Config.TextThemes or {}
  local themeNames, themeHelps = {}, {}

  for name, data in pairs(themes) do
    themeNames[#themeNames+1] = name
    local label = data.label or name
    themeHelps[#themeHelps+1] = name .. " = " .. label
  end

  local list = table.concat(themeNames, ", ")
  local helpText = "Change le style 3D du /me. Styles: " .. list

  TriggerClientEvent('chat:addSuggestion', src, "/metheme", helpText, {
    { name = "style", help = table.concat(themeHelps, " | ") }
  })
end)


-- hMe by Hyveyyy
-- hMe by Hyveyyy
RegisterNetEvent('hMe:auto', function(fragment)
  local src = source
  if onCooldown(src) then return end
  if not fragment or fragment == "" then return end

  local msg = withOptionalName(src, string.format("%s %s", Config.Prefix or "", fragment))
  TriggerClientEvent('hMe:showOverhead', -1, src, msg)
end)

RegisterNetEvent('hMe:autoKey', function(key)
  local src = source
  if onCooldown(src) then return end
  if not key or not Config.Presets then return end

  local preset = Config.Presets[key]
  if not preset then return end

  local msg = withOptionalName(src, string.format("%s %s", Config.Prefix or "", preset))
  TriggerClientEvent('hMe:showOverhead', -1, src, msg)
end)

-- hMe by Hyveyyy
RegisterNetEvent('hMe:set', function(text, durationMs)
  local src = source
  if onCooldown(src) then return end
  if type(text) ~= "string" or text == "" then return end
  TriggerClientEvent('hMe:showOverheadTimed', -1, src, withOptionalName(src, text), tonumber(durationMs) or 0)
end)

RegisterNetEvent('hMe:clear', function()
  local src = source
  TriggerClientEvent('hMe:clearOverhead', -1, src)
end)

-- Optional exports for other resources
exports('Auto', function(src, fragment)
  if type(src) ~= "number" or not fragment or fragment == "" then return end
  local msg = withOptionalName(src, string.format("%s %s", Config.Prefix or "", fragment))
  TriggerClientEvent('hMe:showOverhead', -1, src, msg)
end)

exports('AutoKey', function(src, key)
  if type(src) ~= "number" or not key or not Config.Presets then return end
  local preset = Config.Presets[key]
  if not preset then return end
  local msg = withOptionalName(src, string.format("%s %s", Config.Prefix or "", preset))
  TriggerClientEvent('hMe:showOverhead', -1, src, msg)
end)

-- hMe by Hyveyyy
-- hMe by Hyveyyy
RegisterNetEvent('hIdle:syncAnim', function(anim)
  local src = source
  if type(anim) ~= "table" then return end
  TriggerClientEvent('hIdle:playAnimOn', -1, src, anim)
end)
