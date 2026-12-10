-- ============================================================================
-- MinhDZ Hub Update v61 - GUI ONLY
-- All gameplay logic has been removed. This file creates the Night Hub UI only.
-- No farming, combat, teleport, remote calls, automation workers, or game actions.
-- Developer: dev: P.Minh (2012)
-- ============================================================================

if not game:IsLoaded() then
    game.Loaded:Wait()
end

-- Stop a previous MinhDZ/Night Hub instance before creating the GUI-only shell.
pcall(function()
    if type(getgenv) ~= "function" then
        return
    end

    local env = getgenv()
    local previousHub = env.__NightZHub

    if type(previousHub) == "table" then
        if type(previousHub.StopAll) == "function" then
            pcall(previousHub.StopAll)
        end

        local previousWindow = previousHub.Window
        if previousWindow and type(previousWindow.Destroy) == "function" then
            pcall(function()
                previousWindow:Destroy()
            end)
        end
    end

    local previousGui = env.__MinhDZGuiOnly
    if previousGui and previousGui.Destroy then
        pcall(function()
            previousGui:Destroy()
        end)
    end

    env.__NightZHub = nil
    env.__MinhDZGuiOnly = nil
end)

local NIGHT_UI_LIBRARY_URL = "https://nighthub.site/uilibrary.lua"
local nightUiSource = game:HttpGet(NIGHT_UI_LIBRARY_URL)
assert(type(nightUiSource) == "string" and #nightUiSource > 1000,
    "Night Hub UI library download was empty")

local nightUiLoader, compileError = loadstring(nightUiSource)
assert(type(nightUiLoader) == "function",
    tostring(compileError or "Night Hub UI library did not compile"))

local nightUiLibrary = nightUiLoader()
assert(type(nightUiLibrary) == "table" and type(nightUiLibrary.CreateWindow) == "function",
    "Night Hub UI library API is incompatible")

local function getUiMethod(owner, methodName)
    local ok, method = pcall(function()
        return owner and owner[methodName]
    end)

    if ok and type(method) == "function" then
        return method
    end

    return nil
end

local function callUi(owner, methodName, ...)
    local method = getUiMethod(owner, methodName)
    assert(method, "Night Hub UI method unavailable: " .. tostring(methodName))

    local args = table.pack(...)
    local ok, result = pcall(method, owner, table.unpack(args, 1, args.n))
    if ok then
        return result
    end

    local boundOk, boundResult = pcall(method, table.unpack(args, 1, args.n))
    if boundOk then
        return boundResult
    end

    error("Night Hub UI " .. tostring(methodName) .. " failed: "
        .. tostring(result) .. " | " .. tostring(boundResult))
end

local function yieldUiBuild()
    task.wait(0.008)
end

local window = nightUiLibrary.CreateWindow({
    Title = "MINHDZ HUB",
    SubTitle = "M I N H D Z  |  B L O X  F R U I T S",
    Owner = "MinhDZ",
    Version = "v61 GUI",
    About = "GUI only - gameplay removed",
    Discord = "",
    Website = "",
    Language = "English",
})

assert(window ~= nil, "Night Hub UI CreateWindow returned nil")
assert(window.Gui and typeof(window.Gui) == "Instance",
    "Night Hub UI did not expose its ScreenGui lifecycle object")

-- Keep the existing title cleanup, scoped only to this hub's own ScreenGui.
local function normalizeBrandText(value)
    return tostring(value or "")
        :lower()
        :gsub("<[^>]->", "")
        :gsub("[^%w]", "")
end

local function isTextObject(instance)
    return instance and (
        instance:IsA("TextLabel")
        or instance:IsA("TextButton")
        or instance:IsA("TextBox")
    )
end

local function hideNightBrandLabels(container)
    if not container then
        return
    end

    local labels = {}
    local hasNight, hasZ, hasSeries, hasNightZ, hasZSeries = false, false, false, false, false

    for _, child in ipairs(container:GetChildren()) do
        if isTextObject(child) then
            local compact = normalizeBrandText(child.Text)
            labels[#labels + 1] = { Object = child, Text = compact }

            if compact:find("night", 1, true) then hasNight = true end
            if compact == "z" then hasZ = true end
            if compact == "series" then hasSeries = true end
            if compact:find("nightz", 1, true) then hasNightZ = true end
            if compact:find("zseries", 1, true) then hasZSeries = true end
            if compact:find("nightzseries", 1, true) then hasZSeries = true end
        end
    end

    local matchesBrand = hasZSeries
        or (hasZ and hasSeries)
        or (hasNightZ and hasSeries)
        or (hasNight and hasZ and hasSeries)

    if not matchesBrand then
        return
    end

    for _, item in ipairs(labels) do
        local compact = item.Text
        if compact:find("night", 1, true)
            or compact == "z"
            or compact == "series"
            or compact:find("zseries", 1, true)
            or compact:find("nightz", 1, true) then
            pcall(function()
                item.Object.Visible = false
            end)
        end
    end
end

local watchedLabels = {}
local function watchBrandLabel(instance)
    if not isTextObject(instance) or watchedLabels[instance] then
        return
    end

    watchedLabels[instance] = true

    local function inspect()
        local parent = instance.Parent
        if parent then
            hideNightBrandLabels(parent)
        else
            local compact = normalizeBrandText(instance.Text)
            if compact:find("nightzseries", 1, true)
                or compact:find("zseries", 1, true) then
                pcall(function()
                    instance.Visible = false
                end)
            end
        end
    end

    inspect()
    pcall(function()
        instance:GetPropertyChangedSignal("Text"):Connect(inspect)
    end)
end

for _, descendant in ipairs(window.Gui:GetDescendants()) do
    watchBrandLabel(descendant)
end

local brandConnection = window.Gui.DescendantAdded:Connect(watchBrandLabel)

-- This GUI-only shell intentionally creates no functional callbacks.
-- Each section contains a static notice instead of gameplay controls.
local GUI_ONLY_NOTICE = "GUI only - gameplay controls and actions have been removed."

local function addSection(container, sectionName, description, icon)
    local section = callUi(container, "AddSection", {
        Name = sectionName,
        Desc = description or "",
        Icon = icon or "settings",
    })
    yieldUiBuild()

    callUi(section, "AddLabel", GUI_ONLY_NOTICE)
    yieldUiBuild()
    return section
end

local function addPageTab(tabConfig)
    local page = callUi(window, "AddTab", {
        Name = tabConfig.Name,
        Desc = tabConfig.Desc or "",
        Icon = tabConfig.Icon or "settings",
    })
    yieldUiBuild()

    if tabConfig.SubTabs then
        for _, subConfig in ipairs(tabConfig.SubTabs) do
            local subPage = callUi(page, "AddSubTab", subConfig.Name)
            yieldUiBuild()

            for _, sectionConfig in ipairs(subConfig.Sections or {}) do
                addSection(subPage, sectionConfig.Name, sectionConfig.Desc, sectionConfig.Icon)
            end
        end
    else
        for _, sectionConfig in ipairs(tabConfig.Sections or {}) do
            addSection(page, sectionConfig.Name, sectionConfig.Desc, sectionConfig.Icon)
        end
    end

    return page
end

local pages = {
    {
        Name = "Farm", Desc = "Level, boss, fruit, mastery", Icon = "swords",
        SubTabs = {
            { Name = "Main", Sections = {
                { Name = "Level", Desc = "Level and quest farming", Icon = "swords" },
                { Name = "Material", Desc = "Material farming", Icon = "package" },
                { Name = "Settings", Desc = "Farm display settings", Icon = "settings" },
            } },
            { Name = "Fruit", Sections = {
                { Name = "Fruit", Desc = "Fruit options", Icon = "apple" },
                { Name = "Dealer", Desc = "Fruit dealer", Icon = "tag" },
                { Name = "Shop Stock", Desc = "Fruit stock display", Icon = "shopping-bag" },
            } },
            { Name = "Mastery", Sections = {
                { Name = "All Weapons", Desc = "Mastery categories", Icon = "crosshair" },
                { Name = "Skills", Desc = "Skill display", Icon = "zap" },
            } },
        },
    },
    {
        Name = "Stats", Desc = "Auto stat points", Icon = "sliders-horizontal",
        Sections = {
            { Name = "Points", Desc = "Stat categories", Icon = "sliders-horizontal" },
            { Name = "Preset", Desc = "Stat presets", Icon = "list" },
        },
    },
    {
        Name = "Event", Desc = "Seasonal and island events", Icon = "zap",
        Sections = {
            { Name = "Halloween", Desc = "Seasonal event", Icon = "ghost" },
            { Name = "Island Secrets", Desc = "Secret quest display", Icon = "eye" },
            { Name = "Dojo", Desc = "Dojo progression", Icon = "crown" },
        },
    },
    {
        Name = "Sea", Desc = "Sea event pages", Icon = "globe",
        SubTabs = {
            { Name = "Hunt", Sections = {
                { Name = "Hunt", Desc = "Sea event categories", Icon = "crosshair" },
                { Name = "Boat", Desc = "Boat settings", Icon = "ship" },
                { Name = "Sea Beast", Desc = "Sea Beast display", Icon = "waves" },
            } },
            { Name = "Skills", Sections = {
                { Name = "Skills", Desc = "Weapon skill settings", Icon = "zap" },
            } },
            { Name = "Event", Sections = {
                { Name = "Recommend", Desc = "Sea event setup", Icon = "crown" },
            } },
        },
    },
    {
        Name = "Melee", Desc = "Fighting styles", Icon = "swords",
        Sections = {
            { Name = "Base Styles", Desc = "Base fighting styles", Icon = "swords" },
            { Name = "New Styles", Desc = "New fighting styles", Icon = "zap" },
            { Name = "V2 Styles", Desc = "Upgraded fighting styles", Icon = "trending-up" },
            { Name = "Advanced", Desc = "Advanced style options", Icon = "settings" },
            { Name = "Unlock", Desc = "Style unlock information", Icon = "unlock" },
            { Name = "Dragon Talon Upgrade", Desc = "Style upgrade display", Icon = "zap" },
            { Name = "Sharkman Master", Desc = "Style progression display", Icon = "crosshair" },
        },
    },
    {
        Name = "Haki", Desc = "Aura, Instinct, colours", Icon = "eye",
        Sections = {
            { Name = "Aura", Desc = "Aura settings", Icon = "eye" },
            { Name = "Instinct", Desc = "Instinct settings", Icon = "scan-eye" },
            { Name = "Colours", Desc = "Aura colour display", Icon = "palette" },
            { Name = "Abilities", Desc = "Haki abilities", Icon = "sparkles" },
        },
    },
    {
        Name = "Items", Desc = "Swords, guns, accessories", Icon = "tag",
        SubTabs = {
            { Name = "Swords", Sections = {
                { Name = "Upgrade", Desc = "Sword upgrade display", Icon = "zap" },
                { Name = "Sword Shop", Desc = "Sword shop display", Icon = "shopping-bag" },
            } },
            { Name = "Guns", Sections = {
                { Name = "Upgrade", Desc = "Gun upgrade display", Icon = "zap" },
                { Name = "Gun Shop", Desc = "Gun shop display", Icon = "shopping-bag" },
                { Name = "Special Guns", Desc = "Special gun list", Icon = "crosshair" },
            } },
            { Name = "Accessories", Sections = {
                { Name = "Equip", Desc = "Accessory display", Icon = "crown" },
                { Name = "Accessory Shop", Desc = "Accessory shop display", Icon = "shopping-bag" },
            } },
            { Name = "Craft", Sections = {
                { Name = "Prehistoric", Desc = "Prehistoric craft display", Icon = "zap" },
                { Name = "Leviathan", Desc = "Leviathan craft display", Icon = "globe" },
                { Name = "Scrolls", Desc = "Scroll craft display", Icon = "tag" },
                { Name = "Death King", Desc = "Death King item display", Icon = "crown" },
                { Name = "Enchant", Desc = "Enchant display", Icon = "zap" },
                { Name = "Aura", Desc = "Aura craft display", Icon = "crown" },
            } },
        },
    },
    {
        Name = "Race", Desc = "Race progression", Icon = "user",
        Sections = {
            { Name = "Race Trainer", Desc = "Race training display", Icon = "user" },
            { Name = "Upgraded Race", Desc = "Race upgrade display", Icon = "trending-up" },
            { Name = "Draco", Desc = "Draco progression display", Icon = "crown" },
            { Name = "Temple & Mirage", Desc = "Temple and Mirage display", Icon = "eye" },
            { Name = "Evolve", Desc = "Race evolution display", Icon = "refresh-cw" },
        },
    },
    {
        Name = "Raid", Desc = "Raids and awakening", Icon = "zap",
        Sections = {
            { Name = "Raid", Desc = "Raid options display", Icon = "zap" },
            { Name = "Dungeon", Desc = "Dungeon display", Icon = "crosshair" },
            { Name = "Awakening", Desc = "Awakening display", Icon = "sparkles" },
        },
    },
    {
        Name = "Travel", Desc = "Seas, islands, servers", Icon = "globe",
        Sections = {
            { Name = "Teleport", Desc = "Travel destinations display", Icon = "map-pin" },
            { Name = "Islands", Desc = "Island list display", Icon = "map" },
            { Name = "Server", Desc = "Server options display", Icon = "server" },
            { Name = "Hop Islands / Events", Desc = "Island and event list", Icon = "globe" },
        },
    },
    {
        Name = "Boss", Desc = "Boss pages", Icon = "crown",
        Sections = {
            { Name = "Summon", Desc = "Boss summon display", Icon = "crown" },
            { Name = "Legendary", Desc = "Legendary boss display", Icon = "star" },
            { Name = "Boss Drops", Desc = "Boss drop display", Icon = "package" },
            { Name = "Hop", Desc = "Boss server page", Icon = "server" },
        },
    },
    {
        Name = "Events", Desc = "Leviathan, islands, chests", Icon = "zap",
        Sections = {
            { Name = "Leviathan", Desc = "Leviathan event display", Icon = "waves" },
            { Name = "Islands", Desc = "Event island display", Icon = "map" },
            { Name = "Quests & Crafts", Desc = "Event quest and craft display", Icon = "list" },
            { Name = "Halloween", Desc = "Seasonal event display", Icon = "ghost" },
            { Name = "Island Secrets", Desc = "Secret location display", Icon = "eye" },
        },
    },
    {
        Name = "Player", Desc = "Race skills, haki, movement", Icon = "user",
        Sections = {
            { Name = "Movement", Desc = "Movement display", Icon = "move" },
            { Name = "Combat", Desc = "Combat display", Icon = "crosshair" },
            { Name = "Team", Desc = "Team display", Icon = "users" },
            { Name = "PvP", Desc = "PvP display", Icon = "swords" },
            { Name = "ESP", Desc = "ESP display", Icon = "eye" },
            { Name = "Utility", Desc = "Player utilities display", Icon = "settings" },
        },
    },
    {
        Name = "Fishing", Desc = "Fish, bait, angler quests", Icon = "fish",
        Sections = {
            { Name = "Fishing", Desc = "Fishing display", Icon = "fish" },
            { Name = "Campfire", Desc = "Campfire display", Icon = "flame" },
        },
    },
    {
        Name = "Fruit", Desc = "Fruit options", Icon = "apple",
        Sections = {
            { Name = "Dealer", Desc = "Fruit dealer display", Icon = "tag" },
            { Name = "Stock", Desc = "Fruit stock display", Icon = "shopping-bag" },
            { Name = "Raid", Desc = "Fruit raid display", Icon = "zap" },
        },
    },
    {
        Name = "Config", Desc = "Profiles and presets", Icon = "folder-cog",
        Sections = {
            { Name = "Config", Desc = "Configuration display", Icon = "settings" },
            { Name = "Preset", Desc = "Preset display", Icon = "list" },
        },
    },
    {
        Name = "Status", Desc = "Hub and server status", Icon = "activity",
        Sections = {
            { Name = "Server Status", Desc = "Status display", Icon = "server" },
            { Name = "Status", Desc = "Information display", Icon = "info" },
        },
    },
    {
        Name = "Hop Server", Desc = "Server browser", Icon = "server",
        Sections = {
            { Name = "Server List", Desc = "Server list display", Icon = "list" },
            { Name = "Hop Islands / Events", Desc = "Server destination display", Icon = "globe" },
        },
    },
    {
        Name = "Settings", Desc = "Language and interface", Icon = "settings",
        Sections = {
            { Name = "Settings", Desc = "Interface settings display", Icon = "settings" },
            { Name = "Game", Desc = "Game information display", Icon = "gamepad-2" },
            { Name = "Menus", Desc = "Menu options display", Icon = "layout-dashboard" },
            { Name = "Support", Desc = "Support information", Icon = "help-circle" },
        },
    },
}

for _, pageConfig in ipairs(pages) do
    addPageTab(pageConfig)
end

-- Save only the GUI object reference for clean re-execution; no gameplay state is stored.
pcall(function()
    if type(getgenv) == "function" then
        getgenv().__MinhDZGuiOnly = window
    end
end)

-- Disconnect the title watcher when the window is destroyed.
if window.Gui.Destroying then
    window.Gui.Destroying:Connect(function()
        pcall(function()
            brandConnection:Disconnect()
        end)

        pcall(function()
            if type(getgenv) == "function" then
                local env = getgenv()
                if env.__MinhDZGuiOnly == window then
                    env.__MinhDZGuiOnly = nil
                end
            end
        end)
    end)
end
