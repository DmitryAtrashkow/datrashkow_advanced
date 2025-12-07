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

AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")
include("shared.lua")
util.AddNetworkString("metrostroi-da-znak")
   
local models = {  
	"models/mn_signs/mn_picket.mdl",                                   
	"models/mn_signs/mn_picket_t.mdl",       
}
--ZnakTypesTable = {} 
--if not ZnakTypesTable then
	local dataPath = "datrashkow_data/znak_types.txt"
	local content = file.Read(dataPath, "DATA") -- "DATA"
	ZnakTypesTable = {} 
 
	if content then
		ZnakTypesTable = util.JSONToTable(content) or {}
	else
		print("Ошибка: не найден файл конфигурации знаков... data/znak_types.txt")
	end
--end

function ENT:Initialize()
	self:DrawShadow(false)
	self:SendUpdate()
	--[[
	self:PhysicsInit(SOLID_VPHYSICS)
	self:SetMoveType(MOVETYPE_VPHYSICS)
	self:SetSolid(SOLID_VPHYSICS)
	self:SetUseType(SIMPLE_USE)
	  
	local phys = self:GetPhysicsObject()
	if IsValid(phys) then phys:Wake() end
	--]]
end                      
                                       
function ENT:OnRemove()
end 

function ENT:Think()
end

function ENT:SendUpdate()
	self:SetNWVector("Offset", Vector(0, self.YOffset or 0, self.ZOffset or 0))
	self:SetNWAngle("Angle", Angle(self.PAngle or 0, self.YAngle or 0, 0))
	self:SetNWBool("Left", self.Left or false)
	for k,v in pairs(ZnakTypesTable) do
		if v.sysname == self.sysname then
			self:SetNWString("Model", v.model or "")
			self:SetNWVector("posT", Vector(v.pos[1],v.pos[2],v.pos[3]) or Vector(0,0,0))
			self:SetNWAngle("anglesT", Angle(v.angles[1],v.angles[2],v.angles[3]) or Angle(0,0,0))
			if v.modelNumber and v.firstNumber then
				self:SetNWString("modelNumber", v.modelNumber or "")
				self:SetNW2String("firstNumber", util.TableToJSON(v.firstNumber or {}) or "")                          
				    
				
				self:SetNWString("RightNumber", self.RightNumber or "")
				self:SetNWString("LeftNumber", self.LeftNumber or "")
			end
			if v.model_left then
				self:SetNWString("model_left", v.model_left or "")
			end
			if v.noauto then
				self:SetNWBool("noauto", v.noauto)
			end
			if self.Text1 and #self.Text1 > 0 then
				self:SetNWString("Text1", self.Text1)
			end
			if self.Text2 and #self.Text2 > 0 then
				self:SetNWString("Text2", self.Text2)
			end
			if v.textSettings then
				self:SetNW2String("textSettings", util.TableToJSON(v.textSettings or {}) or "")
				self:SetModel(v.model) 
			end
		end
	end
end
 