local _, F = ...

local presets = {
    {
        name = "Gothic Aether", short = "Aether", seal = "Aether",
        headingFile = "Fonts\\MORPHEUS.TTF",
        cover = {.075, .045, .105}, sidebar = {.135, .09, .185}, panel = {.17, .125, .225},
        paper = {.84, .705, .535}, ink = {.17, .095, .225}, secondaryInk = {.26, .15, .31},
        text = {.955, .925, .985}, muted = {.78, .72, .86}, accent = {.895, .79, 1},
        trim = {.52, .34, .67}, glow = {.54, .81, .98}, model = {.095, .07, .15},
        row = {.17, .12, .235}, selection = {.32, .21, .43}, grain = {.82, .64, .53}, edge = {.55, .36, .39},
    },
    {
        name = "Aged Parchment", short = "Parchment", seal = "Parchment",
        cover = {.105, .048, .04}, sidebar = {.19, .113, .072}, panel = {.32, .22, .133},
        paper = {.83, .66, .45}, ink = {.16, .09, .05}, secondaryInk = {.23, .13, .07},
        text = {.99, .945, .855}, muted = {.83, .75, .62}, accent = {.93, .775, .50},
        trim = {.62, .40, .19}, glow = {1, .82, .54}, model = {.105, .073, .055},
        row = {.19, .121, .081}, selection = {.32, .196, .102}, grain = {.88, .73, .54}, edge = {.61, .40, .21},
    },
    {
        name = "Moonlit Silver", short = "Moonlit", seal = "Moon", headingFile = "Fonts\\FRIZQT__.TTF",
        cover = {.045, .068, .103}, sidebar = {.085, .135, .203}, panel = {.11, .18, .26},
        paper = {.80, .845, .89}, ink = {.075, .12, .20}, secondaryInk = {.12, .205, .29},
        text = {.94, .975, 1}, muted = {.69, .79, .88}, accent = {.76, .885, .98},
        trim = {.31, .48, .63}, glow = {.66, .89, 1}, model = {.05, .095, .15},
        row = {.11, .18, .26}, selection = {.18, .32, .44}, grain = {.72, .82, .92}, edge = {.43, .57, .69},
    },
    {
        name = "Ember and Brass", short = "Ember", seal = "Ember", headingFile = "Fonts\\SKURRI.TTF", headingFallback = "Fonts\\MORPHEUS.TTF",
        cover = {.105, .042, .04}, sidebar = {.195, .08, .075}, panel = {.255, .105, .09},
        paper = {.895, .695, .475}, ink = {.225, .085, .07}, secondaryInk = {.32, .13, .09},
        text = {1, .945, .875}, muted = {.88, .745, .66}, accent = {1, .755, .455},
        trim = {.68, .33, .19}, glow = {1, .49, .24}, model = {.14, .053, .045},
        row = {.225, .098, .083}, selection = {.40, .17, .115}, grain = {.91, .68, .49}, edge = {.66, .38, .235},
    },
    -- Unseelie court jester at midnight: near-black violet, deep plum, rose accents, moon-silver text,
    -- cyan aether highlight on selection, antique-gold rules. Reading pages stay dark, so ink is light.
    {
        name = "Dark Jester Fae", short = "Jester Fae", seal = "Jester", headingFile = "Fonts\\MORPHEUS.TTF",
        cover = {.040, .022, .064}, sidebar = {.115, .065, .165}, panel = {.165, .090, .225},
        paper = {.205, .115, .275}, ink = {.885, .905, .955}, secondaryInk = {.76, .79, .88},
        text = {.905, .920, .962}, muted = {.735, .765, .85}, accent = {.95, .63, .72},
        trim = {.76, .63, .36}, glow = {.40, .86, .95}, model = {.075, .045, .115},
        row = {.135, .072, .190}, selection = {.30, .13, .29}, grain = {.60, .50, .72}, edge = {.62, .50, .30},
    },
}

local themes, names = {}, {}
for i, theme in ipairs(presets) do
    themes[theme.name] = theme
    names[i] = theme.name
end

local defaultTheme = presets[1]
local chapters = setmetatable({}, {__mode = "k"})
local media = "Interface\\AddOns\\ForeverBestiary\\Media\\"

function F.HideNativeCodexInset(frame)
    -- Forever's BasicFrameTemplateWithInset supplies InsetBg (a texture).
    -- Other client templates may also use an Inset frame.
    for _, key in ipairs({"InsetBg","Inset"}) do
        local region=frame[key]
        if region then F.Safe(region.Hide,region) end
    end
end

local function textureLoaded(texture, path)
    local ok, applied = pcall(texture.GetTexture, texture)
    if not ok or applied == nil or applied == false or applied == "" or applied == 0 then
        ok, applied = pcall(texture.GetTextureFileID, texture)
        if not ok or applied == nil or applied == false or applied == 0 then return false end
    end
    if type(applied) == "string" and path and not applied:lower():find((path:match("([^\\/]+)$") or path):lower(), 1, true) then
        -- GetTexture can echo a requested path even when the file is missing; FileID 0 is the reliable miss.
        local idOk, fileID = pcall(texture.GetTextureFileID, texture)
        if idOk and (fileID == 0 or fileID == false or fileID == nil) then return false end
    end
    return true
end

function F.ApplyThemeSeal(texture, theme, color, alpha)
    if not texture then return end
    local function try(path)
        local ok, result = pcall(texture.SetTexture, texture, path)
        return ok and result ~= false and textureLoaded(texture, path)
    end
    local path = media .. "Theme" .. (theme and theme.seal or defaultTheme.seal)
    if not try(path) then
        try(media .. "Theme" .. defaultTheme.seal)
        if theme and not theme.sealFallbackNoted then
            theme.sealFallbackNoted = true
            F.Message("Theme art for " .. (theme.name or "this theme") .. " could not load; using " .. defaultTheme.name .. " art.")
        end
    end
    local rgb = (theme and (color or theme.accent)) or defaultTheme.accent
    F.Safe(texture.SetVertexColor, texture, rgb[1], rgb[2], rgb[3], alpha or 1)
end

function F.ThemeSeal(parent, size, point, x, y, layer, sublevel)
    local seal = parent:CreateTexture(nil, layer or "ARTWORK", nil, sublevel)
    seal:SetSize(size, size)
    seal:SetPoint(point, parent, point, x, y)
    F.ApplyThemeSeal(seal, F.GetCodexTheme())
    return seal
end

function F.RegisterThemeChapter(frame, paint)
    chapters[frame] = paint
    paint(frame, F.GetCodexTheme())
end
local headingFonts = setmetatable({}, {__mode = "k"})

function F.NormalizeCodexTheme(name)
    return F.IsText(name) and themes[name] and name or defaultTheme.name
end

function F.GetCodexTheme()
    local settings = F.db and F.db.settings
    return themes[F.NormalizeCodexTheme(settings and settings.theme)]
end

function F.RefreshCodexTheme()
    local theme = F.GetCodexTheme()
    for frame,paint in pairs(chapters) do F.SupportCall("Chapter theme", paint, frame, theme) end
    if F.RefreshIllustratedTaleTheme then F.SupportCall("Story card theme", F.RefreshIllustratedTaleTheme) end
    if F.RefreshToday then F.SupportCall("Today's Page theme", F.RefreshToday) end
    if F.ApplyBestiaryTheme then F.SupportCall("Bestiary theme", F.ApplyBestiaryTheme) end
    if F.ApplyTalesTheme then F.SupportCall("Campfire Tales theme", F.ApplyTalesTheme) end
    if F.ApplyCodexMinimized then F.SupportCall("Minimize button theme", F.ApplyCodexMinimized) end
end

function F.SetCodexTheme(name)
    if not F.IsText(name) or not themes[name] or not F.db or not F.db.settings then return false end
    F.db.settings.theme = name
    F.RefreshCodexTheme()
    return true
end

local function fontApplied(region, file)
    local ok, applied, size = pcall(region.GetFont, region)
    if not ok or not F.IsText(applied) then return false end
    local want = file:match("([^\\/]+)%.%w+$") or file
    if applied ~= file and not applied:lower():find(want:lower(), 1, true) then return false end
    -- A missing face can still "apply" its path and then render at zero height.
    if F.IsText(F.Safe(region.GetText, region)) and F.Safe(region.GetText, region):find("%S") then
        local height = F.Safe(region.GetStringHeight, region)
        if height == 0 then return false end
    end
    return F.IsNumber(size)
end

function F.StyleCodexHeading(region, theme, color)
    if not region then return end
    F.Safe(region.SetTextColor, region, unpack(color or (theme and theme.accent) or defaultTheme.accent))
    local locale = F.Safe(GetLocale)
    local face = (locale == "enUS" or locale == "enGB") and theme and theme.headingFile or nil
    local original = headingFonts[region]
    if not original then
        local ok, file, size, flags = pcall(region.GetFont, region)
        if ok and F.IsText(file) and F.IsNumber(size) then
            original = {file = file, size = size, flags = F.IsText(flags) and flags or ""}
            headingFonts[region] = original
        end
    end
    if not original then return end
    local function apply(file)
        if not F.IsText(file) then return false end
        local ok, result = pcall(region.SetFont, region, file, original.size, original.flags)
        return ok and result ~= false and fontApplied(region, file)
    end
    if face and apply(face) then return end
    if theme and F.IsText(theme.headingFallback) and apply(theme.headingFallback) then
        if face and not theme.headingFallbackNoted then
            theme.headingFallbackNoted = true
            F.Message("The " .. theme.name .. " heading font is unavailable; using a fallback font.")
        end
        return
    end
    F.Safe(region.SetFont, region, original.file, original.size, original.flags)
    if face and not theme.headingFallbackNoted then
        theme.headingFallbackNoted = true
        F.Message("The " .. theme.name .. " heading font is unavailable; using the default font.")
    end
end

function F.CodexThemeButton(parent, x, y, width)
    local button = F.Dropdown(parent, F.GetCodexTheme().name, x, y, width, function() return names end, F.SetCodexTheme)
    function button:SetChoice(name)
        self.value = name
        self:SetText("Theme: " .. (themes[name] or defaultTheme).short)
    end
    button:SetChoice(F.GetCodexTheme().name)
    return button
end
