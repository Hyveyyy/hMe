-- hMe by Hyveyyy
-- hMe by Hyveyyy
-- hMe by Hyveyyy
local messages = {}     
local playerThemes = {}  
local function DrawText3D(x, y, z, text, themeName)
  local themes = Config.TextThemes or {}
  local defaultThemeName = Config.TextTheme or "default"

  local theme = themes[themeName] or themes[defaultThemeName] or {
    scale = {0.35, 0.35},
    font = 4,
    color = {255, 255, 255, 215},
    background = true,
    backgroundAlpha = 120,
    zOffset = 1.0,
  }

  local onScreen, _x, _y = World3dToScreen2d(x, y, z + (theme.zOffset or 1.0))
  if not onScreen then return end

  local scaleX, scaleY = theme.scale[1], theme.scale[2]
  local r, g, b, a = table.unpack(theme.color)

  SetTextScale(scaleX, scaleY)
  SetTextFont(theme.font)
  SetTextProportional(1)
  SetTextColour(r, g, b, a)
  SetTextCentre(1)
  SetTextEntry("STRING")
  AddTextComponentString(text)

  if theme.background then
    local factor = #text / 300.0
    DrawRect(_x, _y + 0.0125, 0.015 + factor, 0.03, 0, 0, 0, theme.backgroundAlpha or 120)
  end

  DrawText(_x, _y)
end
-- hMe by Hyveyyy
RegisterNetEvent('hMe:updateTheme', function(sourceServerId, themeName)
  playerThemes[sourceServerId] = themeName
end)
-- hMe by Hyveyyy
RegisterCommand('metheme', function(_, args)
  local themeName = args[1]

  if not themeName then
    print("^3[me] Usage: /metheme <style>^0")
    return
  end

  TriggerServerEvent('hMe:setTheme', themeName)
end, false)
-- hMe by Hyveyyy
CreateThread(function()
  while true do
    Wait(0)

    local myPed = PlayerPedId()
    local myCoords = GetEntityCoords(myPed)
    local maxDist = Config.MaxDistance or 25.0
    local defaultThemeName = Config.TextTheme or "default"

    for _, ply in ipairs(GetActivePlayers()) do
      local serverId = GetPlayerServerId(ply)
      local msg = messages[serverId]
      if msg then
        if msg.expires and GetGameTimer() >= msg.expires then
          messages[serverId] = nil
        else
          local ped = GetPlayerPed(ply)
          if DoesEntityExist(ped) then
            local coords = GetEntityCoords(ped)
            local dist = #(myCoords - coords)
            if dist <= maxDist then
              local themeName = playerThemes[serverId] or defaultThemeName
              DrawText3D(coords.x, coords.y, coords.z, msg.text, themeName)
            end
          end
        end
      end
    end
  end
end)

-- =========================
-- Network events
-- =========================
RegisterNetEvent('hMe:showOverhead', function(sourceServerId, text)
  if type(text) ~= "string" or text == "" then return end
  messages[sourceServerId] = {
    text = text,
    expires = GetGameTimer() + (Config.DurationMs or 5000)
  }
end)

RegisterNetEvent('hMe:showOverheadTimed', function(sourceServerId, text, durationMs)
  if type(text) ~= "string" or text == "" then return end
  durationMs = tonumber(durationMs) or 0
  local expires = nil
  if durationMs > 0 then
    expires = GetGameTimer() + durationMs
  end
  messages[sourceServerId] = { text = text, expires = expires }
end)

RegisterNetEvent('hMe:clearOverhead', function(sourceServerId)
  messages[sourceServerId] = nil
end)

CreateThread(function()
  Wait(5000)
  TriggerServerEvent('hMe:registerChatSuggestions')
end)

-- =========================
-- Idle actions (pee, poop, smoke)
-- =========================
local AnimSets = {
  pee = {
    male   = { dict = "misscarsteal2peeing",         name = "peeing_loop",             flag = 1,  dur = -1 },
    female = { dict = "misscarsteal4@toilet",        name = "desperate_toilet_idle_a", flag = 1,  dur = -1 },
  },
  poop = {
    male   = { dict = "switch@trevor@on_toilet",     name = "trev_on_toilet_loop",     flag = 1,  dur = -1 },
    female = { dict = "missfbi3ig_0",                name = "shit_loop_trev",          flag = 1,  dur = -1 },
  },
  smoke = {
    male   = { dict = "amb@world_human_smoking@male@male_b@idle_a", name = "idle_c",   flag = 49, dur = -1 },
    female = { dict = "amb@world_human_smoking@female@idle_a",      name = "idle_b",   flag = 49, dur = -1 },
  }
}

local animActive = false
local currentAction = nil
local lastHint = 0

local function loadAnimDict(dict)
  if HasAnimDictLoaded(dict) then return true end
  RequestAnimDict(dict)
  local t0 = GetGameTimer()
  while not HasAnimDictLoaded(dict) do
    Wait(10)
    if GetGameTimer() - t0 > 5000 then
      return false
    end
  end
  return true
end

local function clearMyAnim()
  ClearPedTasks(PlayerPedId())
  animActive = false
  currentAction = nil
end

local function selectAnimFor(action)
  local ped = PlayerPedId()
  local isMale = IsPedMale(ped)
  local set = AnimSets[action]
  if not set then return nil end
  return isMale and set.male or set.female
end

local function doAction(action)
  if not Config.Idle or not Config.Idle.Enabled then return end
  if animActive then return end

  local def = Config.Idle.Actions and Config.Idle.Actions[action]
  if not def then return end

  local ped = PlayerPedId()
  if IsPedInAnyVehicle(ped, false) then return end

  local anim = selectAnimFor(action)
  if not anim or not anim.dict or not anim.name then return end
  if not loadAnimDict(anim.dict) then return end

  animActive = true
  currentAction = action

  if def.startMessage and def.startMessage ~= "" then
    TriggerServerEvent('hMe:set', def.startMessage, 0)
  end

  TaskPlayAnim(ped, anim.dict, anim.name, 8.0, -8.0, anim.dur or -1, anim.flag or 1, 0.0, false, false, false)
  TriggerServerEvent('hIdle:syncAnim', anim)

  CreateThread(function()
    local stopKey = Config.Idle.StopKey or 73
    local hintInterval = Config.Idle.HintIntervalMs or 3000

    while animActive and currentAction == action do
      Wait(0)

      local now = GetGameTimer()
      if now - lastHint > hintInterval then
        lastHint = now
        BeginTextCommandDisplayHelp("STRING")
        AddTextComponentSubstringPlayerName("~INPUT_VEH_DUCK~ pour arrêter l'animation")
        EndTextCommandDisplayHelp(0, false, true, hintInterval)
      end

      DisableControlAction(0, 24, true)
      DisableControlAction(0, 25, true)
      DisableControlAction(0, 21, true)
      DisableControlAction(0, 22, true)
      DisableControlAction(0, 23, true)
      DisableControlAction(0, 37, true)
      DisableControlAction(0, 199, true)
      DisableControlAction(0, 200, true)

      if IsControlJustPressed(0, stopKey) then
        break
      end
    end

    if currentAction == action then
      clearMyAnim()
      if def.stopMessage and def.stopMessage ~= "" then
        TriggerServerEvent('hMe:set', def.stopMessage, Config.Idle.StopMessageDuration or 3000)
      else
        TriggerServerEvent('hMe:clear')
      end
    end
  end)
end

RegisterNetEvent('hIdle:playAnimOn', function(sourceServerId, anim)
  if not anim or not anim.dict or not anim.name then return end

  local tgt = GetPlayerFromServerId(sourceServerId)
  if tgt == -1 then return end

  local ped = GetPlayerPed(tgt)
  if not DoesEntityExist(ped) then return end

  if not loadAnimDict(anim.dict) then return end
  TaskPlayAnim(ped, anim.dict, anim.name, 8.0, -8.0, anim.dur or -1, anim.flag or 1, 0.0, false, false, false)
end)

CreateThread(function()
  if not Config.Idle or not Config.Idle.Actions then return end
  for key, def in pairs(Config.Idle.Actions) do
    if def.command and def.command ~= "" then
      RegisterCommand(def.command, function()
        doAction(key)
      end, false)
    end
  end
end)
