local addonName, ns = ...
local dev = addonName == "PriestBiS-dev"
local prefix = dev and "PriestBiSDev" or "PriestBiS"
local titleName = dev and "PriestBiS (Dev)" or "PriestBiS"
local dbKey = prefix .. "DB"
local db
local data = ns.data
local spec, slot = "holy", 1
local professions, lists, ranks
local panel, minimapButton, itemTooltip, hoverRequest
local optionsCategory
local titanAlignment = "DisplayOnRightSide"
local icon = "Interface\\Icons\\Spell_Holy_PowerWordShield"
local rowStep, listWidth, listHeight = 39, 405, 375

local function IsSecret(value)
    return issecretvalue and issecretvalue(value)
end

local function ReadProfessions()
    local known = {}
    if GetProfessions and GetProfessionInfo then
        for _, index in pairs({ GetProfessions() }) do
            local name, _, rank, _, _, _, skill = GetProfessionInfo(index)
            if skill and name and rank and rank > 0 then known[skill] = name end
        end
    end
    if C_SkillInfo and C_SkillInfo.GetNumSkillLines and C_SkillInfo.GetSkillLineInfo then
        for index = 1, C_SkillInfo.GetNumSkillLines() do
            local info = C_SkillInfo.GetSkillLineInfo(index)
            if info and info.skillID and info.name and info.rank and info.rank > 0 then
                known[info.skillID] = info.name
            end
        end
    end
    return known
end

local function UpdateRankings(force)
    if not db then return end
    local known = ReadProfessions()
    local changed = force or not lists
    for skill in pairs(data.professions) do
        if known[skill] ~= (professions and professions[skill]) then changed = true end
    end
    professions = known
    if changed then lists, ranks = ns.BuildRankings(professions, db.preset, db.mode) end
end

local function Text(parent, template, justify)
    local label = parent:CreateFontString(nil, "OVERLAY", template)
    label:SetJustifyH(justify or "LEFT")
    return label
end

local function Button(parent, width, height, label, onClick)
    local button = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    button:SetSize(width, height)
    button:SetText(label)
    button:SetScript("OnClick", onClick)
    return button
end

local function ShowItem(row)
    local id = row.itemID
    if not id then return end
    local tip = itemTooltip
    local function DrawItem()
        tip:SetOwner(row, "ANCHOR_RIGHT")
        tip:SetItemByID(id)
        if tip:NumLines() == 0 then
            tip:SetText(data.items[id][1])
            tip:AddLine("Item details unavailable.", 1, 1, 1)
        end
        tip:Show()
    end
    hoverRequest = nil
    local item = Item:CreateFromItemID(id)
    if item:IsItemDataCached() then
        DrawItem()
        return
    end
    tip:SetOwner(row, "ANCHOR_RIGHT")
    tip:SetText(data.items[id][1])
    tip:AddLine("Waiting for item data...", 1, 1, 1)
    tip:Show()
    hoverRequest = DrawItem
    item:ContinueOnItemLoad(function()
        if hoverRequest == DrawItem and row.itemID == id and row:IsVisible() and tip:IsOwned(row) then
            hoverRequest = nil
            DrawItem()
        end
    end)
end

local function HideItem(row)
    if itemTooltip:IsOwned(row) then
        hoverRequest = nil
        itemTooltip:Hide()
    end
end

local function LinkItem(row, button)
    local id = row.itemID
    if not id or button ~= "LeftButton" or not IsModifiedClick("CHATLINK") then return end
    local item = Item:CreateFromItemID(id)
    local function InsertLink()
        if row.itemID ~= id or not row:IsVisible() then return end
        local link = item:GetItemLink()
        if not link then
            UIErrorsFrame:AddMessage("PriestBiS: Item link unavailable for " .. data.items[id][1], 1, 0, 0)
            return
        end
        local insert = ChatFrameUtil and ChatFrameUtil.InsertLink or ChatEdit_InsertLink
        insert(link)
    end
    if item:IsItemDataCached() then
        InsertLink()
    else
        item:ContinueOnItemLoad(InsertLink)
    end
end

local function ReadOwnedItems()
    local ids = {}
    local function Add(id)
        if type(id) == "number" and not IsSecret(id) then ids[id] = true end
    end
    for equipmentSlot = 1, 19 do
        Add(GetInventoryItemID("player", equipmentSlot))
    end
    for bag = 0, NUM_TOTAL_EQUIPPED_BAG_SLOTS or NUM_BAG_SLOTS or 4 do
        for bagSlot = 1, C_Container.GetContainerNumSlots(bag) do
            Add(C_Container.GetContainerItemID(bag, bagSlot))
        end
    end
    return ids
end

local function ShowDelta(label, score, baseline)
    label:SetTextColor(1, 1, 1)
    if not baseline or baseline <= 0 then
        label:SetText("N/A")
        return
    end
    local delta = 100 * (score - baseline) / baseline
    if math.abs(delta) < 0.05 then
        label:SetText("0.0%")
        return
    end
    label:SetText(("%+.1f%%"):format(delta))
    if delta > 0 then
        label:SetTextColor(0.35, 1, 0.35)
    else
        label:SetTextColor(1, 0.42, 0.42)
    end
end

local function Render()
    local known = {}
    for skill in pairs(data.professions) do
        if professions[skill] then known[#known + 1] = professions[skill] end
    end
    table.sort(known)
    panel.status:SetText("Profession filter: " .. (#known > 0 and table.concat(known, ", ") or "no relevant professions"))
    panel.heading:SetText(data.slots[slot] .. "  |  " .. ns.labels[spec] .. " " .. ns.modeLabels[db.mode])
    local baselineName, baseline = ns.BestOwnedItem(spec, slot, ReadOwnedItems(), professions, db.preset, db.mode)
    if baselineName and baseline > 0 then
        panel.comparison:SetText("Compared to best owned: " .. baselineName)
    elseif baselineName then
        panel.comparison:SetText("No positive comparison score: " .. baselineName)
    else
        panel.comparison:SetText("No scored item equipped or in bags for this slot.")
    end
    local config = data.profiles[db.mode][db.preset][spec]
    panel.footer:SetText("Website preset: " .. (ns.presetLabels[db.preset] or db.preset)
        .. "  |  5-piece " .. config.setName .. "  |  Gear: " .. data.snapshot)
    for key, button in pairs(panel.choices) do
        if key == spec or key == slot or key == db.mode then button:LockHighlight() else button:UnlockHighlight() end
    end
    for _, value in ipairs(ns.specs) do
        panel.choices[value]:SetShown(db.showSpecs == "both")
    end
    local top = lists[spec][slot]
    panel.scrollChild:SetHeight(math.max(listHeight, #top * rowStep))
    for index, row in ipairs(panel.rows) do
        local entry = top[index]
        row.itemID = entry and entry[1]
        if entry then
            local item = data.items[entry[1]]
            local color = ITEM_QUALITY_COLORS[item[3]] or ITEM_QUALITY_COLORS[1]
            row.icon:SetTexture(item[2])
            row.name:SetText(index .. ". " .. item[1])
            row.name:SetTextColor(color.r, color.g, color.b)
            row.source:SetText(item[4])
            ShowDelta(row.delta, entry[2], baseline)
            row:Show()
            if itemTooltip:IsShown() and itemTooltip:IsOwned(row) then ShowItem(row) end
        else
            row:Hide()
        end
    end
    panel.empty:SetShown(#top == 0)
end

local function CreatePanel()
    panel = CreateFrame("Frame", prefix .. "Window", UIParent, "BackdropTemplate")
    panel:SetSize(620, 540)
    panel:SetPoint("CENTER")
    panel:SetFrameStrata("DIALOG")
    panel:SetClampedToScreen(true)
    panel:SetMovable(true)
    panel:EnableMouse(true)
    panel:SetBackdrop({
        bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
        edgeSize = 24, insets = { left = 6, right = 6, top = 6, bottom = 6 },
    })
    panel:Hide()
    table.insert(UISpecialFrames, prefix .. "Window")

    local title = CreateFrame("Frame", nil, panel)
    title:SetSize(510, 24)
    title:SetPoint("TOP", 0, -10)
    title:EnableMouse(true)
    title:RegisterForDrag("LeftButton")
    title:SetScript("OnDragStart", function() panel:StartMoving() end)
    title:SetScript("OnDragStop", function() panel:StopMovingOrSizing() end)
    local titleText = Text(title, "GameFontNormalLarge", "CENTER")
    titleText:SetPoint("CENTER")
    titleText:SetText(titleName)
    local close = CreateFrame("Button", nil, panel, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", -4, -4)
    close:SetScript("OnClick", function() panel:Hide() end)

    panel.choices = {}
    for index, value in ipairs(ns.specs) do
        local button = Button(panel, 88, 23, ns.labels[value], function()
            spec = value
            panel.scroll:SetVerticalScroll(0)
            Render()
        end)
        button:SetPoint("TOPLEFT", 14 + (index - 1) * 91, -39)
        panel.choices[value] = button
    end
    for index, value in ipairs(ns.modes) do
        local button = Button(panel, 88, 23, ns.modeLabels[value], function()
            if db.mode == value then return end
            db.mode = value
            UpdateRankings(true)
            panel.scroll:SetVerticalScroll(0)
            Render()
        end)
        button:SetPoint("TOPRIGHT", -14 - (#ns.modes - index) * 91, -39)
        panel.choices[value] = button
    end
    panel.status = Text(panel, "GameFontHighlightSmall")
    panel.status:SetPoint("TOPLEFT", 15, -71)
    panel.status:SetWidth(590)
    panel.status:SetWordWrap(false)
    panel.heading = Text(panel, "GameFontNormal")
    panel.heading:SetPoint("TOPLEFT", 179, -97)
    panel.comparison = Text(panel, "GameFontHighlightSmall")
    panel.comparison:SetPoint("TOPLEFT", 179, -115)
    panel.comparison:SetWidth(listWidth)
    panel.comparison:SetWordWrap(false)
    panel.footer = Text(panel, "GameFontHighlightSmall")
    panel.footer:SetPoint("BOTTOMLEFT", 15, 15)

    for index, label in ipairs(data.slots) do
        local button = Button(panel, 151, 22, label, function()
            slot = index
            panel.scroll:SetVerticalScroll(0)
            Render()
        end)
        button:SetPoint("TOPLEFT", 14, -96 - (index - 1) * 25)
        panel.choices[index] = button
    end

    panel.empty = Text(panel, "GameFontHighlight")
    panel.empty:SetPoint("TOPLEFT", 179, -144)
    panel.empty:SetText("No eligible items for this slot.")
    panel.scroll = CreateFrame("ScrollFrame", prefix .. "RankingScroll", panel, "UIPanelScrollFrameTemplate")
    panel.scroll:SetSize(listWidth, listHeight)
    panel.scroll:SetPoint("TOPLEFT", 179, -132)
    panel.scroll:EnableMouseWheel(true)
    panel.scroll:SetScript("OnMouseWheel", function(self, delta)
        local offset = self:GetVerticalScroll() - delta * rowStep * 3
        self:SetVerticalScroll(math.max(0, math.min(self:GetVerticalScrollRange(), offset)))
    end)
    panel.scrollChild = CreateFrame("Frame", nil, panel.scroll)
    panel.scrollChild:SetSize(listWidth, listHeight)
    panel.scroll:SetScrollChild(panel.scrollChild)
    panel.rows = {}
    for index = 1, data.rankLimit do
        local row = CreateFrame("Button", nil, panel.scrollChild)
        row:SetSize(listWidth, rowStep - 2)
        row:SetPoint("TOPLEFT", 0, -(index - 1) * rowStep)
        row:SetScript("OnClick", LinkItem)
        row:SetScript("OnEnter", ShowItem)
        row:SetScript("OnLeave", HideItem)
        row:SetScript("OnHide", HideItem)
        row.icon = row:CreateTexture(nil, "ARTWORK")
        row.icon:SetSize(27, 27)
        row.icon:SetPoint("LEFT")
        row.name = Text(row, "GameFontHighlight")
        row.name:SetPoint("TOPLEFT", 34, -4)
        row.name:SetWidth(listWidth - 110)
        row.name:SetWordWrap(false)
        row.source = Text(row, "GameFontDisableSmall")
        row.source:SetPoint("TOPLEFT", row.name, "BOTTOMLEFT", 0, -3)
        row.source:SetWidth(listWidth - 110)
        row.source:SetWordWrap(false)
        row.delta = Text(row, "GameFontHighlightSmall", "RIGHT")
        row.delta:SetPoint("RIGHT", -4, 0)
        panel.rows[index] = row
    end
end

local function TogglePanel()
    if panel and panel:IsShown() then panel:Hide(); return end
    UpdateRankings()
    if not panel then CreatePanel() end
    Render()
    panel:Show()
end

local function TitanAlignment()
    if TitanGetVar and TitanSetVar and Titan_G and Titan_G.bars and Titan_G.bars.ShowPlugins then
        local value = TitanGetVar(addonName, titanAlignment)
        if value ~= nil then return not not value and value ~= 0 end
    end
end

local function RegisterOptions()
    if not (Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory) then return end
    local options = CreateFrame("Frame", prefix .. "Options")
    local title = Text(options, "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText(titleName)
    local hint = Text(options, "GameFontHighlight")
    hint:SetPoint("TOPLEFT", 16, -52)
    hint:SetText("Show rankings and tooltip ranks for:")

    local buttons, presetButtons = {}, {}
    local presetHint = Text(options, "GameFontHighlight")
    presetHint:SetPoint("TOPLEFT", 16, -116)
    presetHint:SetText("Stat weight preset (applies to both specs):")
    local sourceNote = Text(options, "GameFontDisableSmall")
    sourceNote:SetPoint("TOPLEFT", 16, -170)
    sourceNote:SetText("Wowhead, WowTBC, and Icy Veins weights are estimates.")
    local align = CreateFrame("CheckButton", nil, options, "UICheckButtonTemplate")
    align:SetPoint("TOPLEFT", 16, -201)
    local alignLabel = Text(align, "GameFontHighlight")
    alignLabel:SetPoint("LEFT", align, "RIGHT", 4, 0)
    local function RefreshOptions()
        for value, button in pairs(buttons) do
            if db.showSpecs == value then button:LockHighlight() else button:UnlockHighlight() end
        end
        for value, button in pairs(presetButtons) do
            if db.preset == value then button:LockHighlight() else button:UnlockHighlight() end
        end
        local right = TitanAlignment()
        if right == nil then align:Disable() else align:Enable() end
        align:SetChecked(right == true)
        alignLabel:SetText(right == nil and "Align right in Titan Panel (Titan launcher unavailable)"
            or "Align right in Titan Panel")
    end
    for index, value in ipairs({ "holy", "shadow", "both" }) do
        local button = Button(options, 98, 24, ns.labels[value] or "Both", function()
            db.showSpecs = value
            if value ~= "both" then spec = value end
            if panel and panel:IsShown() then
                panel.scroll:SetVerticalScroll(0)
                Render()
            end
            RefreshOptions()
        end)
        button:SetPoint("TOPLEFT", 16 + (index - 1) * 102, -75)
        buttons[value] = button
    end
    for index, value in ipairs(data.presets) do
        local label = ns.presetLabels[value] or value
        local button = Button(options, 88, 24, label, function()
            if db.preset == value then return end
            db.preset = value
            UpdateRankings(true)
            if panel and panel:IsShown() then
                panel.scroll:SetVerticalScroll(0)
                Render()
            end
            RefreshOptions()
        end)
        button:SetPoint("TOPLEFT", 16 + (index - 1) * 92, -139)
        presetButtons[value] = button
    end
    align:SetScript("OnClick", function(self)
        if TitanAlignment() ~= nil then
            TitanSetVar(addonName, titanAlignment, self:GetChecked())
            Titan_G.bars.ShowPlugins(addonName .. " alignment changed")
        end
        RefreshOptions()
    end)
    options:SetScript("OnShow", RefreshOptions)
    optionsCategory = Settings.RegisterCanvasLayoutCategory(options, titleName)
    Settings.RegisterAddOnCategory(optionsCategory)
end

local function LauncherClick(_, button)
    if button == "LeftButton" then
        TogglePanel()
    elseif button == "RightButton" and optionsCategory then
        Settings.OpenToCategory(optionsCategory:GetID())
    end
end

local function PlaceMinimapButton()
    local angle = math.rad(db.minimap.minimapPos)
    local width, height = Minimap:GetSize()
    minimapButton:ClearAllPoints()
    minimapButton:SetPoint("CENTER", Minimap, "CENTER", math.cos(angle) * width / 2, math.sin(angle) * height / 2)
end

local function DragMinimapButton()
    local x, y = GetCursorPosition()
    local cx, cy = Minimap:GetCenter()
    local scale = Minimap:GetEffectiveScale()
    if not cx then return end
    db.minimap.minimapPos = math.deg(math.atan2(y / scale - cy, x / scale - cx)) % 360
    PlaceMinimapButton()
end

local function CreateMinimapButton()
    local button = CreateFrame("Button", prefix .. "MinimapButton", Minimap)
    minimapButton = button
    button:SetSize(24, 24)
    button:SetFrameLevel(Minimap:GetFrameLevel() + 8)
    button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
    local artwork = button:CreateTexture(nil, "ARTWORK")
    artwork:SetSize(15, 15)
    artwork:SetPoint("CENTER")
    artwork:SetTexture(icon)
    artwork:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    local border = button:CreateTexture(nil, "OVERLAY")
    border:SetSize(41, 41)
    border:SetPoint("TOPLEFT")
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button:SetScript("OnClick", LauncherClick)
    button:RegisterForDrag("LeftButton")
    button:SetScript("OnDragStart", function(self)
        if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
        self:SetScript("OnUpdate", DragMinimapButton)
    end)
    button:SetScript("OnDragStop", function(self)
        self:SetScript("OnUpdate", nil)
        DragMinimapButton()
    end)
    button:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:SetText(titleName)
        GameTooltip:AddLine("Left-click: rankings. Right-click: options. Drag to move.", 1, 1, 1)
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", function(self)
        if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
    end)
    Minimap:HookScript("OnSizeChanged", PlaceMinimapButton)
    PlaceMinimapButton()
end

local function CreateLauncher()
    local broker = LibStub and LibStub("LibDataBroker-1.1", true)
    local libIcon = LibStub and LibStub("LibDBIcon-1.0", true)
    local launcher = broker and broker:NewDataObject(addonName, {
        type = "launcher",
        label = titleName,
        icon = icon,
        OnClick = LauncherClick,
        OnTooltipShow = function(tip)
            tip:AddLine(titleName)
            tip:AddLine("Left-click: raid rankings. Right-click: options.", 1, 1, 1)
        end,
    })
    if not launcher or not libIcon then
        CreateMinimapButton()
        return
    end
    libIcon:Register(addonName, launcher, db.minimap)
    if libIcon.SetButtonSize and libIcon.SetButtonIcon and libIcon.SetButtonBorder and libIcon.SetButtonBackground then
        libIcon:SetButtonSize(addonName, 24)
        libIcon:SetButtonIcon(addonName, nil, 15, "CENTER")
        libIcon:SetButtonBorder(addonName, nil, 41, "TOPLEFT")
        libIcon:SetButtonBackground(addonName, nil, 16, "CENTER")
    end
end

local equippedTooltipRank

local function TooltipItemID(tooltip)
    if not tooltip.GetItem then return end
    local _, link = tooltip:GetItem()
    if type(link) == "string" and not IsSecret(link) then
        return tonumber(link:match("item:(%d+)"))
    end
end

local function AddTooltipRanks(tooltip, itemID)
    if type(itemID) ~= "number" or IsSecret(itemID) or not ranks then return end
    local isLoaded = C_AddOns and C_AddOns.IsAddOnLoaded or IsAddOnLoaded
    if dev and isLoaded and isLoaded("PriestBiS") then return end
    local result = ranks[itemID]
    if not result then return end
    local visible = db.showSpecs
    local holy = visible ~= "shadow" and result.holy
    local shadow = visible ~= "holy" and result.shadow
    if not holy and not shadow then return end
    if tooltip == GameTooltip then
        if equippedTooltipRank == itemID then return end
        equippedTooltipRank = itemID
    end
    local line = holy and ("Holy #" .. holy) or ""
    if shadow then line = line .. (holy and " / " or "") .. "Shadow #" .. shadow end
    tooltip:AddDoubleLine(titleName .. " " .. ns.modeLabels[db.mode] .. " (" .. data.slots[result.slot] .. ")",
        line, 0.68, 0.83, 1, 1, 1, 1)
    return true
end

local function InstallTooltips()
    local function ClearEquippedRank() equippedTooltipRank = nil end
    GameTooltip:HookScript("OnTooltipCleared", ClearEquippedRank)
    GameTooltip:HookScript("OnHide", ClearEquippedRank)
    if GameTooltip.GetPrimaryTooltipData and TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall
        and Enum and Enum.TooltipDataType and Enum.TooltipDataType.Item then
        TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tooltip, item)
            local id = item and item.id
            if type(id) ~= "number" or IsSecret(id) then id = TooltipItemID(tooltip) end
            AddTooltipRanks(tooltip, id)
        end)
    else
        for _, name in ipairs({ prefix .. "ItemTooltip", "GameTooltip", "ItemRefTooltip", "ShoppingTooltip1", "ShoppingTooltip2",
            "ItemRefShoppingTooltip1", "ItemRefShoppingTooltip2" }) do
            local tooltip = _G[name]
            if tooltip and tooltip:HasScript("OnTooltipSetItem") then
                tooltip:HookScript("OnTooltipSetItem", function(self)
                    AddTooltipRanks(self, TooltipItemID(self))
                end)
            end
        end
    end
    -- Equipped slots can build a tooltip without passing an item ID to the item callback.
    hooksecurefunc(GameTooltip, "SetInventoryItem", function(tooltip, unit, equipmentSlot)
        if IsSecret(unit) or unit ~= "player" or tooltip:NumLines() == 0 then return end
        local id = TooltipItemID(tooltip) or GetInventoryItemID(unit, equipmentSlot)
        if AddTooltipRanks(tooltip, id) and tooltip:IsShown() then tooltip:Show() end
    end)
end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:RegisterEvent("SKILL_LINES_CHANGED")
events:RegisterEvent("BAG_UPDATE_DELAYED")
events:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
events:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_LOGIN" then
        if type(_G[dbKey]) ~= "table" then _G[dbKey] = {} end
        db = _G[dbKey]
        if not data.profiles[db.mode] then db.mode = "raid" end
        if not data.profiles[db.mode][db.preset] then db.preset = "Osiris" end
        UpdateRankings()
        local visible = db.showSpecs
        if visible == "holy" or visible == "shadow" then
            spec = visible
        else
            db.showSpecs = "both"
        end
        local angle = db.minimapAngle
        if type(angle) ~= "number" or angle ~= angle or math.abs(angle) == math.huge then
            angle = math.rad(225)
        end
        if type(db.minimap) ~= "table" then
            db.minimap = { minimapPos = math.deg(angle) % 360 }
        end
        local position = db.minimap.minimapPos
        if type(position) ~= "number" or position ~= position or math.abs(position) == math.huge then
            db.minimap.minimapPos = math.deg(angle) % 360
        end
        itemTooltip = CreateFrame("GameTooltip", prefix .. "ItemTooltip", UIParent, "GameTooltipTemplate")
        itemTooltip:SetClampedToScreen(true)
        itemTooltip:EnableMouse(false)
        CreateLauncher()
        RegisterOptions()
        InstallTooltips()
    elseif db then
        if event ~= "BAG_UPDATE_DELAYED" and event ~= "PLAYER_EQUIPMENT_CHANGED" then UpdateRankings() end
        if panel and panel:IsShown() then Render() end
    end
end)

local slashKey = prefix:upper()
_G["SLASH_" .. slashKey .. "1"] = dev and "/priestbisdev" or "/priestbis"
SlashCmdList[slashKey] = TogglePanel
