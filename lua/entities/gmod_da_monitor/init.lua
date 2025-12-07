AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")
include("shared.lua")
util.AddNetworkString("metrostroi-da-monitor")
util.AddNetworkString("OpenMonitorFrame")

function ENT:Initialize()    
	self:SetModel("models/datrashkow/screen.mdl")
    self:SetMoveType(MOVETYPE_NONE)
    self:SetSolid(SOLID_VPHYSICS)
    self:PhysicsInit(SOLID_VPHYSICS)
    self:DrawShadow(false)
	self:SetPos(self:GetPos() + Vector(0,0,4.7))
	self:SendUpdate()
	-- Создаём кресло
    self.Seat = ents.Create("prop_vehicle_prisoner_pod")
    if IsValid(self.Seat) then
        self.Seat:SetModel("models/nova/jeep_seat.mdl")
		local offset = Vector(0, 50, -40) -- X = вперёд, Y = вбок, Z = вверх

		-- Установка позиции и углов
		self.Seat:SetPos(self:LocalToWorld(offset))
		self.Seat:SetAngles(self:GetAngles() + Angle(0,180,0))
        self.Seat:Spawn()
        self.Seat:Activate()

        local phys = self.Seat:GetPhysicsObject()
        if IsValid(phys) then
            phys:EnableMotion(false)
        end

        self.Seat:SetKeyValue("vehiclescript", "scripts/vehicles/prisoner_pod.txt")
        self.Seat:SetKeyValue("limitview", "0")
        self.Seat:SetKeyValue("vehicleslocked", "0")
        self.Seat:SetParent(self)
		
    end
	
end

function ENT:OnRemove()
    if IsValid(self.Seat) then
        self.Seat:Remove()
    end
end

function ENT:Think()
	self:SendUpdate()
end

function ENT:SendUpdate()
	self:SetNW2Int("WidthUnits", 18)
	self:SetNW2Int("HeightUnits", 15.7)
	self:SetNW2Int("MonitorHeight", 1080)
	self:SetNW2Int("MonitorWidth", 1920)
	self:SetNW2String("Name", self.Name or "default")
end

hook.Remove("PlayerEnteredVehicle", "MonitorSeatCheck")
hook.Add("PlayerEnteredVehicle", "MonitorSeatCheck", function(ply, veh, role)
    if not IsValid(ply) or not IsValid(veh) then return end
    if veh:GetClass() ~= "prop_vehicle_prisoner_pod" then return end

    local parent = veh:GetParent()
    if IsValid(parent) and parent:GetClass() == "gmod_da_monitor" then
        net.Start("OpenMonitorFrame")
        net.WriteEntity(parent) -- передаём ссылку на монитор
        net.Send(ply)
    end
end)