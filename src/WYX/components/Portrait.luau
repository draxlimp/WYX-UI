local UI = require(script.Parent.Parent.utils.UI)
local Portrait = {}

function Portrait.Create(w, parent, player, size, x, y)
    local frame = UI.New('Frame', parent, {
        Name = 'Avatar_' .. player.UserId, Size = UDim2.fromOffset(size,size),
        Position = UDim2.fromOffset(x,y), BorderSizePixel = 0,
    })
    UI.Bind(w, frame, 'BackgroundColor3', 'Hover')
    UI.Round(frame, size / 2)
    local last = utf8.offset(player.DisplayName,2)
    local initial = player.DisplayName:sub(1,(last or (#player.DisplayName+1))-1)
    UI.Text(w, frame, initial, {
        Size = UDim2.fromScale(1,1), TextSize = math.floor(size*.42), TextXAlignment = Enum.TextXAlignment.Center,
    }, 'AccentLight')
    local image = UI.New('ImageLabel', frame, {
        Name = 'Headshot', Size = UDim2.fromScale(1,1), BackgroundTransparency = 1,
        ScaleType = Enum.ScaleType.Crop, ZIndex = 2,
        Image = ('rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150'):format(player.UserId),
    })
    UI.Round(image, size/2)
    UI.Stroke(w, frame)
    return frame
end
return Portrait
