local addonName, addon = ...
local ReadValue = addon.ReadValue
local widgets = addon.SettingsWidgets
local layout = widgets.layout

-- Builds the OneBag page under Options > AddOns > Ph4ntomic QoL and registers /onebag.
local mediaPath = "Interface\\AddOns\\Ph4ntomicBags\\textures\\"
local logoSize = 32
local previewSize = 40
local contactValueX = 64 + layout.gap
local freeBagSlotsCVar = "displayFreeBagSlots"

--[[ Header and display options ]]--

local function AddPanelHeader(panel)
    local headerY = -layout.inset
    local logo = panel:CreateTexture(nil, "ARTWORK")
    logo:SetPoint("TOPLEFT", panel, "TOPLEFT", layout.inset, headerY)
    logo:SetSize(logoSize, logoSize)
    logo:SetTexture(mediaPath .. "BrandIcon.tga")
    local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("LEFT", logo, "RIGHT", layout.gap, 0)
    title:SetText("Ph4ntomic OneBag Button for Forever")
    return widgets.NextRowY(headerY, logoSize)
end

-- The free bag space switch is WoW's own setting; OneBag only shows it where it is relevant.
local function ReadFreeBagSpaceSetting()
    local cvars = C_CVar
    if type(cvars) ~= "table" then
        return
    end
    local shown = ReadValue(cvars.GetCVarBool, freeBagSlotsCVar)
    if type(shown) == "boolean" then
        return shown
    end
end

local function AddDisplayOptions(panel, optionsY, settings)
    local hintY = widgets.NextRowY(optionsY, layout.rowHeight)
    local autoHideY = widgets.NextRowY(hintY, layout.hintHeight)
    local setCVar = type(C_CVar) == "table" and C_CVar.SetCVar
    local function UpdateBagCountCheckbox(checkbox)
        local shown = ReadFreeBagSpaceSetting()
        checkbox:SetEnabled(shown ~= nil and type(setCVar) == "function")
        checkbox:SetChecked(shown == true)
    end
    local showCount = widgets.AddCheckbox(panel, "Show Free Bag Space", optionsY, function(checkbox)
        if type(setCVar) == "function" then
            pcall(setCVar, freeBagSlotsCVar, checkbox:GetChecked() and "1" or "0")
        end
        -- A blocked write can return without reporting an error.
        UpdateBagCountCheckbox(checkbox)
    end)
    UpdateBagCountCheckbox(showCount)
    local positionHint = ("Change the count position via Esc > %s > %s > %s."):format(
        HUD_EDIT_MODE_MENU or "Edit Mode", HUD_EDIT_MODE_BAGS_LABEL or "Bags", HUD_EDIT_MODE_SETTING_BAGS_DIRECTION or "Direction")
    widgets.AddHint(panel, positionHint, layout.inset + layout.rowHeight + layout.gap, hintY)

    local autoHide = widgets.AddCheckbox(panel, "Auto-hide backpack display", autoHideY, function(checkbox)
        settings.autoHide = checkbox:GetChecked()
        addon.RefreshAutoHide()
    end)

    -- Other add-ons or the game can change these while the panel is closed.
    panel:HookScript("OnShow", function()
        UpdateBagCountCheckbox(showCount)
        autoHide:SetChecked(settings.autoHide)
    end)
    return widgets.NextRowY(autoHideY, layout.rowHeight)
end

--[[ Status colors and preview ]]--

-- A miniature backpack with a count. Returns a function that renders a percentage on it.
local function CreatePreviewSample(panel, y)
    local sample = CreateFrame("Frame", nil, panel)
    sample:SetPoint("TOPLEFT", panel, "TOPLEFT", layout.inset, y)
    sample:SetSize(previewSize, previewSize)

    -- Draw the same icon and ring as the backpack on the action bar.
    addon.CreateBackpackIcon(sample)
    local border = addon.CreateBackpackBorder(sample)

    local number = panel:CreateFontString(nil, "ARTWORK", "NumberFontNormal")
    -- Reserve room for fractional counts so the buttons stay in place as the value changes.
    number:SetWidth(110)
    number:SetJustifyH("CENTER")
    addon.StyleFreeSlotsCounter(number)
    number:SetPoint("LEFT", sample, "RIGHT", layout.gap, 0)

    return function(percent, showColors)
        addon.ApplyFreeSlotsColors(number, border, percent, showColors)
        number:SetText(("%g%% free"):format(percent))
    end, number
end

-- The preview heading, the sample, and the three buttons that pick a color to look at.
local function AddColorPreview(panel, headingY, settings)
    local previewY = widgets.NextRowY(headingY, layout.headingHeight)
    widgets.AddLabel(panel, "Preview", layout.inset, headingY, layout.headingHeight, "GameFontNormalLarge")
    local renderSample, buttonAnchor = CreatePreviewSample(panel, previewY)
    local selectedColor

    local function RefreshPreview(clearSelection)
        if clearSelection then
            selectedColor = nil
        end

        -- Show the threshold itself for green and red, and the middle of the band for yellow.
        local percent = settings.greenAt
        if selectedColor == "Red" then
            percent = settings.redAt
        elseif selectedColor == "Yellow" then
            percent = (settings.redAt + settings.greenAt) / 2
        end
        renderSample(percent, selectedColor ~= nil or settings.showStatusColors)
    end

    for _, color in ipairs({ "Green", "Yellow", "Red" }) do
        local button = widgets.CreateButton(panel, color, 88, function()
            selectedColor = color
            RefreshPreview()
        end)
        button:SetPoint("LEFT", buttonAnchor, "RIGHT", layout.gap, 0)
        button:SetEnabled(true)
        button:EnableMouse(true)
        buttonAnchor = button
    end
    return widgets.NextRowY(previewY, previewSize), RefreshPreview
end

local function AddColorOptions(panel, headingY, settings, refreshBackpack)
    widgets.AddLabel(panel, "Color Thresholds", layout.inset, headingY, layout.headingHeight, "GameFontNormalLarge")
    local showColorsY = widgets.NextRowY(headingY, layout.headingHeight)
    local greenSliderY = widgets.NextRowY(showColorsY, layout.rowHeight)

    -- The callbacks share controls created later in the section.
    local greenSlider, redSlider, refreshPreview

    -- The two thresholds may not meet, so the steppers that would make them meet switch off.
    local function UpdateThresholdSteppers()
        if not greenSlider or not redSlider then
            return
        end
        local canMoveCloser = settings.greenAt - settings.redAt > 1
        for _, stepper in ipairs({ greenSlider.Back, redSlider.Forward }) do
            stepper:SetEnabled(canMoveCloser)
            stepper:SetAlpha(canMoveCloser and 1 or 0.5)
            stepper:DesaturateHierarchy(canMoveCloser and 0 or 1)
        end
    end

    -- Applies a changed threshold or color switch to the steppers, the live backpack, and the preview.
    local function RefreshColors(clearPreviewSelection)
        UpdateThresholdSteppers()
        refreshBackpack()
        if refreshPreview then
            refreshPreview(clearPreviewSelection)
        end
    end

    local showColors, colorsLabel = widgets.AddCheckbox(panel, "Show Status Colors", showColorsY, function(checkbox)
        settings.showStatusColors = checkbox:GetChecked() == true
        RefreshColors(true)
    end)
    local thresholdHint = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    thresholdHint:SetPoint("LEFT", colorsLabel, "RIGHT", layout.gap, 0)
    thresholdHint:SetText("Based on the percentage of free bag slots.")

    greenSlider = widgets.AddThresholdSlider(panel, "Green at or above", greenSliderY, 1, 100, settings.greenAt, function(value)
        local greenAt = math.max(value, settings.redAt + 1)
        if greenAt ~= settings.greenAt then
            settings.greenAt = greenAt
            RefreshColors()
        end
        return greenAt
    end)

    local redSliderY = greenSlider and widgets.NextRowY(greenSliderY, layout.rowHeight) or greenSliderY
    redSlider = widgets.AddThresholdSlider(panel, "Red at or below", redSliderY, 0, 99, settings.redAt, function(value)
        local redAt = math.min(value, settings.greenAt - 1)
        if redAt ~= settings.redAt then
            settings.redAt = redAt
            RefreshColors()
        end
        return redAt
    end)
    local resetY = redSlider and widgets.NextRowY(redSliderY, layout.rowHeight) or redSliderY
    if not greenSlider or not redSlider then
        widgets.AddLabel(panel, "Threshold controls are limited in this client version.", layout.inset, resetY, layout.rowHeight,
            "GameFontHighlightSmall")
        resetY = widgets.NextRowY(resetY, layout.rowHeight)
    end

    local function RestoreDefaults()
        settings.greenAt = addon.defaults.greenAt
        settings.redAt = addon.defaults.redAt
        if greenSlider then
            greenSlider:SetValue(settings.greenAt)
        end
        if redSlider then
            redSlider:SetValue(settings.redAt)
        end
        RefreshColors()
    end

    -- WoW's settings panel calls OnDefault when the player presses its Defaults button.
    panel.OnDefault = RestoreDefaults
    local reset = widgets.CreateButton(panel, "Reset Thresholds", 136, RestoreDefaults)
    reset:SetPoint("TOPLEFT", panel, "TOPLEFT", layout.thresholdControlX, resetY)

    local nextY
    nextY, refreshPreview = AddColorPreview(panel, widgets.NextRowY(resetY, layout.rowHeight), settings)

    panel:HookScript("OnShow", function()
        showColors:SetChecked(settings.showStatusColors)
    end)

    UpdateThresholdSteppers()
    refreshPreview()
    return nextY
end

--[[ About box ]]--

-- A read-only text field. Clicking selects the text so it can be copied with Ctrl+C.
local function AddContactField(box, label, value, y)
    local caption = widgets.AddLabel(box, label, 0, y, layout.rowHeight, "GameFontHighlight")
    caption:SetTextColor(0.85, 0.85, 0.85)

    local copyBox = CreateFrame("EditBox", nil, box)
    copyBox:SetPoint("TOPLEFT", box, "TOPLEFT", contactValueX, y)
    copyBox:SetPoint("TOPRIGHT", box, "TOPRIGHT", 0, y)
    copyBox:SetHeight(layout.rowHeight)
    copyBox:SetFontObject(GameFontHighlight)
    copyBox:EnableMouse(true)
    copyBox:SetAutoFocus(false)
    copyBox:SetText(value)
    copyBox:SetScript("OnMouseUp", function(self)
        self:SetFocus()
        self:HighlightText()
    end)
    copyBox:SetScript("OnTextChanged", function(self, userInput)
        if userInput then
            self:SetText(value)
            self:HighlightText()
        end
    end)
    copyBox:SetScript("OnEscapePressed", copyBox.ClearFocus)
    copyBox:SetScript("OnEnterPressed", copyBox.ClearFocus)
    box:HookScript("OnHide", function()
        copyBox:ClearFocus()
    end)
end

local function AddAboutBox(panel, y)
    widgets.AddLabel(panel, "About the Add-on", layout.inset, y, layout.headingHeight, "GameFontNormalLarge")

    -- The box has its own coordinate space, so its rows count from 0.
    local box = CreateFrame("Frame", nil, panel)
    local rowsY = widgets.NextRowY(y, layout.headingHeight)
    box:SetPoint("TOPLEFT", panel, "TOPLEFT", layout.inset, rowsY)
    box:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -layout.inset, rowsY)

    -- Author and version come from the TOC, so a release only has to change them there.
    local getMetadata = C_AddOns and C_AddOns.GetAddOnMetadata
    local version = ReadValue(getMetadata, addonName, "Version") or "Unknown"
    local author = ReadValue(getMetadata, addonName, "Author") or "Ph4ntomic"
    local metadata = widgets.AddLabel(box, ("By %s  ·  Version %s"):format(author, version),
        0, 0, layout.hintHeight, "GameFontHighlightSmall")
    metadata:SetTextColor(0.85, 0.85, 0.85)

    local contactY = widgets.NextRowY(0, layout.hintHeight)
    for _, contact in ipairs({
        { label = "GitHub", value = "https://github.com/Ph4ntomic" },
        { label = "Discord", value = "ph4ntomic_" },
        { label = "Website", value = "https://ph4ntomic.de/" },
    }) do
        AddContactField(box, contact.label, contact.value, contactY)
        contactY = widgets.NextRowY(contactY, layout.rowHeight)
    end
    widgets.AddHint(box, "Click the text and press Ctrl+C to copy.", contactValueX, contactY)
    box:SetHeight(-contactY + layout.hintHeight)
end

--[[ Panel assembly ]]--

local function BuildSettingsPanel(refreshBackpack)
    local settings = addon.settings
    local panel = CreateFrame("Frame")
    panel:Hide()

    local glow = panel:CreateTexture(nil, "BACKGROUND")
    glow:SetTexture(mediaPath .. "SettingsGlow.tga")
    glow:SetPoint("TOPLEFT", panel, "LEFT")
    glow:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT")

    -- Each section returns the y position where the next one starts.
    local y = AddPanelHeader(panel)
    y = AddDisplayOptions(panel, y, settings)
    y = AddColorOptions(panel, y, settings, refreshBackpack)
    AddAboutBox(panel, y)
    return panel
end

--[[ Registration and slash command ]]--

function addon.CreateSettingsPanel(refreshBackpack)
    local settingsApi = Settings
    local bagsCategory
    local function OpenOneBagSettings()
        if not bagsCategory then
            print("Ph4ntomic OneBag: Settings are unavailable in this client version.")
        elseif type(settingsApi.OpenToCategory) == "function" and type(bagsCategory.GetID) == "function" then
            settingsApi.OpenToCategory(bagsCategory:GetID())
        else
            print("Ph4ntomic OneBag: Open Options > AddOns > Ph4ntomic QoL.")
        end
    end

    if type(SlashCmdList) == "table" then
        SLASH_PH4NTOMICBAGS1 = "/onebag"
        SlashCmdList.PH4NTOMICBAGS = OpenOneBagSettings
    end
    if not settingsApi or type(settingsApi.RegisterCanvasLayoutCategory) ~= "function"
        or type(settingsApi.RegisterAddOnCategory) ~= "function" then
        return
    end

    -- "Ph4ntomic QoL" is the shared entry for all Ph4ntomic add-ons; OneBag is one page below it.
    local panel = BuildSettingsPanel(refreshBackpack)
    if type(settingsApi.RegisterCanvasLayoutSubcategory) == "function" then
        local overview = CreateFrame("Frame")
        overview:Hide()
        local mainCategory = settingsApi.RegisterCanvasLayoutCategory(overview, "Ph4ntomic QoL")
        bagsCategory = settingsApi.RegisterCanvasLayoutSubcategory(mainCategory, panel, "OneBag Button")
        settingsApi.RegisterAddOnCategory(mainCategory)
        local button = widgets.CreateButton(overview, "OneBag Button", 152, OpenOneBagSettings)
        button:SetPoint("TOPLEFT", overview, "TOPLEFT", layout.inset, -layout.inset)
    else
        bagsCategory = settingsApi.RegisterCanvasLayoutCategory(panel, "Ph4ntomic QoL")
        settingsApi.RegisterAddOnCategory(bagsCategory)
    end
end
