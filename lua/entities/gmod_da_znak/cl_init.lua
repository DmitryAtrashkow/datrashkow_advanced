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

include("shared.lua")

hook.Add("PostDrawOpaqueRenderables", "metrostroi_znak_debug_draw", function(isDD)
		if isDD then return end
		if GetConVarNumber("metrostroi_drawsignaldebug") == 0 then return end
		
		for _,self in pairs(ents.FindByClass("gmod_da_znak")) do
			local pos = self:LocalToWorld(Vector(0,0,0))
			local ang = self:LocalToWorldAngles(Angle(0,90,90))
			cam.Start3D2D(pos , ang, 0.25)
				surface.SetDrawColor(200, 255, 40, 50)
				surface.DrawRect(-40*4, -20*4, 80*4, 20*4)
				draw.SimpleText(
					self.mtable.model,         -- текст
					"DermaDefault",    -- шрифт
					0, -30,            -- позиция относительно центра
					Color(0, 50, 0),    -- цвет текста
					TEXT_ALIGN_CENTER,
					TEXT_ALIGN_CENTER
				)
			cam.End3D2D()
		end
end)

function ENT:Initialize()
end

function ENT:ReceiveUpdate()
    local left = self:GetNWBool("Left", false)
    local offset = self:GetNWVector("Offset", Vector(0, 0, 0))
    local angle = self:GetNWAngle("Angle", Angle(0, 0, 0))
    local rightNumber = self:GetNWString("RightNumber", "")
    local leftNumber = self:GetNWString("LeftNumber", "")
    local ModelT = self:GetNWString("Model", "")
	local modelNumber = self:GetNWString("modelNumber", "")
	local firstNumber = self:GetNW2String("firstNumber", "")
	local textSettings = self:GetNW2String("textSettings", "")
	local ModelTL = self:GetNWString("model_left")
	local noauto = self:GetNWBool("noauto")
	
	local Text1 = self:GetNWString("Text1")
	local Text2 = self:GetNWString("Text2")
	
	local posT = self:GetNWVector("posT", Vector(0, 0, 0))
	local anglesT = self:GetNWAngle("anglesT",  Angle(0, 0, 0))
	
	self.mtable = {
		model = ModelT,
		modelNumber = modelNumber,
		noauto = noauto,
		firstNumber = util.JSONToTable(firstNumber),
		textSettings = util.JSONToTable(textSettings),
		pos = posT,
		model_left = ModelTL,
		angles = anglesT,
		text1 = Text1,
		text2 = Text2
	}
	
	if (self.Left ~= left or self.Offset ~= offset or self.Angle ~= angle or self.RightNumber ~= rightNumber or self.LeftNumber ~= leftNumber) then
		self.Left = left
		self.Offset = offset
        self.Angle = angle
		self.RightNumber = rightNumber
		self.LeftNumber = leftNumber
        return true
	end

    return false
end 

function ENT:SetZnakModel()
	local pos = self.mtable.pos + self.Offset
	local angles = self.mtable.angles + self.Angle
	if not self.Left then
		self.ZnakModel = ClientsideModel(self.mtable.model, RENDERGROUP_OTHER)
	else
		local model = self.mtable.model
		if self.mtable.model_left and #self.mtable.model_left > 0 then model = self.mtable.model_left end
		self.ZnakModel = ClientsideModel(model, RENDERGROUP_OTHER)
		if self.mtable.model_left and #self.mtable.model_left > 0 then
			pos = self.mtable.pos + self.Offset + Vector(0,-180,0)
			angles = self.mtable.angles + self.Angle
		end
	end
	
	if self.ZnakModel then
		self.ZnakModel:SetParent(self)
		self.ZnakModel:SetPos(self:LocalToWorld(pos))
		self.ZnakModel:SetAngles(self:LocalToWorldAngles(angles))
	end
end

function ENT:SetRightNumberModels()
    self.RightNumberModels = { }

    if (self.RightNumber == "") then return end

    self.RightNumberModels = { }

    local format = "XXX"

    if (#self.RightNumber == 1) then format = "X"
    elseif (#self.RightNumber == 2) then format = "XX"    
    end
        
    for i=1, #format do
		local p = self.mtable.firstNumber[format].pos2 or self.mtable.firstNumber[format].pos
        local pos = Vector(p[1],p[2],p[3])
        local angles = Angle(self.mtable.firstNumber[format].angles[1],self.mtable.firstNumber[format].angles[2],self.mtable.firstNumber[format].angles[3])
		if angles == Angle(0,45,0) then 
			angles = angles + Angle(0, -270, 0) 
			pos = pos + Vector(5,11.5,0)
		end
		
		local d = self.mtable.firstNumber[format].pos2 and (self.mtable.firstNumber[format].dis[1] * -1) or self.mtable.firstNumber[format].dis[1]
        pos = pos + Vector(d,self.mtable.firstNumber[format].dis[2],self.mtable.firstNumber[format].dis[3]) * (i - 1)

        local model = ClientsideModel(self.mtable.modelNumber, RENDERGROUP_OTHER)
        model:SetParent(self.ZnakModel)
        model:SetPos(self.ZnakModel:LocalToWorld(pos))
        model:SetAngles(self.ZnakModel:LocalToWorldAngles(angles)) 
        model:SetSkin(self.RightNumber[i])    

        table.insert(self.RightNumberModels, model)
    end
end

function ENT:SetLeftNumberModels()
    self.LeftNumberModels = { }

    if (self.LeftNumber == "") then return end

    local format = "XXX"

    if (#self.LeftNumber == 1) then format = "X"
    elseif (#self.LeftNumber == 2) then format = "XX"    
    end
        
    for i=1, #format do
        local pos = Vector(self.mtable.firstNumber[format].pos[1],self.mtable.firstNumber[format].pos[2],self.mtable.firstNumber[format].pos[3])
		local baseangle = Angle(self.mtable.firstNumber[format].angles[1],self.mtable.firstNumber[format].angles[2],self.mtable.firstNumber[format].angles[3])
        local angles = baseangle + Angle(0, -90, 0) 

        if (format == "XX") then pos = pos + Vector(0.25, 1.25, 0)
        elseif (format == "X") then pos = pos + Vector(0, 3.5, 0)
        end

        pos = pos + Vector(self.mtable.firstNumber[format].dis[1],self.mtable.firstNumber[format].dis[2],self.mtable.firstNumber[format].dis[3]) * Vector(1, -1, 1) * (i - 1)

        local model = ClientsideModel(self.mtable.modelNumber, RENDERGROUP_OTHER)
		if model and self.ZnakModel then
			model:SetParent(self.ZnakModel)
			model:SetPos(self.ZnakModel:LocalToWorld(pos))
			model:SetAngles(self.ZnakModel:LocalToWorldAngles(angles)) 
			model:SetSkin(self.LeftNumber[i])
		end

        table.insert(self.LeftNumberModels, model)
    end
end


-- для знаков без "Левой" модели
function ENT:SetLeft()
    local oldPos = self:WorldToLocal(self.ZnakModel:GetPos())
    local oldAngles = self.ZnakModel:GetAngles()

    oldPos = (oldPos - self.Offset * 2) * Vector(1, -1, 1)

    self.ZnakModel:SetPos(self:LocalToWorld(oldPos))
	
	if not self.mtable.noauto then --вращать. если есть флаг то не вращать
		self.ZnakModel:SetAngles( self.ZnakModel:GetAngles() + Angle(0, 180, 0))
	end
end

-- небольшая рандомизация положения
function ENT:SetRand()
    local rand = math.random(-2, 2)
	if self.ZnakModel then
		self.ZnakModel:SetAngles(self.ZnakModel:GetAngles() + Angle(0, 0, rand))
	end
end

function ENT:MissingModel()
    if (not self.ZnakModel) then
        return true
    end
    if (not self.RightNumberModels) then
        return true
    end
    if (not self.LeftNumberModels) then
        return true
    end
    return false
end

function ENT:RemoveModels()
    if (self.RightNumberModels) then
        for _, model in ipairs(self.RightNumberModels) do SafeRemoveEntity(model) end
	end
    if (self.LeftNumberModels) then
        for _, model in ipairs(self.LeftNumberModels) do SafeRemoveEntity(model) end
    end

    SafeRemoveEntity(self.ZnakModel)

	self.ZnakModel = nil
    self.LeftNumberModels = nil
    self.RightNumberModels = nil
end

function ENT:OnRemove()
	self:RemoveModels()
end

function ENT:Think()
	local remodel
    
    self:NextThink(CurTime()+5)

	if self:IsDormant() or Metrostroi and Metrostroi.ReloadClientside then
		if IsValid(self.ZnakModel) then
			self:RemoveModels()
		end
		self.MustDraw = false
        
		return true
	else
		self.MustDraw = true
	end

    remodel = remodel or self:ReceiveUpdate() or self:MissingModel()
    
    if not self.mtable then return true end

    if (remodel) then
        
        self:RemoveModels()
		if not ((self.mtable.text1 and #self.mtable.text1 > 0) or (self.mtable.text2 and #self.mtable.text2 > 0)) then
			self:SetZnakModel()
			
			-- только для пикета
			self:SetRightNumberModels()
			self:SetLeftNumberModels()
			
			if (self.Left and not (self.mtable.model_left and #self.mtable.model_left > 0)) then
			   self:SetLeft() -- повернуть на 180 гр.
			end

			self:SetRand()
		end
    end
    
    return true
end


surface.CreateFont("StationBoardFont", {
	font = "MSF2",
	size = 80,
	antialias = true,
	additive = false,
	extended = true
})

local function WrapText(text, font, maxw)
	surface.SetFont(font)
	local words = string.Explode(" ", text)
	local lines, cur = {}, ""

	for _, w in ipairs(words) do
		local try = (cur == "" and w) or (cur .. " " .. w)
		local tw = surface.GetTextSize(try)
		if tw <= maxw then
			cur = try
		else
			if cur ~= "" then table.insert(lines, cur) end
			cur = w
		end
	end
	if cur ~= "" then table.insert(lines, cur) end
	return lines
end

function ENT:Draw()
	if self.mtable.textSettings and ((self.mtable.text1 and #self.mtable.text1 > 0) or (self.mtable.text2 and #self.mtable.text2 > 0)) then
		
		self:DrawModel()

	    -- Проверка расстояния
		local ply = LocalPlayer()
		if not IsValid(ply) then return end

		local p = ply:GetPos()
		local e = self:GetPos()

		-- Разница по осям
		local dx = math.abs(p.x - e.x)
		local dy = math.abs(p.y - e.y)
		local dz = math.abs(p.z - e.z)

		-- Если игрок слишком далеко — не рисуем
		if dx > 2048 or dy > 2048 or dz > 512 then
			return
		end
	
		local scale = math.Clamp(0.2, 0.05, 1)
		surface.SetFont("StationBoardFont")
		local _, lineh = surface.GetTextSize("Tg")

		local lineSpacing = lineh * 0.3
		local sides = {
			{
				pos = self:LocalToWorld(Vector(self.mtable.textSettings[1].pos[1],self.mtable.textSettings[1].pos[2],self.mtable.textSettings[1].pos[3])),
				ang = self:LocalToWorldAngles(Angle(0,0, 90)),
				text = self.mtable.text1
			},
			{
				pos = self:LocalToWorld(Vector(self.mtable.textSettings[2].pos[1],self.mtable.textSettings[2].pos[2],self.mtable.textSettings[2].pos[3])),
				ang = self:LocalToWorldAngles(Angle(0, 180, 90)),
				text = self.mtable.text2
			}
		}

		for _, side in ipairs(sides) do
			local pos, ang = side.pos, side.ang
			local maxTextPixels = 500

			local lines = WrapText(side.text, "StationBoardFont", maxTextPixels)
			local totalH = #lines * (lineh + lineSpacing)
			
			local sc = 0.12
			if #side.text > 9 then sc = 0.1 end
			cam.Start3D2D(pos, ang, scale * sc)
				surface.SetFont("StationBoardFont")
				surface.SetTextColor(0, 0, 0, 255)

				for i, line in ipairs(lines) do
					local w = surface.GetTextSize(line)
					local x = -w / 2
					local y = -(totalH / 2) + (i - 1) * (lineh + lineSpacing)
					surface.SetTextPos(x, y)
					surface.DrawText(line)
				end
			cam.End3D2D()
		end
	end
end
