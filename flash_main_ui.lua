-- ============================================================================
-- PUBGM Flash Main Menu UI (Arena Breakout MintraHax Style / slua_unreal Lua 5.3)
-- Compatible with com.tencent.igfit / PUBGM Global
-- Layout:
--   1. Top-Center Pill HUD: [ FPS 0  |  เมนู  |  LUA KB ]
--   2. Centered Rounded Main Menu Window (760 x 480)
--   3. Tabs: Status | Tools | Console | Setting
-- ============================================================================

local UI_KEY = "__FLASH_MAIN_UI"

if _G[UI_KEY] and type(_G[UI_KEY].Destroy) == "function" then
    pcall(_G[UI_KEY].Destroy)
    _G[UI_KEY] = nil
end

local okBuild, errBuild = pcall(function()
    local hud = _G.slua_GameFrontendHUD
    if not hud or not hud.GetUtils then return end
    local utils = hud:GetUtils()
    if not utils or not utils.GetGlobalUIContainer then return end

    local container = utils:GetGlobalUIContainer("Top") or utils:GetGlobalUIContainer("Default")
    if not container then return end

    local CGame = _G.CGame
    if not CGame or not CGame.NewObjectFromPath then return end

    local function SafeImport(name)
        local ok, res = pcall(function() return import and import(name) end)
        if ok then return res end
        return nil
    end

    local WidgetLayoutLibrary    = _G.WidgetLayoutLibrary or SafeImport("WidgetLayoutLibrary")
    local KismetRenderingLibrary = SafeImport("KismetRenderingLibrary")
    local ESlateVisibility       = (_G.UEnums and _G.UEnums.ESlateVisibility) or SafeImport("ESlateVisibility")
    local EHorizontalAlignment   = (_G.UEnums and _G.UEnums.EHorizontalAlignment) or SafeImport("EHorizontalAlignment")
    local EVerticalAlignment     = (_G.UEnums and _G.UEnums.EVerticalAlignment) or SafeImport("EVerticalAlignment")
    local ESlateSizeRule         = (_G.UEnums and _G.UEnums.ESlateSizeRule) or SafeImport("ESlateSizeRule")
    local ESlateBrushDrawType    = (_G.UEnums and _G.UEnums.ESlateBrushDrawType) or SafeImport("ESlateBrushDrawType")

    local VIS_VISIBLE   = (ESlateVisibility and ESlateVisibility.Visible) or 0
    local VIS_COLLAPSED = (ESlateVisibility and ESlateVisibility.Collapsed) or 1
    local VIS_HTI       = (ESlateVisibility and ESlateVisibility.HitTestInvisible) or 3
    local VIS_SELF_HTI  = (ESlateVisibility and ESlateVisibility.SelfHitTestInvisible) or 4
    local H_FILL        = (EHorizontalAlignment and EHorizontalAlignment.HAlign_Fill) or 0
    local V_CENTER      = (EVerticalAlignment and EVerticalAlignment.VAlign_Center) or 2

    local keepRefs = {}

    local function NewUMG(classPath, outer)
        local obj = nil
        pcall(function()
            obj = CGame:NewObjectFromPath(classPath, outer or container)
        end)
        if obj then keepRefs[#keepRefs + 1] = obj end
        return obj
    end

    local function MakeVec2(x, y)
        if _G.FVector2D then
            local ok, v = pcall(_G.FVector2D, x, y)
            if ok and v then return v end
            local ok2, v2 = pcall(_G.FVector2D)
            if ok2 and v2 then v2.X, v2.Y = x, y; return v2 end
        end
        local cls = SafeImport("Vector2D")
        if cls then
            local ok, v = pcall(cls, x, y)
            if ok and v then return v end
            local ok2, v2 = pcall(cls)
            if ok2 and v2 then v2.X, v2.Y = x, y; return v2 end
        end
        return nil
    end

    local function MakeColor(r, g, b, a)
        if _G.FLinearColor then
            local ok, c = pcall(_G.FLinearColor, r, g, b, a or 1.0)
            if ok and c then return c end
            local ok2, c2 = pcall(_G.FLinearColor)
            if ok2 and c2 then c2.R, c2.G, c2.B, c2.A = r, g, b, a or 1.0; return c2 end
        end
        local cls = SafeImport("LinearColor")
        if cls then
            local ok, c = pcall(cls, r, g, b, a or 1.0)
            if ok and c then return c end
        end
        return nil
    end

    local function MakeSlateColor(r, g, b, a)
        local sc = (_G.FSlateColor and _G.FSlateColor()) or (SafeImport("SlateColor") and SafeImport("SlateColor")())
        if sc then sc.SpecifiedColor = MakeColor(r, g, b, a or 1.0) end
        return sc
    end

    local function MakeMargin(l, t, r, b)
        if _G.FMargin then
            local ok, m = pcall(_G.FMargin, l, t, r, b)
            if ok and m then return m end
            local ok2, m2 = pcall(_G.FMargin)
            if ok2 and m2 then m2.Left, m2.Top, m2.Right, m2.Bottom = l, t, r, b; return m2 end
        end
        local cls = SafeImport("Margin")
        if cls then
            local ok, m = pcall(cls, l, t, r, b)
            if ok and m then return m end
        end
        return nil
    end

    local function MakeAnchors(minX, minY, maxX, maxY)
        if _G.FAnchors then
            local ok, a = pcall(_G.FAnchors, minX, minY, maxX, maxY)
            if ok and a then return a end
            local ok2, a2 = pcall(_G.FAnchors)
            if ok2 and a2 then
                pcall(function()
                    a2.Minimum = MakeVec2(minX, minY)
                    a2.Maximum = MakeVec2(maxX, maxY)
                end)
                return a2
            end
        end
        local cls = SafeImport("Anchors")
        if cls then
            local ok, a = pcall(cls, minX, minY, maxX, maxY)
            if ok and a then return a end
        end
        return nil
    end

    local function SetVis(widget, vis)
        if not widget then return end
        pcall(function()
            if widget.SetVisibility then
                widget:SetVisibility(vis)
            elseif widget.SetWidgetVisibility then
                widget:SetWidgetVisibility(vis)
            end
        end)
    end

    local function SetTextStyle(tb, text, size, r, g, b)
        if not tb then return end
        pcall(function() tb:SetText(tostring(text or "")) end)
        pcall(function() tb:SetColorAndOpacity(MakeSlateColor(r or 1, g or 1, b or 1, 1.0)) end)
        if size then
            pcall(function()
                local font = tb.Font
                if font then
                    font.Size = size
                    tb:SetFont(font)
                end
            end)
        end
    end

    local function SetPadding(slotOrWidget, l, t, r, b)
        if not slotOrWidget or not slotOrWidget.SetPadding then return end
        local m = MakeMargin(l, t, r, b)
        if m then pcall(function() slotOrWidget:SetPadding(m) end) end
    end

    local function MakeFillSize()
        local fsc = (_G.FSlateChildSize and _G.FSlateChildSize()) or (SafeImport("SlateChildSize") and SafeImport("SlateChildSize")())
        if fsc then
            fsc.SizeRule = (ESlateSizeRule and ESlateSizeRule.Fill) or 1
            fsc.Value = 1.0
        end
        return fsc
    end

    local function GetWorldObj()
        local w = nil
        pcall(function()
            if hud.GetWorld then w = hud:GetWorld() end
            if not w and _G.GetCurrentWorld then w = _G.GetCurrentWorld() end
            if not w and _G.GWorld then w = _G.GWorld end
        end)
        return w
    end

    local function TryRoundBorder(border, r, g, b, a)
        if not border then return end
        pcall(function()
            border:SetBrushColor(MakeColor(r, g, b, a or 0.93))
            local w = GetWorldObj()
            if not w or not KismetRenderingLibrary or not KismetRenderingLibrary.ImportFileAsTexture2D then
                return
            end
            local tex = KismetRenderingLibrary.ImportFileAsTexture2D(w, "/data/local/tmp/mh_round.png")
            if not tex then return end
            keepRefs[#keepRefs + 1] = tex
            local brush = border.Background
            if brush then
                brush.ResourceObject = tex
                brush.DrawAs = (ESlateBrushDrawType and ESlateBrushDrawType.Box) or 1
                local m = MakeMargin(0.35, 0.35, 0.35, 0.35)
                if m then brush.Margin = m end
                brush.TintColor = MakeSlateColor(r, g, b, a or 0.93)
                border:SetBrushColor(MakeColor(1.0, 1.0, 1.0, 1.0))
                border:SetBrush(brush)
            end
        end)
    end

    local function ConfigureButton(btn)
        if not btn then return end
        SetVis(btn, VIS_VISIBLE)
        pcall(function() btn:SetClickMethod(0) end)
        pcall(function() btn:SetTouchMethod(0) end)
        pcall(function() btn:SetIsFocusable(false) end)
    end

    local function BindClick(btn, fn)
        if not btn or type(fn) ~= "function" then return end
        pcall(function()
            if btn.OnClicked and btn.OnClicked.Add then
                local handle = btn.OnClicked:Add(function(...)
                    pcall(fn, ...)
                end)
                if handle then keepRefs[#keepRefs + 1] = handle end
            end
        end)
    end

    -- Themes matching Arena Breakout menu
    local THEMES = {
        { name = "Midnight", bg = { 0.06, 0.08, 0.13, 0.93 }, tabOn = { 0.18, 0.35, 0.65, 1.0 }, tabOff = { 0.14, 0.16, 0.22, 1.0 } },
        { name = "Crimson",  bg = { 0.11, 0.06, 0.08, 0.93 }, tabOn = { 0.68, 0.18, 0.24, 1.0 }, tabOff = { 0.20, 0.12, 0.14, 1.0 } },
        { name = "Emerald",  bg = { 0.05, 0.10, 0.08, 0.93 }, tabOn = { 0.16, 0.55, 0.36, 1.0 }, tabOff = { 0.12, 0.18, 0.15, 1.0 } },
        { name = "Obsidian", bg = { 0.05, 0.05, 0.07, 0.95 }, tabOn = { 0.85, 0.58, 0.12, 1.0 }, tabOff = { 0.15, 0.15, 0.18, 1.0 } },
    }
    local curThemeIdx = 1

    local rootCanvas = NewUMG("/Script/UMG.CanvasPanel", container)
    if not rootCanvas then return end
    SetVis(rootCanvas, VIS_SELF_HTI)

    -- ========================================================================
    -- 1. Top-Center Pill HUD: [ FPS --  |  เมนู  |  LUA -- ]
    -- ========================================================================
    local hudBorder = NewUMG("/Script/UMG.Border", rootCanvas)
    local hudRow    = NewUMG("/Script/UMG.HorizontalBox", hudBorder)
    local fpsTxt    = NewUMG("/Script/UMG.TextBlock", hudRow)
    local pillSB    = NewUMG("/Script/UMG.SizeBox", hudRow)
    local pillBtn   = NewUMG("/Script/UMG.Button", pillSB or hudRow)
    local pillTxt   = NewUMG("/Script/UMG.TextBlock", pillBtn)
    local memTxt    = NewUMG("/Script/UMG.TextBlock", hudRow)

    SetVis(hudBorder, VIS_SELF_HTI)
    SetVis(hudRow, VIS_SELF_HTI)
    SetVis(fpsTxt, VIS_HTI)
    SetVis(memTxt, VIS_HTI)
    if pillSB then
        SetVis(pillSB, VIS_SELF_HTI)
        pcall(function() pillSB:SetWidthOverride(82) end)
        pcall(function() pillSB:SetHeightOverride(28) end)
    end
    ConfigureButton(pillBtn)
    SetVis(pillTxt, VIS_HTI)

    SetPadding(hudBorder, 10, 4, 10, 4)
    TryRoundBorder(hudBorder, 0.06, 0.07, 0.10, 0.90)
    pcall(function() hudBorder:SetContent(hudRow) end)

    SetTextStyle(fpsTxt, "  FPS 60  ", 11, 1.0, 0.35, 0.35)
    pcall(function() pillBtn:SetBackgroundColor(MakeColor(0.14, 0.17, 0.24, 0.95)) end)
    SetTextStyle(pillTxt, "  เมนู  ", 12, 1.0, 1.0, 1.0)
    pcall(function() pillBtn:SetContent(pillTxt) end)
    if pillSB then pcall(function() pillSB:SetContent(pillBtn) end) end
    SetTextStyle(memTxt, "  LUA OK  ", 11, 0.25, 0.95, 0.45)

    local s1 = hudRow:AddChildToHorizontalBox(fpsTxt)
    local s2 = hudRow:AddChildToHorizontalBox(pillSB or pillBtn)
    local s3 = hudRow:AddChildToHorizontalBox(memTxt)
    pcall(function()
        if s1 then s1:SetVerticalAlignment(V_CENTER) end
        if s2 then s2:SetVerticalAlignment(V_CENTER) end
        if s3 then s3:SetVerticalAlignment(V_CENTER) end
    end)

    local hudSlot = rootCanvas:AddChildToCanvas(hudBorder)
    if hudSlot then
        pcall(function()
            local anchors = MakeAnchors(0.5, 0.0, 0.5, 0.0)
            if anchors then hudSlot:SetAnchors(anchors) end
            hudSlot:SetAlignment(MakeVec2(0.5, 0.0))
            hudSlot:SetPosition(MakeVec2(0, 10))
            hudSlot:SetSize(MakeVec2(250, 36))
            hudSlot:SetZOrder(100000)
        end)
    end

    -- ========================================================================
    -- 2. Main Menu Window (540 x 340, Centered + Rounded)
    -- ========================================================================
    local winBorder = NewUMG("/Script/UMG.Border", rootCanvas)
    local mainVBox  = NewUMG("/Script/UMG.VerticalBox", winBorder)
    SetVis(winBorder, VIS_SELF_HTI)
    SetVis(mainVBox, VIS_SELF_HTI)
    SetPadding(winBorder, 14, 12, 14, 12)
    TryRoundBorder(winBorder, 0.06, 0.08, 0.13, 0.93)
    pcall(function() winBorder:SetContent(mainVBox) end)

    local winSlot = rootCanvas:AddChildToCanvas(winBorder)
    if winSlot then
        pcall(function()
            local anchors = MakeAnchors(0.5, 0.5, 0.5, 0.5)
            if anchors then winSlot:SetAnchors(anchors) end
            winSlot:SetAlignment(MakeVec2(0.5, 0.5))
            winSlot:SetPosition(MakeVec2(0, 0))
            winSlot:SetSize(MakeVec2(540, 340))
            winSlot:SetZOrder(99999)
        end)
    end

    -- Header Row
    local hdrRow    = NewUMG("/Script/UMG.HorizontalBox", mainVBox)
    local headerTxt = NewUMG("/Script/UMG.TextBlock", hdrRow)
    local authTxt   = NewUMG("/Script/UMG.TextBlock", hdrRow)
    SetVis(hdrRow, VIS_SELF_HTI)
    SetVis(headerTxt, VIS_HTI)
    SetVis(authTxt, VIS_HTI)

    local authInfo = _G.__MINTRA_AUTH or {}
    SetTextStyle(headerTxt, "MintraHax - PUBGM Flash", 15, 1.0, 1.0, 1.0)
    SetTextStyle(authTxt, string.format("[%s | %s]",
        tostring(authInfo.tier or "USER"),
        tostring(authInfo.remaining_days or "Active")), 11, 1.0, 0.85, 0.25)

    local hs1 = hdrRow:AddChildToHorizontalBox(headerTxt)
    local hs2 = hdrRow:AddChildToHorizontalBox(authTxt)
    pcall(function()
        if hs1 then
            local sz = MakeFillSize()
            if sz and hs1.SetSize then hs1:SetSize(sz) end
            hs1:SetHorizontalAlignment(H_FILL)
            hs1:SetVerticalAlignment(V_CENTER)
        end
        if hs2 then hs2:SetVerticalAlignment(V_CENTER) end
    end)
    SetPadding(mainVBox:AddChildToVerticalBox(hdrRow), 0, 0, 0, 4)

    -- Status Feedback Bar
    local logLine = NewUMG("/Script/UMG.TextBlock", mainVBox)
    SetVis(logLine, VIS_HTI)
    SetTextStyle(logLine, "Ready.", 11, 0.40, 1.0, 0.60)
    SetPadding(mainVBox:AddChildToVerticalBox(logLine), 0, 0, 0, 4)

    local function SetLog(msg, r, g, b)
        SetTextStyle(logLine, tostring(msg or ""), 11, r or 0.40, g or 1.0, b or 0.60)
    end

    -- Tab Bar
    local tabHBox  = NewUMG("/Script/UMG.HorizontalBox", mainVBox)
    local pageHost = NewUMG("/Script/UMG.VerticalBox", mainVBox)
    SetVis(tabHBox, VIS_SELF_HTI)
    SetVis(pageHost, VIS_SELF_HTI)
    SetPadding(mainVBox:AddChildToVerticalBox(tabHBox),  0, 0, 0, 10)
    SetPadding(mainVBox:AddChildToVerticalBox(pageHost), 0, 2, 0, 4)

    local pages      = {}
    local tabButtons = {}
    local activeTab  = nil

    local function UpdateTabColors()
        local th = THEMES[curThemeIdx]
        for k, b in pairs(tabButtons) do
            local c = (k == activeTab) and th.tabOn or th.tabOff
            pcall(function() b:SetBackgroundColor(MakeColor(c[1], c[2], c[3], c[4])) end)
        end
    end

    local function ApplyTheme()
        local th = THEMES[curThemeIdx]
        TryRoundBorder(winBorder, th.bg[1], th.bg[2], th.bg[3], th.bg[4])
        TryRoundBorder(hudBorder, th.bg[1], th.bg[2], th.bg[3], 0.90)
        UpdateTabColors()
    end

    local function SwitchTab(name)
        activeTab = name
        for k, p in pairs(pages) do
            SetVis(p, (k == name) and VIS_SELF_HTI or VIS_COLLAPSED)
        end
        UpdateTabColors()
    end

    local function CreateTab(name)
        local wrap = NewUMG("/Script/UMG.Border", tabHBox)
        local sb   = NewUMG("/Script/UMG.SizeBox", wrap or tabHBox)
        local btn  = NewUMG("/Script/UMG.Button", sb or wrap or tabHBox)
        local txt  = NewUMG("/Script/UMG.TextBlock", btn)

        if wrap then
            SetVis(wrap, VIS_SELF_HTI)
            pcall(function() wrap:SetBrushColor(MakeColor(0, 0, 0, 0)) end)
            SetPadding(wrap, 0, 0, 6, 0)
        end
        if sb then
            SetVis(sb, VIS_SELF_HTI)
            pcall(function() sb:SetHeightOverride(34) end)
        end
        ConfigureButton(btn)
        SetVis(txt, VIS_HTI)
        SetTextStyle(txt, " " .. name .. " ", 12, 1.0, 1.0, 1.0)
        pcall(function() btn:SetContent(txt) end)
        if sb then pcall(function() sb:SetContent(btn) end) end
        if wrap then pcall(function() wrap:SetContent(sb or btn) end) end

        local tSlot = tabHBox:AddChildToHorizontalBox(wrap or sb or btn)
        pcall(function()
            if tSlot then
                local sz = MakeFillSize()
                if sz and tSlot.SetSize then tSlot:SetSize(sz) end
                tSlot:SetHorizontalAlignment(H_FILL)
                tSlot:SetVerticalAlignment(V_CENTER)
            end
        end)
        BindClick(btn, function() SwitchTab(name) end)
        tabButtons[name] = btn

        local box = NewUMG("/Script/UMG.VerticalBox", pageHost)
        SetVis(box, VIS_COLLAPSED)
        pageHost:AddChildToVerticalBox(box)
        pages[name] = box
        return box
    end

    -- Arena Breakout signature padded button & toggle style
    local function AddStyledButton(parentBox, label, r, g, b, onClick)
        local wrap = NewUMG("/Script/UMG.Border", parentBox)
        local sb   = NewUMG("/Script/UMG.SizeBox", wrap or parentBox)
        local btn  = NewUMG("/Script/UMG.Button", sb or wrap or parentBox)
        local txt  = NewUMG("/Script/UMG.TextBlock", btn)

        if wrap then
            SetVis(wrap, VIS_SELF_HTI)
            pcall(function() wrap:SetBrushColor(MakeColor(0, 0, 0, 0)) end)
            SetPadding(wrap, 2, 2, 2, 2)
        end
        if sb then
            SetVis(sb, VIS_SELF_HTI)
            pcall(function() sb:SetHeightOverride(36) end)
        end
        ConfigureButton(btn)
        SetVis(txt, VIS_HTI)

        pcall(function() btn:SetBackgroundColor(MakeColor(r or 0.20, g or 0.23, b or 0.30, 1.0)) end)
        SetTextStyle(txt, "  " .. label .. "  ", 12, 1.0, 1.0, 1.0)
        pcall(function() btn:SetContent(txt) end)
        if sb then pcall(function() sb:SetContent(btn) end) end
        if wrap then pcall(function() wrap:SetContent(sb or btn) end) end
        parentBox:AddChildToVerticalBox(wrap or sb or btn)

        BindClick(btn, function()
            local ok, err = pcall(onClick, txt, btn)
            if not ok then
                SetLog("Error: " .. tostring(err), 1.0, 0.40, 0.40)
            end
        end)
        return btn, txt
    end

    local function AddToggle(parentBox, label, initialState, onToggle)
        local isOn = (initialState == true)
        local btn, txt = AddStyledButton(parentBox, label, 0.20, 0.23, 0.30, function() end)
        local function Refresh()
            if isOn then
                pcall(function() btn:SetBackgroundColor(MakeColor(0.15, 0.55, 0.30, 1.0)) end)
                SetTextStyle(txt, "  " .. label .. " : ON  ", 14, 1.0, 1.0, 1.0)
            else
                pcall(function() btn:SetBackgroundColor(MakeColor(0.20, 0.23, 0.30, 1.0)) end)
                SetTextStyle(txt, "  " .. label .. " : OFF  ", 14, 0.88, 0.90, 0.95)
            end
        end
        Refresh()
        BindClick(btn, function()
            isOn = not isOn
            Refresh()
            local ok, err = pcall(onToggle, isOn)
            if not ok then
                SetLog("Toggle error: " .. tostring(err), 1.0, 0.40, 0.40)
            end
        end)
        return btn
    end

    -- ========================================================================
    -- Tab 1: ESP (Line, Bone, Box 3D, Name, Team, Weapon, Mag, Distance)
    -- ========================================================================
    local tabEsp = CreateTab("ESP")
    local cfgESP = {
        Line     = false,
        Bone     = false,
        Box3D    = false,
        Name     = false,
        Team     = false,
        Weapon   = false,
        Mag      = false,
        Distance = false,
    }
    _G.__FLASH_ESP_CFG = cfgESP

    local espItems = {
        { key = "Line",     label = "Line" },
        { key = "Bone",     label = "Bone" },
        { key = "Box3D",    label = "Box 3D" },
        { key = "Name",     label = "Name" },
        { key = "Team",     label = "Team" },
        { key = "Weapon",   label = "Weapon" },
        { key = "Mag",      label = "Mag" },
        { key = "Distance", label = "Distance" },
    }

    local espGrid  = NewUMG("/Script/UMG.HorizontalBox", tabEsp)
    local colLeft  = NewUMG("/Script/UMG.VerticalBox", espGrid)
    local colRight = NewUMG("/Script/UMG.VerticalBox", espGrid)
    SetVis(espGrid,  VIS_SELF_HTI)
    SetVis(colLeft,  VIS_SELF_HTI)
    SetVis(colRight, VIS_SELF_HTI)

    local clSlot = espGrid:AddChildToHorizontalBox(colLeft)
    local crSlot = espGrid:AddChildToHorizontalBox(colRight)
    pcall(function()
        if clSlot then
            local sz = MakeFillSize()
            if sz and clSlot.SetSize then clSlot:SetSize(sz) end
            clSlot:SetHorizontalAlignment(H_FILL)
        end
        if crSlot then
            local sz = MakeFillSize()
            if sz and crSlot.SetSize then crSlot:SetSize(sz) end
            crSlot:SetHorizontalAlignment(H_FILL)
        end
    end)
    tabEsp:AddChildToVerticalBox(espGrid)

    for idx, item in ipairs(espItems) do
        local targetCol = ((idx % 2) == 1) and colLeft or colRight
        AddToggle(targetCol, item.label, cfgESP[item.key], function(enabled)
            cfgESP[item.key] = enabled
            SetLog(item.label .. " : " .. (enabled and "ON" or "OFF"))
            if type(_G.__FlashOnEspChanged) == "function" then
                pcall(_G.__FlashOnEspChanged, item.key, enabled, cfgESP)
            end
        end)
    end

    -- ========================================================================
    -- Tab 2: Aimbot (Speed, Distance, Target: Head/Chest, Trigger: Fire/Aiming)
    -- ========================================================================
    local tabAim = CreateTab("Aimbot")
    local cfgAim = {
        Enabled  = false,
        Speed    = 5,
        Distance = 150,
        Target   = "Head",
        Trigger  = "Fire",
    }
    _G.__FLASH_AIM_CFG = cfgAim

    local function NotifyAim(key, val)
        if type(_G.__FlashOnAimChanged) == "function" then
            pcall(_G.__FlashOnAimChanged, key, val, cfgAim)
        end
    end

    AddToggle(tabAim, "Aimbot", cfgAim.Enabled, function(enabled)
        cfgAim.Enabled = enabled
        SetLog("Aimbot : " .. (enabled and "ON" or "OFF"))
        NotifyAim("Enabled", enabled)
    end)

    local aimGrid  = NewUMG("/Script/UMG.HorizontalBox", tabAim)
    local aimLeft  = NewUMG("/Script/UMG.VerticalBox", aimGrid)
    local aimRight = NewUMG("/Script/UMG.VerticalBox", aimGrid)
    SetVis(aimGrid,  VIS_SELF_HTI)
    SetVis(aimLeft,  VIS_SELF_HTI)
    SetVis(aimRight, VIS_SELF_HTI)
    local alSlot = aimGrid:AddChildToHorizontalBox(aimLeft)
    local arSlot = aimGrid:AddChildToHorizontalBox(aimRight)
    pcall(function()
        if alSlot then
            local sz = MakeFillSize()
            if sz and alSlot.SetSize then alSlot:SetSize(sz) end
            alSlot:SetHorizontalAlignment(H_FILL)
        end
        if arSlot then
            local sz = MakeFillSize()
            if sz and arSlot.SetSize then arSlot:SetSize(sz) end
            arSlot:SetHorizontalAlignment(H_FILL)
        end
    end)
    tabAim:AddChildToVerticalBox(aimGrid)

    local speedOpts = { 1, 3, 5, 8, 12, 20 }
    local speedIdx  = 3
    AddStyledButton(aimLeft, "Speed : " .. tostring(cfgAim.Speed), 0.18, 0.34, 0.56, function(txt)
        speedIdx = (speedIdx % #speedOpts) + 1
        cfgAim.Speed = speedOpts[speedIdx]
        SetTextStyle(txt, "  Speed : " .. tostring(cfgAim.Speed) .. "  ", 14, 1.0, 1.0, 1.0)
        SetLog("Aimbot Speed : " .. tostring(cfgAim.Speed))
        NotifyAim("Speed", cfgAim.Speed)
    end)

    local distOpts = { 50, 100, 150, 200, 300, 500 }
    local distIdx  = 3
    AddStyledButton(aimRight, "Distance : " .. tostring(cfgAim.Distance) .. "m", 0.18, 0.34, 0.56, function(txt)
        distIdx = (distIdx % #distOpts) + 1
        cfgAim.Distance = distOpts[distIdx]
        SetTextStyle(txt, "  Distance : " .. tostring(cfgAim.Distance) .. "m  ", 14, 1.0, 1.0, 1.0)
        SetLog("Aimbot Distance : " .. tostring(cfgAim.Distance) .. "m")
        NotifyAim("Distance", cfgAim.Distance)
    end)

    local targetOpts = { "Head", "Chest" }
    local targetIdx  = 1
    AddStyledButton(aimLeft, "Target : " .. cfgAim.Target, 0.20, 0.23, 0.30, function(txt)
        targetIdx = (targetIdx % #targetOpts) + 1
        cfgAim.Target = targetOpts[targetIdx]
        SetTextStyle(txt, "  Target : " .. cfgAim.Target .. "  ", 14, 1.0, 1.0, 1.0)
        SetLog("Aimbot Target : " .. cfgAim.Target)
        NotifyAim("Target", cfgAim.Target)
    end)

    local triggerOpts = { "Fire", "Aiming", "Fire + Aiming" }
    local triggerIdx  = 1
    AddStyledButton(aimRight, "Trigger : " .. cfgAim.Trigger, 0.20, 0.23, 0.30, function(txt)
        triggerIdx = (triggerIdx % #triggerOpts) + 1
        cfgAim.Trigger = triggerOpts[triggerIdx]
        SetTextStyle(txt, "  Trigger : " .. cfgAim.Trigger .. "  ", 14, 1.0, 1.0, 1.0)
        SetLog("Aimbot Trigger : " .. cfgAim.Trigger)
        NotifyAim("Trigger", cfgAim.Trigger)
    end)

    -- ========================================================================
    -- Tab 3: Status
    -- ========================================================================
    local tabStatus = CreateTab("Status")
    local infoText  = NewUMG("/Script/UMG.TextBlock", tabStatus)
    SetVis(infoText, VIS_HTI)
    SetTextStyle(infoText, "Press [Refresh System Info] to inspect VM & GameStatus.", 13, 0.85, 0.90, 0.95)
    SetPadding(tabStatus:AddChildToVerticalBox(infoText), 4, 4, 4, 8)

    AddStyledButton(tabStatus, "Refresh System Info", 0.18, 0.38, 0.68, function()
        local memKb = collectgarbage("count")
        local gs = (_G.GameStatus and _G.GameStatus.GetGameStatus and _G.GameStatus.GetGameStatus()) or "N/A"
        local mapName = (hud and hud.CurrentMapName) or "N/A"
        local posStr = "N/A"
        local actorCount = 0
        pcall(function()
            local gp = _G.GameplayStatics or SafeImport("GameplayStatics")
            local w = GetWorldObj()
            local pc = (gp and w and gp.GetPlayerController) and gp.GetPlayerController(w, 0) or nil
            local lp = pc and (pc.Pawn or (pc.K2_GetPawn and pc:K2_GetPawn())) or nil
            if lp and lp.K2_GetActorLocation then
                local p = lp:K2_GetActorLocation()
                if p then posStr = string.format("%.0f, %.0f, %.0f", p.X or 0, p.Y or 0, p.Z or 0) end
            end
            if _G.CGame and _G.CGame.GetAllPlayerPawns then
                local pawns = _G.CGame:GetAllPlayerPawns()
                if pawns then actorCount = (type(pawns.Num) == "function" and pawns:Num()) or #pawns end
            end
        end)
        SetTextStyle(infoText, string.format("Lua Mem: %.1f KB | GameStatus: %s | Map: %s\nLocalPos: (%s) | Pawns: %d",
            tonumber(memKb) or 0, tostring(gs), tostring(mapName), posStr, actorCount), 12, 0.85, 0.95, 1.0)
        SetLog("System info updated.")
    end)

    AddStyledButton(tabStatus, "Run Lua Garbage Collector (Full GC)", 0.20, 0.23, 0.30, function()
        local before = collectgarbage("count")
        collectgarbage("collect")
        local after = collectgarbage("count")
        SetLog(string.format("GC complete: %.1f KB -> %.1f KB", before, after))
    end)

    -- ========================================================================
    -- Tab 2: Tools
    -- ========================================================================
    local tabTools = CreateTab("Tools")
    local state = {
        root = rootCanvas,
        container = container,
        refs = keepRefs,
        menuVisible = true,
        hudLive = true,
        destroyed = false,
        tickCount = 0,
        lastTickTime = os.clock(),
        fpsAvg = 60,
    }

    AddToggle(tabTools, "Live FPS & Lua Mem Pill", true, function(enabled)
        state.hudLive = enabled
        SetLog(enabled and "Pill telemetry ON" or "Pill telemetry PAUSED")
    end)

    AddStyledButton(tabTools, "Inspect Global UI Containers", 0.20, 0.23, 0.30, function()
        local cDef = utils:GetGlobalUIContainer("Default")
        local cTop = utils:GetGlobalUIContainer("Top")
        local cBot = utils:GetGlobalUIContainer("Bottom")
        SetLog(string.format("Default=%s | Top=%s | Bottom=%s",
            tostring(cDef ~= nil), tostring(cTop ~= nil), tostring(cBot ~= nil)))
    end)

    AddStyledButton(tabTools, "Run /data/local/tmp/flash_run.lua", 0.20, 0.45, 0.30, function()
        local f = io and io.open and io.open("/data/local/tmp/flash_run.lua", "rb")
        if not f then
            SetLog("File /data/local/tmp/flash_run.lua not found", 1.0, 0.45, 0.35)
            return
        end
        local src = f:read("*a")
        f:close()
        local fn, lerr = load(src, "@/data/local/tmp/flash_run.lua")
        if not fn then
            SetLog("Load error: " .. tostring(lerr), 1.0, 0.40, 0.40)
            return
        end
        local ok, rerr = pcall(fn)
        if not ok then
            SetLog("Exec error: " .. tostring(rerr), 1.0, 0.40, 0.40)
        else
            SetLog("Executed /data/local/tmp/flash_run.lua OK")
        end
    end)

    -- ========================================================================
    -- Tab 3: Console
    -- ========================================================================
    local tabConsole = CreateTab("Console")
    local cmdSB      = NewUMG("/Script/UMG.SizeBox", tabConsole)
    local cmdInput   = NewUMG("/Script/UMG.EditableTextBox", cmdSB or tabConsole)
    if cmdSB then
        SetVis(cmdSB, VIS_SELF_HTI)
        pcall(function() cmdSB:SetHeightOverride(52) end)
        pcall(function() cmdSB:SetContent(cmdInput) end)
    end
    SetVis(cmdInput, VIS_VISIBLE)
    pcall(function() cmdInput:SetHintText("Enter Lua snippet, e.g. return collectgarbage('count')") end)
    SetPadding(tabConsole:AddChildToVerticalBox(cmdSB or cmdInput), 4, 4, 4, 8)

    AddStyledButton(tabConsole, "Execute Lua Snippet", 0.18, 0.40, 0.75, function()
        local code = ""
        pcall(function() code = tostring(cmdInput:GetText() or "") end)
        if #code == 0 then
            SetLog("Snippet is empty.", 1.0, 0.70, 0.30)
            return
        end
        local fn, lerr = load(code, "@console")
        if not fn then
            SetLog("Syntax error: " .. tostring(lerr), 1.0, 0.40, 0.40)
            return
        end
        local ok, res = pcall(fn)
        if ok then
            SetLog("Result: " .. tostring(res))
        else
            SetLog("Runtime error: " .. tostring(res), 1.0, 0.40, 0.40)
        end
    end)

    -- ========================================================================
    -- Tab 4: Setting
    -- ========================================================================
    local tabSetting = CreateTab("Setting")
    AddStyledButton(tabSetting, "Theme: Switch Color Palette", 0.18, 0.38, 0.68, function(txt)
        curThemeIdx = (curThemeIdx % #THEMES) + 1
        ApplyTheme()
        SetLog("Theme: " .. THEMES[curThemeIdx].name)
    end)

    AddStyledButton(tabSetting, "Hide Menu (Use Top Pill to Reopen)", 0.20, 0.23, 0.30, function()
        state.menuVisible = false
        SetVis(winBorder, VIS_COLLAPSED)
    end)

    AddStyledButton(tabSetting, "Unload & Close Flash UI", 0.55, 0.16, 0.18, function()
        if state.Destroy then state.Destroy() end
    end)

    SwitchTab("ESP")

    local function ToggleMenu()
        state.menuVisible = not state.menuVisible
        SetVis(winBorder, state.menuVisible and VIS_SELF_HTI or VIS_COLLAPSED)
    end
    BindClick(pillBtn, ToggleMenu)

    -- ========================================================================
    -- 3. Live ESP (UMG Pool) & Aimbot Engine (slua_unreal / LuaDump APIs)
    -- ========================================================================
    local GameplayStatics       = _G.GameplayStatics or SafeImport("GameplayStatics")
    local SlateBlueprintLibrary = _G.SlateBlueprintLibrary or SafeImport("SlateBlueprintLibrary")
    local STExtraCharClass      = SafeImport("/Script/ShadowTrackerExtra.STExtraBaseCharacter") or SafeImport("STExtraBaseCharacter")

    local function MakeVec3(x, y, z)
        if _G.FVector then
            local ok, v = pcall(_G.FVector, x, y, z)
            if ok and v then return v end
        end
        local cls = SafeImport("Vector")
        if cls then
            local ok, v = pcall(cls, x, y, z)
            if ok and v then return v end
        end
        return nil
    end

    local function MakeRotator(p, y, r)
        if _G.FRotator then
            local ok, rot = pcall(_G.FRotator, p, y, r)
            if ok and rot then return rot end
        end
        local cls = SafeImport("Rotator")
        if cls then
            local ok, rot = pcall(cls, p, y, r)
            if ok and rot then return rot end
        end
        return nil
    end

    local espCanvas = NewUMG("/Script/UMG.CanvasPanel", rootCanvas)
    if espCanvas then
        SetVis(espCanvas, VIS_HTI)
        local espSlot = rootCanvas:AddChildToCanvas(espCanvas)
        if espSlot then
            pcall(function()
                local anchors = MakeAnchors(0, 0, 1, 1)
                if anchors and espSlot.SetAnchors then espSlot:SetAnchors(anchors) end
                local m = MakeMargin(0, 0, 0, 0)
                if m and espSlot.SetOffsets then espSlot:SetOffsets(m) end
                if espSlot.SetAutoSize then espSlot:SetAutoSize(false) end
                if espSlot.SetZOrder then espSlot:SetZOrder(100) end
            end)
        end
    end

    local espPool = {}
    local MAX_ESP_SLOTS = 24
    local BONE_PAIRS = {
        { "Head", "neck_01" },
        { "neck_01", "pelvis" },
        { "upperarm_l", "lowerarm_l" },
        { "lowerarm_l", "hand_l" },
        { "upperarm_r", "lowerarm_r" },
        { "lowerarm_r", "hand_r" },
        { "thigh_l", "calf_l" },
        { "calf_l", "foot_l" },
        { "thigh_r", "calf_r" },
        { "calf_r", "foot_r" },
    }
    local BOX3D_EDGES = {
        {1,2},{2,3},{3,4},{4,1},
        {5,6},{6,7},{7,8},{8,5},
        {1,5},{2,6},{3,7},{4,8},
    }

    local function CreateLineWidget()
        if not espCanvas then return nil end
        local b = NewUMG("/Script/UMG.Border", espCanvas)
        if not b then return nil end
        SetVis(b, VIS_COLLAPSED)
        local sl = espCanvas:AddChildToCanvas(b)
        if sl then
            pcall(function()
                local anc = MakeAnchors(0, 0, 0, 0)
                if anc and sl.SetAnchors then sl:SetAnchors(anc) end
                sl:SetAlignment(MakeVec2(0, 0.5))
            end)
        end
        pcall(function() b:SetRenderTransformPivot(MakeVec2(0, 0.5)) end)
        return { border = b, slot = sl }
    end

    local function DrawLine2D(lineObj, x1, y1, x2, y2, thickness, r, g, b, a)
        if not lineObj or not lineObj.border or not lineObj.slot then return end
        local dx = x2 - x1
        local dy = y2 - y1
        local len = math.sqrt(dx * dx + dy * dy)
        if len < 1.0 then
            SetVis(lineObj.border, VIS_COLLAPSED)
            return
        end
        local angle = math.deg(math.atan(dy, dx))
        pcall(function()
            lineObj.slot:SetPosition(MakeVec2(x1, y1))
            lineObj.slot:SetSize(MakeVec2(len, thickness or 1.5))
            lineObj.border:SetRenderTransformAngle(angle)
            lineObj.border:SetBrushColor(MakeColor(r, g, b, a or 0.90))
            SetVis(lineObj.border, VIS_HTI)
        end)
    end

    local function HideLine(lineObj)
        if lineObj and lineObj.border then SetVis(lineObj.border, VIS_COLLAPSED) end
    end

    local function GetOrCreateEspSlot(idx)
        if espPool[idx] then return espPool[idx] end
        if not espCanvas then return nil end
        local entry = {
            snapLine = CreateLineWidget(),
            boxEdges = {},
            boneLines = {},
            infoTxt = NewUMG("/Script/UMG.TextBlock", espCanvas),
            infoSlot = nil,
        }
        for i = 1, 12 do entry.boxEdges[i] = CreateLineWidget() end
        for i = 1, #BONE_PAIRS do entry.boneLines[i] = CreateLineWidget() end
        if entry.infoTxt then
            SetVis(entry.infoTxt, VIS_COLLAPSED)
            entry.infoSlot = espCanvas:AddChildToCanvas(entry.infoTxt)
            if entry.infoSlot then
                pcall(function()
                    local anc = MakeAnchors(0, 0, 0, 0)
                    if anc and entry.infoSlot.SetAnchors then entry.infoSlot:SetAnchors(anc) end
                    entry.infoSlot:SetAlignment(MakeVec2(0.5, 1.0))
                    entry.infoSlot:SetAutoSize(true)
                end)
            end
        end
        espPool[idx] = entry
        return entry
    end

    local function HideEspSlot(entry)
        if not entry then return end
        HideLine(entry.snapLine)
        for i = 1, #entry.boxEdges do HideLine(entry.boxEdges[i]) end
        for i = 1, #entry.boneLines do HideLine(entry.boneLines[i]) end
        if entry.infoTxt then SetVis(entry.infoTxt, VIS_COLLAPSED) end
    end

    local function HideAllEsp()
        for i = 1, #espPool do HideEspSlot(espPool[i]) end
    end

    local function GetCanvasMetrics(pc)
        local vpW, vpH = 1920, 1080
        local cw, ch = 1920, 1080
        pcall(function()
            if pc and pc.GetViewportSize then
                local vx, vy = pc:GetViewportSize()
                if type(vx) == "number" and vx > 10 then vpW, vpH = vx, vy end
            end
        end)
        pcall(function()
            if SlateBlueprintLibrary and SlateBlueprintLibrary.GetLocalSize and rootCanvas.GetCachedGeometry then
                local lsz = SlateBlueprintLibrary.GetLocalSize(rootCanvas:GetCachedGeometry())
                if lsz and lsz.X and lsz.X > 10 then cw, ch = lsz.X, lsz.Y end
            else
                cw, ch = vpW, vpH
            end
        end)
        return cw, ch, vpW, vpH
    end

    local function ProjectToScreen(pc, wx, wy, wz, cw, ch, vpW, vpH)
        local v3 = MakeVec3(wx, wy, wz)
        local sp = MakeVec2(0, 0)
        if not v3 or not sp then return false, 0, 0 end
        local ok = false
        pcall(function()
            ok = pc:ProjectWorldLocationToScreen(v3, sp, true)
        end)
        if not ok then return false, 0, 0 end
        local sx = (sp.X / vpW) * cw
        local sy = (sp.Y / vpH) * ch
        if sx < -250 or sx > cw + 250 or sy < -250 or sy > ch + 250 then
            return false, sx, sy
        end
        return true, sx, sy
    end

    local function GetPawnTeam(pawn)
        local t = 0
        pcall(function()
            if pawn.GetTeamId then t = pawn:GetTeamId()
            elseif pawn.TeamID ~= nil then t = pawn.TeamID end
        end)
        return tonumber(t) or 0
    end

    local function GetPawnHealth(pawn)
        local hp = 100
        pcall(function()
            if pawn.Health ~= nil then hp = pawn.Health
            elseif pawn.GetHealth then hp = pawn:GetHealth() end
        end)
        return tonumber(hp) or 0
    end

    local function IsPawnBot(pawn)
        local bot = false
        pcall(function()
            if _G.Game and _G.Game.IsAI and _G.Game:IsAI(pawn) then bot = true
            elseif pawn.bIsAI == true or pawn.IsBot == true then bot = true end
        end)
        return bot
    end

    local function GetBonePos(pawn, boneName, fallbackPos, zOff)
        local bx, by, bz = nil, nil, nil
        pcall(function()
            local mesh = pawn.Mesh
            if mesh and mesh.GetSocketLocation then
                local loc = mesh:GetSocketLocation(boneName)
                if loc and loc.X then bx, by, bz = loc.X, loc.Y, loc.Z end
            end
        end)
        if bx then return bx, by, bz end
        return fallbackPos.X, fallbackPos.Y, fallbackPos.Z + (zOff or 0)
    end

    local function GetPawnWeaponAndMag(pawn)
        local wName, ammo, maxAmmo = "None", 0, 0
        pcall(function()
            local w = pawn.CurrentWeaponReplicated
            if not w and pawn.GetCurrentWeapon then w = pawn:GetCurrentWeapon() end
            if w then
                if w.GetWeaponName then wName = tostring(w:GetWeaponName() or "Weapon")
                elseif w.WeaponName then wName = tostring(w.WeaponName)
                elseif w.GetName then wName = tostring(w:GetName()):match("^[^_]+") or "Weapon" end
                if w.CurBulletNumInClip ~= nil then ammo = tonumber(w.CurBulletNumInClip) or 0 end
                if w.CurMaxBulletNumInOneClip ~= nil then maxAmmo = tonumber(w.CurMaxBulletNumInOneClip) or 0 end
            end
        end)
        return wName, ammo, maxAmmo
    end

    local function GetAllEnemyPawns(world, localPawn, localTeam)
        local list = {}
        local raw = nil
        pcall(function()
            if CGame.GetAllPlayerPawns then
                raw = CGame:GetAllPlayerPawns()
            elseif GameplayStatics and GameplayStatics.GetAllActorsOfClass and STExtraCharClass then
                raw = {}
                GameplayStatics.GetAllActorsOfClass(world, STExtraCharClass, raw)
            end
        end)
        if not raw then return list end
        local n = (type(raw.Num) == "function" and raw:Num()) or #raw
        for i = 1, n do
            local p = (type(raw.Get) == "function" and raw:Get(i - 1)) or raw[i]
            if p and p ~= localPawn then
                local hp = GetPawnHealth(p)
                local tm = GetPawnTeam(p)
                if hp > 0 and (localTeam == 0 or tm ~= localTeam) then
                    list[#list + 1] = p
                end
            end
        end
        return list
    end

    local function WrapAngle180(a)
        a = (a + 180) % 360 - 180
        return a
    end

    local function IsAimTriggerActive(localPawn)
        local firing, aiming = false, false
        pcall(function()
            firing = (localPawn.bIsFiring == true) or (localPawn.IsFiring == true)
            aiming = (localPawn.bIsGunADS == true) or (localPawn.bIsAiming == true)
        end)
        if cfgAim.Trigger == "Fire" then return firing end
        if cfgAim.Trigger == "Aiming" then return aiming end
        return firing or aiming
    end

    local function UpdateEspAndAimbot()
        local anyEsp = cfgESP.Line or cfgESP.Bone or cfgESP.Box3D or cfgESP.Name or cfgESP.Team or cfgESP.Weapon or cfgESP.Mag or cfgESP.Distance
        if not anyEsp and not cfgAim.Enabled then
            HideAllEsp()
            return
        end

        local world = GetWorldObj()
        if not world or not GameplayStatics or not GameplayStatics.GetPlayerController then
            HideAllEsp()
            return
        end
        local pc = nil
        pcall(function() pc = GameplayStatics.GetPlayerController(world, 0) end)
        local localPawn = pc and (pc.Pawn or (pc.K2_GetPawn and pc:K2_GetPawn())) or nil
        if not pc or not localPawn then
            HideAllEsp()
            return
        end

        local lpos = nil
        pcall(function() lpos = localPawn:K2_GetActorLocation() end)
        if not lpos then
            HideAllEsp()
            return
        end

        local localTeam = GetPawnTeam(localPawn)
        local cw, ch, vpW, vpH = GetCanvasMetrics(pc)
        local enemies = GetAllEnemyPawns(world, localPawn, localTeam)

        local bestAimTarget = nil
        local bestAimScore = 1e9
        local maxAimDistCm = (cfgAim.Distance or 150) * 100
        local aimBone = (cfgAim.Target == "Chest") and "spine_03" or "Head"
        local aimZOff = (cfgAim.Target == "Chest") and 35 or 62
        local cxMid, cyMid = cw * 0.5, ch * 0.5

        local slotIdx = 0
        for _, pawn in ipairs(enemies) do
            local pos = nil
            pcall(function() pos = pawn:K2_GetActorLocation() end)
            if pos and pos.X then
                local dx, dy, dz = pos.X - lpos.X, pos.Y - lpos.Y, pos.Z - lpos.Z
                local distCm = math.sqrt(dx * dx + dy * dy + dz * dz)
                local distM = distCm * 0.01

                local hx, hy, hz = GetBonePos(pawn, "Head", pos, 72)
                local okH, sxH, syH = ProjectToScreen(pc, hx, hy, hz + 14, cw, ch, vpW, vpH)

                if cfgAim.Enabled and distCm <= maxAimDistCm then
                    local tx, ty, tz = GetBonePos(pawn, aimBone, pos, aimZOff)
                    local okA, sxA, syA = ProjectToScreen(pc, tx, ty, tz, cw, ch, vpW, vpH)
                    if okA then
                        local fovDist = math.sqrt((sxA - cxMid) ^ 2 + (syA - cyMid) ^ 2)
                        if fovDist < bestAimScore then
                            bestAimScore = fovDist
                            bestAimTarget = { x = tx, y = ty, z = tz }
                        end
                    end
                end

                if anyEsp and okH and slotIdx < MAX_ESP_SLOTS then
                    slotIdx = slotIdx + 1
                    local entry = GetOrCreateEspSlot(slotIdx)
                    if entry then
                        local isBot = IsPawnBot(pawn)
                        local cr, cg, cb = isBot and 0.35 or 1.0, isBot and 0.90 or 0.28, isBot and 1.0 or 0.25

                        if cfgESP.Line then
                            DrawLine2D(entry.snapLine, cxMid, 0, sxH, syH, 1.5, cr, cg, cb, 0.85)
                        else
                            HideLine(entry.snapLine)
                        end

                        if cfgESP.Box3D then
                            local ext, zBot, zTop = 36, pos.Z - 88, hz + 12
                            local corners = {
                                { pos.X - ext, pos.Y - ext, zBot }, { pos.X + ext, pos.Y - ext, zBot },
                                { pos.X + ext, pos.Y + ext, zBot }, { pos.X - ext, pos.Y + ext, zBot },
                                { pos.X - ext, pos.Y - ext, zTop }, { pos.X + ext, pos.Y - ext, zTop },
                                { pos.X + ext, pos.Y + ext, zTop }, { pos.X - ext, pos.Y + ext, zTop },
                            }
                            local pts, allOk = {}, true
                            for ci = 1, 8 do
                                local okC, px, py = ProjectToScreen(pc, corners[ci][1], corners[ci][2], corners[ci][3], cw, ch, vpW, vpH)
                                if not okC then allOk = false; break end
                                pts[ci] = { px, py }
                            end
                            for ei = 1, 12 do
                                if allOk then
                                    local a, b = BOX3D_EDGES[ei][1], BOX3D_EDGES[ei][2]
                                    DrawLine2D(entry.boxEdges[ei], pts[a][1], pts[a][2], pts[b][1], pts[b][2], 1.4, cr, cg, cb, 0.85)
                                else
                                    HideLine(entry.boxEdges[ei])
                                end
                            end
                        else
                            for ei = 1, 12 do HideLine(entry.boxEdges[ei]) end
                        end

                        if cfgESP.Bone then
                            for bi = 1, #BONE_PAIRS do
                                local b1x, b1y, b1z = GetBonePos(pawn, BONE_PAIRS[bi][1], pos, 0)
                                local b2x, b2y, b2z = GetBonePos(pawn, BONE_PAIRS[bi][2], pos, 0)
                                local ok1, x1, y1 = ProjectToScreen(pc, b1x, b1y, b1z, cw, ch, vpW, vpH)
                                local ok2, x2, y2 = ProjectToScreen(pc, b2x, b2y, b2z, cw, ch, vpW, vpH)
                                if ok1 and ok2 then
                                    DrawLine2D(entry.boneLines[bi], x1, y1, x2, y2, 1.4, 1.0, 0.95, 0.35, 0.90)
                                else
                                    HideLine(entry.boneLines[bi])
                                end
                            end
                        else
                            for bi = 1, #BONE_PAIRS do HideLine(entry.boneLines[bi]) end
                        end

                        if cfgESP.Name or cfgESP.Team or cfgESP.Weapon or cfgESP.Mag or cfgESP.Distance then
                            local parts = {}
                            if cfgESP.Team then parts[#parts + 1] = "[" .. tostring(GetPawnTeam(pawn)) .. "]" end
                            if cfgESP.Name then
                                local pName = "Player"
                                pcall(function()
                                    if pawn.GetPlayerNameSafety then pName = tostring(pawn:GetPlayerNameSafety() or "Player")
                                    elseif pawn.PlayerName then pName = tostring(pawn.PlayerName) end
                                end)
                                parts[#parts + 1] = isBot and (pName .. " [BOT]") or pName
                            end
                            if cfgESP.Distance then parts[#parts + 1] = string.format("%.0fm", distM) end
                            if cfgESP.Weapon or cfgESP.Mag then
                                local wName, ammo, maxAmmo = GetPawnWeaponAndMag(pawn)
                                if cfgESP.Weapon and cfgESP.Mag then
                                    parts[#parts + 1] = string.format("%s (%d/%d)", wName, ammo, maxAmmo)
                                elseif cfgESP.Weapon then
                                    parts[#parts + 1] = wName
                                else
                                    parts[#parts + 1] = string.format("[%d/%d]", ammo, maxAmmo)
                                end
                            end
                            if entry.infoTxt and entry.infoSlot then
                                SetTextStyle(entry.infoTxt, table.concat(parts, " "), 11, cr, cg, cb)
                                pcall(function() entry.infoSlot:SetPosition(MakeVec2(sxH, syH - 4)) end)
                                SetVis(entry.infoTxt, VIS_HTI)
                            end
                        elseif entry.infoTxt then
                            SetVis(entry.infoTxt, VIS_COLLAPSED)
                        end
                    end
                end
            end
        end

        for i = slotIdx + 1, #espPool do
            HideEspSlot(espPool[i])
        end

        if cfgAim.Enabled and bestAimTarget and IsAimTriggerActive(localPawn) then
            pcall(function()
                local camPos = nil
                if pc.PlayerCameraManager and pc.PlayerCameraManager.GetCameraLocation then
                    camPos = pc.PlayerCameraManager:GetCameraLocation()
                end
                if not camPos then camPos = MakeVec3(lpos.X, lpos.Y, lpos.Z + 64) end
                local dx = bestAimTarget.x - camPos.X
                local dy = bestAimTarget.y - camPos.Y
                local dz = bestAimTarget.z - camPos.Z
                local dist2d = math.sqrt(dx * dx + dy * dy)
                if dist2d > 1.0 then
                    local tYaw = math.deg(math.atan(dy, dx))
                    local tPitch = math.deg(math.atan(dz, dist2d))
                    local curRot = pc:GetControlRotation()
                    if curRot then
                        local dYaw = WrapAngle180(tYaw - (curRot.Yaw or 0))
                        local dPitch = WrapAngle180(tPitch - (curRot.Pitch or 0))
                        local alpha = math.min(1.0, (cfgAim.Speed or 5) * 0.06)
                        local nPitch = (curRot.Pitch or 0) + dPitch * alpha
                        local nYaw = (curRot.Yaw or 0) + dYaw * alpha
                        local newRot = MakeRotator(nPitch, nYaw, curRot.Roll or 0)
                        if newRot then pc:SetControlRotation(newRot) end
                    end
                end
            end)
        end
    end

    pcall(function()
        local gfh = require and require("game_frontend_hud")
        if gfh and gfh.SetSluaTickListener then
            gfh.SetSluaTickListener(function()
                if state.destroyed then return end
                pcall(UpdateEspAndAimbot)
                if not state.hudLive then return end
                state.tickCount = state.tickCount + 1
                if (state.tickCount % 25) == 0 then
                    local now = os.clock()
                    local dt = now - state.lastTickTime
                    state.lastTickTime = now
                    if dt > 0.001 then
                        state.fpsAvg = 25.0 / dt
                    end
                    SetTextStyle(fpsTxt, string.format("  FPS %.0f  ", state.fpsAvg), 13, 1.0, 0.35, 0.35)
                    SetTextStyle(memTxt, string.format("  %.0f KB  ", collectgarbage("count")), 13, 0.25, 0.95, 0.45)
                end
            end)
        end
    end)

    -- Attach rootCanvas & stretch full screen
    if container.AddWidgetWithZOrder then
        container:AddWidgetWithZOrder(rootCanvas, 99999)
    elseif container.AddChildToCanvas then
        local cs = container:AddChildToCanvas(rootCanvas)
        if cs and cs.SetZOrder then cs:SetZOrder(99999) end
    end

    pcall(function()
        local rSlot = (WidgetLayoutLibrary and WidgetLayoutLibrary.SlotAsCanvasSlot and WidgetLayoutLibrary.SlotAsCanvasSlot(rootCanvas)) or rootCanvas.Slot
        if rSlot then
            local anchors = MakeAnchors(0, 0, 1, 1)
            if anchors and rSlot.SetAnchors then rSlot:SetAnchors(anchors) end
            local m = MakeMargin(0, 0, 0, 0)
            if m and rSlot.SetOffsets then rSlot:SetOffsets(m) end
            if rSlot.SetAutoSize then rSlot:SetAutoSize(false) end
            if rSlot.SetZOrder then rSlot:SetZOrder(99999) end
        end
    end)

    function state.Destroy()
        if state.destroyed then return end
        state.destroyed = true
        pcall(function()
            if state.container and state.root then
                if state.container.RemoveWidget then
                    state.container:RemoveWidget(state.root)
                elseif state.root.RemoveFromParent then
                    state.root:RemoveFromParent()
                end
            end
        end)
        state.refs = nil
        _G.__FLASH_MAIN_UI_READY = false
    end

    _G.__FlashShowAnnouncement = function(text)
        if state.destroyed then return end
        SetLog("[Notice] " .. tostring(text or ""), 1.0, 0.82, 0.20)
    end

    _G.__FlashRegisterTool = function(tabName, label, fn)
        if state.destroyed or type(fn) ~= "function" then return false end
        local targetBox = pages[tabName] or CreateTab(tostring(tabName))
        AddStyledButton(targetBox, tostring(label), 0.20, 0.23, 0.30, fn)
        return true
    end

    _G.__FlashDestroyMainUi = state.Destroy
    _G.__FlashMenuToggle = ToggleMenu
    _G[UI_KEY] = state
    _G.__FLASH_MAIN_UI_READY = true
end)

if not okBuild then
    _G.__FLASH_MAIN_UI_ERR = tostring(errBuild)
end
