local ns = {}
for _, file in ipairs({ "Data.lua", "Rankings.lua" }) do
    assert(loadfile(file))("PriestBiS", ns)
end

local allProfessions = {}
for skill, name in pairs(ns.data.professions) do allProfessions[skill] = name end
local unrestricted = ns.BuildRankings(allProfessions, "Osiris", "raid")
local filtered, noRanks = ns.BuildRankings({}, "Osiris", "raid")
local gated, gatedProfile, gatedSlot
assert(ns.data.rankLimit == 20)
assert(filtered.holy and filtered.shadow, "Both raid lists are required")
for profile, slots in pairs(unrestricted) do
    assert(profile == "holy" or profile == "shadow", "Only raid rankings should ship")
    assert(#slots == 16 and #filtered[profile] == 16)
    for slot, entries in ipairs(slots) do
        assert(#entries <= 20 and #filtered[profile][slot] <= 20, profile .. " slot " .. slot)
        for _, entry in ipairs(entries) do
            local id = entry[1]
            local item = ns.data.items[id]
            if #item[5] > 0 or #item[6] > 0 then
                assert(not noRanks[id], "Gated item leaked into the unskilled ranks")
                gated, gatedProfile, gatedSlot = id, profile, slot
            end
        end
        for rank, entry in ipairs(filtered[profile][slot]) do
            local record = noRanks[entry[1]]
            assert(record[profile] == rank and record.slot == slot)
        end
    end
end
assert(gated, "Fixture needs a profession-gated top-20 item")

local function HeadScore(profile, id)
    for _, entry in ipairs(filtered[profile][1]) do
        if entry[1] == id then return entry[2] end
    end
    error("Expected set piece to rank in " .. profile)
end
-- Halo shares Spirit and Healing; Crown shares 14 spell damage and 1% plain hit.
assert(math.abs(HeadScore("holy", 280918) - (88.035 + 8.4)) < 1e-8)
assert(math.abs(HeadScore("shadow", 280924) - (69.785 + 6.94)) < 1e-8)

local methods = {}
for _, name in ipairs({ "SetSize", "SetWidth", "SetPoint", "ClearAllPoints", "SetFrameStrata",
    "SetFrameLevel", "SetClampedToScreen", "SetMovable", "EnableMouse", "SetBackdrop",
    "RegisterForDrag", "RegisterForClicks", "SetWordWrap", "SetJustifyH", "SetTexture", "SetTextColor",
    "SetTexCoord", "SetHighlightTexture", "LockHighlight", "UnlockHighlight", "EnableMouseWheel" }) do
    methods[name] = function() end
end
local function Frame(_, name)
    local frame = setmetatable({ scripts = {}, events = {}, lines = {}, shown = true }, { __index = methods })
    if name then _G[name] = frame end
    return frame
end
methods.CreateTexture = Frame
methods.CreateFontString = Frame
function methods:SetText(text) self.text = text end
function methods:GetSize() return 140, 140 end
function methods:SetSize(_, height) self.height = height end
function methods:SetHeight(height) self.height = height end
function methods:SetScrollChild(child) self.scrollChild = child end
function methods:SetVerticalScroll(offset) self.offset = offset end
function methods:GetVerticalScroll() return self.offset or 0 end
function methods:GetVerticalScrollRange() return math.max(0, self.scrollChild.height - self.height) end
function methods:GetFrameLevel() return 1 end
function methods:SetScript(script, handler) self.scripts[script] = handler end
function methods:HookScript(script, handler) self.scripts[script] = handler end
function methods:Show() self.shown = true end
function methods:Hide()
    self.shown = false
    if self.scripts.OnHide then self.scripts.OnHide(self) end
end
function methods:IsShown() return self.shown end
function methods:IsVisible() return self.shown and (not self.parent or self.parent:IsVisible()) end
function methods:SetShown(shown) self.shown = shown end
function methods:IsOwned(owner) return self.owner == owner end
function methods:SetOwner(owner) self.owner, self.lines = owner, {} end
function methods:RegisterEvent(name) self.events[name] = true end
function methods:AddDoubleLine(title, ranks) self.lines[#self.lines + 1] = title .. ": " .. ranks end
function methods:AddLine(text) self.lines[#self.lines + 1] = text end
function methods:NumLines() return #self.lines end
function methods:SetChecked(value) self.checked = value end
function methods:GetChecked() return self.checked end
function methods:Enable() self.disabled = false end
function methods:Disable() self.disabled = true end
function hooksecurefunc(object, name, hook)
    local original = assert(object[name])
    object[name] = function(...)
        original(...)
        hook(...)
    end
end

local listener
function CreateFrame(frameType, name, parent)
    local frame = Frame(frameType, name)
    frame.parent = parent
    frame.children = {}
    frame.frameType = frameType
    if parent and parent.children then table.insert(parent.children, frame) end
    listener = frame
    return frame
end
function issecretvalue(value) return value == -99 end
local learned = {}
function GetProfessions() return unpack(learned) end
function GetProfessionInfo(id) return allProfessions[id], nil, 300, nil, nil, nil, id end
Minimap, UIParent, GameTooltip = Frame(), Frame(), Frame()
ITEM_QUALITY_COLORS = setmetatable({}, { __index = function() return { r = 1, g = 1, b = 1 } end })
SlashCmdList, UISpecialFrames = {}, {}
local category
Settings = {
    RegisterCanvasLayoutCategory = function(frame, name)
        assert(name == "PriestBiS")
        return { GetID = function() return name end, frame = frame }
    end,
    RegisterAddOnCategory = function(value) category = value end,
    OpenToCategory = function(id)
        assert(id == category:GetID())
        category.frame.scripts.OnShow()
    end,
}
local function OptionButtons()
    local buttons = {}
    for _, frame in ipairs(category.frame.children) do buttons[frame.text or frame.frameType] = frame end
    return buttons
end
local callback
Enum = { TooltipDataType = { Item = 0 } }
function GameTooltip:GetPrimaryTooltipData() end
local equipped = { [11] = 20632, [12] = 275738 }
local bags = { [-1] = { 19426 }, [4] = {} }
C_Container = {
    GetContainerNumSlots = function(bag) return bags[bag] and #bags[bag] or 0 end,
    GetContainerItemID = function(bag, slot) return bags[bag][slot] end,
}
function GetInventoryItemID(unit, slot)
    assert(unit == "player")
    return equipped[slot]
end
function GameTooltip:SetInventoryItem(_, slot)
    self.scripts.OnTooltipCleared()
    self.lines = { "Equipped item" }
    if slot == 11 then callback(self, {}) end
    if slot == 12 then callback(self, { id = equipped[slot] }) end
end
TooltipDataProcessor = { AddTooltipPostCall = function(kind, handler)
    assert(kind == Enum.TooltipDataType.Item)
    callback = handler
end }
local cached, pending = {}, {}
Item = { CreateFromItemID = function(_, id)
    return {
        IsItemDataCached = function() return cached[id] ~= false end,
        GetItemLink = function() if cached[id] ~= false then return "|Hitem:" .. id .. "|h[Test]|h" end end,
        ContinueOnItemLoad = function(_, ready) pending[id] = ready end,
    }
end }
function methods:SetItemByID(id)
    assert(cached[id] ~= false, "Native tooltip must wait for item data")
    self.lines = {}
    self.loadedID = id
    callback(self, { id = id })
end

assert(loadfile("PriestBiS.lua"))("PriestBiS", ns)
local events = listener
local function Fire(event)
    assert(events.events[event], "Unregistered event: " .. event)
    events.scripts.OnEvent(events, event)
end
Fire("PLAYER_LOGIN")
assert(PriestBiSDB.preset == "Osiris" and PriestBiSDB.mode == "raid", "Existing installs default to Osiris Raid")
for slot = 11, 12 do
    local id = equipped[slot]
    GameTooltip:SetInventoryItem("player", slot)
    assert(#GameTooltip.lines == 2, "Expected exactly one raid rank for equipped ring")
    assert(GameTooltip.lines[2]:match("^PriestBiS Raid %(Rings %(2 slots%)%): .*Shadow #" .. noRanks[id].shadow .. "$"))
end
GameTooltip:SetInventoryItem("player", 11)
assert(#GameTooltip.lines == 2, "A new hover should still show the rank")
GameTooltip:SetInventoryItem("player", 13)
assert(#GameTooltip.lines == 1, "An unranked item must not inherit the previous ring's rank")
PriestBiSMinimapButton.scripts.OnClick(nil, "LeftButton")
local window = PriestBiSWindow
assert(window:IsShown() and window.footer.text:find("5-piece Vestments of Conviction", 1, true))
assert(window.rows[20].itemID == filtered.holy[1][20][1])
window.choices.shadow.scripts.OnClick()
window.choices[2].scripts.OnClick()
assert(window.rows[1].itemID == 278495 and window.rows[3].itemID == 22403, "King's Covenant should be #1 and Nacreous Shell Necklace #3 with Osiris Shadow Raid weights")
local necklaceTip = Frame()
callback(necklaceTip, { id = 22403 })
assert(necklaceTip.lines[1]:match("Shadow #3$"))

local function AssertNeckComparison(baseline, firstDelta, secondDelta)
    assert(window.comparison.text:find(baseline, 1, true), window.comparison.text)
    assert(window.rows[1].delta.text == firstDelta, window.rows[1].delta.text)
    if secondDelta then assert(window.rows[2].delta.text == secondDelta, window.rows[2].delta.text) end
end
AssertNeckComparison("No scored item", "N/A")
equipped[2] = 22403
Fire("PLAYER_EQUIPMENT_CHANGED")
AssertNeckComparison("Nacreous Shell Necklace", "+71.0%", "+7.3%")
bags[4] = { 18723, 19426 }
Fire("BAG_UPDATE_DELAYED")
AssertNeckComparison("Orb of the Darkmoon", "+59.3%", "0.0%")
PriestBiSMinimapButton.scripts.OnClick(nil, "RightButton")
local presetOptions = OptionButtons()
for _, choice in ipairs({
    { "Pawn", "Pawn", 18 }, { "WowTBC", "WowTBC", 4 }, { "Icy Veins", "IcyVeins", 3 }, { "Wowhead", "Wowhead", 2 },
}) do
    local label, key, rank = unpack(choice)
    presetOptions[label].scripts.OnClick()
    assert(PriestBiSDB.preset == key and window.rows[rank].itemID == 22403)
    assert(window.footer.text:find("Website preset: " .. label, 1, true))
    local updated = Frame()
    callback(updated, { id = 22403 })
    assert(updated.lines[1]:match("Shadow #" .. rank .. "$"))
end
AssertNeckComparison("Nacreous Shell Necklace", "+63.3%", "0.0%")
presetOptions.Osiris.scripts.OnClick()
AssertNeckComparison("Orb of the Darkmoon", "+59.3%", "0.0%")
window.choices.dungeon.scripts.OnClick()
assert(PriestBiSDB.mode == "dungeon" and window.heading.text == "Neck  |  Shadow Dungeon")
assert(window.rows[4].itemID == 22403)
AssertNeckComparison("Orb of the Darkmoon", "+44.8%", "0.0%")
local dungeonTip = Frame()
callback(dungeonTip, { id = 22403 })
assert(dungeonTip.lines[1] == "PriestBiS Dungeon (Neck): Shadow #4")
window.choices.raid.scripts.OnClick()
AssertNeckComparison("Orb of the Darkmoon", "+59.3%", "0.0%")
window.choices.holy.scripts.OnClick()
assert(window.comparison.text:find("Animated Chain Necklace", 1, true))
window.choices.shadow.scripts.OnClick()
equipped[2] = nil
bags[4] = { 18723 }
Fire("BAG_UPDATE_DELAYED")
assert(not noRanks[18723].shadow, "Fixture must be outside the Shadow top 20")
-- The exact 181.25% midpoint formats differently on Windows and Linux.
AssertNeckComparison("Animated Chain Necklace", string.format("%+.1f%%", 181.25), "+76.5%")
bags[4] = { 12019 }
Fire("BAG_UPDATE_DELAYED")
AssertNeckComparison("No positive comparison score: Cerulean Talisman", "N/A")
bags[4] = {}

window.choices[11].scripts.OnClick()
assert(window.heading.text == "Rings (2 slots)  |  Shadow Raid")
assert(window.footer.text:find("5-piece Raiments of Conviction", 1, true))
local ring20 = filtered.shadow[11][20][1]
assert(window.rows[20].itemID == ring20)
local bottom = window.scroll:GetVerticalScrollRange()
assert(bottom > 0)
window.scroll.scripts.OnMouseWheel(window.scroll, -10)
assert(window.scroll:GetVerticalScroll() == bottom)
local rank20Tip = Frame()
callback(rank20Tip, { id = ring20 })
assert(rank20Tip.lines[1]:find("Shadow #20", 1, true))
window.choices[1].scripts.OnClick()
assert(window.scroll:GetVerticalScroll() == 0)

local first, second = window.rows[1], window.rows[2]
local firstID, secondID = first.itemID, second.itemID
local linking, links = false, {}
function IsModifiedClick(action) return action == "CHATLINK" and linking end
function ChatEdit_InsertLink(link) links[#links + 1] = assert(link) end
first.scripts.OnClick(first, "LeftButton")
linking = true
first.scripts.OnClick(first, "RightButton")
assert(#links == 0, "Only a modified left click should insert a link")
first.scripts.OnClick(first, "LeftButton")
assert(#links == 1 and links[1] == "|Hitem:" .. firstID .. "|h[Test]|h")
cached[secondID] = false
second.scripts.OnClick(second, "LeftButton")
linking = false
assert(#links == 1)
cached[secondID] = true
pending[secondID]()
assert(#links == 2 and links[2] == "|Hitem:" .. secondID .. "|h[Test]|h")
local rowTip = PriestBiSItemTooltip
cached[firstID], cached[secondID] = false, false
first.scripts.OnEnter(first)
assert(rowTip:IsShown() and rowTip.lines[1] == "Waiting for item data...")
cached[firstID] = true
pending[firstID]()
assert(rowTip.loadedID == firstID, "Tooltip should refresh when the item arrives")
cached[firstID] = false
first.scripts.OnEnter(first)
first.scripts.OnLeave(first)
second.scripts.OnEnter(second)
cached[firstID] = true
pending[firstID]()
assert(rowTip:IsOwned(second) and rowTip.lines[1] == "Waiting for item data...")
second.scripts.OnLeave(second)
cached[secondID] = true
pending[secondID]()
assert(not rowTip:IsShown(), "A late item response must not reopen a dismissed tooltip")

local tip = Frame()
callback(tip, { id = gated })
callback(tip, { id = -99 })
callback(tip, { id = 1 })
assert(#tip.lines == 0)

local skillLines = {}
for skill, name in pairs(allProfessions) do
    if #learned == 0 then
        learned[1] = skill
    else
        skillLines[#skillLines + 1] = { skillID = skill, name = name, rank = 300 }
    end
end
C_SkillInfo = {
    GetNumSkillLines = function() return #skillLines end,
    GetSkillLineInfo = function(index) return skillLines[index] end,
}
Fire("SKILL_LINES_CHANGED")
window.choices[gatedProfile].scripts.OnClick()
window.choices[gatedSlot].scripts.OnClick()
local gatedRow
for _, row in ipairs(window.rows) do if row.itemID == gated then gatedRow = row end end
assert(gatedRow, "Learning the profession must update the open panel")
gatedRow.scripts.OnEnter(gatedRow)
callback(tip, { id = gated })
assert(#tip.lines > 0 and table.concat(tip.lines, "\n") == table.concat(rowTip.lines, "\n"))

local both, bothRanks
for id, record in pairs(select(2, ns.BuildRankings(allProfessions, "Osiris", "raid"))) do
    if record.holy and record.shadow and noRanks[id] and noRanks[id].holy and noRanks[id].shadow then
        both, bothRanks = id, record
        break
    end
end
assert(both)
tip.lines = {}
callback(tip, { id = both })
assert(#tip.lines == 1)
assert(tip.lines[1] == ("PriestBiS Raid (%s): Holy #%d / Shadow #%d"):format(
    ns.data.slots[bothRanks.slot], bothRanks.holy, bothRanks.shadow))
learned, skillLines = {}, {}
Fire("SKILL_LINES_CHANGED")
tip.lines = {}
callback(tip, { id = gated })
assert(#tip.lines == 0, "Unlearning a profession must also update tooltip ranks")
PriestBiSMinimapButton.scripts.OnClick(nil, "RightButton")
local options = OptionButtons()
assert(options.CheckButton.disabled, "Titan alignment is unavailable without Titan")
options.Holy.scripts.OnClick()
assert(PriestBiSDB.showSpecs == "holy" and not window.choices.shadow:IsShown())
tip.lines = {}
callback(tip, { id = both })
assert(#tip.lines == 1 and tip.lines[1]:find("Holy #", 1, true) and not tip.lines[1]:find("Shadow #", 1, true))
options.Shadow.scripts.OnClick()
assert(PriestBiSDB.showSpecs == "shadow" and not window.choices.holy:IsShown())
tip.lines = {}
callback(tip, { id = both })
assert(#tip.lines == 1 and tip.lines[1]:find("Shadow #", 1, true) and not tip.lines[1]:find("Holy #", 1, true))
options.Both.scripts.OnClick()
assert(window.choices.holy:IsShown() and window.choices.shadow:IsShown())
PriestBiSMinimapButton.scripts.OnClick(nil, "LeftButton")
assert(not window:IsShown())

GameTooltip.GetPrimaryTooltipData = nil
ItemRefTooltip, ShoppingTooltip1 = Frame(), Frame()
function methods:HasScript(script) return script == "OnTooltipSetItem" end
function methods:GetItem() return nil, "item:" .. both end
assert(loadfile("PriestBiS.lua"))("PriestBiS", ns)
listener.scripts.OnEvent(listener, "PLAYER_LOGIN")
for _, tooltip in ipairs({ GameTooltip, ItemRefTooltip, ShoppingTooltip1 }) do
    tooltip.lines = {}
    tooltip.scripts.OnTooltipSetItem(tooltip)
    assert(#tooltip.lines > 0, "Legacy item hooks must cover hover, linked and comparison items")
end

local launcher, registered, buttonSize
local libs = {
    ["LibDataBroker-1.1"] = { NewDataObject = function(_, name, data)
        assert(name == "PriestBiS")
        launcher = data
        return data
    end },
    ["LibDBIcon-1.0"] = {
        Register = function(_, name, data, settings)
            assert(name == "PriestBiS" and data == launcher)
            registered = settings
        end,
        SetButtonSize = function(_, _, size) buttonSize = size end,
        SetButtonIcon = function() end,
        SetButtonBorder = function() end,
        SetButtonBackground = function() end,
    },
}
LibStub = function(name) return libs[name] end
PriestBiSDB = { minimapAngle = math.rad(90), showSpecs = "shadow", preset = "Pawn", mode = "dungeon" }
local right, relayouts = true, 0
TitanGetVar = function(name, key)
    assert(name == "PriestBiS" and key == "DisplayOnRightSide")
    return right
end
TitanSetVar = function(name, key, value)
    TitanGetVar(name, key)
    right = value
end
Titan_G = { bars = { ShowPlugins = function() relayouts = relayouts + 1 end } }
PriestBiSMinimapButton = nil
assert(loadfile("PriestBiS.lua"))("PriestBiS", ns)
listener.scripts.OnEvent(listener, "PLAYER_LOGIN")
assert(launcher.type == "launcher" and launcher.icon and launcher.label == "PriestBiS")
assert(registered == PriestBiSDB.minimap and registered.minimapPos == 90)
assert(buttonSize == 24 and not PriestBiSMinimapButton)
launcher.OnClick(nil, "LeftButton")
assert(PriestBiSWindow:IsShown())
assert(PriestBiSWindow.heading.text:find("Shadow Dungeon", 1, true), "Saved content mode must load")
assert(PriestBiSWindow.footer.text:find("Website preset: Pawn", 1, true), "Saved preset must load before opening the window")
launcher.OnClick(nil, "RightButton")
assert(PriestBiSWindow:IsShown())
local titanOptions = OptionButtons()
local alignment = titanOptions.CheckButton
assert(not alignment.disabled and alignment:GetChecked())
alignment:SetChecked(false)
alignment.scripts.OnClick(alignment)
assert(right == false and relayouts == 1)
Settings.OpenToCategory("PriestBiS")
assert(not alignment:GetChecked())
alignment:SetChecked(true)
alignment.scripts.OnClick(alignment)
assert(right and relayouts == 2)
titanOptions.Both.scripts.OnClick()
assert(PriestBiSDB.showSpecs == "both" and PriestBiSWindow.choices.holy:IsShown())
launcher.OnClick(nil, "LeftButton")
assert(not PriestBiSWindow:IsShown())

local releaseLauncher = launcher
local releaseCategory = category
local releaseSlash = SlashCmdList.PRIESTBIS
local releaseDB = PriestBiSDB
local loadedRelease = true
C_AddOns = { IsAddOnLoaded = function(name) return name == "PriestBiS" and loadedRelease end }
Settings.RegisterCanvasLayoutCategory = function(frame, name)
    assert(name == "PriestBiS (Dev)")
    return { GetID = function() return name end, frame = frame }
end
libs["LibDataBroker-1.1"].NewDataObject = function(_, name, data)
    assert(name == "PriestBiS-dev")
    launcher = data
    return data
end
libs["LibDBIcon-1.0"].Register = function(_, name, data, settings)
    assert(name == "PriestBiS-dev" and data == launcher)
    registered = settings
end
TitanGetVar = function(name, key)
    assert(name == "PriestBiS-dev" and key == "DisplayOnRightSide")
    return false
end
GameTooltip.GetPrimaryTooltipData = function() end
assert(loadfile("PriestBiS.lua"))("PriestBiS-dev", ns)
listener.scripts.OnEvent(listener, "PLAYER_LOGIN")
assert(launcher.label == "PriestBiS (Dev)" and launcher ~= releaseLauncher)
assert(registered == PriestBiSDevDB.minimap and registered ~= releaseDB.minimap)
assert(category:GetID() ~= releaseCategory:GetID())
assert(SlashCmdList.PRIESTBIS == releaseSlash and SLASH_PRIESTBISDEV1 == "/priestbisdev")
SlashCmdList.PRIESTBISDEV()
assert(PriestBiSDevWindow:IsShown() and not PriestBiSWindow:IsShown())
releaseSlash()
assert(PriestBiSDevWindow:IsShown() and PriestBiSWindow:IsShown())
launcher.OnClick(nil, "RightButton")
OptionButtons().Shadow.scripts.OnClick()
assert(PriestBiSDevDB.showSpecs == "shadow" and releaseDB.showSpecs == "both")
tip.lines = {}
callback(tip, { id = both })
assert(#tip.lines == 0, "Only the installed release may annotate item tooltips while both copies are loaded")
loadedRelease = false
callback(tip, { id = both })
assert(#tip.lines == 1 and tip.lines[1]:find("PriestBiS (Dev) Raid", 1, true))

print("PriestBiS ranking, profession refresh, window and tooltip tests passed.")
