local UI = require(script.Parent.Parent.utils.UI)
local Mascot = require(script.Parent.Mascot)
local Players = game:GetService('Players')
local Run = game:GetService('RunService')
local Marketplace = game:GetService('MarketplaceService')
local Overlay = {}

function Overlay.Avatar(w, parent, size, x, y)
    local image = UI.New('ImageLabel', parent, {
        Size = UDim2.fromOffset(size, size), Position = UDim2.fromOffset(x, y), Image = '',
    })
    UI.Bind(w, image, 'BackgroundColor3', 'Surface')
    UI.Round(image, size / 2)
    w.scope:Add(task.spawn(function()
        local ok, url = pcall(function()
            return Players:GetUserThumbnailAsync(Players.LocalPlayer.UserId,
                Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
        end)
        if ok and image.Parent then image.Image = url end
    end))
    return image
end

function Overlay.Attach(w, options)
    w.menuSync = w:GetSetting('MenuSync', true)
    w.downloadDone, w.downloadTotal, w.downloadFailed = 0, 0, 0
    w.overlayEnabled = w:GetSetting('Overlay', options.Overlay ~= false)
    local box = UI.Panel(w, w.viewport, {
        Position = UDim2.fromOffset(9, 9), Size = UDim2.new(1, -18, 0, 79),
        BackgroundTransparency = .09, BorderSizePixel = 0, Visible = false, ZIndex = 12,
    }, 'Panel')
    UI.New('UISizeConstraint', box, {MaxSize = Vector2.new(268, 79)})
    UI.Stroke(w, box)
    w.overlay = box

    local function label(value, x, y, width, color, parent)
        return UI.Text(w, parent or box, value, {
            Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(width, 16),
            TextSize = 11, TextTruncate = Enum.TextTruncate.AtEnd,
        }, color)
    end
    local goat = Mascot.Create(w, box, 25)
    goat.Position = UDim2.fromOffset(12, 10)
    label('WYX', 46, 8, 83, 'AccentLight').TextSize = 13
    label('@' .. Players.LocalPlayer.Name, 46, 25, 89, 'Muted')
    local gameIcon = UI.New('ImageLabel', box, {
        Position = UDim2.fromOffset(141, 10), Size = UDim2.fromOffset(30, 30),
        Image = 'rbxthumb://type=GameIcon&id=' .. game.GameId .. '&w=150&h=150',
    })
    UI.Bind(w, gameIcon, 'BackgroundColor3', 'Surface')
    UI.Round(gameIcon, 7)
    label('Playing', 181, 8, 78, 'Muted')
    local title = label('Loading...', 181, 24, 78, 'Text')
    w.scope:Add(task.spawn(function()
        local ok, info = pcall(function() return Marketplace:GetProductInfoAsync(game.PlaceId) end)
        if title.Parent then
            title.Text = ok and info.Name or (Run:IsStudio() and 'Studio' or 'Roblox')
        end
    end))
    local footer = UI.Panel(w, box, {
        Position = UDim2.new(0, 0, 0, 51), Size = UDim2.new(1, 0, 0, 28),
        BackgroundTransparency = .25, BorderSizePixel = 0,
    }, 'Base')
    local fps = label('-- FPS', 14, 6, 62, 'Text', footer)
    label('•', 78, 6, 12, 'AccentLight', footer)
    local count = label('', 94, 6, 145, 'Muted', footer)
    local function showCount(n)
        count.Text = tostring(n) .. (n == 1 and ' Player' or ' Players')
    end
    local function refresh(leaving)
        local n = 0
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= leaving then n = n + 1 end
        end
        showCount(n)
    end
    refresh()
    w.scope:Connect(Players.PlayerAdded, function() refresh() end)
    w.scope:Connect(Players.PlayerRemoving, refresh)

    w.metrics = {gameFPS = 0, menuHz = 0}
    local elapsed, frames, updates, budget = 0, 0, 0, 0
    w.scope:Connect(Run.PreRender, function(dt)
        elapsed, frames, budget = elapsed + dt, frames + 1, budget + dt
        if w.root.Visible or box.Visible then
            if w.menuSync or budget >= 1/30 then
                updates = updates + 1
                UI.Call(w, options.OnMenuFrame, dt)
                budget = w.menuSync and 0 or budget % (1/30)
            end
        else
            budget = 0
        end
        if elapsed >= .5 then
            w.metrics.gameFPS = math.floor(frames / elapsed + .5)
            w.metrics.menuHz = math.floor(updates / elapsed + .5)
            fps.Text = w.metrics.gameFPS .. ' FPS'
            w.headerFPS.Text = w.metrics.gameFPS .. ' fps'
            elapsed, frames, updates = 0, 0, 0
        end
    end)
end
return Overlay
