local MeuScript = {}

function MeuScript.definirFov(valor)
    local camera = workspace.CurrentCamera
    if camera then
        camera.FieldOfView = math.clamp(valor, 40, 100)
    end
end

return MeuScript
