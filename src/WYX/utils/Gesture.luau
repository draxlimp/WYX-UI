local UIS=game:GetService('UserInputService')
local Gesture={}
function Gesture.Bind(scope,target,begin,move,finish)
    local active,origin,initial
    scope:Connect(target.InputBegan,function(input)
        if active or (input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch) then return end
        active=input; origin=Vector2.new(input.Position.X,input.Position.Y); initial=begin(origin)
    end)
    scope:Connect(UIS.InputChanged,function(input)
        if not active then return end
        if input==active or (active.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseMovement) then
            local p=Vector2.new(input.Position.X,input.Position.Y); move(initial,p-origin,p)
        end
    end)
    scope:Connect(UIS.InputEnded,function(input) if input==active then active=nil; if finish then finish() end end end)
    scope:Connect(UIS.WindowFocusReleased,function() active=nil; if finish then finish() end end)
end
return Gesture
