-- ============================================================================
-- MinhDZ Hub Update v62 - EMPTY GUI SHELL
-- Keeps only the Night Hub window GUI. All tabs, sub-tabs, sections,
-- controls, callbacks, gameplay logic, remotes, and automation workers are absent.
-- Developer: dev: P.Minh (2012)
-- ============================================================================

if not game:IsLoaded() then
    game.Loaded:Wait()
end

-- Stop and remove a previous instance before creating the empty GUI shell.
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
    if previousGui and type(previousGui.Destroy) == "function" then
        pcall(function()
            previousGui:Destroy()
        end)
    end

    env.__NightZHub = nil
    env.__MinhDZGuiOnly = nil
end)

-- Load the UI library and create the window only. No page-creation or control
-- APIs are called anywhere in this build.
local NIGHT_UI_LIBRARY_URL = "https://nighthub.site/uilibrary.lua"
local nightUiSource = game:HttpGet(NIGHT_UI_LIBRARY_URL)
assert(type(nightUiSource) == "string" and #nightUiSource > 1000,
    "Night Hub UI library download was empty")

local nightUiLoader, compileError = loadstring(nightUiSource)
assert(type(nightUiLoader) == "function",
    tostring(compileError or "Night Hub UI library did not compile"))

local nightUiLibrary = nightUiLoader()
assert(type(nightUiLibrary) == "table"
    and type(nightUiLibrary.CreateWindow) == "function",
    "Night Hub UI library API is incompatible")

local window = nightUiLibrary.CreateWindow({
    Title = "MINHDZ HUB",
    SubTitle = "M I N H D Z  |  B L O X  F R U I T S",
    Owner = "MinhDZ",
    Version = "v62 GUI",
    About = "Empty GUI shell",
    Discord = "",
    Website = "",
    Language = "English",
})

assert(window ~= nil, "Night Hub UI CreateWindow returned nil")
assert(window.Gui and typeof(window.Gui) == "Instance",
    "Night Hub UI did not expose its ScreenGui lifecycle object")

-- Hide Night Hub branding labels only inside this window's own ScreenGui.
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

-- Save only the GUI reference to support clean re-execution.
pcall(function()
    if type(getgenv) == "function" then
        getgenv().__MinhDZGuiOnly = window
    end
end)

-- Release the title watcher and stored GUI reference when the window is destroyed.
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
