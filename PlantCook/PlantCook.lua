local PLANT_ICON = 133968  -- ID of the icon to replace the cooking icon

local COOK_ICON = 133971   -- fileID of the default/vanilla cooking icon (to be replaced)

local function hookTexture(tex)
    if tex.plantPatched then return end -- already hooked
    tex.plantPatched = true

    hooksecurefunc(tex, "SetTexture", function(self, t)
        if t == COOK_ICON then
            self:SetTexture(PLANT_ICON)
        end
    end)

    -- the icon might already be showing before we hooked it;
    -- GetTexture() can hand back a path string or a fileID, so normalise it
    if tonumber(tex:GetTexture()) == COOK_ICON then
        tex:SetTexture(PLANT_ICON)
    end
end

-- walk over textures in the Professions window
local function patch()
    if not ProfessionsFrame then return end
    local function walk(f)
        for _, r in ipairs({ f:GetRegions() }) do
            if r.SetTexture and r.GetTexture then hookTexture(r) end
        end
        for _, c in ipairs({ f:GetChildren() }) do walk(c) end
    end
    walk(ProfessionsFrame)
end

-- wait for ProfessionsFrame to first exist, then stop listening
local loader = CreateFrame("Frame")
loader:RegisterEvent("ADDON_LOADED")
loader:RegisterEvent("PLAYER_LOGIN")
loader:SetScript("OnEvent", function(self)
    if not ProfessionsFrame then return end
    self:UnregisterAllEvents()
    self:SetScript("OnEvent", nil)

    -- hooksecurefunc instead of HookScript: our patch runs, but the frame's
    -- own OnShow chain stays untainted
    hooksecurefunc(ProfessionsFrame, "Show", patch)

    if ProfessionsFrame:IsShown() then patch() end
end)
