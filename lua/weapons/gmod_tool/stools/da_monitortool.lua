-----------------------------------------------------------------------
--  			www.datrashkow.ru
--	Скрипт написан в 2025 году для аддона Metrostroi.
--	Аддон добавляет тул для спавна мониторов.
--	Автор: 	Dmitry_Atrashkow
--  https://t.me/datrashkow_home
-----------------------------------------------------------------------

TOOL.Category   = "Metro"
TOOL.Name       = "DAtrashkow Monitor Tool"
TOOL.Command    = nil
TOOL.ConfigName = ""
TOOL.Information = {
	{ name = "left" },
	{ name = "right" },
	{ name = "reload" }
}

if CLIENT then
	language.Add("Tool.monitor.name", "DAtrashkow Monitor Tool")
	language.Add("Tool.monitor.desc", "Sets monitors")
	language.Add("Tool.monitor.left", "Set/Update")
	language.Add("Tool.monitor.right", "Remove")
	language.Add("Tool.monitor.reload", "Scan")
end

local Types = {"1920x1080", "1280x1024", "800x600"}

if SERVER then util.AddNetworkString("metrostroi-stool-da-monitor") end

function TOOL:SpawnMonitor(ply,trace,param)
    local pos = trace.HitPos
	local startPos = ply:EyePos()
	local direction = ply:EyeAngles():Forward() -- куда смотрит игрок
	local angle_ofeye = (pos - startPos):Angle() -- угол от игрока до точки попадания
    -- Create self.Monitor entity
    local ent
    local found = false
    local entlist = ents.FindInSphere(pos,64)
    for k,v in pairs(entlist) do
        if v:GetClass() == "gmod_da_monitor" then
            ent = v
            found = true
        end
    end

    if not ent then
		ent = ents.Create("gmod_da_monitor") 
	end
    if IsValid(ent) then
        ent:SetPos(pos)
		
        ent:SetAngles(Angle(0,angle_ofeye.yaw,0) + Angle (0,90,0))
        --[[
        ent.Type = self.Monitor.Type
        ent.Left = self.Monitor.Left
        ent.YOffset = self.Monitor.YOffset
        ent.ZOffset = self.Monitor.ZOffset
        ent.PAngle = self.Monitor.PAngle
        ent.YAngle = self.Monitor.YAngle
        ent.RightNumber = self.Monitor.RightNumber
        ent.LeftNumber = (self.Monitor.LeftNumberCheck) and self.Monitor.LeftNumber or self.Monitor.RightNumber
		--]]
		if not ent.Monitor then ent.Monitor = {} end
		--ent.Monitor.TopLeft = Vector(3745.7-5, -14772, -13541.3)
        ent.Monitor.WidthUnits = 18
        ent.Monitor.HeightUnits = 15.7
        ent.Monitor.MonitorWidth = 1920
        ent.Monitor.MonitorHeight = 1080
        ent.Monitor.Angle = Angle(0, 270, 90)
        ent.Name = self.Monitor.Name
		
        ent:SendUpdate()
		
        ent:Spawn() 
        ent:Activate()

        if not found then
            ent:Spawn()
            -- Add to undo
            undo.Create("monitor")
                undo.AddEntity(ent)
                undo.SetPlayer(ply)
            undo.Finish()
        end
    end
    return ent
end

function TOOL:GetMonitor(ply,trace)
    local ent
    local pos = trace.HitPos

    local entlist = ents.FindInSphere(pos,64)
    for k,v in pairs(entlist) do
        if v:GetClass() == "gmod_da_monitor" then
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
  
    ent = self:SpawnMonitor(ply,trace)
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
        if v:GetClass() == "gmod_da_monitor" then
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
    
    local ent = self:GetMonitor(ply, trace)

    if (not ent ) then return true end

    self.Monitor.Type = ent.Type
    self.Monitor.Left = ent.Left
    self.Monitor.YOffset = ent.YOffset
    self.Monitor.ZOffset = ent.ZOffset
    self.Monitor.PAngle = ent.PAngle
    self.Monitor.YOffset = ent.YOffset 
    self.Monitor.RightNumber = ent.RightNumber
    self.Monitor.LeftNumber = ent.LeftNumber

    if (self.Monitor.RightNumber ~= self.Monitor.LeftNumber) then
        self.Monitor.LeftNumberCheck = true   
    end

    net.Start("metrostroi-stool-da-monitor")
        net.WriteTable(self.Monitor)
    net.Send(self:GetOwner())

    return true
end

function TOOL:SendSettings()
    if not self.Monitor then return end

    net.Start("metrostroi-stool-da-monitor")
        net.WriteTable(self.Monitor)
    net.SendToServer()
end

net.Receive("metrostroi-stool-da-monitor", function(_, ply)
    local TOOL = LocalPlayer and LocalPlayer():GetTool("da_monitortool") or ply:GetTool("da_monitortool")
    TOOL.Monitor = net.ReadTable()
    if CLIENT then
        NeedUpdate = true
    end
end)

function TOOL:BuildCPanelCustom()
    local tool = self
    local CPanel = controlpanel.Get("da_monitortool")
    if not CPanel then return end

    CPanel:ClearControls()
    CPanel:SetPadding(0)
    CPanel:SetSpacing(0)
    CPanel:Dock( FILL )

    local VType = vgui.Create("DComboBox")
    VType:ChooseOption(Types[self.Monitor.Type or 1], self.Monitor.Type or 1)
    VType:SetColor(color_black)
    for i = 1, 3 do
        VType:AddChoice(Types[i])
    end
    VType.OnSelect = function(_, index, name)
        VType:SetValue(name)
        tool.Monitor.Type = index
        tool:SendSettings()
    end
    CPanel:AddItem(VType)

    local VName = CPanel:TextEntry("ID компьютера:")
    VName:SetValue(tool.Monitor.Name or "")
    function VName:OnChange()
        local value = self:GetValue()
        local newValue = ""
        for i = 1, #value do
            if ( ('0' <= value[i] and value[i] <= '9') and #newValue <= 2 ) then
                newValue = newValue..value[i] 
            end
        end
        self:SetText(newValue)
        self:SetCaretPos(#newValue)
        tool.Monitor.Name = self:GetValue()
        tool:SendSettings()
    end
	--[[
    local VYOffT = CPanel:NumSlider("Смещение по оси X:",nil,-200,200,0)
    VYOffT:SetValue(tool.Monitor.YOffset or 0)
    VYOffT.OnValueChanged = function(num)
        tool.Monitor.YOffset = VYOffT:GetValue()
        tool:SendSettings()
    end

    local VYOffT = CPanel:NumSlider("Смещение по оси Y:",nil,-200,200,0)
    VYOffT:SetValue(tool.Monitor.YOffset or 0)
    VYOffT.OnValueChanged = function(num)
        tool.Monitor.YOffset = VYOffT:GetValue()
        tool:SendSettings()
    end

    local VZOffT = CPanel:NumSlider("Смещение по оси Z:",nil,-200,200,0)
    VZOffT:SetValue(tool.Monitor.ZOffset or 0)
    VZOffT.OnValueChanged = function(num)
        tool.Monitor.ZOffset = VZOffT:GetValue()
        tool:SendSettings()
    end

    local VPAngle = CPanel:NumSlider("Угол поворота вперед/назад:",nil,-10,10,0)
    VPAngle:SetValue(tool.Monitor.PAngle or 0)
    VPAngle.OnValueChanged = function(num)
        tool.Monitor.PAngle = VPAngle:GetValue()
        tool:SendSettings()
    end

    local VYAngle = CPanel:NumSlider("Угол поворота влево/вправо:",nil,-15,15,0)
    VYAngle:SetValue(tool.Monitor.YAngle or 0)
    VYAngle.OnValueChanged = function(num)
        tool.Monitor.YAngle = VYAngle:GetValue()
        tool:SendSettings()
    end
	--]]
end

TOOL.NotBuilt = true
function TOOL:Think()
    if CLIENT and (self.NotBuilt or NeedUpdate) then
        self.Monitor = self.Monitor or util.JSONToTable(string.Replace(GetConVarString("da_monitortool"),"'","\"")) or {}
        self:SendSettings()
        self:BuildCPanelCustom()
        self.NotBuilt = false
        NeedUpdate = false
    end
end
function TOOL.BuildCPanel(panel)
    panel:AddControl("Header", { Text = "#Tool.monitor.name", Description = "#Tool.monitor.desc" })
    if not self then return end
    self:BuildCPanelCustom()
end