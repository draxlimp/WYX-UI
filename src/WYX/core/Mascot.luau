local UI = require(script.Parent.Parent.utils.UI)
local shape = require(script.Parent.GoatShape)
local Mascot = {}
local GRID = 128

function Mascot.Create(w, parent, size, outline)
    local mark = UI.New('Frame', parent, {
        Size = UDim2.fromOffset(size, size),
        BackgroundTransparency = 1,
    })
    local pieces = {}
    if outline then
        for _, contour in ipairs(shape.contours) do
            for i, a in ipairs(contour) do
                local b = contour[i % #contour + 1]
                local dx, dy = b[1] - a[1], b[2] - a[2]
                local line = UI.New('Frame', mark, {
                    AnchorPoint = Vector2.new(.5, .5),
                    Position = UDim2.fromScale((a[1]+b[1])/(2*GRID), (a[2]+b[2])/(2*GRID)),
                    Size = UDim2.new(math.sqrt(dx*dx + dy*dy)/GRID, 1, 0, 2),
                    Rotation = math.deg(math.atan2(dy, dx)),
                    BorderSizePixel = 0,
                    BackgroundTransparency = 1,
                })
                UI.Bind(w, line, 'BackgroundColor3', 'AccentLight')
                table.insert(pieces, line)
            end
        end
    else
        -- Each horizontal strip follows the supplied silhouette, including the gap between horns.
        local stride = math.clamp(math.floor(GRID / size), 1, 8)
        local firstY = shape.strips[1][2]
        for _, strip in ipairs(shape.strips) do
            if (strip[2] - firstY) % stride == 0 then
                local line = UI.New('Frame', mark, {
                    Position = UDim2.fromScale(strip[1]/GRID, strip[2]/GRID),
                    Size = UDim2.fromScale(strip[3]/GRID, (stride + .15)/GRID),
                    BorderSizePixel = 0,
                })
                UI.Bind(w, line, 'BackgroundColor3', 'Accent')
                local shade = 1 - .47 * strip[2]/GRID
                local left = Color3.new(shade, shade, 1)
                local right = Color3.new(shade * .74, shade * .77, .80)
                UI.New('UIGradient', line, {Color = ColorSequence.new(left, right)})
                table.insert(pieces, line)
            end
        end
    end
    return mark, pieces
end
return Mascot
