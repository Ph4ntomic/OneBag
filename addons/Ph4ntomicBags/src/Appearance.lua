local _, addon = ...
local IsReadable = addon.IsReadable

-- The live backpack and the settings preview share everything in this file, so both always
-- look the same: the status palette, the colored ring, the icon, and the outlined count.

--[[ Status palette ]]--

local roundedBorderTexture = "Interface\\AddOns\\Ph4ntomicBags\\textures\\RoundedBorder.tga"
local backpackIconTexture = "Interface\\Icons\\ui-hud-actionbar-bag"

-- Colors as 0-1 RGB, the range WoW's texture and font functions expect.
local statusColors = {
    green = { 111 / 255, 170 / 255, 67 / 255 },
    yellow = { 222 / 255, 177 / 255, 78 / 255 },
    red = { 199 / 255, 89 / 255, 79 / 255 },
}

local function GetStatusColor(freePercent)
    local color = statusColors.yellow
    if freePercent >= addon.settings.greenAt then
        color = statusColors.green
    elseif freePercent <= addon.settings.redAt then
        color = statusColors.red
    end
    return color[1], color[2], color[3]
end

--[[ Count and border colors ]]--

-- Colors the count and ring for a free-slot percentage. Without colors, or while the
-- percentage is unknown, the count keeps its default color.
function addon.ApplyFreeSlotsColors(counter, border, freePercent, showStatusColors)
    if not showStatusColors or freePercent == nil then
        local red, green, blue = NumberFontNormal:GetTextColor()
        counter:SetTextColor(red, green, blue)
        -- With colors switched off the ring is black; while the percentage is unknown it stays invisible.
        border:SetVertexColor(0, 0, 0, showStatusColors and 0 or 1)
        return
    end

    local red, green, blue = GetStatusColor(freePercent)
    border:SetVertexColor(red, green, blue, 1)
    -- Blend the text toward white so it stays readable on top of its outline.
    local whiteBlend = 0.45
    counter:SetTextColor(
        red + (1 - red) * whiteBlend,
        green + (1 - green) * whiteBlend,
        blue + (1 - blue) * whiteBlend
    )
end

--[[ Rounded border ]]--

-- Creates the ring. Its color is set later through SetVertexColor.
function addon.CreateBackpackBorder(parent, subLevel)
    local border = parent:CreateTexture(nil, "OVERLAY", nil, subLevel)
    border:SetAllPoints(parent)

    if type(parent.CreateMaskTexture) == "function" and type(border.AddMaskTexture) == "function" then
        -- Use the asset's alpha as a mask for a ring with one solid color.
        local mask = parent:CreateMaskTexture()
        mask:SetAllPoints(border)
        mask:SetTexture(roundedBorderTexture, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        border:SetColorTexture(1, 1, 1, 1)
        border:AddMaskTexture(mask)
    else
        border:SetTexture(roundedBorderTexture)
    end
    return border
end

--[[ Count font ]]--

local minimumCountSize = 17
local countSizeIncrease = 4

-- Enlarges the count and gives it a thick outline. Keeps the font face WoW chose.
function addon.StyleFreeSlotsCounter(counter)
    if type(counter.GetFont) ~= "function" or type(counter.SetFont) ~= "function" then
        return
    end

    local font, size = counter:GetFont()
    if type(font) ~= "string" or type(size) ~= "number" or not IsReadable(font) or not IsReadable(size) then
        return
    end
    counter:SetFont(font, math.max(minimumCountSize, size + countSizeIncrease), "THICKOUTLINE")
end

--[[ Backpack icon ]]--

function addon.CreateBackpackIcon(parent)
    -- Draw on a separate region so the native item button's icon mask cannot clip it.
    local icon = parent:CreateTexture(nil, "ARTWORK", nil, 1)
    icon:SetAllPoints(parent)
    icon:SetTexture(backpackIconTexture)
end
