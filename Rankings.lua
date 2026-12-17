local _, ns = ...
local data = ns.data
local limit = data.rankLimit
ns.specs = { "holy", "shadow" }
ns.labels = { holy = "Holy", shadow = "Shadow" }
ns.modes = { "raid", "dungeon" }
ns.modeLabels = { raid = "Raid", dungeon = "Dungeon" }
ns.presetLabels = { IcyVeins = "Icy Veins" }

local function meetsRequirements(required, professions)
    if required then
        for _, skill in ipairs(required) do
            if not professions[skill] then return false end
        end
    end
    return true
end

local function eligible(item, professions)
    if not meetsRequirements(item[5], professions) then return false end
    if #item[6] == 0 then return true end
    for _, skill in ipairs(item[6]) do
        if professions[skill] then return true end
    end
    return false
end

function ns.BestOwnedItem(spec, slot, ids, professions, preset, mode)
    local scoreIndex = data.profiles[mode][preset][spec].scoreIndex
    local bestID, best
    for id in pairs(ids) do
        local item = data.ownedScores[id]
        if item and item[1] == slot and meetsRequirements(item[3], professions) then
            local score = item[scoreIndex]
            if not best or score > best or (score == best and id < bestID) then
                bestID, best = id, score
            end
        end
    end
    if bestID then return data.ownedScores[bestID][2], best end
end

function ns.BuildRankings(professions, preset, mode)
    local lists, byItem = {}, {}
    for _, spec in ipairs(ns.specs) do
        local candidates = data.profiles[mode][preset][spec]
        local slots = {}
        lists[spec] = slots
        for slot, entries in ipairs(candidates) do
            local top = {}
            slots[slot] = top
            for _, entry in ipairs(entries) do
                local id = entry[1]
                if eligible(data.items[id], professions) then
                    top[#top + 1] = entry
                    local ranks = byItem[id]
                    if not ranks then
                        ranks = { slot = slot }
                        byItem[id] = ranks
                    end
                    ranks[spec] = #top
                    if #top == limit then break end
                end
            end
        end
    end
    return lists, byItem
end
