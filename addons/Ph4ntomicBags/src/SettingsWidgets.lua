local _, addon = ...

-- Share the panel measurements and keep WoW template fallbacks close to the controls that use them.
local widgets = {
    layout = {
        inset = 28,
        gap = 10,
        rowHeight = 24,
        headingHeight = 20,
        hintHeight = 14,
    },
}
local layout = widgets.layout
local thresholdLabelWidth = 132
layout.thresholdControlX = layout.inset + thresholdLabelWidth + layout.gap

-- The y position of the next row after one that starts at y.
function widgets.NextRowY(y, height)
    return y - height - layout.gap
end

-- Use the template when this client supports it.
local function CreateTemplateFrame(frameType, parent, template)
    if type(DoesTemplateExist) == "function" and not DoesTemplateExist(template) then
        return
    end

    -- Older clients may only report a missing template during frame creation.
    local ok, frame = pcall(CreateFrame, frameType, nil, parent, template)
    if ok then
        return frame
    end
end

function widgets.AddLabel(panel, text, x, y, height, fontTemplate)
    local label = panel:CreateFontString(nil, "ARTWORK", fontTemplate)
    label:SetPoint("LEFT", panel, "TOPLEFT", x, y - height / 2)
    label:SetText(text)
    return label
end

function widgets.AddHint(panel, text, x, y)
    local hint = widgets.AddLabel(panel, text, x, y, layout.hintHeight, "GameFontHighlightSmall")
    hint:SetTextColor(0.67, 0.75, 0.84)
end

function widgets.CreateButton(panel, text, width, onClick)
    local button = CreateTemplateFrame("Button", panel, "UIPanelButtonTemplate")
    if not button then
        button = CreateFrame("Button", nil, panel)
        button:SetNormalFontObject(GameFontNormal)
        button:SetHighlightFontObject(GameFontHighlight)
        button:SetDisabledFontObject(GameFontDisable)
    end
    button:SetSize(width, layout.rowHeight)
    button:SetText(text)
    button:SetScript("OnClick", onClick)
    return button
end

function widgets.AddCheckbox(panel, text, y, onClick)
    local checkbox = CreateTemplateFrame("CheckButton", panel, "InterfaceOptionsCheckButtonTemplate")
        or CreateTemplateFrame("CheckButton", panel, "UICheckButtonTemplate")
    if not checkbox then
        checkbox = CreateFrame("CheckButton", nil, panel)
        checkbox:SetNormalTexture("Interface\\Buttons\\UI-CheckBox-Up")
        checkbox:SetCheckedTexture("Interface\\Buttons\\UI-CheckBox-Check")
    end

    checkbox:SetPoint("TOPLEFT", panel, "TOPLEFT", layout.inset, y)
    checkbox:SetSize(layout.rowHeight, layout.rowHeight)
    -- The two templates name their label differently; without a template there is none.
    local label = checkbox.Text or checkbox.text
    if not label then
        label = checkbox:CreateFontString(nil, "ARTWORK")
    end
    label:ClearAllPoints()
    label:SetPoint("LEFT", checkbox, "RIGHT", layout.gap, 0)
    label:SetFontObject(GameFontHighlightSmall)
    label:SetText(text)
    checkbox:HookScript("OnClick", onClick)
    return checkbox, label
end

-- A slider with stepper buttons. onChange receives the rounded value and returns the value
-- that was actually saved, so the slider can snap back when a threshold was clamped.
function widgets.AddThresholdSlider(panel, label, y, minimum, maximum, value, onChange)
    local mixin = MinimalSliderWithSteppersMixin
    local rightLabel = mixin and mixin.Label and mixin.Label.Right
    if rightLabel == nil then
        return
    end

    local slider = CreateTemplateFrame("Frame", panel, "MinimalSliderWithSteppersTemplate")
    if not slider then
        return
    end
    if type(slider.Init) ~= "function" or type(slider.RegisterCallback) ~= "function"
        or type(slider.SetValue) ~= "function" or not slider.Back or not slider.Forward then
        slider:Hide()
        return
    end
    slider:SetPoint("TOPLEFT", panel, "TOPLEFT", layout.thresholdControlX, y)
    slider:SetSize(216, layout.rowHeight)
    local ok = pcall(slider.Init, slider, value, minimum, maximum, maximum - minimum, {
        [rightLabel] = function(percent)
            return ("%.0f%%"):format(percent)
        end,
    })
    if not ok then
        slider:Hide()
        return
    end

    local registered = pcall(slider.RegisterCallback, slider, "OnValueChanged", function(self, percent)
        local savedThreshold = onChange(math.floor(percent + 0.5))
        if percent ~= savedThreshold then
            self:SetValue(savedThreshold)
        end
    end, slider)
    if not registered then
        slider:Hide()
        return
    end

    widgets.AddLabel(panel, label, layout.inset, y, layout.rowHeight, "GameFontHighlight")
    return slider
end

addon.SettingsWidgets = widgets
