-----------------------------------------------------------------------
--  			Творческое объединение "MetroPack"
--	Скрипт написан в 2021 году для аддона Metrostroi.
--	Аддон реализует необходимую логику для пикетов.
--	Автор: 	klusandr
--	Steam: 	https://steamcommunity.com/id/andr47/
--	VK:		https://vk.com/andreyklysevich
--
--	Дополнено Дмитрием Атрашковым в 2025 году для аддона "Путевые знаки для Metrostroi"
--	https://t.me/datrashkow_home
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

local function loadZnak(name, keep)
    name = name or game.GetMap()

    local znak_ents = ents.FindByClass("gmod_da_znak")
    for k,v in pairs(znak_ents) do SafeRemoveEntity(v) end

    if keep then return end
    local znak = getFile("datrashkow_data/"..name.."/znak","znak","znak")
    if not znak then return end

    for k,v in pairs(znak) do
        local ent = ents.Create("gmod_da_znak")
        if IsValid(ent) then
            ent:SetPos(v.Pos)
            ent:SetAngles(v.Angles)
            
            ent.YOffset = v.YOffset or 0
            ent.ZOffset = v.ZOffset or 0
            ent.PAngle = v.PAngle or 0
            ent.YAngle = v.YAngle or 0
            ent.Left = v.Left or false 
            ent.RightNumber = v.RightNumber or ""
            ent.LeftNumber = v.LeftNumber or ""
			ent.sysname = v.sysname or ""
			ent.Text1 = v.Text1 or ""
			ent.Text2 = v.Text2 or ""
            ent:SendUpdate()
            ent:Spawn()
        end
    end
    
end

hook.Add("Initialize", "Metrostroi_DAZnakLoad", function()
    timer.Simple(2.0, loadZnak)
end)


timer.Simple(2, function()                  --Задержка после загрузки игры

local m_save = Metrostroi.Save
function Metrostroi.Save(name)
    m_save(name)

    if not file.Exists("datrashkow_data","DATA") or file.Exists("datrashkow_data/"..game.GetMap(),"DATA") then
        file.CreateDir("datrashkow_data")
		file.CreateDir("datrashkow_data/"..game.GetMap())
    end
    name = name or game.GetMap()

    -- Format signs, signal, switch data
    local znak = {}
    local znak_ents = ents.FindByClass("gmod_da_znak")
    
    for k,v in pairs(znak_ents) do
        table.insert(znak, {
            Pos = v:GetPos(),
            Angles = v:GetAngles(),
            YOffset = (v.YOffset ~= 0) and v.YOffset or nil,
            ZOffset = (v.ZOffset ~= 0) and v.ZOffset or nil,
            PAngle = (v.PAngle ~= 0) and v.PAngle or nil,
            YAngle = (v.YAngle ~= 0) and v.YAngle or nil,
            Left = (v.Left ~= false) and v.Left or nil,
			Text1 = v.Text1,
			Text2 = v.Text2,
            RightNumber = v.RightNumber,
            LeftNumber = v.LeftNumber,
			sysname = v.sysname,
        })
    end
    local data = util.TableToJSON(znak, true)
    file.Write(string.format("datrashkow_data/%s/znak.txt", name), data)
end

local m_load = Metrostroi.Load
function Metrostroi.Load(name,keep_signs)
    m_load(name,keep_signs)
    loadZnak(name,keep_signs)
end

end)                                        --Окончание тела функции с задержкой

Metrostroi.Znak = {}

function Metrostroi.Znak.TeleportTo(ply, rightNum, leftNum)
    leftNum = leftNum or rightNum

    if (rightNum == nil) then return end

    local entList = ents.FindByClass("gmod_da_znak")

    for _, ent in pairs(entList) do
        if (ent.RightNumber == rightNum and ent.LeftNumber == leftNum) then
            ply:SetPos(ent:GetPos() + Vector(0, 0, 20))
        end
    end
end

concommand.Add("da_znak_tp", function (ply, _, args)
    local rightNum = args[2] or args[1]
    local leftNum = args[1]

    Metrostroi.Znak.TeleportTo(ply, rightNum, leftNum)
end)

