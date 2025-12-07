
-----------------------------------------------------------------------

local function getFile(path,name,id)
    local data,found
    if file.Exists(Format(path..".txt",name),"DATA") then
        data= util.JSONToTable(file.Read(Format(path..".txt",name),"DATA"))
        found = true
    end
    if not data and file.Exists(Format(path..".lua",name),"LUA") then
        --print(Format("Metrostroi: Loading default %s definition...",id))
        data= util.JSONToTable(file.Read(Format(path..".lua",name),"LUA"))
        found = true
    end
    if not found then
        print(Format("%s definition file not found: %s",id,Format(path,name)))
        return
    elseif not data then
        --print(Format("Parse error in %s %s definition JSON",id,Format(path,name)))
        return
    end
    return data
end

local function loadMonitors(name, keep)
    name = name or game.GetMap()

    local monitors_ents = ents.FindByClass("gmod_da_monitor")
    for k,v in pairs(monitors_ents) do SafeRemoveEntity(v) end

    if keep then return end
    local monitors = getFile("datrashkow_data/"..name.."/monitor","monitor","Monitor")
    if not monitors then return end

    for k,v in pairs(monitors) do
        local ent = ents.Create("gmod_da_monitor")
        if IsValid(ent) then
            ent:SetPos(v.Pos)
            ent:SetAngles(v.Angles)
            
            ent:SendUpdate()
            ent:Spawn()
			ent.Name = v.Name or "default"
        end
    end
    
end

hook.Add("Initialize", "Metrostroi_DAMonitorsLoad", function()
    timer.Simple(3.0, loadMonitors)
end)


timer.Simple(3, function()                  --Задержка после загрузки игры

local m_save = Metrostroi.Save
function Metrostroi.Save(name)
    m_save(name)

	if not file.Exists("datrashkow_data", "DATA") then
		file.CreateDir("datrashkow_data")
	end

	if not file.Exists("datrashkow_data/" .. game.GetMap(), "DATA") then
		file.CreateDir("datrashkow_data/" .. game.GetMap())
	end

    name = name or game.GetMap()

    -- Format signs, signal, switch data
    local monitors = {}
    local monitors_ents = ents.FindByClass("gmod_da_monitor")
    
    for k,v in pairs(monitors_ents) do
        table.insert(monitors, {
            Pos = v:GetPos(),
            Angles = v:GetAngles(),
			Name = v.Name
        })
    end
    local data = util.TableToJSON(monitors, true)
    file.Write(string.format("datrashkow_data/%s/monitor.txt", name), data)
end

local m_load = Metrostroi.Load
function Metrostroi.Load(name,keep_signs)
    m_load(name,keep_signs)
    loadMonitors(name,keep_signs)
end

end)                                        --Окончание тела функции с задержкой

Metrostroi.Monitor = {}