include("shared.lua")

function ENT:CreateRenderHook()
	hook.Remove("PostDrawOpaqueRenderables", "RenderMonitorWithOffsetPoints"..self:EntIndex())
	hook.Add("PostDrawOpaqueRenderables", "RenderMonitorWithOffsetPoints"..self:EntIndex(), function()
		if self and IsValid(self) then
			local bottomRight = self:GetPos() + Vector(self.WidthUnits, 0, -self.HeightUnits)
			local size = 5
			local scale = (self.WidthUnits / self.MonitorWidth + self.HeightUnits / self.MonitorHeight) / 2
			cam.Start3D2D(self:LocalToWorld(Vector(12.5,-0.05,9.2)), self:GetAngles() + Angle(0,180,90), scale)
				self:DrawMonitorInterface(self.MonitorWidth, self.MonitorHeight, 1.12, 1.1)
			cam.End3D2D()
		end
	end)
end

function ENT:Initialize()
	self.MonitorFrames = {}
	self:ReceiveUpdate()
	self.MonitorState = {
		cursor = {x = 0, y = 0},
		cursorActive = false
	}
	self:CreateRenderHook()
end

function ENT:OnRemove()
	hook.Remove("PostDrawOpaqueRenderables", "RenderMonitorWithOffsetPoints"..self:EntIndex())
	if self.MonitorFrames and ispanel(self.MonitorFrames) then self.MonitorFrames:Close() end
end

function ENT:ReceiveUpdate()
	self.WidthUnits = self:GetNW2Int("WidthUnits")
	self.HeightUnits = self:GetNW2Int("HeightUnits")
	self.MonitorHeight = self:GetNW2Int("MonitorHeight")
	self.MonitorWidth = self:GetNW2Int("MonitorWidth")
	self.Name = self:GetNW2String("Name")
end

function ENT:Draw()  
	self:DrawModel()
	self:ReceiveUpdate()
	
	local hookName = "RenderMonitorWithOffsetPoints"..self:EntIndex()

	local hooks = hook.GetTable()
	if not (hooks.PostDrawOpaqueRenderables and hooks.PostDrawOpaqueRenderables[hookName]) then
		self:CreateRenderHook()
	end
	
	
end

-------------------

-- Функция отрисовки монитора
function ENT:DrawMonitorInterface(w, h, scaleX, scaleY)
    -- Усреднённый масштаб для текста
    local scale = (scaleX + scaleY) / 2

    -- Фон
    surface.SetDrawColor(30, 0, 0, 255)
    surface.DrawRect(0, 0, w * scaleX, h * scaleY)

    -- Курсор
    local cursor = self.MonitorState.cursor
    if cursor and self.MonitorState.cursorActive then
        -- Размер шрифта, округлённый до десятых
        local fontSize = math.max(1, math.Round(24 * scale, 1))
        local fontName = "MonitorTextScaled_" .. tostring(fontSize)

        -- Создаём шрифт только если он ещё не существует
        if not self._createdFonts then self._createdFonts = {} end
        if not self._createdFonts[fontName] then
            surface.CreateFont(fontName, {
                font = "DermaLarge",
                size = fontSize,
                weight = 500,
                antialias = true
            })
            self._createdFonts[fontName] = true
        end

        -- Позиция курсора
        surface.SetFont(fontName)
        surface.SetTextColor(255, 255, 255, 255)
        surface.SetTextPos(100 * scale, 100 * scale)
        surface.DrawText(string.format("X: %.0f  Y: %.0f", cursor.x, cursor.y))
		
		surface.SetFont(fontName)
        surface.SetTextColor(255, 255, 255, 255)
        surface.SetTextPos(100 * scale, 130 * scale)
		local name = self.Name or "def"
        surface.DrawText("Монитор привязан к компьютеру с ID: "..name..", компьютер выключен")
		
        -- Курсор по реальным координатам
        surface.SetDrawColor(0, 255, 0, 255)
        surface.DrawRect(cursor.x * scaleX - 4, cursor.y * scaleY - 4, 8 * scaleX, 8 * scaleY)
    end
end

-- Открытие окна монитора
local function OpenMonitorFrame(ent)
    if ent.MonitorFrames and IsValid(ent.MonitorFrames) then return end

    local frame = vgui.Create("DFrame")
    frame:SetTitle("Монитор")
    frame:SetSize(ent.MonitorWidth, ent.MonitorHeight)
    frame:Center()
    frame:MakePopup()
    frame:SetDraggable(true)
    frame:SetSizable(false)
    local panel = vgui.Create("DPanel", frame)
    panel:Dock(FILL)

    local monitorW, monitorH = ent.MonitorWidth, ent.MonitorHeight
    local resizing = false
    local resizeDir = nil
    local gripSize = 10

    -- Определяем, за какой край/угол тянут
    local function GetResizeDir(mx, my, w, h)
        local dirs = {}
        if mx >= w - gripSize then dirs.x = 1 elseif mx <= gripSize then dirs.x = -1 end
        if my >= h - gripSize then dirs.y = 1 elseif my <= gripSize then dirs.y = -1 end
        if dirs.x or dirs.y then return dirs end
        return nil
    end

    panel.Paint = function(self, w, h)
        local mx, my = self:CursorPos()

        -- Курсор мыши при наведении
        local dirs = GetResizeDir(mx, my, w, h)
        if dirs then
            if dirs.x and dirs.y then
                self:SetCursor("sizenwse")
            elseif dirs.x then
                self:SetCursor("sizewe")
            elseif dirs.y then
                self:SetCursor("sizens")
            end
        else
            self:SetCursor("arrow")
        end

        -- Обработка ресайза
        if resizing and resizeDir then
            local fw, fh = resizing.startW, resizing.startH
            local fx, fy = resizing.startX, resizing.startY
            local mouseDX = gui.MouseX() - resizing.mouseX
            local mouseDY = gui.MouseY() - resizing.mouseY

            local newW, newH = fw, fh
            local newX, newY = fx, fy

            -- Горизонталь
            if resizeDir.x == 1 then
                newW = math.max(fw + mouseDX, 100)
            elseif resizeDir.x == -1 then
                newW = math.max(fw - mouseDX, 100)
                newX = fx + (fw - newW)
            end

            -- Вертикаль
            if resizeDir.y == 1 then
                newH = math.max(fh + mouseDY, 100)
            elseif resizeDir.y == -1 then
                newH = math.max(fh - mouseDY, 100)
                newY = fy + (fh - newH)
            end

            frame:SetPos(newX, newY)
            frame:SetSize(newW, newH)
        end

        -- Масштаб интерфейса
        local scaleX = w / monitorW
        local scaleY = h / monitorH

        -- Глобальный курсор (не зависит от ресайза)
        ent.MonitorState.cursor.x = math.Clamp(mx / scaleX, 0, monitorW)
        ent.MonitorState.cursor.y = math.Clamp(my / scaleY, 0, monitorH)
        ent.MonitorState.cursorActive = true

        -- Рисуем монитор
        ent:DrawMonitorInterface(monitorW, monitorH, scaleX, scaleY)
    end

    -- Начало ресайза
    panel.OnMousePressed = function(self, code)
        if code ~= MOUSE_LEFT then return end
        local mx, my = self:CursorPos()
        local dirs = GetResizeDir(mx, my, self:GetWide(), self:GetTall())
        if dirs then
            resizing = true
            resizeDir = dirs
            resizing = {
                mouseX = gui.MouseX(),
                mouseY = gui.MouseY(),
                startX = frame:GetX(),
                startY = frame:GetY(),
                startW = frame:GetWide(),
                startH = frame:GetTall()
            }
        end
    end

    -- Завершение ресайза
    panel.OnMouseReleased = function(self, code)
        resizing = false
        resizeDir = nil
    end

    ent.MonitorFrames = frame

    frame.OnClose = function()
        ent.MonitorFrames = nil
    end
end

------------------

net.Receive("OpenMonitorFrame", function()
    local monitorEnt = net.ReadEntity()
    if not IsValid(monitorEnt) then return end

    OpenMonitorFrame(monitorEnt) -- функция, открывающая VGUI
end)