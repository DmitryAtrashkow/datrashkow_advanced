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

TOOL.Category   = "Metro"
TOOL.Name       = "DAtrashkow Znak Tool"
TOOL.Command    = nil
TOOL.ConfigName = ""
TOOL.Information = {
	{ name = "left" },
	{ name = "right" },
	{ name = "reload" }
}

TOOL.noleft = false
TOOL.showVNumbers = false
TOOL.oldVLangValue = "RU"
if CLIENT then
	language.Add("Tool.znak.name", "DAtrashkow Znak Tool")
	language.Add("Tool.znak.desc", "Sets znaks")
	language.Add("Tool.znak.left", "Set/Update")
	language.Add("Tool.znak.right", "Remove")
	language.Add("Tool.znak.reload", "Scan")
end

if SERVER then 
	util.AddNetworkString("metrostroi-stool-da-znak")
	util.AddNetworkString("metrostroi-stool-da-znaktypes") 
	local dataPath = "datrashkow_data/znak_types.txt"
	local content = file.Read(dataPath, "DATA") -- "DATA" = папка garrysmod/data
	local ZnakTypesTable = {}

	if content then
		ZnakTypesTable = util.JSONToTable(content) or {}
	else
		print("Ошибка: не найден файл конфигурации знаков... data/znak_types.txt")
	end
	
	net.Receive( "metrostroi-stool-da-znaktypes", function( len, ply )
		net.Start( "metrostroi-stool-da-znaktypes" )
		net.WriteTable(ZnakTypesTable)
		net.Send(ply)
	end)
	
	hook.Add( "PlayerInitialSpawn", "znaktoolstart", function( ply )
		net.Start( "metrostroi-stool-da-znaktypes" )
			net.WriteTable(ZnakTypesTable)
		net.Send(ply)
	end)
	
end

function TOOL:SpawnZnak(ply,trace,param)
    local pos = trace.HitPos
	local base = trace.HitNormal:Angle()
	local look = ply:EyeAngles()
    -- Use some code from rerailer
	local tr = Metrostroi.RerailGetTrackData(pos,ply:GetAimVector())
	
    --if not tr then return end

    -- Create self.Znak entity
    local ent
    local found = false
    local entlist = ents.FindInSphere(pos,64)
    for k,v in pairs(entlist) do
        if v:GetClass() == "gmod_da_znak" then
            ent = v
            found = true
        end
    end

    if not ent then ent = ents.Create("gmod_da_znak") end
    if IsValid(ent) then
		for k,v in pairs(ZnakTypesTable) do
			if v.sysname == self.Znak.sysname then
				if v.norerail or not tr then -- без рераила
					ent:SetPos(trace.HitPos + trace.HitNormal + Vector (v.pos[1], v.pos[2], v.pos[3]))
					local off = Angle(v.angles[1], v.angles[2], v.angles[3])
					if not v.textSettings then
						off.p = off.p + 90
						off.y = off.y + 90
					end
					ent:SetAngles(Angle(
						base.p + off.p,
						look.y + off.y,
						base.r + off.r
					))
				else -- рераил
					ent:SetPos(tr.centerpos - tr.up * 9.5)
					ent:SetAngles((-tr.right):Angle() + Angle(0,90,0))
				end
			end
		end
        ent.Left = self.Znak.Left
        ent.YOffset = self.Znak.YOffset
        ent.ZOffset = self.Znak.ZOffset
        ent.PAngle = self.Znak.PAngle
        ent.YAngle = self.Znak.YAngle
        ent.RightNumber = self.Znak.RightNumber

		ent.sysname = self.Znak.sysname
		
        ent.LeftNumber = self.Znak.LeftNumber
		
		ent.Text1 = self.Znak.Text1
		ent.Text2 = self.Znak.Text2
		
        ent:SendUpdate()

        if not found then
            ent:Spawn()
            -- Add to undo
            undo.Create("znak")
                undo.AddEntity(ent)
                undo.SetPlayer(ply)
            undo.Finish()
        end
    end
    return ent
end

function TOOL:GetZnak(ply,trace)
    local ent
    local pos = trace.HitPos

    local entlist = ents.FindInSphere(pos,64)
    for k,v in pairs(entlist) do
        if v:GetClass() == "gmod_da_znak" then
            ent = v
        end
    end

    return ent
end

function TOOL:LeftClick(trace)
    if CLIENT then
        return true
    end

    local ply = self:GetOwner()
    if (ply:IsValid()) and (not ply:IsAdmin()) then return false end
    if not trace then return false end
    if trace.Entity and trace.Entity:IsPlayer() then return false end
  
     ent = self:SpawnZnak(ply,trace)

    return true
end


function TOOL:RightClick(trace)
    if CLIENT then
        return true
    end

    local ply = self:GetOwner()
    if (ply:IsValid()) and (not ply:IsAdmin()) then return false end
    if not trace then return false end
    if trace.Entity and trace.Entity:IsPlayer() then return false end

    local entlist = ents.FindInSphere(trace.HitPos,(self.Type == 3 and self.Auto.Type == 5) and 192 or 64)
    for k,v in pairs(entlist) do
        if v:GetClass() == "gmod_da_znak" then
            if IsValid(v) then SafeRemoveEntity(v) end
        end
    end
    return true
end

function TOOL:Reload(trace)
    if CLIENT then return true end
    
    local ply = self:GetOwner()
    
    if not trace then return false end
    if trace.Entity and trace.Entity:IsPlayer() then return false end
    
    local ent = self:GetZnak(ply, trace)

    if (not ent ) then return true end

    self.Znak.Left = ent.Left
    self.Znak.YOffset = ent.YOffset
    self.Znak.ZOffset = ent.ZOffset
    self.Znak.PAngle = ent.PAngle
    self.Znak.YOffset = ent.YOffset 
    self.Znak.RightNumber = ent.RightNumber
    self.Znak.LeftNumber = ent.LeftNumber

    if (self.Znak.RightNumber ~= self.Znak.LeftNumber) then
        self.Znak.LeftNumberCheck = true   
    end

    net.Start("metrostroi-stool-da-znak")
        net.WriteTable(self.Znak)
    net.Send(self:GetOwner())

    return true
end

function TOOL:SendSettings()
    if not self.Znak then return end

    net.Start("metrostroi-stool-da-znak")
        net.WriteTable(self.Znak)
    net.SendToServer()
end

net.Receive("metrostroi-stool-da-znak", function(_, ply)
    local TOOL = LocalPlayer and LocalPlayer():GetTool("da_znaktool") or ply:GetTool("da_znaktool")
    TOOL.Znak = net.ReadTable()
    if CLIENT then
        NeedUpdate = true
    end
end)

if CLIENT then
	net.Receive( "metrostroi-stool-da-znaktypes", function( len, ply )
		local TOOL = LocalPlayer and LocalPlayer():GetTool("da_znaktool") or ply:GetTool("da_znaktool")
		TOOL.ZnakTypesTable = net.ReadTable()
		if TOOL.VZnakType then
			TOOL.VZnakType:Clear()
		end
		
		TOOL.categories = {
			RU = {},
			EN = {}
		}
		local catExists = {
			RU = {},
			EN = {}
		}
		for _, sign in pairs(TOOL.ZnakTypesTable) do
			if sign.category then
				local ru = sign.category.RU
				local en = sign.category.EN

				if ru and not catExists.RU[ru] then
					table.insert(TOOL.categories.RU, ru)
					catExists.RU[ru] = true
				end

				if en and not catExists.EN[en] then
					table.insert(TOOL.categories.EN, en)
					catExists.EN[en] = true
				end
			end
		end
		table.insert(TOOL.categories.RU, "Прочее")
		table.insert(TOOL.categories.EN, "Other")
	end )
end

local znaklangs = {"RU","EN"}

function TOOL:FindCatNameInNewLang(oldlang, newlang, cat)
	local result
	if oldlang and newlang then
		for k,v in pairs(self.categories[oldlang]) do
			if v == cat then
				result = self.categories[newlang][k]
			end
		end
	end
	if result and #result > 0 then return result end
end

function TOOL:FindZnakTypeNameInNewLang(oldlang, newlang, znaktype)
	local result
	if oldlang and newlang then
		for k,v in pairs(self.ZnakTypesTable) do
			if v.name[oldlang] == znaktype then
				result = v.name[newlang]
			end
		end
	end
	if result and #result > 0 then return result end
end


function TOOL:RebuildCategories(oldlang, newlang)
    self.VCat:Clear()
	
    if not self.categories or not self.VLangValue then return end
	
	local tolang = self.VLangValue or "RU"
	
    for _, cat in ipairs(self.categories[self.VLangValue]) do
		if oldlang and newlang then
			self.VCat:AddChoice(self:FindCatNameInNewLang(oldlang, newlang, cat))
		else
			self.VCat:AddChoice(cat)
		end
    end

    if self.VCatValue then
		if oldlang and newlang then
			self.VCat:ChooseOption(self:FindCatNameInNewLang(oldlang, newlang, self.VCatValue))
		else
			self.VCat:ChooseOption(self.VCatValue)
		end
    end
end

function TOOL:RebuildZnakTypeList(oldlang,newlang)
    self.VZnakType:Clear()
	local tool = self
    if not self.ZnakTypesTable then return end
    if not self.VLangValue or not self.VCatValue then return end
	
    for _, zn in ipairs(self.ZnakTypesTable) do
        if zn.category and zn.category[self.VLangValue] == self.VCatValue then
			if oldlang and newlang then
				self.VZnakType:AddChoice(zn.name[self.VLangValue], zn.sysname)
			else
				self.VZnakType:AddChoice(zn.name[self.VLangValue], zn.sysname)
			end
        else
			if not zn.category and (self.VCatValue == "Other" or self.VCatValue == "Прочее") then
				if oldlang and newlang then
					self.VZnakType:AddChoice(zn.name[self.VLangValue], zn.sysname)
				else
					self.VZnakType:AddChoice(zn.name[self.VLangValue], zn.sysname)
				end
			end
		end
    end

    if self.VZnakTypeValue then
		if oldlang and newlang then
			self.VZnakType:ChooseOption(self:FindZnakTypeNameInNewLang(oldlang, newlang, self.VZnakTypeValue))
		else
			self.VZnakType:ChooseOption(self.VZnakTypeValue)
		end
	end
end


function TOOL:CreateElements()
    local tool = self
    local CPanel = controlpanel.Get("da_znaktool")
    tool.CPanel = CPanel
    if not CPanel then return end

    CPanel:ClearControls()

    -------------------------------------------------------
    -- Combo: Language
    -------------------------------------------------------
    tool.VLang = vgui.Create("DComboBox")
    tool.VLang:SetValue(tool.VLangValue or "RU")
    tool.VLang:SetSortItems(false)
    tool.VLang:SetFont("DermaDefaultBold")

    for _, lang in ipairs({"RU","EN"}) do
        tool.VLang:AddChoice(lang)
    end

	function tool.VLang:OnSelect(_, text)
		tool:RebuildCategories(tool.VLangValue,text)      -- обновляем категории на новом языке
		local oldlang = tool.VLangValue
		tool.VLangValue = text
		tool:RebuildZnakTypeList(oldlang,text)    -- обновляем список ZnakType для выбранной категории
	end

    CPanel:AddItem(tool.VLang)

    -------------------------------------------------------
    -- Combo: Category
    -------------------------------------------------------
    tool.VCat = vgui.Create("DComboBox")
    tool.VCat:SetFont("DermaDefaultBold")
    tool.VCat:SetSortItems(false)

    function tool.VCat:OnSelect(_, text)
        tool.VCatValue = text
        tool:RebuildZnakTypeList()
    end

    CPanel:AddItem(tool.VCat)

    -------------------------------------------------------
    -- Combo: Znak Type
    -------------------------------------------------------
    tool.VZnakType = vgui.Create("DComboBox")
    tool.VZnakType:SetFont("DermaDefaultBold")
    tool.VZnakType:SetSortItems(false)

    function tool.VZnakType:OnSelect(_, text, data)
        tool.VZnakTypeValue = text

        for _, v in pairs(tool.ZnakTypesTable or {}) do
            if v.sysname == data then
                tool.Znak.sysname   = v.sysname
                tool.showVNumbers   = v.modelNumber and true or false
                tool.noleft         = not v.noleft
                tool.showVText      = v.textSettings and true or false

                if not tool.showVText then
                    tool.Znak.Text1 = ""
                    tool.Znak.Text2 = ""
                end

                tool:SendSettings()
                tool:BuildCPanelCustom()
                break
            end
        end
    end

    CPanel:AddItem(tool.VZnakType)
	
	if tool.showVText == true then
		-------------------------------------------------------
		-- Panel: Text inputs (Text1 / Text2)
		-------------------------------------------------------
		tool.textPanel = vgui.Create("DPanel")
		tool.textPanel:SetTall(60)
		tool.textPanel.Paint = function() end

		tool.VText1 = vgui.Create("DTextEntry", tool.textPanel)
		tool.VText1:SetPlaceholderText("Текст 1")
		tool.VText1:SetValue(tool.Znak.Text1 or "")
		tool.VText1:SetSize(260, 20)
		tool.VText1:SetPos(0, 0)
		function tool.VText1:OnChange()
			tool.Znak.Text1 = self:GetValue()
			tool:SendSettings()
		end

		tool.VText2 = vgui.Create("DTextEntry", tool.textPanel)
		tool.VText2:SetPlaceholderText("Текст 2")
		tool.VText2:SetValue(tool.Znak.Text2 or "")
		tool.VText2:SetSize(260, 20)
		tool.VText2:SetPos(0, 30)
		function tool.VText2:OnChange()
			tool.Znak.Text2 = self:GetValue()
			tool:SendSettings()
		end

		CPanel:AddItem(tool.textPanel)
	end
	
	if tool.showVNumbers == true then
		-------------------------------------------------------
		-- Panel: Numbers (LeftNumber / RightNumber)
		-------------------------------------------------------
		tool.numbersPanel = vgui.Create("DPanel")
		tool.numbersPanel:SetTall(40)
		tool.numbersPanel.Paint = function() end

		local numLabel = vgui.Create("DLabel", tool.numbersPanel)
		numLabel:SetText("Настройки знаков с числами")
		numLabel:SetFont("DermaDefaultBold")
		numLabel:SetColor(Color(0, 0, 0))  -- черный цвет
		numLabel:SizeToContents()
		numLabel:SetPos(0, 0)

		tool.VRightNum = vgui.Create("DTextEntry", tool.numbersPanel)
		tool.VRightNum:SetPlaceholderText("Номер справа")
		tool.VRightNum:SetValue(tool.Znak.RightNumber or "")
		tool.VRightNum:SetPos(0, 20)
		tool.VRightNum:SetSize(80, 20)
		function tool.VRightNum:OnChange()
			local value = self:GetValue():gsub("%D", ""):sub(1,2)
			self:SetText(value)
			self:SetCaretPos(#value)
			tool.Znak.RightNumber = value
			tool:SendSettings()
		end

		tool.VLeftNum = vgui.Create("DTextEntry", tool.numbersPanel)
		tool.VLeftNum:SetPlaceholderText("Номер слева")
		tool.VLeftNum:SetValue(tool.Znak.LeftNumber or "")
		tool.VLeftNum:SetPos(90, 20)
		tool.VLeftNum:SetSize(80, 20)
		function tool.VLeftNum:OnChange()
			local value = self:GetValue():gsub("%D", ""):sub(1,2)
			self:SetText(value)
			self:SetCaretPos(#value)
			tool.Znak.LeftNumber = value
			tool:SendSettings()
		end

		CPanel:AddItem(tool.numbersPanel)
	end
	
	if tool.noleft == true then
		-------------------------------------------------------
		-- Checkbox: Left side
		-------------------------------------------------------
		tool.VLeftOC = vgui.Create("DCheckBoxLabel")
		tool.VLeftOC:SetText("Левосторонний")
		tool.VLeftOC:SetValue(tool.Znak.Left or false)
		tool.VLeftOC:SizeToContents()
		
		if IsValid(tool.VLeftOC.Label) then
			tool.VLeftOC.Label:SetColor(Color(0, 0, 0))
		end
		
		function tool.VLeftOC:OnChange(new)
			tool.Znak.Left = new
			tool:SendSettings()
		end
		CPanel:AddItem(tool.VLeftOC)
	end
    -------------------------------------------------------
    -- Sliders
    -------------------------------------------------------

	local function AddSlider(var, name, min, max)
		local s = vgui.Create("DNumSlider")
		s:SetText(name)
		s:SetMin(min)
		s:SetMax(max)
		s:SetDecimals(0)
		s:SetValue(tool.Znak[var] or 0)
		
		-- Установка черного цвета текста слайдера
		if IsValid(s.Label) then
			s.Label:SetColor(Color(0, 0, 0))
		end
		if IsValid(s.TextArea) then
			s.TextArea:SetTextColor(Color(0, 0, 0))
		end

		function s:OnValueChanged(val)
			tool.Znak[var] = val
			tool:SendSettings()
		end

		CPanel:AddItem(s)
		return s
	end


    tool.VYOffT  = AddSlider("YOffset",  "Смещение Y", -200, 200)
    tool.VZOffT  = AddSlider("ZOffset",  "Смещение Z", -200, 200)
    tool.VPAngle = AddSlider("PAngle",   "Поворот вперёд/назад", -10, 10)
    tool.VYAngle = AddSlider("YAngle",   "Поворот влево/вправо", -15, 15)

    -------------------------------------------------------
    -- Первичная инициализация списков
    -------------------------------------------------------
    tool:RebuildCategories()
    tool:RebuildZnakTypeList()
end



function TOOL:UpdateInfo()
	local tool = self
	if not tool.ZnakTypesTable or #tool.ZnakTypesTable < 1 then
		net.Start("metrostroi-stool-da-znaktypes") 
			net.WriteBool(true)
		net.SendToServer()
	end
end

function TOOL:BuildCPanelCustom()
    local tool = self
    local CPanel = controlpanel.Get("da_znaktool")
    if not CPanel then return end

    -- Чистим старые элементы
    CPanel:ClearControls()

    -- Заголовок
    CPanel:AddControl("Header", {
        Text = "#Tool.znak.name",
        Description = "#Tool.znak.desc"
    })

    -- Создаем все элементы
    tool:CreateElements()
end

TOOL.NotBuilt = true

function TOOL:Think()
    if CLIENT and (self.NotBuilt or NeedUpdate) then
        self.Znak = self.Znak or util.JSONToTable(string.Replace(GetConVarString("da_znaktool"),"'","\"")) or {}
        self:SendSettings()
        self:BuildCPanelCustom()
		self:UpdateInfo()
        self.NotBuilt = false
        NeedUpdate = false
    end
end

function TOOL.BuildCPanel(panel)
    panel:AddControl("Header", { Text = "#Tool.znak.name", Description = "#Tool.znak.desc" })
    if not self then return end
    self:BuildCPanelCustom()
end