local UI = require(script.Parent.Parent.utils.UI)
local atlas = require(script.Parent.IconPixels)
local Icon = {}
local names = {home = 0, sliders = 1, players = 2, settings = 3}
local side = atlas.size

function Icon.Has(name)
    return names[name] ~= nil
end

local function texture(w)
    if w.iconContent ~= nil then return w.iconContent end
    w.iconContent = false
    -- One shared alpha atlas per window, generated from the four PNG files.
    local ok, content = pcall(function()
        local width = side * 4
        local image = game:GetService('AssetService'):CreateEditableImage({Size = Vector2.new(width, side)})
        if not image then return false end
        w.scope:Add(image)
        local pixels = buffer.create(width * side * 4)
        for name, offset in pairs(names) do
            local data = atlas[name]
            for y = 0, side - 1 do
                for x = 0, side - 1 do
                    local i = 2 * (y * side + x) + 1
                    local alpha = tonumber(data:sub(i, i + 1), 16)
                    buffer.writeu32(pixels, 4 * (y * width + offset * side + x), 0xffffff + alpha * 0x1000000)
                end
            end
        end
        image:WritePixelsBuffer(Vector2.new(0, 0), image.Size, pixels)
        return Content.fromObject(image)
    end)
    if ok then w.iconContent = content end
    return w.iconContent
end

function Icon.Tint(w, icon, key)
    for _, part in ipairs(icon.parts) do
        UI.Bind(w, part, icon.property, key)
    end
end

function Icon.Draw(w, parent, name, size, position, key)
    local root = UI.New('Frame', parent, {
        Name = name, BackgroundTransparency = 1, Size = UDim2.fromOffset(size,size), Position = position,
    })
    local icon = {root = root, parts = {}, property = 'ImageColor3'}
    local content = not w.iconAtlas and texture(w)
    if w.iconAtlas or content then
        local image = UI.New('ImageLabel', root, {
            Size = UDim2.fromScale(1,1), BackgroundTransparency = 1,
            ImageRectOffset = Vector2.new(names[name]*side, 0), ImageRectSize = Vector2.new(side,side),
        })
        if w.iconAtlas then image.Image = w.iconAtlas else image.ImageContent = content end
        table.insert(icon.parts, image)
    else
        -- Published experiences can disable EditableImage. Keep the PNG silhouette offline.
        icon.property = 'BackgroundColor3'
        for _, strip in ipairs(atlas.fallback[name]) do
            local part = UI.New('Frame', root, {
                BorderSizePixel = 0, Position = UDim2.fromScale(strip[1]/20,strip[2]/20),
                Size = UDim2.fromScale(strip[3]/20,1/20), BackgroundTransparency = 1-strip[4]/3,
            })
            table.insert(icon.parts, part)
        end
    end
    Icon.Tint(w, icon, key or 'Muted')
    return icon
end
return Icon
