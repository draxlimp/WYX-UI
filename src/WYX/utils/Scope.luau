local Scope = {}
Scope.__index = Scope
function Scope.new()
    return setmetatable({items = {}, closed = false}, Scope)
end
local function clean(item)
    local kind = typeof(item)
    if kind == 'RBXScriptConnection' then item:Disconnect()
    elseif kind == 'Instance' then item:Destroy()
    elseif kind == 'thread' then if coroutine.status(item) == 'suspended' then task.cancel(item) end
    elseif kind == 'function' then item()
    elseif type(item) == 'table' and item.Destroy then item:Destroy() end
end
function Scope:Add(item)
    if self.closed then clean(item) else
        self.items[#self.items+1] = item
        if getmetatable(item)==Scope then item.parent=self end
    end
    return item
end
function Scope:Connect(signal, fn) return self:Add(signal:Connect(fn)) end
function Scope:Destroy()
    if self.closed then return end
    self.closed = true
    if self.parent and not self.parent.closed then
        local index=table.find(self.parent.items,self); if index then table.remove(self.parent.items,index) end
    end
    self.parent=nil
    for i = #self.items, 1, -1 do
        local ok, err = pcall(clean, self.items[i]); if not ok then warn('[WYX] cleanup', err) end
    end
    table.clear(self.items)
end
return Scope
