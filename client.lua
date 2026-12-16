local validIcons = {fire=true,water=true,lightning=true,ice=true,leaf=true,rock=true,wind=true,blood=true,shadow=true,light=true,void=true,shield=true,healing=true,heart=true,skull=true,eye=true,sigil=true,moon=true,sun=true,sparkles=true,wand=true,potion=true,book=true,crystal=true,portal=true,chain=true,sword=true,fist=true,person=true,group=true,paw=true,car=true,key=true,bag=true,message=true,music=true,dice=true,clock=true,location=true,settings=true,chair=true,penis=true,pose=true,building=true,house=true,wave=true,handshake=true,laugh=true,angry=true,kiss=true,smoking=true,walk=true,dance=true,police_badge=true,siren=true,handcuffs=true,target=true,ambulance=true,medical=true,bandage=true,radio=true,bicycle=true,truck=true,airplane=true,boat=true,fuel=true,repair=true,speed=true,lock=true,phone=true,camera=true,food=true,drink=true,coffee=true,sleep=true,clothing=true,wallet=true,ghost=true,feather=true,hourglass=true,smoke=true,invisibility=true,mark=true,infinity=true,crown=true,door=true,flashlight=true,megaphone=true,hammer=true,gift=true,money=true,map=true,cancel=true}
local mode, held = nil, false
local releasing = false
local pages = {}
local function clean(data)
    local out = {}
    for i=1,12 do
        local v = type(data)=='table' and data[i] or nil
        local cmd = type(v)=='table' and type(v.command)=='string' and v.command or ''
        local label = type(v)=='table' and type(v.label)=='string' and v.label or ''
        cmd = cmd:sub(1,256):gsub('[\r\n%z]',''):gsub('^%s*/?%s*',''):gsub('%s+$','')
        local icon = type(v)=='table' and type(v.icon)=='string' and v.icon or ''
        local color = type(v)=='table' and type(v.color)=='string' and v.color or ''
        if not color:match('^#%x%x%x%x%x%x$') then color = '' end
        out[i] = {command=cmd,label=label:sub(1,48),icon=validIcons[icon] and icon or '',color=color}
    end
    return out
end
local function cleanPages(data)
    local out = {}
    if type(data)=='table' and type(data.pages)=='table' then
        for i=1,math.min(#data.pages, Config.MaxPages) do
            local v=data.pages[i]
            if type(v)=='table' then
                local name=type(v.name)=='string' and v.name:sub(1,48) or ''
                out[#out+1]={name=name,slots=clean(v.slots)}
            end
        end
    else
        out[1]={name='',slots=clean(data)}
    end
    if #out==0 then out[1]={name='',slots=clean({})} end
    return out
end
local profile, session = nil, 0
local core
local movement = {21,22,30,31,32,33,34,35}
local attacks = {24,25,140,141,142,257,263,264}
local unloaded = false
local function identity()
    local provider = Config.CharacterProvider or 'auto'
    if provider == 'standalone' then return 'standalone' end
    local resource = Config.QBCoreResource or 'qb-core'
    if provider == 'qbcore' or GetResourceState(resource) == 'started' then
        if GetResourceState(resource) ~= 'started' then return nil end
        local ok, id = pcall(function()
            if unloaded then return nil end
            core = core or exports[resource]:GetCoreObject()
            local data = core.Functions.GetPlayerData()
            return data and data.citizenid
        end)
        if ok and type(id)=='string' and id~='' then return 'qb:'..id end
        return nil
    end
    return 'standalone'
end
local function storageKey(id)
    return id=='standalone' and 'hexbinds_slots_v1' or 'hexbinds_character_v1:'..id
end
local function close()
    releasing = false
    mode = nil
    SetNuiFocus(false,false)
    SetNuiFocusKeepInput(false)
    SendNUIMessage({action='close'})
end
local function refreshProfile()
    local id = identity()
    if id ~= profile then
        if mode then close() end
        held = false
        profile = id
        local ok, saved = pcall(json.decode, id and GetResourceKvpString(storageKey(id)) or '[]')
        pages = cleanPages(ok and saved or {})
    end
    return id ~= nil
end
local function validSession(data)
    return refreshProfile() and mode ~= nil and data.session == session
end
RegisterNetEvent('QBCore:Client:OnPlayerUnload', function()
    unloaded = true
    if mode then close() end
    profile, held, pages = nil, false, cleanPages({})
end)
RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function() unloaded = false; refreshProfile() end)
local function open(which)
    if not refreshProfile() or mode then return end
    session = session + 1
    mode = which
    SetNuiFocus(true,true)
    SetNuiFocusKeepInput(which=='radial')
    SendNUIMessage({action=which,pages=pages,maxPages=Config.MaxPages,session=session})
    if which=='radial' then
        CreateThread(function()
            local activeSession = session
            local nextCheck = GetGameTimer() + 1000
            while mode=='radial' and session==activeSession do
                local now = GetGameTimer()
                if now >= nextCheck then
                    nextCheck = now + 1000
                    if not refreshProfile() or mode~='radial' then break end
                end
                DisableAllControlActions(0)
                DisableAllControlActions(1)
                DisableAllControlActions(2)
                -- Allow on-foot movement only; keep camera, combat and interactions blocked.
                for _, control in ipairs(movement) do
                    EnableControlAction(0, control, true)
                end
                DisablePlayerFiring(PlayerId(),true)
                Wait(0)
            end
            -- Suppress the closing click for a few frames.
            for i=1,5 do
                DisablePlayerFiring(PlayerId(),true)
                for _,c in ipairs(attacks) do DisableControlAction(0,c,true) end
                Wait(0)
            end
        end)
    end
end
RegisterCommand('+hexbinds_radial',function()
    if held then return end
    if not refreshProfile() then return end
    held=true
    open('radial')
end,false)
RegisterCommand('-hexbinds_radial',function()
    held=false
    if mode~='radial' or releasing then return end
    releasing=true
    local activeSession=session
    SendNUIMessage({action='releaseSelect',session=activeSession})
    SetTimeout(500,function()
        if mode=='radial' and releasing and session==activeSession then close() end
    end)
end,false)
RegisterKeyMapping('+hexbinds_radial','Hex-Binds: hold radial menu',Config.DefaultMapper,Config.DefaultKey)
RegisterCommand(Config.EditorCommand,function()
    if mode=='radial' then close() end
    open('editor')
end,false)
RegisterNUICallback('release',function(data,cb)
    if mode=='radial' and data.session==session then held=false; close() end
    cb({ok=true})
end)
RegisterNUICallback('releaseSelect',function(data,cb)
    if not validSession(data) or mode~='radial' or not releasing then cb({ok=false}); return end
    local i, page=tonumber(data.index),tonumber(data.page)
    local slot=i and page and pages[page] and pages[page].slots[i]
    local cmd=slot and slot.command or ''
    close()
    cb({ok=true})
    if cmd~='' then ExecuteCommand(cmd) end
end)
RegisterNUICallback('close',function(_,cb) close(); cb({ok=true}) end)
RegisterNUICallback('save',function(data,cb)
    if not validSession(data) or mode~='editor' then cb({ok=false}); return end
    pages=cleanPages({pages=data.pages})
    SetResourceKvp(storageKey(profile),json.encode({pages=pages}))
    close(); cb({ok=true})
end)
RegisterNUICallback('select',function(data,cb)
    local i=tonumber(data.index)
    local page=tonumber(data.page)
    if not validSession(data) or mode~='radial' or not held or not i or i%1~=0 then cb({ok=false}); return end
    local slots=page and pages[page] and pages[page].slots or {}
    if not slots[i] then cb({ok=false}); return end
    local cmd=slots[i].command
    if cmd=='' then cb({ok=false}); return end
    if Config.CloseAfterSelection then close() end
    cb({ok=true})
    ExecuteCommand(cmd)
end)
AddEventHandler('onResourceStop',function(name)
    if name==GetCurrentResourceName() and mode then close() end
end)

AddEventHandler('onClientResourceStop',function(name)
    if name==(Config.QBCoreResource or 'qb-core') then
        core=nil
        if mode then close() end
        profile,held=nil,false
    end
end)
AddEventHandler('onClientResourceStart',function(name)
    if name==(Config.QBCoreResource or 'qb-core') then
        core=nil; unloaded=false
        refreshProfile()
    end
end)
