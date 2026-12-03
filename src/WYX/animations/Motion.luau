local TweenService = game:GetService('TweenService')
local Motion = {}; Motion.__index = Motion
function Motion.new(scale)
    return setmetatable({scale = math.max(0, scale or 1), active = {}}, Motion)
end
function Motion:Cancel(obj)
    local previous=self.active[obj]
    if previous then
        self.active[obj]=nil; previous.connection:Disconnect(); previous.destroying:Disconnect(); previous.tween:Cancel(); previous.tween:Destroy()
    end
end
function Motion:Play(obj, goals, seconds, style)
    self:Cancel(obj)
    if self.scale == 0 then for k,v in pairs(goals) do obj[k] = v end; return end
    local tween = TweenService:Create(obj, TweenInfo.new((seconds or .18)*self.scale, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out), goals)
    local connection, destroying
    connection = tween.Completed:Connect(function()
        connection:Disconnect(); destroying:Disconnect()
        if self.active[obj] and self.active[obj].tween == tween then self.active[obj] = nil end
        tween:Destroy()
    end)
    destroying=obj.Destroying:Connect(function() self:Cancel(obj) end)
    self.active[obj] = {tween=tween, connection=connection,destroying=destroying}; tween:Play()
end
function Motion:Destroy()
    for obj in pairs(self.active) do self:Cancel(obj) end
    table.clear(self.active)
end
return Motion
