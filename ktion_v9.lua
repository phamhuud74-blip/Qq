--[[ KTION HUB v4 | PHAN 1/4 - GIAO DIEN
     Menu dang luoi: thanh tab nam ngang o tren, moi o co nut tron bat/tat.
     O nao co mui ten (v) thi bam vao mui ten de xo danh sach chon. ]]
KT = {flags = {}, setters = {}, ddsetters = {}}
-- cac che do vua fam vua bay: bat 1 cai thi tat cac cai con lai (tab moi them vao day)
KT.modes = {"FarmLevel", "FarmNearest", "FarmBone", "FarmEcto", "FarmChest", "FruitTP"}
-- nhat ky (hien o tab Cai > Nhat ky, copy duoc de gui cho nguoi sua loi)
KT.logs = {}
function KT.Log(...)
    local t = {}
    for i, v in ipairs({...}) do t[i] = tostring(v) end
    local line = os.date("%H:%M:%S") .. " " .. table.concat(t, " ")
    local L = KT.logs
    if L[#L] and L[#L]:sub(10) == line:sub(10) then return end   -- bo dong lap
    L[#L + 1] = line
    if #L > 80 then table.remove(L, 1) end
end
function KT.Warn(...)
    pcall(KT.Log, ...)
    warn(...)
end
-- ten hien thi cua vu khi (gia tri that van la Melee / Sword / Gun / Blox Fruit)
KT.ToolNames = {["Melee"] = "Melee", ["Sword"] = "Kiem", ["Gun"] = "Sung", ["Blox Fruit"] = "Trai cay"}
do
    local Players = game:GetService("Players")
    local UIS     = game:GetService("UserInputService")
    local plr     = Players.LocalPlayer
    if not game:IsLoaded() then game.Loaded:Wait() end
    local function guiParent()
        local ok, p = pcall(function() return gethui and gethui() or game:GetService("CoreGui") end)
        if ok and p then return p end
        return plr:WaitForChild("PlayerGui")
    end
    local parent = guiParent()
    local old = parent:FindFirstChild("KtionHubV2")
    if old then old:Destroy() end

    local ARROW = "\u{25BC}"
    local C = {
        bg     = Color3.fromRGB(30, 30, 36),
        top    = Color3.fromRGB(45, 45, 54),
        btn    = Color3.fromRGB(52, 52, 64),
        cellOn = Color3.fromRGB(38, 72, 52),
        dd     = Color3.fromRGB(44, 62, 104),
        on     = Color3.fromRGB(70, 200, 100),
        onRing = Color3.fromRGB(190, 255, 205),
        dot    = Color3.fromRGB(30, 30, 36),
        ring   = Color3.fromRGB(150, 150, 165),
        sel    = Color3.fromRGB(60, 90, 160),
        text   = Color3.fromRGB(255, 255, 255),
        dim    = Color3.fromRGB(200, 200, 210),
        sec    = Color3.fromRGB(120, 170, 255),
    }
    local function make(class, props, par)
        local o = Instance.new(class)
        for k, v in pairs(props) do o[k] = v end
        if par then o.Parent = par end
        return o
    end
    local function corner(o, r)
        make("UICorner", {CornerRadius = UDim.new(0, r or 6)}, o)
    end
    local function stroke(o, color, th)
        return make("UIStroke", {Color = color, Thickness = th or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, o)
    end
    local function textLimit(o, mx, mn)
        make("UITextSizeConstraint", {MaxTextSize = mx or 14, MinTextSize = mn or 8}, o)
    end

    -- kich thuoc cua so theo man hinh
    local vx, vy = 800, 400
    pcall(function()
        local v = workspace.CurrentCamera.ViewportSize
        if type(v.X) == "number" and v.X > 0 then vx, vy = v.X, v.Y end
    end)
    local W = math.clamp(vx - 150, 420, 640)
    local H = math.clamp(vy - 60, 230, 300)
    local PAD, CELLH, TOPH = 4, 34, 26
    local cols = (W >= 520) and 6 or 4

    local gui = make("ScreenGui", {Name = "KtionHubV2", ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling}, parent)
    local Main = make("Frame", {
        Size = UDim2.new(0, W, 0, H),
        Position = UDim2.new(0, 110, 0, 10),
        BackgroundColor3 = C.bg,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, gui)
    corner(Main, 8)
    local Top = make("TextLabel", {
        Size = UDim2.new(1, 0, 0, TOPH),
        BackgroundColor3 = C.top,
        BorderSizePixel = 0,
        Font = Enum.Font.SourceSansBold,
        TextSize = 16,
        TextColor3 = C.text,
        Text = "KTION HUB v4.2",
    }, Main)
    corner(Top, 8)
    local MinBtn = make("TextButton", {
        Size = UDim2.new(0, 30, 0, TOPH),
        Position = UDim2.new(1, -30, 0, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.SourceSansBold,
        TextSize = 22,
        TextColor3 = C.text,
        Text = "-",
    }, Top)
    local TabBar = make("Frame", {
        Size = UDim2.new(1, -8, 0, 26),
        Position = UDim2.new(0, 4, 0, TOPH + 3),
        BackgroundTransparency = 1,
    }, Main)
    local Pages = make("Frame", {
        Size = UDim2.new(1, 0, 1, -(TOPH + 3 + 26 + 4 + 18)),
        Position = UDim2.new(0, 0, 0, TOPH + 3 + 26 + 4),
        BackgroundTransparency = 1,
    }, Main)
    local StatusBar = make("TextLabel", {
        Size = UDim2.new(1, 0, 0, 18),
        Position = UDim2.new(0, 0, 1, -18),
        BackgroundColor3 = C.top,
        BorderSizePixel = 0,
        Font = Enum.Font.SourceSans,
        TextSize = 13,
        TextColor3 = C.dim,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = " Trang thai: dang tat",
    }, Main)
    KT.StatusBar = StatusBar

    -- keo tha cua so
    do
        local dragging, dragInput, dragStart, startPos
        Top.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = input.Position
                startPos = Main.Position
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then dragging = false end
                end)
            end
        end)
        Top.InputChanged:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                dragInput = input
            end
        end)
        UIS.InputChanged:Connect(function(input)
            if input == dragInput and dragging then
                local d = input.Position - dragStart
                Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
            end
        end)
    end

    ----------------------------------------------------------------
    -- DANH SACH CHON (dung chung cho moi o co mui ten)
    ----------------------------------------------------------------
    local Overlay = make("Frame", {
        Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Visible = false, ZIndex = 50,
    }, Main)
    local Blocker = make("TextButton", {
        Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", AutoButtonColor = false,
    }, Overlay)
    local PopList = make("ScrollingFrame", {
        Size = UDim2.new(0, 120, 0, 100),
        BackgroundColor3 = C.top,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ZIndex = 2,
    }, Overlay)
    corner(PopList, 6)
    stroke(PopList, C.sel, 1)
    make("UIListLayout", {Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder}, PopList)
    make("UIPadding", {PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 3),
        PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 3)}, PopList)
    local function closePopup()
        Overlay.Visible = false
        for _, c in ipairs(PopList:GetChildren()) do
            if c:IsA("TextButton") then c:Destroy() end
        end
    end
    Blocker.MouseButton1Click:Connect(closePopup)

    -- mo danh sach duoi o "anchor". values: bang hoac ham tra ve bang
    -- names: bang doi ten hien thi (co the nil), current: gia tri dang chon, onPick(v)
    local function openPopup(anchor, values, names, current, onPick)
        closePopup()
        local vals = values
        if type(values) == "function" then
            local ok, r = pcall(values)
            vals = ok and r or {}
        end
        if type(vals) ~= "table" or #vals == 0 then return end
        for i, v in ipairs(vals) do
            local label = (names and names[v]) or tostring(v)
            local b = make("TextButton", {
                Size = UDim2.new(1, 0, 0, 24),
                BackgroundColor3 = (v == current) and C.sel or C.btn,
                BorderSizePixel = 0,
                Font = Enum.Font.SourceSansBold,
                TextSize = 14,
                TextColor3 = C.text,
                Text = label,
                LayoutOrder = i,
                ZIndex = 3,
            }, PopList)
            corner(b, 4)
            b.MouseButton1Click:Connect(function()
                closePopup()
                onPick(v)
            end)
        end
        local ok = pcall(function()
            local ap, as, mp = anchor.AbsolutePosition, anchor.AbsoluteSize, Main.AbsolutePosition
            local ax, ay = ap.X - mp.X, ap.Y - mp.Y
            local pw = math.max(as.X, 120)
            local ph = #vals * 26 + 6
            local below = H - (ay + as.Y) - 22
            local above = ay - TOPH - 4
            local y
            if ph <= below or below >= above then
                ph = math.min(ph, math.max(below, 60))
                y = ay + as.Y + 2
            else
                ph = math.min(ph, math.max(above, 60))
                y = ay - ph - 2
            end
            local x = math.clamp(ax, 4, math.max(4, W - pw - 4))
            PopList.Size = UDim2.new(0, pw, 0, ph)
            PopList.Position = UDim2.new(0, x, 0, y)
        end)
        if not ok then
            PopList.Size = UDim2.new(0, 140, 0, 120)
            PopList.Position = UDim2.new(0, 10, 0, 60)
        end
        Overlay.Visible = true
    end

    local minimized = false
    MinBtn.MouseButton1Click:Connect(function()
        minimized = not minimized
        closePopup()
        TabBar.Visible = not minimized
        Pages.Visible = not minimized
        StatusBar.Visible = not minimized
        Main.Size = minimized and UDim2.new(0, W, 0, TOPH) or UDim2.new(0, W, 0, H)
        MinBtn.Text = minimized and "+" or "-"
    end)

    -- thong bao nho
    function KT.Notify(text)
        pcall(function()
            game:GetService("StarterGui"):SetCore("SendNotification", {Title = "Ktion Hub", Text = tostring(text), Duration = 4})
        end)
    end
    -- chay ham an toan (khong lam chet script khi loi)
    function KT.Safe(fn, ...)
        local ok, err = pcall(fn, ...)
        if not ok then KT.Warn("[Ktion] " .. tostring(err)) end
        return ok
    end

    ----------------------------------------------------------------
    -- TAB NGANG: Farm | Raid | ESP | Shop | Bien | TV4 | Combo | Cai
    ----------------------------------------------------------------
    local TOP = {"Farm", "Raid", "ESP", "Shop", "Bien", "TV4", "Combo", "Cai"}
    make("UIGridLayout", {
        CellSize = UDim2.new(1 / #TOP, -4, 1, 0),
        CellPadding = UDim2.new(0, 4, 0, 0),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, TabBar)
    local tops = {}
    local function showTop(x)
        closePopup()
        for _, y in ipairs(tops) do
            local on = (y == x)
            y.page.Visible = on
            y.btn.BackgroundColor3 = on and C.sel or C.btn
        end
    end
    for i, name in ipairs(TOP) do
        local btn = make("TextButton", {
            BackgroundColor3 = C.btn,
            BorderSizePixel = 0,
            Font = Enum.Font.SourceSansBold,
            TextSize = 15,
            TextScaled = true,
            TextColor3 = C.text,
            Text = name,
            LayoutOrder = i,
        }, TabBar)
        corner(btn, 6)
        textLimit(btn, 15, 9)
        local page = make("ScrollingFrame", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Visible = false,
        }, Pages)
        make("UIListLayout", {Padding = UDim.new(0, PAD), SortOrder = Enum.SortOrder.LayoutOrder}, page)
        make("UIPadding", {PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 8),
            PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6)}, page)
        local top = {name = name, btn = btn, page = page, used = false}
        tops[#tops + 1] = top
        tops[name] = top
        btn.MouseButton1Click:Connect(function() showTop(top) end)
    end
    showTop(tops[1])

    -- ten tab cu -> (tab ngang, thu tu trong tab)
    local MAP = {
        ["FAM LV"] = {"Farm", 1},  ["MASTERY"] = {"Farm", 2},
        ["RAID"] = {"Raid", 1},    ["BOSS"] = {"Raid", 2},
        ["ESP"] = {"ESP", 1},
        ["FRUIT"] = {"Shop", 1},   ["STATS"] = {"Shop", 2},   ["QUEST"] = {"Shop", 3},   ["SHOP"] = {"Shop", 4},
        ["MIRAGE"] = {"TV4", 1},
        ["COMBO MAS"] = {"Combo", 1},
        ["SEA"] = {"Bien", 1}, ["COMBO SEA"] = {"Bien", 2}, ["THUYEN"] = {"Bien", 3}, ["DAO SK"] = {"Bien", 4},
        ["CAI DAT"] = {"Cai", 1},  ["CAI DAT 2"] = {"Cai", 2}, ["DICH CHUYEN"] = {"Cai", 3},
        ["MISC"] = {"Cai", 4},     ["NHAT KY"] = {"Cai", 9},
    }
    function KT.Tab(name)
        local m = MAP[name] or {"Cai", 9}
        local top = tops[m[1]]
        top.used = true
        local frame = make("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            LayoutOrder = m[2],
        }, top.page)
        make("UIListLayout", {Padding = UDim.new(0, PAD), SortOrder = Enum.SortOrder.LayoutOrder}, frame)
        return {page = frame, top = top, n = 0, grid = nil}
    end
    -- tab nao khong co gi (vd: TV4 o Sea 1/2) thi ghi chu cho de hieu
    function KT.FinishUI()
        for _, x in ipairs(tops) do
            if not x.used then
                make("TextLabel", {
                    Size = UDim2.new(1, 0, 0, 40),
                    BackgroundTransparency = 1,
                    Font = Enum.Font.SourceSans,
                    TextSize = 14,
                    TextColor3 = C.dim,
                    TextWrapped = true,
                    Text = "Tab nay chua co tinh nang o Sea hien tai (San bien / Mirage / Race V4 chi co o Sea 3).",
                }, x.page)
            end
        end
    end

    ----------------------------------------------------------------
    -- LUOI O
    ----------------------------------------------------------------
    local grids = {}
    local function cellSize() return UDim2.new(1 / cols, -PAD, 0, CELLH) end
    function KT.SetCols(n)
        cols = math.clamp(math.floor(tonumber(n) or 6), 2, 8)
        for _, g in ipairs(grids) do g.CellSize = cellSize() end
    end
    function KT.GetCols() return cols end
    local function ord(t)
        t.n = t.n + 1
        return t.n
    end
    local function gridOf(t)
        if t.grid then return t.grid end
        local g = make("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            LayoutOrder = ord(t),
        }, t.page)
        grids[#grids + 1] = make("UIGridLayout", {
            CellSize = cellSize(),
            CellPadding = UDim2.new(0, PAD, 0, PAD),
            SortOrder = Enum.SortOrder.LayoutOrder,
        }, g)
        t.grid = g
        return g
    end
    -- mot o: nen bam duoc + nhan o ben trai; "right" = be rong chua cho nut tron / mui ten
    local function mkCell(t, text, right, center)
        local b = make("TextButton", {
            BackgroundColor3 = C.btn,
            BorderSizePixel = 0,
            Text = "",
            LayoutOrder = ord(t),
        }, gridOf(t))
        corner(b, 6)
        local lbl = make("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 6, 0, 2),
            Size = UDim2.new(1, -(12 + (right or 0)), 1, -4),
            Font = Enum.Font.SourceSansBold,
            TextSize = 14,
            TextScaled = true,
            TextWrapped = true,
            TextColor3 = C.text,
            TextXAlignment = center and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left,
            Text = text,
        }, b)
        textLimit(lbl, 14, 8)
        return b, lbl
    end
    local function mkArrow(parentCell, x)
        local a = make("TextButton", {
            Size = UDim2.new(0, 20, 0, 22),
            Position = UDim2.new(1, x, 0.5, -11),
            BackgroundColor3 = C.top,
            BorderSizePixel = 0,
            Font = Enum.Font.SourceSansBold,
            TextSize = 11,
            TextColor3 = C.text,
            Text = ARROW,
        }, parentCell)
        corner(a, 4)
        stroke(a, C.ring, 1)
        return a
    end

    -- THANH PHAN
    function KT.Section(t, text)
        t.grid = nil
        return make("TextLabel", {
            Size = UDim2.new(1, 0, 0, 20),
            BackgroundTransparency = 1,
            Font = Enum.Font.SourceSansBold,
            TextSize = 14,
            TextColor3 = C.sec,
            TextXAlignment = Enum.TextXAlignment.Left,
            Text = "== " .. text .. " ==",
            LayoutOrder = ord(t),
        }, t.page)
    end
    function KT.Label(t, text)
        t.grid = nil
        return make("TextLabel", {
            Size = UDim2.new(1, 0, 0, 16),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Font = Enum.Font.SourceSans,
            TextSize = 13,
            TextColor3 = C.dim,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            Text = text,
            LayoutOrder = ord(t),
        }, t.page)
    end
    function KT.Button(t, text, cb)
        local b = mkCell(t, text, 0, true)
        b.BackgroundColor3 = C.top
        stroke(b, C.sel, 1)
        b.MouseButton1Click:Connect(function()
            task.spawn(KT.Safe, cb)
        end)
        return b
    end

    -- Cong tac: o co nut tron (xanh = bat). dd (tuy chon) them mui ten chon gia tri:
    --   dd = {flag = "farmTool", values = {...}|ham, default = "Melee", names = {..}, valueOnly = true, cb = ham}
    -- valueOnly: o chi hien gia tri dang chon (vd "Melee"); neu khong thi hien "ten" + dong duoi la gia tri
    function KT.Toggle(t, text, flag, default, cb, dd)
        local b, lbl = mkCell(t, text, dd and 52 or 28)
        local dot = make("Frame", {
            Size = UDim2.new(0, 16, 0, 16),
            Position = UDim2.new(1, -22, 0.5, -8),
            BackgroundColor3 = C.dot,
            BorderSizePixel = 0,
        }, b)
        corner(dot, 8)
        local ring = stroke(dot, C.ring, 2)
        local function paint()
            local on = KT.flags[flag]
            dot.BackgroundColor3 = on and C.on or C.dot
            ring.Color = on and C.onRing or C.ring
            b.BackgroundColor3 = on and C.cellOn or C.btn
        end
        KT.flags[flag] = default and true or false
        paint()
        local function set(v, silent)
            KT.flags[flag] = v and true or false
            paint()
            if cb and not silent then task.spawn(KT.Safe, cb, KT.flags[flag]) end
        end
        KT.setters[flag] = set
        b.MouseButton1Click:Connect(function() set(not KT.flags[flag]) end)

        if dd then
            if KT.flags[dd.flag] == nil then
                local first = type(dd.values) == "table" and dd.values[1] or nil
                KT.flags[dd.flag] = dd.default or first
            end
            local function paintDD()
                local v = KT.flags[dd.flag]
                local name = (dd.names and dd.names[v]) or tostring(v)
                lbl.Text = dd.valueOnly and name or (text .. "\n" .. name)
            end
            local function setDD(v, silent)
                KT.flags[dd.flag] = v
                paintDD()
                if dd.cb and not silent then task.spawn(KT.Safe, dd.cb, v) end
            end
            KT.ddsetters[dd.flag] = setDD
            paintDD()
            local arrow = mkArrow(b, -48)
            arrow.MouseButton1Click:Connect(function()
                openPopup(b, dd.values, dd.names, KT.flags[dd.flag], setDD)
            end)
        end
        return b
    end

    -- hang co nut - / +
    function KT.Stepper(t, text, flag, min, max, step, default, cb)
        t.grid = nil
        local row = make("Frame", {
            Size = UDim2.new(1, 0, 0, 28),
            BackgroundColor3 = C.btn,
            BorderSizePixel = 0,
            LayoutOrder = ord(t),
        }, t.page)
        corner(row, 6)
        local lbl = make("TextLabel", {
            Size = UDim2.new(1, -76, 1, 0),
            Position = UDim2.new(0, 8, 0, 0),
            BackgroundTransparency = 1,
            Font = Enum.Font.SourceSansBold,
            TextSize = 14,
            TextColor3 = C.text,
            TextXAlignment = Enum.TextXAlignment.Left,
            Text = "",
        }, row)
        local function sbtn(txt, x)
            local s = make("TextButton", {
                Size = UDim2.new(0, 30, 0, 22),
                Position = UDim2.new(1, x, 0, 3),
                BackgroundColor3 = C.top,
                BorderSizePixel = 0,
                Font = Enum.Font.SourceSansBold,
                TextSize = 18,
                TextColor3 = C.text,
                Text = txt,
            }, row)
            corner(s, 4)
            return s
        end
        local minus, plus = sbtn("-", -68), sbtn("+", -34)
        KT.flags[flag] = default
        local function paint() lbl.Text = text .. ": " .. tostring(KT.flags[flag]) end
        paint()
        local function bump(d)
            local v = math.clamp(KT.flags[flag] + d, min, max)
            v = math.floor(v * 100 + 0.5) / 100
            KT.flags[flag] = v
            paint()
            if cb then task.spawn(KT.Safe, cb, v) end
        end
        minus.MouseButton1Click:Connect(function() bump(-step) end)
        plus.MouseButton1Click:Connect(function() bump(step) end)
    end

    -- o chon gia tri (khong co nut tron): bam o la xo danh sach
    function KT.Dropdown(t, text, flag, values, default, cb)
        local b, lbl = mkCell(t, text, 20)
        b.BackgroundColor3 = C.dd
        make("TextLabel", {
            Size = UDim2.new(0, 16, 1, 0),
            Position = UDim2.new(1, -20, 0, 0),
            BackgroundTransparency = 1,
            Font = Enum.Font.SourceSansBold,
            TextSize = 11,
            TextColor3 = C.text,
            Text = ARROW,
        }, b)
        KT.flags[flag] = default
        local obj = {}
        local function paint()
            lbl.Text = text .. "\n" .. tostring(KT.flags[flag] or "-")
        end
        function obj.Set(v)
            KT.flags[flag] = v
            paint()
            if cb then task.spawn(KT.Safe, cb, v) end
        end
        function obj.Refresh(vals) values = vals end
        b.MouseButton1Click:Connect(function()
            openPopup(b, values, nil, KT.flags[flag], obj.Set)
        end)
        paint()
        return obj
    end
end
print("[Ktion] Phan 1 OK - giao dien")

--[[ KTION HUB v2 | PHAN 2/4 - DU LIEU
     Nhan dien Sea, ham goi remote, bang quest theo level ]]
do
    local plr = game:GetService("Players").LocalPlayer
    local RS  = game:GetService("ReplicatedStorage")
    local pid = game.PlaceId
    KT.Sea = (pid == 2753915549 and 1) or (pid == 4442272183 and 2) or (pid == 7449423635 and 3) or 0
    if KT.Sea == 0 then
        KT.Notify("Day khong phai Blox Fruits")
        KT.Warn("[Ktion] Khong phai Blox Fruits (PlaceId " .. tostring(pid) .. ")")
        return
    end
    repeat task.wait() until plr:FindFirstChild("Data") and plr.Data:FindFirstChild("Level")
    -- goi remote CommF_ (cua hang, doi phe, ...)
    function KT.Fire(...)
        local args = table.pack(...)
        local ok, res = pcall(function()
            return RS.Remotes.CommF_:InvokeServer(table.unpack(args, 1, args.n))
        end)
        if ok then return res end
        return nil
    end
    -- BANG QUEST: Q(sea, level tu, ten day du, so quest, ten quest, ten quai, vi tri NPC, [cua vao])
    local V = Vector3.new
    local data = {{}, {}, {}}
    local function Q(sea, minLv, mon, lq, nq, nm, pos, ent)
        table.insert(data[sea], {
            minLv = minLv, Mon = mon, LevelQuest = lq, NameQuest = nq,
            NameMon = nm, CF = CFrame.new(pos), Ent = ent,
        })
    end
    local E_FISH   = V(61163.85, 11.68, 1819.78)
    local E_GODS   = V(-4607.82, 872.54, -1667.56)
    local E_SHANDA = V(-7894.62, 5547.14, -380.29)
    local E_SHIP   = V(923.21, 126.98, 32852.83)
    local E_FROST  = V(-6508.56, 5000.03, -132.84)
    -- SEA 1
    Q(1, 1,   "Bandit [Lv. 5]",                1, "BanditQuest1",   "Bandit",              V(1059.37, 15.45, 1550.42))
    Q(1, 10,  "Monkey [Lv. 14]",               1, "JungleQuest",    "Monkey",              V(-1598.09, 35.55, 153.38))
    Q(1, 15,  "Gorilla [Lv. 20]",              2, "JungleQuest",    "Gorilla",             V(-1598.09, 35.55, 153.38))
    Q(1, 30,  "Pirate [Lv. 35]",               1, "BuggyQuest1",    "Pirate",              V(-1141.07, 4.10, 3831.55))
    Q(1, 40,  "Brute [Lv. 45]",                2, "BuggyQuest1",    "Brute",               V(-1141.07, 4.10, 3831.55))
    Q(1, 60,  "Desert Bandit [Lv. 60]",        1, "DesertQuest",    "Desert Bandit",       V(894.49, 5.14, 4392.43))
    Q(1, 75,  "Desert Officer [Lv. 70]",       2, "DesertQuest",    "Desert Officer",      V(894.49, 5.14, 4392.43))
    Q(1, 90,  "Snow Bandit [Lv. 90]",          1, "SnowQuest",      "Snow Bandit",         V(1389.74, 88.15, -1298.91))
    Q(1, 100, "Snowman [Lv. 100]",             2, "SnowQuest",      "Snowman",             V(1389.74, 88.15, -1298.91))
    Q(1, 120, "Chief Petty Officer [Lv. 120]", 1, "MarineQuest2",   "Chief Petty Officer", V(-5039.59, 27.35, 4324.68))
    Q(1, 150, "Sky Bandit [Lv. 150]",          1, "SkyQuest",       "Sky Bandit",          V(-4839.53, 716.37, -2619.44))
    Q(1, 175, "Dark Master [Lv. 175]",         2, "SkyQuest",       "Dark Master",         V(-4839.53, 716.37, -2619.44))
    Q(1, 190, "Prisoner [Lv. 190]",            1, "PrisonerQuest",  "Prisoner",            V(5308.93, 1.66, 475.12))
    Q(1, 210, "Dangerous Prisoner [Lv. 210]",  2, "PrisonerQuest",  "Dangerous Prisoner",  V(5308.93, 1.66, 475.12))
    Q(1, 250, "Toga Warrior [Lv. 250]",        1, "ColosseumQuest", "Toga Warrior",        V(-1580.05, 6.35, -2986.48))
    Q(1, 275, "Gladiator [Lv. 275]",           2, "ColosseumQuest", "Gladiator",           V(-1580.05, 6.35, -2986.48))
    Q(1, 300, "Military Soldier [Lv. 300]",    1, "MagmaQuest",     "Military Soldier",    V(-5313.37, 10.95, 8515.29))
    Q(1, 325, "Military Spy [Lv. 325]",        2, "MagmaQuest",     "Military Spy",        V(-5313.37, 10.95, 8515.29))
    Q(1, 375, "Fishman Warrior [Lv. 375]",     1, "FishmanQuest",   "Fishman Warrior",     V(61122.65, 18.50, 1569.40), E_FISH)
    Q(1, 400, "Fishman Commando [Lv. 400]",    2, "FishmanQuest",   "Fishman Commando",    V(61122.65, 18.50, 1569.40), E_FISH)
    Q(1, 450, "God's Guard [Lv. 450]",         1, "SkyExp1Quest",   "God's Guard",         V(-4721.89, 843.87, -1949.97), E_GODS)
    Q(1, 475, "Shanda [Lv. 475]",              2, "SkyExp1Quest",   "Shanda",              V(-7859.10, 5544.19, -381.48), E_SHANDA)
    Q(1, 525, "Royal Squad [Lv. 525]",         1, "SkyExp2Quest",   "Royal Squad",         V(-7906.82, 5634.66, -1411.99))
    Q(1, 550, "Royal Soldier [Lv. 550]",       2, "SkyExp2Quest",   "Royal Soldier",       V(-7906.82, 5634.66, -1411.99))
    Q(1, 625, "Galley Pirate [Lv. 625]",       1, "FountainQuest",  "Galley Pirate",       V(5259.82, 37.35, 4050.03))
    Q(1, 650, "Galley Captain [Lv. 650]",      2, "FountainQuest",  "Galley Captain",      V(5259.82, 37.35, 4050.03))
    -- SEA 2
    Q(2, 700,  "Raider [Lv. 700]",             1, "Area1Quest",         "Raider",            V(-429.54, 71.77, 1836.18))
    Q(2, 725,  "Mercenary [Lv. 725]",          2, "Area1Quest",         "Mercenary",         V(-429.54, 71.77, 1836.18))
    Q(2, 775,  "Swan Pirate [Lv. 775]",        1, "Area2Quest",         "Swan Pirate",       V(638.44, 71.77, 918.28))
    Q(2, 800,  "Factory Staff [Lv. 800]",      2, "Area2Quest",         "Factory Staff",     V(632.70, 73.11, 918.67))
    Q(2, 875,  "Marine Lieutenant [Lv. 875]",  1, "MarineQuest3",       "Marine Lieutenant", V(-2440.80, 71.71, -3216.07))
    Q(2, 900,  "Marine Captain [Lv. 900]",     2, "MarineQuest3",       "Marine Captain",    V(-2440.80, 71.71, -3216.07))
    Q(2, 950,  "Zombie [Lv. 950]",             1, "ZombieQuest",        "Zombie",            V(-5497.06, 47.59, -795.24))
    Q(2, 975,  "Vampire [Lv. 975]",            2, "ZombieQuest",        "Vampire",           V(-5497.06, 47.59, -795.24))
    Q(2, 1000, "Snow Trooper [Lv. 1000]",      1, "SnowMountainQuest",  "Snow Trooper",      V(609.86, 400.12, -5372.26))
    Q(2, 1050, "Winter Warrior [Lv. 1050]",    2, "SnowMountainQuest",  "Winter Warrior",    V(609.86, 400.12, -5372.26))
    Q(2, 1100, "Lab Subordinate [Lv. 1100]",   1, "IceSideQuest",       "Lab Subordinate",   V(-6064.07, 15.24, -4902.98))
    Q(2, 1125, "Horned Warrior [Lv. 1125]",    2, "IceSideQuest",       "Horned Warrior",    V(-6064.07, 15.24, -4902.98))
    Q(2, 1175, "Magma Ninja [Lv. 1175]",       1, "FireSideQuest",      "Magma Ninja",       V(-5428.03, 15.06, -5299.43))
    Q(2, 1200, "Lava Pirate [Lv. 1200]",       2, "FireSideQuest",      "Lava Pirate",       V(-5428.03, 15.06, -5299.43))
    Q(2, 1250, "Ship Deckhand [Lv. 1250]",     1, "ShipQuest1",         "Ship Deckhand",     V(1037.80, 125.09, 32911.60), E_SHIP)
    Q(2, 1275, "Ship Engineer [Lv. 1275]",     2, "ShipQuest1",         "Ship Engineer",     V(1037.80, 125.09, 32911.60), E_SHIP)
    Q(2, 1300, "Ship Steward [Lv. 1300]",      1, "ShipQuest2",         "Ship Steward",      V(968.81, 125.09, 33244.13), E_SHIP)
    Q(2, 1325, "Ship Officer [Lv. 1325]",      2, "ShipQuest2",         "Ship Officer",      V(968.81, 125.09, 33244.13), E_SHIP)
    Q(2, 1350, "Arctic Warrior [Lv. 1350]",    1, "FrostQuest",         "Arctic Warrior",    V(5667.66, 26.80, -6486.09), E_FROST)
    Q(2, 1375, "Snow Lurker [Lv. 1375]",       2, "FrostQuest",         "Snow Lurker",       V(5667.66, 26.80, -6486.09))
    Q(2, 1425, "Sea Soldier [Lv. 1425]",       1, "ForgottenQuest",     "Sea Soldier",       V(-3054.44, 235.54, -10142.82))
    Q(2, 1450, "Water Fighter [Lv. 1450]",     2, "ForgottenQuest",     "Water Fighter",     V(-3054.44, 235.54, -10142.82))
    -- SEA 3
    Q(3, 1500, "Pirate Millionaire [Lv. 1500]",  1, "PiratePortQuest",     "Pirate Millionaire",  V(-290.07, 42.90, 5581.59))
    Q(3, 1525, "Pistol Billionaire [Lv. 1525]",  2, "PiratePortQuest",     "Pistol Billionaire",  V(-290.07, 42.90, 5581.59))
    Q(3, 1575, "Dragon Crew Warrior [Lv. 1575]", 1, "AmazonQuest",         "Dragon Crew Warrior", V(5832.84, 51.68, -1101.52))
    Q(3, 1600, "Dragon Crew Archer [Lv. 1600]",  2, "AmazonQuest",         "Dragon Crew Archer",  V(5833.11, 51.60, -1103.07))
    Q(3, 1625, "Female Islander [Lv. 1625]",     1, "AmazonQuest2",        "Female Islander",     V(5446.88, 601.63, 749.46))
    Q(3, 1650, "Giant Islander [Lv. 1650]",      2, "AmazonQuest2",        "Giant Islander",      V(5446.88, 601.63, 749.46))
    Q(3, 1700, "Marine Commodore [Lv. 1700]",    1, "MarineTreeIsland",    "Marine Commodore",    V(2180.54, 27.82, -6741.55))
    Q(3, 1725, "Marine Rear Admiral [Lv. 1725]", 2, "MarineTreeIsland",    "Marine Rear Admiral", V(2179.99, 28.73, -6740.06))
    Q(3, 1775, "Fishman Raider [Lv. 1775]",      1, "DeepForestIsland3",   "Fishman Raider",      V(-10581.66, 330.87, -8761.19))
    Q(3, 1800, "Fishman Captain [Lv. 1800]",     2, "DeepForestIsland3",   "Fishman Captain",     V(-10581.66, 330.87, -8761.19))
    Q(3, 1825, "Forest Pirate [Lv. 1825]",       1, "DeepForestIsland",    "Forest Pirate",       V(-13234.04, 331.49, -7625.40))
    Q(3, 1850, "Mythological Pirate [Lv. 1850]", 2, "DeepForestIsland",    "Mythological Pirate", V(-13234.04, 331.49, -7625.40))
    Q(3, 1900, "Jungle Pirate [Lv. 1900]",       1, "DeepForestIsland2",   "Jungle Pirate",       V(-12680.38, 389.97, -9902.02))
    Q(3, 1925, "Musketeer Pirate [Lv. 1925]",    2, "DeepForestIsland2",   "Musketeer Pirate",    V(-12680.38, 389.97, -9902.02))
    Q(3, 1975, "Reborn Skeleton [Lv. 1975]",     1, "HauntedQuest1",       "Reborn Skeleton",     V(-9479.22, 141.22, 5566.09))
    Q(3, 2000, "Living Zombie [Lv. 2000]",       2, "HauntedQuest1",       "Living Zombie",       V(-9479.22, 141.22, 5566.09))
    Q(3, 2025, "Demonic Soul [Lv. 2025]",        1, "HauntedQuest2",       "Demonic Soul",        V(-9516.99, 172.02, 6078.47))
    Q(3, 2050, "Posessed Mummy [Lv. 2050]",      2, "HauntedQuest2",       "Posessed Mummy",      V(-9516.99, 172.02, 6078.47))
    Q(3, 2075, "Peanut Scout [Lv. 2075]",        1, "NutsIslandQuest",     "Peanut Scout",        V(-2104.39, 38.10, -10194.22))
    Q(3, 2100, "Peanut President [Lv. 2100]",    2, "NutsIslandQuest",     "Peanut President",    V(-2104.39, 38.10, -10194.22))
    Q(3, 2125, "Ice Cream Chef [Lv. 2125]",      1, "IceCreamIslandQuest", "Ice Cream Chef",      V(-820.65, 65.82, -10965.80))
    Q(3, 2150, "Ice Cream Commander [Lv. 2150]", 2, "IceCreamIslandQuest", "Ice Cream Commander", V(-820.65, 65.82, -10965.80))
    Q(3, 2200, "Cookie Crafter [Lv. 2200]",      1, "CakeQuest1",          "Cookie Crafter",      V(-2021.32, 37.80, -12028.73))
    Q(3, 2225, "Cake Guard [Lv. 2225]",          2, "CakeQuest1",          "Cake Guard",          V(-2021.32, 37.80, -12028.73))
    Q(3, 2250, "Baking Staff [Lv. 2250]",        1, "CakeQuest2",          "Baking Staff",        V(-1927.92, 37.80, -12842.54))
    Q(3, 2275, "Head Baker [Lv. 2275]",          2, "CakeQuest2",          "Head Baker",          V(-1927.92, 37.80, -12842.54))
    Q(3, 2300, "Cocoa Warrior [Lv. 2300]",         1, "ChocQuest1",  "Cocoa Warrior",         V(235, 25, -12199))
    Q(3, 2325, "Chocolate Bar Battler [Lv. 2325]", 2, "ChocQuest1",  "Chocolate Bar Battler", V(235, 25, -12199))
    Q(3, 2350, "Sweet Thief [Lv. 2350]",           1, "ChocQuest2",  "Sweet Thief",           V(150, 25, -12777))
    Q(3, 2375, "Candy Rebel [Lv. 2375]",           2, "ChocQuest2",  "Candy Rebel",           V(150, 25, -12777))
    Q(3, 2400, "Candy Pirate [Lv. 2400]",          1, "CandyQuest1", "Candy Pirate",          V(-1148, 14, -14446))
    Q(3, 2425, "Snow Demon [Lv. 2425]",            2, "CandyQuest1", "Snow Demon",            V(-1148, 14, -14446))
    Q(3, 2450, "Isle Outlaw [Lv. 2450]",           1, "TikiQuest1",  "Isle Outlaw",           V(-16547, 56, -172))
    Q(3, 2475, "Island Boy [Lv. 2475]",            2, "TikiQuest1",  "Island Boy",            V(-16547, 56, -172))
    Q(3, 2500, "Sun-kissed Warrior [Lv. 2500]",    1, "TikiQuest2",  "Sun-kissed Warrior",    V(-16540, 56, 1051))
    Q(3, 2525, "Isle Champion [Lv. 2525]",         2, "TikiQuest2",  "Isle Champion",         V(-16540, 56, 1051))
    local marineStart = {
        Mon = "Trainee", LevelQuest = 1, NameQuest = "MarineQuest",
        NameMon = "Trainee", CF = CFrame.new(-2708, 25, 2103),
    }
    KT.q = {}
    -- chon quest theo level hien tai, ghi vao KT.q
    function KT.CheckQuest()
        local lv = plr.Data.Level.Value
        local pick
        if KT.Sea == 1 and lv < 10 and tostring(plr.Team) == "Marines" then
            pick = marineStart
        else
            local lst = data[KT.Sea]
            pick = lst[1]
            for _, q in ipairs(lst) do
                if lv >= q.minLv then pick = q else break end
            end
        end
        local q = KT.q
        q.Level, q.Mon, q.LevelQuest, q.NameQuest = lv, pick.Mon, pick.LevelQuest, pick.NameQuest
        q.NameMon, q.CF, q.Ent = pick.NameMon, pick.CF, pick.Ent
    end
    KT.CheckQuest()
end
print("[Ktion] Phan 2 OK - du lieu quest")
--[[ KTION HUB v2 | PHAN 3/4 - DONG CO FAM
     Bay, danh nhanh, gom quai, nhan quest, doi quai, chest, nhat fruit ]]
do
    local plr          = game:GetService("Players").LocalPlayer
    local RS           = game:GetService("ReplicatedStorage")
    local TweenService = game:GetService("TweenService")
    local RunService   = game:GetService("RunService")
    local VU           = game:GetService("VirtualUser")
    local F            = KT.flags
    KT.statusText = "dang tat"
    local function status(s) KT.statusText = s end
    KT.status = status
    local function getRoot()
        return plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
    end
    local function alive()
        local h = plr.Character and plr.Character:FindFirstChild("Humanoid")
        return h ~= nil and h.Health > 0
    end
    -- dang o che do nao can bay / xuyen vat the
    function KT.farming()
        for _, f in ipairs(KT.modes) do
            if F[f] then return true end
        end
        return false
    end
    function KT.moving()
        return KT.farming() or KT.tpActive or false
    end
    -- BAY / DICH CHUYEN
    local curTween
    function KT.StopTween()
        if curTween then curTween:Cancel() curTween = nil end
        local root = getRoot()
        local bc = root and root:FindFirstChild("KtClip")
        if bc then bc:Destroy() end
    end
    -- vi tri dung so voi quai: tren dau (cao = F.height), hoac quay vong (cai dat "Quay quanh quai")
    local spinAng = 0
    task.spawn(function()
        while task.wait() do spinAng = (spinAng + 30) % 360 end
    end)
    function KT.FarmOffset()
        local h = F.height or 35
        if F.FarmSpin then
            local a = math.rad(spinAng)
            return CFrame.new(math.cos(a) * 20, h, math.sin(a) * 20)
        end
        return CFrame.new(0, h, 0)
    end
    local lowHold = false
    -- force = true: bay du khong o che do fam (dung cho nut Teleport)
    function KT.topos(Pos, force)
        if not force and not KT.farming() then return end
        local root = getRoot()
        local hum = plr.Character and plr.Character:FindFirstChild("Humanoid")
        if not root or not hum then return end
        if hum.Sit then hum.Sit = false end
        -- mau thap: bay len cao tranh don, hoi du moi quay lai (Cai dat > Bay len khi mau thap)
        if F.LowHpUp and not force and hum.MaxHealth > 0 then
            local pct = hum.Health * 100 / hum.MaxHealth
            local lim = F.LowHpPct or 30
            if pct <= lim then lowHold = true elseif pct >= math.min(95, lim + 25) then lowHold = false end
            if lowHold and hum.Health > 0 then
                if curTween then curTween:Cancel() curTween = nil end
                root.CFrame = CFrame.new(root.Position.X, Pos.Position.Y + 150, root.Position.Z)
                return
            end
        end
        if curTween then curTween:Cancel() curTween = nil end
        local dist = (Pos.Position - root.Position).Magnitude
        if dist <= 250 then
            root.CFrame = Pos
        else
            local speed = F.speed or 200
            curTween = TweenService:Create(root, TweenInfo.new(dist / speed, Enum.EasingStyle.Linear), {CFrame = Pos})
            curTween:Play()
        end
    end
    -- giu nguoi tren khong
    task.spawn(function()
        while task.wait() do
            pcall(function()
                if KT.noHold then
                    -- dang lai thuyen bang vat ly: khong giu nguoi lai
                    local r0 = getRoot()
                    local old = r0 and r0:FindFirstChild("KtClip")
                    if old then old:Destroy() end
                elseif KT.moving() then
                    local root = getRoot()
                    if root and not root:FindFirstChild("KtClip") then
                        local bv = Instance.new("BodyVelocity")
                        bv.Name = "KtClip"
                        bv.MaxForce = Vector3.new(100000, 100000, 100000)
                        bv.Velocity = Vector3.new(0, 0, 0)
                        bv.Parent = root
                    end
                end
            end)
        end
    end)
    -- xuyen vat the khi bay
    RunService.Stepped:Connect(function()
        if KT.moving() and plr.Character then
            for _, v in ipairs(plr.Character:GetDescendants()) do
                if v:IsA("BasePart") then v.CanCollide = false end
            end
        end
    end)
    -- chong AFK
    plr.Idled:Connect(function()
        if F.AntiAFK == false then return end
        VU:Button2Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
        task.wait(1)
        VU:Button2Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
    end)
    -- dat diem hoi sinh
    task.spawn(function()
        while task.wait(3) do
            if F.AutoSpawn and alive() then KT.Fire("SetSpawnPoint") end
        end
    end)
    -- VU KHI / HAKI
    local function equipTool()
        if F.AutoEquip == false then return end
        local tip = F.farmTool or "Melee"
        local c = plr.Character
        if not c then return end
        local cur = c:FindFirstChildOfClass("Tool")
        if cur and cur.ToolTip == tip then return end
        local hum = c:FindFirstChild("Humanoid")
        for _, t in ipairs(plr.Backpack:GetChildren()) do
            if t:IsA("Tool") and t.ToolTip == tip and hum then
                hum:EquipTool(t)
                return
            end
        end
    end
    local function autoHaki()
        if F.AutoHaki and plr.Character and not plr.Character:FindFirstChild("HasBuso") then
            KT.Fire("Buso")
        end
    end
    -- DANH NHANH (RegisterAttack + RegisterHit)
    local Net
    pcall(function()
        local m = RS:WaitForChild("Modules", 10)
        Net = m and m:WaitForChild("Net", 10)
    end)
    local REAttack = Net and (Net:FindFirstChild("RE/RegisterAttack") or Net:FindFirstChild("RegisterAttack"))
    local REHit    = Net and (Net:FindFirstChild("RE/RegisterHit") or Net:FindFirstChild("RegisterHit"))
    local hasNet   = REAttack ~= nil and REHit ~= nil
    KT.hasNet      = hasNet
    local hits     = 0
    local ATK_DELAY = {["Nhanh"] = 0.05, ["Vua"] = 0.12, ["Cham"] = 0.25}
    if not hasNet then
        KT.Warn("[Ktion] Khong thay RegisterAttack/RegisterHit - se danh bang cach bam nut thuong.")
    end
    -- ham gui don danh cua chinh game (nhu cac hub moi): PlayerScripts > module "Combat" > SendHitsToServer
    local sendHits, sendHitsTried = nil, false
    local function findSendHits()
        if sendHitsTried then return end
        sendHitsTried = true
        pcall(function()
            local ps = plr:FindFirstChild("PlayerScripts")
            if not ps then return end
            for _, d in ipairs(ps:GetDescendants()) do
                if d:IsA("ModuleScript") and d.Name:find("Combat") then
                    local ok, m = pcall(require, d)
                    if ok and type(m) == "table" and type(m.SendHitsToServer) == "function" then
                        sendHits = m.SendHitsToServer
                        return
                    end
                end
            end
        end)
        KT.Log("danh nhanh:", sendHits and "dung SendHitsToServer cua game" or "dung RegisterHit")
    end
    -- bo phan co the danh trung (moi quai khong chac co Head)
    local HIT_PARTS = {"Head", "UpperTorso", "HumanoidRootPart", "LowerTorso", "RightUpperArm", "LeftUpperArm", "RightHand", "LeftHand"}
    local function hitPartOf(e)
        for _, n in ipairs(HIT_PARTS) do
            local p = e:FindFirstChild(n)
            if p then return p end
        end
        return nil
    end
    local function attackNearby()
        local c = plr.Character
        if not hasNet or not c or not c:FindFirstChildOfClass("Tool") then return end
        findSendHits()
        local pos = c:GetPivot().Position
        local lst, firstHead = {}, nil
        for _, e in ipairs(workspace.Enemies:GetChildren()) do
            local hum = e:FindFirstChildOfClass("Humanoid")
            local part = hum and hum.Health > 0 and not e:GetAttribute("IsBoat") and hitPartOf(e)
            if part and (part.Position - pos).Magnitude <= 60 then
                lst[#lst + 1] = {e, part}
                firstHead = firstHead or part
            end
        end
        if firstHead then
            REAttack:FireServer(1e-9)
            local sent = false
            if sendHits then sent = pcall(sendHits, firstHead, lst) end
            if not sent then REHit:FireServer(firstHead, lst) end
            hits = hits + 1
        end
    end
    -- click du phong: danh nhanh co the bi game tu choi, nen van bam M1 (cham hon) de chac chan co sat thuong
    local lastClick = 0
    function KT.Click()
        if F.ClickBackup == false and F.FastAttack and hasNet then return end
        local gap = (F.FastAttack and hasNet) and 0.3 or 0
        if tick() - lastClick < gap then return end
        lastClick = tick()
        VU:CaptureController()
        VU:Button1Down(Vector2.new(1280, 672))
    end
    task.spawn(function()
        while true do
            task.wait(ATK_DELAY[F.atkSpeed] or 0.05)
            if F.FastAttack and KT.farming() and hasNet then pcall(attackNearby) end
        end
    end)
    -- GOM QUAI (bo qua quai bi khoa)
    local blocked = setmetatable({}, {__mode = "k"})
    local switches = 0
    local matchFn, posMon, magnet = nil, nil, false
    local function isBlocked(v)
        local t = blocked[v]
        if t and t > tick() then return true end
        blocked[v] = nil
        return false
    end
    local function simRadius()
        pcall(function() sethiddenproperty(plr, "SimulationRadius", math.huge) end)
    end
    task.spawn(function()
        while task.wait() do
            pcall(function()
                if F.Bring and KT.farming() and magnet and posMon and matchFn then
                    local root = getRoot()
                    if not root then return end
                    local range = F.bringRange or 275
                    for _, v in pairs(workspace.Enemies:GetChildren()) do
                        local hum = v:FindFirstChild("Humanoid")
                        local hrp = v:FindFirstChild("HumanoidRootPart")
                        if hum and hrp and hum.Health > 0 and matchFn(v) and not isBlocked(v)
                            and (hrp.Position - root.Position).Magnitude <= range then
                            hrp.CFrame = posMon
                            hum:ChangeState(14)
                            hrp.CanCollide = false
                            if v:FindFirstChild("Head") then v.Head.CanCollide = false end
                            local an = hum:FindFirstChild("Animator")
                            if an then an:Destroy() end
                            simRadius()
                        end
                    end
                end
            end)
        end
    end)
    -- DOC QUEST THEO CHU TREN MAN HINH: "Defeat 6 Monkeys (0/6)"
    local qLabel, lastScan, assumedUntil = nil, 0, 0
    local function cleanText(t)
        return (t:gsub("<[^>]+>", ""))
    end
    local function looksLikeQuest(t)
        t = cleanText(t)
        return t:lower():find("defeat", 1, true) ~= nil and t:find("%(%d+%s*/%s*%d+%)") ~= nil
    end
    local function chainVisible(obj)
        local pg = plr:FindFirstChild("PlayerGui")
        local cur = obj
        while cur and cur ~= pg do
            if cur:IsA("GuiObject") and not cur.Visible then return false end
            if cur:IsA("ScreenGui") and not cur.Enabled then return false end
            cur = cur.Parent
        end
        return cur == pg
    end
    local function questState()
        local pg = plr:FindFirstChild("PlayerGui")
        if not pg then return false, "" end
        if qLabel and qLabel.Parent then
            local ok, t = pcall(function() return qLabel.Text end)
            if ok and looksLikeQuest(t) and chainVisible(qLabel) then
                return true, cleanText(t)
            end
        end
        qLabel = nil
        if tick() - lastScan < 0.5 then return false, "" end
        lastScan = tick()
        for _, d in ipairs(pg:GetDescendants()) do
            if d:IsA("TextLabel") or d:IsA("TextButton") then
                local t = d.Text
                if t ~= "" and looksLikeQuest(t) and chainVisible(d) then
                    qLabel = d
                    return true, cleanText(t)
                end
            end
        end
        return false, ""
    end
    local function questActive()
        local a, t = questState()
        if a then
            assumedUntil = 0
            return true, t
        end
        if tick() < assumedUntil then return true, "" end
        return false, ""
    end
    local function titleHas(title, nm)
        local key = nm:sub(1, math.max(3, #nm - 2)):lower()
        return string.find(title:lower(), key, 1, true) ~= nil
    end
    -- TIM QUAI / DANH QUAI
    local function pickTarget(match, root)
        local target, best = nil, math.huge
        for _, v in pairs(workspace.Enemies:GetChildren()) do
            local hum = v:FindFirstChild("Humanoid")
            local hrp = v:FindFirstChild("HumanoidRootPart")
            if hum and hrp and hum.Health > 0 and match(v) and not isBlocked(v) then
                local d = (hrp.Position - root.Position).Magnitude
                if d < best then
                    best = d
                    target = v
                end
            end
        end
        return target
    end
    -- diem spawn gan nhat co ten chua mot trong cac ten quai
    local function nearestSpawn(names)
        local root = getRoot()
        local wo = workspace:FindFirstChild("_WorldOrigin")
        local folder = wo and wo:FindFirstChild("EnemySpawns")
        if not root or not folder or not names then return nil end
        local best, bd = nil, math.huge
        for _, p in ipairs(folder:GetChildren()) do
            if p:IsA("BasePart") then
                for _, nm in ipairs(names) do
                    if string.find(p.Name, nm, 1, true) then
                        local d = (p.Position - root.Position).Magnitude
                        if d < bd then best, bd = p, d end
                        break
                    end
                end
            end
        end
        return best
    end
    local function fight(target, match, valid)
        local lastHp = target.Humanoid.Health
        local lastChange = tick()
        matchFn = match
        repeat
            task.wait()
            local hrp = target:FindFirstChild("HumanoidRootPart")
            local hum = target:FindFirstChild("Humanoid")
            if not hrp or not hum then break end
            local tool = plr.Character and plr.Character:FindFirstChildOfClass("Tool")
            status("danh " .. target.Name .. " | " .. (tool and tool.Name or "chua cam vu khi")
                .. " | hit " .. hits .. " | doi " .. switches)
            equipTool()
            autoHaki()
            posMon = hrp.CFrame
            KT.topos(posMon * KT.FarmOffset())
            hrp.CanCollide = false
            hum.WalkSpeed = 0
            if target:FindFirstChild("Head") then target.Head.CanCollide = false end
            magnet = true
            KT.Click()
            -- mau khong giam 5 giay -> doi quai khac
            if hum.Health < lastHp then
                lastHp = hum.Health
                lastChange = tick()
            elseif tick() - lastChange > 5 then
                blocked[target] = tick() + 15
                switches = switches + 1
                break
            end
        until not KT.farming() or not alive() or hum.Health <= 0 or not target.Parent or not valid()
    end
    -- fam khong can quest: nearest / bone / ecto
    local function freeStep(root, match, spawnNames, label)
        local target = pickTarget(match, root)
        if target then
            fight(target, match, function() return true end)
        else
            magnet = false
            status("tim quai: " .. label .. " | doi " .. switches)
            local sp = nearestSpawn(spawnNames)
            if sp then
                KT.topos(sp.CFrame * KT.FarmOffset())
            elseif posMon then
                KT.topos(posMon * KT.FarmOffset())
            end
        end
    end
    -- fam level co quest
    local function levelStep(root)
        KT.CheckQuest()
        local q = KT.q
        local function match(v) return v.Name == q.NameMon or v.Name == q.Mon end
        if q.Ent and (q.CF.Position - root.Position).Magnitude > 10000 then
            status("vao dao dac biet")
            KT.Fire("requestEntrance", q.Ent)
            task.wait(1)
            return
        end
        local active, title = questActive()
        if active and title ~= "" and not titleHas(title, q.NameMon) then
            magnet = false
            status("bo quest sai: " .. title)
            KT.Fire("AbandonQuest")
            qLabel = nil
            task.wait(0.5)
            return
        end
        if not active then
            magnet = false
            status("bay toi NPC quest")
            repeat
                task.wait()
                KT.topos(q.CF)
                root = getRoot()
            until not F.FarmLevel or not root or (q.CF.Position - root.Position).Magnitude <= 3
            if not F.FarmLevel or not root then return end
            status("nhan " .. tostring(q.NameQuest) .. " #" .. tostring(q.LevelQuest))
            task.wait(1.2)
            KT.Fire("StartQuest", q.NameQuest, q.LevelQuest)
            local t = 0
            while not questState() and t < 3 and F.FarmLevel do
                task.wait(0.2)
                t = t + 0.2
            end
            if not questState() then
                assumedUntil = tick() + 45
                status("khong doc duoc chu quest - gia dinh da nhan")
            end
            return
        end
        local target = pickTarget(match, root)
        if target then
            fight(target, match, questActive)
        else
            magnet = false
            status("tim quai: " .. tostring(q.NameMon) .. " | doi " .. switches)
            local spawned = RS:FindFirstChild(q.NameMon) or RS:FindFirstChild(q.Mon)
            local sp = nearestSpawn({q.NameMon})
            if spawned and spawned:FindFirstChild("HumanoidRootPart") then
                KT.topos(spawned.HumanoidRootPart.CFrame * KT.FarmOffset())
            elseif sp then
                KT.topos(sp.CFrame * KT.FarmOffset())
            elseif posMon then
                KT.topos(posMon * KT.FarmOffset())
            end
        end
    end
    local boneNames = {"Reborn Skeleton", "Living Zombie", "Demonic Soul", "Posessed Mummy"}
    local ectoNames = {"Ship Deckhand", "Ship Engineer", "Ship Steward", "Ship Officer"}
    local function inList(lst, name)
        for _, n in ipairs(lst) do
            if string.find(name, n, 1, true) then return true end
        end
        return false
    end
    -- vong lap chinh
    task.spawn(function()
        while task.wait() do
            if F.FarmLevel or F.FarmNearest or F.FarmBone or F.FarmEcto then
                local ok, err = pcall(function()
                    local root = getRoot()
                    if not root or not alive() then status("cho hoi sinh") return end
                    if F.FarmLevel then
                        levelStep(root)
                    elseif F.FarmBone then
                        freeStep(root, function(v) return inList(boneNames, v.Name) end, boneNames, "Bone")
                    elseif F.FarmEcto then
                        freeStep(root, function(v) return inList(ectoNames, v.Name) end, ectoNames, "Ectoplasm")
                    else
                        freeStep(root, function() return true end, nil, "quai gan nhat")
                    end
                end)
                if not ok then
                    status("LOI: " .. tostring(err))
                    KT.Warn("[Ktion] " .. tostring(err))
                    task.wait(1)
                end
            elseif not KT.moving() then
                magnet = false
                status("dang tat")
            end
        end
    end)
    -- CHEST: ruong gan tag "_ChestTagged" (neu khong co thi thu cach cu Chest1/2/3)
    local CS = game:GetService("CollectionService")
    local chestDone = 0
    -- lay phan BasePart cua ruong (ruong co the la Part hoac Model)
    local function chestPart(c)
        if c:IsA("BasePart") then return c end
        return c:FindFirstChildWhichIsA("BasePart", true)
    end
    -- danh sach ruong chua nhat
    function KT.AllChests()
        local out, seen = {}, {}
        local function add(c)
            if c and c.Parent and c:IsDescendantOf(workspace) and not seen[c] and not c:GetAttribute("IsDisabled") then
                seen[c] = true
                out[#out + 1] = c
            end
        end
        for _, c in ipairs(CS:GetTagged("_ChestTagged")) do add(c) end
        if #out == 0 then
            for _, c in ipairs(workspace:GetChildren()) do
                if c:IsA("BasePart") and c.Transparency < 1
                    and (c.Name == "Chest1" or c.Name == "Chest2" or c.Name == "Chest3") then
                    add(c)
                end
            end
        end
        return out
    end
    -- ruong gan nhat + khoang cach
    function KT.NearestChest(pos)
        local best, bd = nil, math.huge
        for _, c in ipairs(KT.AllChests()) do
            local d = (c:GetPivot().Position - pos).Magnitude
            if d < bd then best, bd = c, d end
        end
        return best, bd
    end
    task.spawn(function()
        while task.wait() do
            if F.FarmChest then
                local ok, err = pcall(function()
                    local root = getRoot()
                    if not root or not alive() then
                        status("cho hoi sinh")
                        task.wait(0.5)
                        return
                    end
                    local c, dist = KT.NearestChest(root.Position)
                    if not c then
                        local n = #CS:GetTagged("_ChestTagged")
                        status("khong con ruong (tag " .. n .. ")")
                        KT.Log("Farm ruong: khong con ruong nao, so ruong gan tag = " .. n)
                        task.wait(1)
                        return
                    end
                    status("bay toi ruong " .. math.floor(dist) .. "m | da nhat " .. chestDone)
                    KT.topos(CFrame.new(c:GetPivot().Position))
                    if dist <= 15 then
                        -- toi sat ruong: cham vao ruong de nhat (firetouchinterest cho chac an)
                        local part = chestPart(c)
                        if part and type(firetouchinterest) == "function" then
                            pcall(function()
                                firetouchinterest(part, root, 0)
                                task.wait(0.05)
                                firetouchinterest(part, root, 1)
                            end)
                        end
                        task.wait(0.3)
                        if c:GetAttribute("IsDisabled") then chestDone = chestDone + 1 end
                    end
                end)
                if not ok then
                    status("LOI ruong: " .. tostring(err))
                    KT.Warn("[Ktion] chest: " .. tostring(err))
                    task.wait(1)
                end
            end
        end
    end)
    -- BAY TOI FRUIT GAN NHAT
    function KT.NearestFruit()
        local root = getRoot()
        if not root then return nil end
        local best, bd = nil, math.huge
        for _, f in ipairs(workspace:GetChildren()) do
            if f:IsA("Tool") and f:FindFirstChild("Handle") and string.find(f.Name, "Fruit", 1, true) then
                local d = (f.Handle.Position - root.Position).Magnitude
                if d < bd then best, bd = f, d end
            end
        end
        return best
    end
    task.spawn(function()
        while task.wait() do
            if F.FruitTP then
                pcall(function()
                    local f = KT.NearestFruit()
                    if f then
                        status("bay toi " .. f.Name)
                        KT.topos(f.Handle.CFrame)
                    else
                        status("khong co fruit tren map")
                        task.wait(1)
                    end
                end)
            end
        end
    end)
    -- bay toi 1 vi tri roi dung (nut Teleport)
    function KT.TweenTo(cf)
        KT.tpActive = true
        local started = tick()
        repeat
            task.wait()
            KT.topos(cf, true)
            local root = getRoot()
        until not KT.tpActive or not root or (cf.Position - root.Position).Magnitude < 8 or tick() - started > 120
        KT.tpActive = false
        KT.StopTween()
    end
    function KT.CancelTween()
        KT.tpActive = false
        KT.StopTween()
    end
end
print("[Ktion] Phan 3 OK - dong co fam")
--[[ KTION HUB v2 | PHAN 4/4 - CAC TAB
     FAM LV, STATS, SHOP, DICH CHUYEN, FRUIT, ESP, MISC ]]
do
    local plr      = game:GetService("Players").LocalPlayer
    local Players  = game:GetService("Players")
    local RS       = game:GetService("ReplicatedStorage")
    local Lighting = game:GetService("Lighting")
    local TS       = game:GetService("TeleportService")
    local HttpSvc  = game:GetService("HttpService")
    local F        = KT.flags
    -- bat mot che do fam thi tat cac che do khac; tat het thi dung bay
    local farmModes = KT.modes
    local function exclusive(me)
        return function(on)
            if on then
                for _, f in ipairs(farmModes) do
                    if f ~= me and KT.setters[f] then KT.setters[f](false, true) end
                end
            elseif not KT.farming() then
                KT.StopTween()
            end
        end
    end
    -- TAB: FARM (o dau tien: Farm Lv | Vu khi v | Danh nhanh v)
    local tFarm = KT.Tab("FAM LV")
    task.spawn(function()
        while task.wait(0.5) do
            pcall(function()
                KT.CheckQuest()
                KT.StatusBar.Text = " Lv " .. plr.Data.Level.Value .. " | " .. tostring(KT.q.NameMon)
                    .. " | " .. tostring(KT.statusText)
            end)
        end
    end)
    KT.Section(tFarm, "Farm")
    KT.Toggle(tFarm, "Farm Lv", "FarmLevel", false, exclusive("FarmLevel"))
    KT.Toggle(tFarm, "Vu khi", "AutoEquip", true, nil, {
        flag = "farmTool", values = {"Melee", "Sword", "Gun", "Blox Fruit"}, default = "Melee",
        names = KT.ToolNames, valueOnly = true})
    KT.Toggle(tFarm, "Danh nhanh", "FastAttack", true, nil, {
        flag = "atkSpeed", values = {"Nhanh", "Vua", "Cham"}, default = "Nhanh", valueOnly = true})
    KT.Toggle(tFarm, "Click du phong", "ClickBackup", true)
    KT.Toggle(tFarm, "Gom quai", "Bring", true)
    KT.Toggle(tFarm, "Quai gan nhat", "FarmNearest", false, exclusive("FarmNearest"))
    if KT.Sea == 3 then
        KT.Toggle(tFarm, "Farm Bone", "FarmBone", false, exclusive("FarmBone"))
    end
    if KT.Sea == 2 then
        KT.Toggle(tFarm, "Farm Ecto", "FarmEcto", false, exclusive("FarmEcto"))
    end
    KT.Toggle(tFarm, "Farm ruong", "FarmChest", false, exclusive("FarmChest"))
    KT.Toggle(tFarm, "Tu bat Haki", "AutoHaki", true)
    KT.Toggle(tFarm, "Diem hoi sinh", "AutoSpawn", true)
    -- TAB: CAI (thong so bay / gom quai / so cot)
    local tSet = KT.Tab("CAI DAT")
    KT.Section(tSet, "Cai dat farm")
    KT.Stepper(tSet, "Do cao bay", "height", 10, 60, 5, 35)
    KT.Stepper(tSet, "Toc do bay", "speed", 50, 300, 10, 200)
    KT.Stepper(tSet, "Khoang cach gom", "bringRange", 100, 500, 25, 275)
    KT.Section(tSet, "Giao dien")
    KT.Stepper(tSet, "So cot o", "uiCols", 2, 8, 1, KT.GetCols(), function(v) KT.SetCols(v) end)
    KT.Section(tSet, "Code")
    KT.Button(tSet, "Nhap tat ca Code", function()
        local codes = {
            "NEWTROLL", "KITT_RESET", "Sub2Fer999", "Magicbus", "kittgaming", "SECRET_ADMIN",
            "EXP_5B", "CONTROL", "UPDATE11", "XMASEXP", "1BILLION", "ShutDownFix2", "UPD14",
            "STRAWHATMAINE", "TantaiGaming", "Colosseum", "Axiore", "Sub2Daigrock", "Sky Island 3",
            "Sub2OfficialNoobie", "SUB2NOOBMASTER123", "THEGREATACE", "Fountain City", "BIGNEWS",
            "FUDD10", "SUB2GAMERROBOT_EXP1", "UPD15", "2BILLION", "UPD16", "3BVISITS",
            "Starcodeheo", "Bluxxy", "DRAGONABUSE", "Sub2CaptainMaui", "DEVSCOOKING",
            "Enyu_is_Pro", "JCWK", "fudd10_v2", "Sub2NoobMaster123", "Sub2UncleKizaru",
            "SUB2GAMERROBOT_RESET1", "StarcodeHEO", "MagicBus", "KittGaming", "Sub2OfficalNoobie",
            "TheGreatAce", "StrawHatMaine", "Chandler", "NOMOREHACK", "BANEXPLOIT", "WildDares",
            "BossBuild", "GetPranked", "EARN_FRUITS", "FIGHT4FRUIT", "NOEXPLOITER", "NOOB2ADMIN",
            "CODESLIDE", "ADMINHACKED", "ADMINDARES", "fruitconcepts", "krazydares", "TRIPLEABUSE",
            "SEATROLLING", "24NOADMIN", "REWARDFUN", "Fudd10", "Bignews",
        }
        local remotes = game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
        local redeem = remotes and remotes:FindFirstChild("Redeem")
        if not redeem then
            KT.Notify("Khong thay remote Redeem")
            KT.Warn("[Ktion] nhap code: khong thay Remotes.Redeem")
            return
        end
        KT.Notify("Dang nhap " .. #codes .. " code...")
        local sent = 0
        for _, code in ipairs(codes) do
            if pcall(function() redeem:InvokeServer(code) end) then sent = sent + 1 end
            task.wait(0.15)
        end
        KT.Log("Nhap code: da gui " .. sent .. "/" .. #codes)
        KT.Notify("Da gui xong " .. sent .. "/" .. #codes .. " code")
    end)

    -- NHAT KY / CHAN DOAN: ghi lai loi de biet tinh nang nao hong va hong o dau
    local tLog = KT.Tab("NHAT KY")
    KT.Section(tLog, "Nhat ky / Chan doan")
    local logLbl = KT.Label(tLog, "(chua co nhat ky)")
    task.spawn(function()
        while task.wait(1) do
            pcall(function()
                local L = KT.logs
                local t = {}
                for i = math.max(1, #L - 5), #L do t[#t + 1] = L[i] end
                logLbl.Text = (#t > 0) and table.concat(t, "\n") or "(chua co nhat ky)"
            end)
        end
    end)
    local function ok(v) return type(v) == "function" and "OK" or "THIEU" end
    function KT.Diagnose()
        KT.Log("== KIEM TRA MOI TRUONG ==")
        KT.Log("EXEC fireclickdetector=" .. ok(fireclickdetector) .. " firetouchinterest=" .. ok(firetouchinterest)
            .. " fireproximityprompt=" .. ok(fireproximityprompt))
        KT.Log("EXEC hookmetamethod=" .. ok(hookmetamethod) .. " getnamecallmethod=" .. ok(getnamecallmethod)
            .. " sethiddenproperty=" .. ok(sethiddenproperty) .. " setclipboard=" .. ok(setclipboard))
        local remotes = RS:FindFirstChild("Remotes")
        KT.Log("GAME Sea=" .. tostring(KT.Sea) .. " Lv=" .. tostring(pcall(function() return plr.Data.Level.Value end) and plr.Data.Level.Value or "?")
            .. " CommF_=" .. ((remotes and remotes:FindFirstChild("CommF_")) and "OK" or "THIEU")
            .. " RegisterAttack/Hit=" .. (KT.hasNet and "OK" or "THIEU"))
        local tool = plr.Character and plr.Character:FindFirstChildOfClass("Tool")
        KT.Log("TOOL dang cam=" .. (tool and (tool.Name .. " (" .. tostring(tool.ToolTip) .. ")") or "khong co")
            .. " | vu khi fam=" .. tostring(KT.flags.farmTool))
        KT.Log("WORKSPACE Enemies=" .. (workspace:FindFirstChild("Enemies") and "OK" or "THIEU")
            .. " Boats=" .. (workspace:FindFirstChild("Boats") and "OK" or "THIEU")
            .. " SeaBeasts=" .. (workspace:FindFirstChild("SeaBeasts") and "OK" or "THIEU")
            .. " Map=" .. (workspace:FindFirstChild("Map") and "OK" or "THIEU"))
        local on = {}
        for _, f in ipairs(KT.modes) do if KT.flags[f] then on[#on + 1] = f end end
        KT.Log("DANG BAT: " .. ((#on > 0) and table.concat(on, ",") or "khong che do nao") .. " | trang thai: " .. tostring(KT.statusText))
        KT.Notify("Da ghi ket qua vao Nhat ky (tab Cai)")
    end
    KT.Button(tLog, "Kiem tra moi truong", function() KT.Diagnose() end)
    KT.Button(tLog, "Copy nhat ky", function()
        local text = table.concat(KT.logs, "\n")
        if type(setclipboard) == "function" then
            setclipboard(text)
            KT.Notify("Da copy nhat ky (" .. #KT.logs .. " dong)")
        else
            KT.Notify("Executor khong ho tro copy - chup man hinh nhat ky")
        end
    end)
    KT.Button(tLog, "Xoa nhat ky", function()
        for i = #KT.logs, 1, -1 do table.remove(KT.logs, i) end
        logLbl.Text = "(chua co nhat ky)"
    end)
    -- TAB: STATS
    local tStats = KT.Tab("STATS")
    KT.Section(tStats, "Cong diem Stats")
    KT.Toggle(tStats, "Auto cong diem", "AutoStats", false)
    KT.Stepper(tStats, "Diem moi lan", "statPoints", 1, 100, 1, 3)
    KT.Section(tStats, "Chon chi so")
    KT.Toggle(tStats, "Melee", "StatMelee", true)
    KT.Toggle(tStats, "Defense", "StatDefense", false)
    KT.Toggle(tStats, "Sword", "StatSword", false)
    KT.Toggle(tStats, "Gun", "StatGun", false)
    KT.Toggle(tStats, "Demon Fruit", "StatFruit", false)
    task.spawn(function()
        local map = {
            {"StatMelee", "Melee"}, {"StatDefense", "Defense"}, {"StatSword", "Sword"},
            {"StatGun", "Gun"}, {"StatFruit", "Demon Fruit"},
        }
        while task.wait(0.5) do
            if F.AutoStats then
                pcall(function()
                    for _, m in ipairs(map) do
                        local pts = plr.Data.Points.Value
                        if F[m[1]] and pts >= 1 then
                            KT.Fire("AddPoint", m[2], math.clamp(F.statPoints or 1, 1, pts))
                        end
                    end
                end)
            end
        end
    end)
    -- TAB: SHOP
    local tShop = KT.Tab("SHOP")
    local function buyBtn(label, ...)
        local args = table.pack(...)
        KT.Button(tShop, label, function()
            KT.Fire(table.unpack(args, 1, args.n))
            KT.Notify("Da gui lenh: " .. label)
        end)
    end
    KT.Section(tShop, "Vo thuat")
    for _, s in ipairs({
        {"Black Leg", "BuyBlackLeg"}, {"Electro", "BuyElectro"}, {"Fishman Karate", "BuyFishmanKarate"},
        {"Superhuman", "BuySuperhuman"}, {"Death Step", "BuyDeathStep"}, {"Sharkman Karate", "BuySharkmanKarate"},
        {"Electric Claw", "BuyElectricClaw"}, {"Dragon Talon", "BuyDragonTalon"},
        {"GodHuman", "BuyGodhuman"}, {"Sanguine Art", "BuySanguineArt"},
    }) do
        buyBtn("Mua " .. s[1], s[2])
    end
    KT.Button(tShop, "Mua Dragon Claw", function()
        KT.Fire("BlackbeardReward", "DragonClaw", "1")
        KT.Fire("BlackbeardReward", "DragonClaw", "2")
        KT.Notify("Da gui lenh: Dragon Claw")
    end)
    KT.Section(tShop, "Ky nang (Ability)")
    for _, n in ipairs({"Geppo", "Buso", "Soru"}) do
        buyBtn("Mua " .. n, "BuyHaki", n)
    end
    KT.Section(tShop, "Kiem")
    for _, n in ipairs({
        "Katana", "Cutlass", "Dual Katana", "Iron Mace", "Triple Katana",
        "Pipe", "Dual-Headed Blade", "Soul Cane", "Bisento",
    }) do
        buyBtn("Mua " .. n, "BuyItem", n)
    end
    KT.Section(tShop, "Sung")
    for _, n in ipairs({
        "Musket", "Slingshot", "Flintlock", "Refined Slingshot", "Refined Flintlock", "Cannon",
    }) do
        buyBtn("Mua " .. n, "BuyItem", n)
    end
    KT.Button(tShop, "Mua Kabucha", function()
        KT.Fire("BlackbeardReward", "Slingshot", "1")
        KT.Fire("BlackbeardReward", "Slingshot", "2")
        KT.Notify("Da gui lenh: Kabucha")
    end)
    KT.Section(tShop, "Phu kien")
    for _, n in ipairs({"Black Cape", "Swordsman Hat", "Tomoe Ring"}) do
        buyBtn("Mua " .. n, "BuyItem", n)
    end
    KT.Section(tShop, "Fragment / Toc")
    KT.Button(tShop, "Doi toc (Race Reroll)", function()
        KT.Fire("BlackbeardReward", "Reroll", "1")
        KT.Fire("BlackbeardReward", "Reroll", "2")
        KT.Notify("Da gui lenh: doi toc")
    end)
    KT.Button(tShop, "Reset diem Stats", function()
        KT.Fire("BlackbeardReward", "Refund", "1")
        KT.Fire("BlackbeardReward", "Refund", "2")
        KT.Notify("Da gui lenh: reset stats")
    end)
    buyBtn("Toc Ghoul", "Ectoplasm", "Change", 4)
    buyBtn("Toc Cyborg", "CyborgTrainer", "Buy")
    -- TAB: DICH CHUYEN
    local tTp = KT.Tab("DICH CHUYEN")
    KT.Section(tTp, "Chuyen Sea")
    KT.Button(tTp, "Qua Sea 1", function() KT.Fire("TravelMain") end)
    KT.Button(tTp, "Qua Sea 2", function() KT.Fire("TravelDressrosa") end)
    KT.Button(tTp, "Qua Sea 3", function() KT.Fire("TravelZou") end)
    local C = CFrame.new
    local islands = {
        [1] = {
            {"Windmill", C(889, 17, 1434)}, {"Marine Start", C(-2728, 25, 2056)},
            {"Middle Town", C(-688, 15, 1585)}, {"Jungle", C(-1614, 37, 146)},
            {"Pirate Village", C(-1173, 45, 3837)}, {"Desert", C(894, 6, 4392)},
            {"Snow Island", C(1298, 87, -1344)}, {"Marine Fortress", C(-4810, 21, 4359)},
            {"Colosseum", C(-1535, 7, -3014)}, {"Sky Island 1", C(-4814, 718, -2551)},
            {"Sky Island 2", C(-4652, 873, -1754)}, {"Sky Island 3", C(-7895, 5547, -380)},
            {"Prison", C(4870, 6, 736)}, {"Magma Village", C(-5290, 9, 8349)},
            {"Under Water", C(61164, 5, 1820)}, {"Fountain City", C(5259, 37, 4050)},
        },
        [2] = {
            {"The Cafe", C(-382, 73, 290)}, {"First Spot", C(-11, 29, 2771)},
            {"Dark Area", C(3494, 13, -3259)}, {"Flamingo Mansion", C(-317, 331, 597)},
            {"Flamingo Room", C(2285, 15, 905)}, {"Green Zone", C(-2258, 73, -2696)},
            {"Zombie Island", C(-5552, 194, -776)}, {"Two Snow Mountain", C(752, 408, -5277)},
            {"Punk Hazard", C(-5897, 18, -5096)}, {"Cursed Ship", C(919, 125, 32869)},
            {"Ice Castle", C(5505, 40, -6178)}, {"Forgotten Island", C(-3050, 240, -10178)},
            {"Usopp Island", C(4816, 8, 2863)},
        },
        [3] = {
            {"Mansion", C(-12471, 374, -7551)}, {"Port Town", C(-334, 7, 5300)},
            {"Castle On The Sea", C(-5073, 315, -3153)}, {"Hydra Island", C(5756, 610, -282)},
            {"Great Tree", C(2681, 1682, -7190)}, {"Floating Turtle", C(-12528, 332, -8658)},
            {"Haunted Castle", C(-9517, 142, 5528)}, {"Ice Cream Island", C(-902, 79, -10988)},
            {"Peanut Island", C(-2062, 50, -10232)}, {"Cake Island", C(-1897, 14, -11576)},
            {"Candy Cane Island", C(-1038, 10, -14076)}, {"Tiki Outpost", C(-16224, 9, 439)},
        },
    }
    local islandList = islands[KT.Sea] or {}
    local islandNames = {}
    for _, i in ipairs(islandList) do islandNames[#islandNames + 1] = i[1] end
    KT.Section(tTp, "Dao (Sea hien tai)")
    KT.Dropdown(tTp, "Chon dao", "island", islandNames, islandNames[1])
    KT.Button(tTp, "Bay toi dao", function()
        for _, i in ipairs(islandList) do
            if i[1] == F.island then
                KT.Notify("Dang bay toi " .. i[1])
                KT.TweenTo(i[2])
                return
            end
        end
    end)
    KT.Button(tTp, "DUNG BAY", function() KT.CancelTween() end)
    if KT.Sea == 3 then
        KT.Section(tTp, "Race V4")
        KT.Button(tTp, "Toi Temple", function()
            for _ = 1, 5 do
                task.wait()
                if plr.Character then plr.Character:SetPrimaryPartCFrame(C(28286, 14897, 103)) end
            end
        end)
    end
    -- TAB: FRUIT
    local tFruit = KT.Tab("FRUIT")
    KT.Section(tFruit, "Fruit")
    KT.Toggle(tFruit, "Cat fruit vao kho", "AutoStore", false, function(on)
        if not on then return end
        local black = {}
        task.spawn(function()
            while F.AutoStore do
                pcall(function()
                    local function try(tool)
                        if tool:IsA("Tool") and tool:FindFirstChild("Fruit") and not black[tool.Name] then
                            local base = tool.Name:gsub(" Fruit$", "")
                            local id = (base ~= tool.Name) and (base .. "-" .. base) or tool.Name
                            if KT.Fire("StoreFruit", id, tool) ~= true then
                                black[tool.Name] = true
                            end
                        end
                    end
                    if plr.Character then
                        for _, t in ipairs(plr.Character:GetChildren()) do try(t) end
                    end
                    for _, t in ipairs(plr.Backpack:GetChildren()) do try(t) end
                end)
                task.wait(1)
            end
        end)
    end)
    KT.Toggle(tFruit, "Bay toi fruit", "FruitTP", false, exclusive("FruitTP"))
    -- Mua fruit ngau nhien (Cousin): hien ket qua server tra ve + fruit moi nhan duoc
    local function fruitNames()
        local s = {}
        for _, c in ipairs({plr.Backpack, plr.Character}) do
            if c then
                for _, t in ipairs(c:GetChildren()) do
                    if t:IsA("Tool") and t:FindFirstChild("Fruit") then s[#s + 1] = t.Name end
                end
            end
        end
        return s
    end
    local function countOf(list, name)
        local n = 0
        for _, v in ipairs(list) do
            if v == name then n = n + 1 end
        end
        return n
    end
    local function describe(res)
        if type(res) == "table" then
            local parts = {}
            for k, v in pairs(res) do
                if type(v) ~= "table" and type(v) ~= "userdata" then parts[#parts + 1] = tostring(k) .. "=" .. tostring(v) end
            end
            table.sort(parts)
            return "{" .. table.concat(parts, ", ") .. "}"
        end
        return tostring(res)
    end
    local lastRandMsg = ""
    local function buyRandomOnce()
        local beli = 0
        pcall(function() beli = plr.Data.Beli.Value end)
        local before = fruitNames()
        local res = KT.Fire("Cousin", "Buy")
        task.wait(0.6)
        local after = fruitNames()
        local got
        for _, n in ipairs(after) do
            if countOf(after, n) > countOf(before, n) then
                got = n
                break
            end
        end
        local msg
        if got then
            msg = "Random duoc: " .. got
        else
            msg = "Server tra ve: " .. describe(res) .. " | Beli " .. tostring(beli)
        end
        KT.Log("Random fruit:", msg)
        if msg ~= lastRandMsg then
            KT.Notify(msg)
            lastRandMsg = msg
        end
        return got ~= nil
    end
    KT.Toggle(tFruit, "Mua fruit ngau nhien", "AutoRandom", false, function(on)
        if not on then return end
        task.spawn(function()
            while F.AutoRandom do
                local ok, err = pcall(buyRandomOnce)
                if not ok then KT.Warn("[Ktion] random fruit: " .. tostring(err)) end
                task.wait(1.5)
            end
        end)
    end)
    KT.Button(tFruit, "Mua 1 fruit (xem ket qua)", function() buyRandomOnce() end)
    KT.Button(tFruit, "Mo Shop Devil Fruit", function()
        KT.Fire("GetFruits")
        plr.PlayerGui.Main.FruitShop.Visible = true
    end)
    -- TAB: ESP
    local tEsp = KT.Tab("ESP")
    KT.Section(tEsp, "ESP")
    local function startESP(flag, getTargets, color)
        task.spawn(function()
            local made = {}
            while F[flag] do
                pcall(function()
                    local root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
                    for _, t in ipairs(getTargets()) do
                        local part, text = t[1], t[2]
                        if part and part.Parent then
                            local g = part:FindFirstChild("KtESP")
                            if not g then
                                g = Instance.new("BillboardGui")
                                g.Name = "KtESP"
                                g.AlwaysOnTop = true
                                g.Size = UDim2.new(0, 140, 0, 22)
                                g.StudsOffset = Vector3.new(0, 3, 0)
                                local l = Instance.new("TextLabel")
                                l.Name = "L"
                                l.Size = UDim2.new(1, 0, 1, 0)
                                l.BackgroundTransparency = 1
                                l.TextColor3 = color
                                l.TextStrokeTransparency = 0.4
                                l.Font = Enum.Font.SourceSansBold
                                l.TextSize = 14
                                l.Parent = g
                                g.Parent = part
                                made[#made + 1] = g
                            end
                            local d = root and math.floor((part.Position - root.Position).Magnitude) or 0
                            g.L.Text = text .. " [" .. d .. "m]"
                        end
                    end
                end)
                task.wait(1)
            end
            for _, g in ipairs(made) do pcall(function() g:Destroy() end) end
        end)
    end
    KT.Toggle(tEsp, "ESP nguoi choi", "EspPlayers", false, function(on)
        if not on then return end
        startESP("EspPlayers", function()
            local out = {}
            for _, p in ipairs(Players:GetPlayers()) do
                local hrp = p ~= plr and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
                if hrp then out[#out + 1] = {hrp, p.Name} end
            end
            return out
        end, Color3.fromRGB(255, 120, 120))
    end)
    KT.Toggle(tEsp, "ESP fruit", "EspFruits", false, function(on)
        if not on then return end
        startESP("EspFruits", function()
            local out = {}
            for _, f in ipairs(workspace:GetChildren()) do
                if f:IsA("Tool") and f:FindFirstChild("Handle") and string.find(f.Name, "Fruit", 1, true) then
                    out[#out + 1] = {f.Handle, f.Name}
                end
            end
            return out
        end, Color3.fromRGB(255, 220, 90))
    end)
    KT.Toggle(tEsp, "ESP ruong", "EspChests", false, function(on)
        if not on then return end
        startESP("EspChests", function()
            local out = {}
            for _, c in ipairs(KT.AllChests()) do
                local part = c:IsA("BasePart") and c or c:FindFirstChildWhichIsA("BasePart", true)
                if part then out[#out + 1] = {part, "Ruong"} end
            end
            return out
        end, Color3.fromRGB(120, 255, 160))
    end)
    KT.Toggle(tEsp, "ESP dao", "EspIslands", false, function(on)
        if not on then return end
        startESP("EspIslands", function()
            local out = {}
            local origin = workspace:FindFirstChild("_WorldOrigin")
            local loc = origin and origin:FindFirstChild("Locations")
            if loc then
                for _, i in ipairs(loc:GetChildren()) do
                    if i:IsA("BasePart") then out[#out + 1] = {i, i.Name} end
                end
            end
            return out
        end, Color3.fromRGB(90, 220, 255))
    end)
    if KT.Sea == 2 then
        KT.Toggle(tEsp, "ESP hoa", "EspFlowers", false, function(on)
            if not on then return end
            startESP("EspFlowers", function()
                local out = {}
                for _, f in ipairs(workspace:GetChildren()) do
                    if f:IsA("BasePart") and (f.Name == "Flower1" or f.Name == "Flower2" or f.Name == "Flower3") then
                        out[#out + 1] = {f, f.Name}
                    end
                end
                return out
            end, Color3.fromRGB(255, 130, 220))
        end)
    end
    -- TAB: MISC
    local tMisc = KT.Tab("MISC")
    KT.Section(tMisc, "Tai khoan")
    KT.Button(tMisc, "Nhap tat ca Code", function()
        local codes = {
            "NEWTROLL", "KITT_RESET", "Sub2Fer999", "Magicbus", "kittgaming", "SECRET_ADMIN",
            "EXP_5B", "CONTROL", "UPDATE11", "XMASEXP", "1BILLION", "ShutDownFix2", "UPD14",
            "STRAWHATMAINE", "TantaiGaming", "Colosseum", "Axiore", "Sub2Daigrock", "Sky Island 3",
            "Sub2OfficialNoobie", "SUB2NOOBMASTER123", "THEGREATACE", "Fountain City", "BIGNEWS",
            "FUDD10", "SUB2GAMERROBOT_EXP1", "UPD15", "2BILLION", "UPD16", "3BVISITS",
            "Starcodeheo", "Bluxxy", "DRAGONABUSE", "Sub2CaptainMaui", "DEVSCOOKING",
            "Enyu_is_Pro", "JCWK", "fudd10_v2", "Sub2NoobMaster123", "Sub2UncleKizaru",
        }
        for _, code in ipairs(codes) do
            task.spawn(function() pcall(function() RS.Remotes.Redeem:InvokeServer(code) end) end)
        end
        KT.Notify("Da nhap " .. #codes .. " code")
    end)
    KT.Button(tMisc, "Vao phe Pirates", function() KT.Fire("SetTeam", "Pirates") end)
    KT.Button(tMisc, "Vao phe Marines", function() KT.Fire("SetTeam", "Marines") end)
    KT.Section(tMisc, "Menu cua game")
    KT.Button(tMisc, "Shop Devil Fruit", function()
        KT.Fire("GetFruits")
        plr.PlayerGui.Main.FruitShop.Visible = true
    end)
    KT.Button(tMisc, "Danh hieu (Titles)", function()
        KT.Fire("getTitles")
        plr.PlayerGui.Main.Titles.Visible = true
    end)
    KT.Button(tMisc, "Mau Haki", function()
        plr.PlayerGui.Main.Colors.Visible = true
    end)
    KT.Section(tMisc, "Hieu nang")
    KT.Toggle(tMisc, "An so sat thuong", "NoDamage", false, function(on)
        pcall(function() RS.Assets.GUI.DamageCounter.Enabled = not on end)
    end)
    KT.Toggle(tMisc, "An thong bao", "NoNotify", false, function(on)
        pcall(function() plr.PlayerGui.Notifications.Enabled = not on end)
    end)
    KT.Toggle(tMisc, "Giam do hoa", "LowGfx", false, function(on)
        pcall(function()
            Lighting.GlobalShadows = not on
            settings().Rendering.QualityLevel = on and Enum.QualityLevel.Level01 or Enum.QualityLevel.Automatic
        end)
    end)
    KT.Toggle(tMisc, "Di tren nuoc", "WalkWater", false, function(on)
        if not on then return end
        task.spawn(function()
            local map = workspace:FindFirstChild("Map")
            local plane = map and map:FindFirstChild("WaterBase-Plane")
            if not plane then return end
            while F.WalkWater do
                plane.Size = Vector3.new(1000, 113, 1000)
                task.wait(0.2)
            end
            plane.Size = Vector3.new(1000, 80, 1000)
        end)
    end)
    KT.Section(tMisc, "Server")
    KT.Button(tMisc, "Doi server", function()
        local ok, body = pcall(function()
            return game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId
                .. "/servers/Public?sortOrder=Asc&limit=100")
        end)
        if not ok then
            KT.Notify("Khong lay duoc danh sach server")
            return
        end
        local data = HttpSvc:JSONDecode(body)
        for _, s in ipairs(data.data or {}) do
            if s.playing < s.maxPlayers and s.id ~= game.JobId then
                KT.Notify("Dang sang server khac...")
                TS:TeleportToPlaceInstance(game.PlaceId, s.id, plr)
                return
            end
        end
        KT.Notify("Khong tim thay server con cho")
    end)
    KT.Button(tMisc, "Rejoin", function()
        TS:Teleport(game.PlaceId, plr)
    end)
end
print("[Ktion] Phan 4 OK - tat ca tab da tai")

--[[ KTION HUB v4 | PHAN 5 - NEN TANG MO RONG
     Ham dung chung cho cac tab moi (SEA, MIRAGE, RAID, BOSS, MASTERY, QUEST):
     tim quai/boss, trang bi, quest, bam phim ky nang, thuyen, aim, kill aura, doi server ]]
do
    local Players      = game:GetService("Players")
    local RS           = game:GetService("ReplicatedStorage")
    local VIM          = game:GetService("VirtualInputManager")
    local VU           = game:GetService("VirtualUser")
    local TweenService = game:GetService("TweenService")
    local HttpSvc      = game:GetService("HttpService")
    local TS           = game:GetService("TeleportService")
    local plr          = Players.LocalPlayer
    local F            = KT.flags
    local X            = {}
    KT.X = X

    ----------------------------------------------------------------
    -- NHAN VAT
    ----------------------------------------------------------------
    function X.root() return plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") end
    function X.hum() return plr.Character and plr.Character:FindFirstChildOfClass("Humanoid") end
    function X.alive()
        local h = X.hum()
        return h ~= nil and h.Health > 0
    end
    -- dang o gan vi tri pos trong r studs
    function X.near(pos, r)
        local root = X.root()
        return root ~= nil and (root.Position - pos).Magnitude <= r
    end

    ----------------------------------------------------------------
    -- CHE DO FAM (tao cong tac, tu tat cac che do khac, chay vong lap an toan)
    -- run(isOn): chay vong lap while isOn() do ... end
    ----------------------------------------------------------------
    function KT.Mode(t, text, flag, run, dd)
        KT.modes[#KT.modes + 1] = flag
        local gen = 0
        return KT.Toggle(t, text, flag, false, function(on)
            if on then
                for _, f in ipairs(KT.modes) do
                    if f ~= flag and KT.setters[f] then KT.setters[f](false, true) end
                end
                gen = gen + 1
                local mine = gen
                local function isOn() return F[flag] and gen == mine end
                task.spawn(function()
                    while isOn() do
                        local ok, err = pcall(run, isOn)
                        if ok then break end
                        KT.Warn("[Ktion] " .. flag .. ": " .. tostring(err))
                        KT.status("LOI: " .. tostring(err))
                        task.wait(1)
                    end
                    X.aimOn = false
                    if gen == mine and not KT.farming() then KT.StopTween() end
                end)
            else
                X.aimOn = false
                if not KT.farming() then KT.StopTween() end
            end
        end, dd)
    end

    -- chay fn moi khung hinh; loi trong fn chi bao ra, khong lam chet che do
    function X.each(isOn, fn, delay)
        local lastWarn = 0
        while isOn() do
            local ok, err = pcall(fn)
            if not ok then
                if tick() - lastWarn > 5 then
                    KT.Warn("[Ktion] " .. tostring(err))
                    lastWarn = tick()
                end
                KT.status("LOI: " .. tostring(err))
                task.wait(0.5)
            end
            task.wait(delay or 0)
        end
    end

    -- nhan trang thai hien dong chu "dang lam gi" tren dau tab
    -- (v4 moi: trang thai hien o thanh duoi cung cua menu, ham nay giu lai cho tuong thich)
    function X.statusLabel(tab)
        return {Text = ""}
    end

    ----------------------------------------------------------------
    -- TIM QUAI / BOSS (workspace.Enemies, va ReplicatedStorage = boss chua xuat hien)
    ----------------------------------------------------------------
    local function eachEnemy(fn)
        local en = workspace:FindFirstChild("Enemies")
        if en then
            for _, v in ipairs(en:GetChildren()) do fn(v) end
        end
        for _, v in ipairs(RS:GetChildren()) do fn(v) end
    end

    -- con gan nhat trong danh sach ten (con song)
    function X.enemy(names)
        local root = X.root()
        if not root then return nil end
        local set = {}
        for _, n in ipairs(names) do set[n] = true end
        local best, bd = nil, math.huge
        eachEnemy(function(v)
            if set[v.Name] then
                local hum = v:FindFirstChildOfClass("Humanoid")
                local hrp = v:FindFirstChild("HumanoidRootPart")
                if hum and hrp and hum.Health > 0 then
                    local d = (hrp.Position - root.Position).Magnitude
                    if d < bd then best, bd = v, d end
                end
            end
        end)
        return best
    end
    function X.exists(name) return X.enemy({name}) ~= nil end

    ----------------------------------------------------------------
    -- VU KHI / DO
    ----------------------------------------------------------------
    function X.tool(name)
        local c = plr.Character
        return (c and c:FindFirstChild(name)) or plr.Backpack:FindFirstChild(name)
    end
    function X.equip(name)
        local hum, t = X.hum(), plr.Backpack:FindFirstChild(name)
        if hum and t then hum:EquipTool(t) end
    end
    function X.hasTip(tip)
        local c = plr.Character
        for _, src in ipairs({plr.Backpack, c}) do
            if src then
                for _, t in ipairs(src:GetChildren()) do
                    if t:IsA("Tool") and t.ToolTip == tip then return true end
                end
            end
        end
        return false
    end
    function X.equipTip(tip)
        local hum, c = X.hum(), plr.Character
        if not hum then return end
        if c then
            for _, t in ipairs(c:GetChildren()) do
                if t:IsA("Tool") and t.ToolTip == tip then return end
            end
        end
        for _, t in ipairs(plr.Backpack:GetChildren()) do
            if t:IsA("Tool") and t.ToolTip == tip then
                hum:EquipTool(t)
                return
            end
        end
    end
    function X.equipFarm()
        if F.AutoEquip == false then return end
        X.equipTip(F.farmTool or "Melee")
    end

    -- luan phien cac loai vu khi de moi loai deu duoc xai ky nang
    local tips = {"Melee", "Blox Fruit", "Sword", "Gun"}
    local cyc = {i = 1, t = 0}
    function X.cycleEquip()
        if tick() - cyc.t > 2.5 then
            cyc.t = tick()
            for _ = 1, #tips do
                cyc.i = cyc.i % #tips + 1
                if X.hasTip(tips[cyc.i]) then break end
            end
        end
        X.equipTip(tips[cyc.i])
    end

    function X.haki()
        if F.AutoHaki and plr.Character and not plr.Character:FindFirstChild("HasBuso") then
            KT.Fire("Buso")
        end
    end

    -- danh thuong: neu DANH NHANH dang chay (RegisterAttack) thi khong can bam
    function X.click()
        KT.Click()
    end

    function X.key(k)
        local kc = Enum.KeyCode[k]
        if not kc then return end
        VIM:SendKeyEvent(true, kc, false, game)
        VIM:SendKeyEvent(false, kc, false, game)
    end
    -- bam cac phim ky nang theo cong tac <prefix>Z, <prefix>X, <prefix>C, <prefix>V, <prefix>F
    function X.skills(prefix)
        for _, k in ipairs({"Z", "X", "C", "V", "F"}) do
            if F[prefix .. k] then X.key(k) end
        end
    end

    ----------------------------------------------------------------
    -- AIM: doi huong ky nang (RemoteEvent nhan Vector3) ve muc tieu
    -- chi cai hook khi nguoi dung bat Aim lan dau
    ----------------------------------------------------------------
    X.aimPos, X.aimOn = nil, false
    local aimHooked = false
    function X.ensureAimHook()
        if aimHooked then return true end
        if not (hookmetamethod and getnamecallmethod) then return false end
        local old
        local function handler(self, ...)
            if X.aimOn and X.aimPos and getnamecallmethod() == "FireServer" and self.Name == "RemoteEvent" then
                local a = {...}
                if typeof(a[1]) == "Vector3" then
                    a[1] = X.aimPos
                    return old(self, table.unpack(a, 1, select("#", ...)))
                end
            end
            return old(self, ...)
        end
        local ok = pcall(function()
            old = hookmetamethod(game, "__namecall", newcclosure and newcclosure(handler) or handler)
        end)
        aimHooked = ok
        return ok
    end
    function X.aim(part, enabled)
        if enabled and part and X.ensureAimHook() then
            X.aimPos, X.aimOn = part.Position, true
        end
    end

    ----------------------------------------------------------------
    -- DI CHUYEN
    ----------------------------------------------------------------
    function X.above(cf, h)
        if h then return cf * CFrame.new(0, h, 0) end
        return cf * KT.FarmOffset()
    end

    -- bay lan luot qua cac diem cho den khi done() hoac het che do
    function X.sweep(points, done, isOn)
        for _, cf in ipairs(points) do
            local t0 = tick()
            local root
            repeat
                task.wait()
                if done() or not isOn() then return end
                KT.topos(cf)
                root = X.root()
            until not root or (root.Position - cf.Position).Magnitude < 10 or tick() - t0 > 10
        end
    end

    -- gom quai cung ten (hoac all = moi quai) ve cho muc tieu
    function X.bring(target, all)
        if not F.Bring then return end
        local tpart = target and target:FindFirstChild("HumanoidRootPart")
        local en = workspace:FindFirstChild("Enemies")
        if not tpart or not en then return end
        local range = F.bringRange or 275
        for _, v in ipairs(en:GetChildren()) do
            if v ~= target and (all or v.Name == target.Name) then
                local hum = v:FindFirstChildOfClass("Humanoid")
                local hrp = v:FindFirstChild("HumanoidRootPart")
                if hum and hrp and hum.Health > 0 then
                    local m = (hrp.Position - tpart.Position).Magnitude
                    if m < range and m >= 1 then
                        hrp.CFrame = tpart.CFrame
                        hrp.CanCollide = false
                        hum.WalkSpeed = 0
                        hum:ChangeState(14)
                        local an = hum:FindFirstChild("Animator")
                        if an then an:Destroy() end
                        if v:FindFirstChild("Head") then v.Head.CanCollide = false end
                        pcall(sethiddenproperty, plr, "SimulationRadius", math.huge)
                    end
                end
            end
        end
    end

    -- tan cong 1 muc tieu: bay len tren dau, cam vu khi, bat haki, danh.
    -- bringAll = nil: khong gom quai; false: gom cung ten; true: gom tat ca
    function X.engage(enemy, bringAll)
        local hrp = enemy and enemy:FindFirstChild("HumanoidRootPart")
        if not hrp then return false end
        KT.topos(X.above(hrp.CFrame))
        X.equipFarm()
        X.haki()
        X.click()
        if bringAll ~= nil then X.bring(enemy, bringAll) end
        return true
    end

    -- diet het quai trong tam (dung cho Raid / thu thach Human, Ghoul)
    function X.killAura(radius)
        local root, en = X.root(), workspace:FindFirstChild("Enemies")
        if not root or not en then return end
        for _, v in ipairs(en:GetChildren()) do
            local hum = v:FindFirstChildOfClass("Humanoid")
            local hrp = v:FindFirstChild("HumanoidRootPart")
            if hum and hum.Health > 0 and hrp and (hrp.Position - root.Position).Magnitude < (radius or 1500) then
                hum.Health = 0
                hrp.CanCollide = false
                pcall(sethiddenproperty, plr, "SimulationRadius", math.huge)
            end
        end
    end

    ----------------------------------------------------------------
    -- QUEST (doc chu tren giao dien Main.Quest)
    ----------------------------------------------------------------
    local function questGui()
        local pg = plr:FindFirstChild("PlayerGui")
        local main = pg and pg:FindFirstChild("Main")
        return main and main:FindFirstChild("Quest")
    end
    function X.questVisible()
        local q = questGui()
        return q ~= nil and q.Visible
    end
    function X.questTitle()
        local q = questGui()
        if not (q and q.Visible) then return "" end
        local ok, t = pcall(function() return q.Container.QuestTitle.Title.Text end)
        if not ok or type(t) ~= "string" then return "" end
        return (t:gsub("<[^>]+>", ""))
    end
    -- quest dang nhan co chua ten nay khong
    function X.questHas(name)
        local a = (X.questTitle():gsub("-", "")):lower()
        local b = (name:gsub("-", "")):lower()
        return a:find(b, 1, true) ~= nil
    end
    -- toi NPC roi nhan quest; tra ve true khi da gui lenh nhan
    function X.startQuest(name, num, cf)
        if X.near(cf.Position, 3) then
            KT.Fire("StartQuest", name, num)
            task.wait(0.5)
            return true
        end
        KT.topos(cf)
        return false
    end

    ----------------------------------------------------------------
    -- THUYEN
    ----------------------------------------------------------------
    X.boatDealer = Vector3.new(-6123, 16, -2247)

    function X.myBoat()
        local boats = workspace:FindFirstChild("Boats")
        if not boats then return nil end
        for _, b in ipairs(boats:GetChildren()) do
            local owner = b:FindFirstChild("Owner")
            local hv = b:FindFirstChild("Humanoid")
            if owner and owner.Value and owner.Value.Name == plr.Name and hv and hv.Value > 0 then
                return b
            end
        end
        return nil
    end

    -- giu thuyen dung yen + xuyen vat the (moi 0.5 giay)
    local lastPrep = 0
    function X.boatPrep(boat)
        if not boat or tick() - lastPrep < 0.5 then return end
        lastPrep = tick()
        local pp = boat.PrimaryPart
        if pp and not pp:FindFirstChild("KtBV") then
            local bv = Instance.new("BodyVelocity")
            bv.Name = "KtBV"
            bv.Velocity = Vector3.new(0, 0, 0)
            bv.MaxForce = Vector3.new(1e6, 1e6, 1e6)
            bv.Parent = pp
        end
        for _, p in ipairs(boat:GetDescendants()) do
            if p:IsA("BasePart") and p.Name ~= "VehicleSeat" then p.CanCollide = false end
        end
    end

    local boatTween, boatGoal
    function X.boatTp(boat, cf, speed)
        local pp = boat and boat.PrimaryPart
        if not pp then return end
        local goal = CFrame.new(cf.Position) * (pp.CFrame - pp.CFrame.Position)
        if boatTween and boatGoal and boatTween.PlaybackState == Enum.PlaybackState.Playing
            and (boatGoal - goal.Position).Magnitude < 5 then
            return
        end
        if boatTween then boatTween:Cancel() end
        local d = (pp.Position - goal.Position).Magnitude
        boatGoal = goal.Position
        boatTween = TweenService:Create(pp,
            TweenInfo.new(math.max(d / (speed or F.SeaBoatSpd or 250), 0.05), Enum.EasingStyle.Linear),
            {CFrame = goal})
        boatTween:Play()
    end
    function X.boatStop()
        if boatTween then boatTween:Cancel() end
        boatTween, boatGoal = nil, nil
    end

    -- ngoi len ghe lai thuyen; true khi da ngoi
    function X.seated(boat)
        local hum = X.hum()
        local seat = boat and boat:FindFirstChild("VehicleSeat")
        if not (hum and seat) then return false end
        if hum.SeatPart == seat then return true end
        KT.topos(seat.CFrame)
        return false
    end

    -- mua thuyen o NPC (bay toi roi mua); true khi da gui lenh mua
    function X.buyBoat()
        if X.near(X.boatDealer, 5) then
            KT.Fire("BuyBoat", "Guardian")
            task.wait(1)
            return true
        end
        KT.topos(CFrame.new(X.boatDealer))
        return false
    end

    ----------------------------------------------------------------
    -- DOI SERVER
    ----------------------------------------------------------------
    function X.hop()
        local cursor
        for _ = 1, 5 do
            local url = "https://games.roblox.com/v1/games/" .. game.PlaceId
                .. "/servers/Public?sortOrder=Asc&limit=100" .. (cursor and ("&cursor=" .. cursor) or "")
            local ok, body = pcall(function() return game:HttpGet(url) end)
            if not ok then
                KT.Notify("Khong lay duoc danh sach server")
                return
            end
            local data = HttpSvc:JSONDecode(body)
            for _, s in ipairs(data.data or {}) do
                if s.playing < s.maxPlayers and s.id ~= game.JobId then
                    KT.Notify("Dang sang server khac...")
                    TS:TeleportToPlaceInstance(game.PlaceId, s.id, plr)
                    task.wait(5)
                    return
                end
            end
            cursor = data.nextPageCursor
            if not cursor then break end
        end
        KT.Notify("Khong tim thay server con cho")
    end
end
print("[Ktion] Phan 5 OK - nen tang mo rong")

--[[ KTION HUB v4 | PHAN 6 - SEA (Kitsune, Sea Beast, su kien bien) + MIRAGE / RACE V4
     Chi co o Sea 3. Nguon: Redz Hub (Kitsune, Sea), Banana Hub (Mirage, Temple of Time), Vxeze (bat V4) ]]
do
    local plr = game:GetService("Players").LocalPlayer
    local RS  = game:GetService("ReplicatedStorage")
    local VIM = game:GetService("VirtualInputManager")
    local X   = KT.X
    local F   = KT.flags

    if KT.Sea == 3 then
        ----------------------------------------------------------------
        -- TAB SEA
        ----------------------------------------------------------------
        local tSea = KT.Tab("SEA")
        local tSeaC = KT.Tab("COMBO SEA")
        X.statusLabel(tSea)

        KT.Section(tSea, "Kitsune")
        local kiLbl = KT.Label(tSea, "Kitsune Island: chua xuat hien")
        task.spawn(function()
            while task.wait(1) do
                pcall(function()
                    local map = workspace:FindFirstChild("Map")
                    local ki = map and map:FindFirstChild("KitsuneIsland")
                    local root = X.root()
                    if ki and root then
                        kiLbl.Text = "Kitsune Island: DA XUAT HIEN | cach "
                            .. math.floor((root.Position - ki:GetPivot().Position).Magnitude / 3) .. "m"
                    else
                        kiLbl.Text = "Kitsune Island: chua xuat hien"
                    end
                end)
            end
        end)

        local kRoute = {
            CFrame.new(-42000, 21, 500), CFrame.new(-50000, 21, 500),
            CFrame.new(-50000, 21, 2000), CFrame.new(-42000, 21, -1000),
        }
        local function nearestEmber()
            local root = X.root()
            if not root then return nil end
            local best, bd = nil, math.huge
            for _, f in ipairs(workspace:GetChildren()) do
                if f.Name == "EmberTemplate" and f:FindFirstChild("Part") then
                    local d = (f.Part.Position - root.Position).Magnitude
                    if d < bd then best, bd = f.Part, d end
                end
            end
            return best
        end
        KT.Mode(tSea, "Auto Kitsune", "AutoKitsune", function(on)
            local wp = 1
            X.each(on, function()
                local boat = X.myBoat()
                X.boatPrep(boat)
                local map = workspace:FindFirstChild("Map")
                local ki = map and map:FindFirstChild("KitsuneIsland")
                local hum = X.hum()
                if ki then
                    X.boatStop()
                    if hum and hum.Sit then hum.Sit = false end
                    local ember = nearestEmber()
                    if ember then
                        KT.status("lum Azure Ember")
                        KT.topos(ember.CFrame)
                    else
                        local stone = ki:FindFirstChild("ShrineDialogPart")
                        KT.status("bay toi dao Kitsune")
                        KT.topos(stone and stone.CFrame or ki:GetPivot())
                    end
                elseif not boat then
                    KT.status("mua thuyen")
                    X.buyBoat()
                elseif X.seated(boat) then
                    local goal = kRoute[wp]
                    KT.status("lai thuyen di tim Kitsune (diem " .. wp .. "/4)")
                    X.boatTp(boat, goal)
                    if boat.PrimaryPart and (boat.PrimaryPart.Position - goal.Position).Magnitude < 25 then
                        wp = wp % #kRoute + 1
                    end
                else
                    KT.status("len thuyen")
                end
            end)
            X.boatStop()
        end)

        KT.Toggle(tSea, "Doi Azure Ember", "TradeEmber", false, function(on)
            if not on then return end
            task.spawn(function()
                local ok, remote = pcall(function()
                    return RS:WaitForChild("Modules", 10):WaitForChild("Net", 10):WaitForChild("RF/KitsuneStatuePray", 10)
                end)
                if not ok or not remote then
                    KT.Notify("Khong thay RF/KitsuneStatuePray")
                    return
                end
                while F.TradeEmber do
                    pcall(function() remote:InvokeServer() end)
                    task.wait(1)
                end
            end)
        end)

        ----------------------------------------------------------------
        -- FAM SEA: ca map, Sea Beast, thuyen dich
        ----------------------------------------------------------------
        KT.Section(tSea, "Sea Beast")

        local seaLevels = {
            ["1"] = -22000, ["2"] = -26000, ["3"] = -30000,
            ["4"] = -34000, ["5"] = -38000, ["6"] = -42700, ["inf"] = -100000000,
        }

        -- quai bien (nam trong workspace.Enemies), tinh khoang cach tu thuyen
        local function seaEnemy(name)
            return function(boat)
                local pp = boat and boat.PrimaryPart
                local en = workspace:FindFirstChild("Enemies")
                if not (pp and en) then return nil end
                local best, bd = nil, 2500
                for _, v in ipairs(en:GetChildren()) do
                    if v.Name == name then
                        local hum = v:FindFirstChildOfClass("Humanoid")
                        local hrp = v:FindFirstChild("HumanoidRootPart")
                        if hum and hum.Health > 0 and hrp then
                            local d = (hrp.Position - pp.Position).Magnitude
                            if d < bd then best, bd = v, d end
                        end
                    end
                end
                return best
            end
        end
        -- thuyen dich: co gia tri Health, khong co Humanoid thuong
        local function seaBoat(name)
            return function(boat)
                local pp = boat and boat.PrimaryPart
                local en = workspace:FindFirstChild("Enemies")
                if not (pp and en) then return nil end
                local best, bd = nil, 2500
                for _, v in ipairs(en:GetChildren()) do
                    local hv = v:FindFirstChild("Health")
                    if v.Name == name and hv and hv.Value > 0 and v.PrimaryPart then
                        local d = (v.PrimaryPart.Position - pp.Position).Magnitude
                        if d < bd then best, bd = v, d end
                    end
                end
                return best
            end
        end
        -- Sea Beast nam trong workspace.SeaBeasts
        local function seaBeast(boat)
            local pp = boat and boat.PrimaryPart
            local folder = workspace:FindFirstChild("SeaBeasts")
            if not (pp and folder) then return nil end
            local best, bd = nil, 2500
            for _, v in ipairs(folder:GetChildren()) do
                local hrp = v:FindFirstChild("HumanoidRootPart") or v.PrimaryPart
                local hum = v:FindFirstChildOfClass("Humanoid")
                local hv = v:FindFirstChild("Health")
                local alive = true
                if hum then alive = hum.Health > 0 elseif hv then alive = hv.Value > 0 end
                if hrp and alive then
                    local d = (hrp.Position - pp.Position).Magnitude
                    if d < bd then best, bd = v, d end
                end
            end
            return best
        end

        -- thu tu uu tien: Terrorshark, Sea Beast, Piranha, Fish Crew, Shark, 3 loai thuyen dich
        local plans = {
            {flag = "SeaTerror",   kind = "fish",  find = seaEnemy("Terrorshark"),       off = CFrame.new(0, 40, 50), die = true},
            {flag = "SeaBeast",    kind = "beast", find = seaBeast},
            {flag = "SeaPiranha",  kind = "fish",  find = seaEnemy("Piranha"),           bring = true},
            {flag = "SeaCrew",     kind = "fish",  find = seaEnemy("Fish Crew"),  bring = true},
            {flag = "SeaShark",    kind = "fish",  find = seaEnemy("Shark"),             die = true},
            {flag = "SeaGrand",    kind = "boat",  find = seaBoat("PirateGrandBrigade")},
            {flag = "SeaBrigade",  kind = "boat",  find = seaBoat("PirateBrigade")},
            {flag = "SeaFishBoat", kind = "boat",  find = seaBoat("FishBoat")},
        }

        local inPanic = false
        KT.Mode(tSea, "Auto Sea Beast", "AutoSea", function(on)
            local wp = 1
            -- tron len cao khi mau thap
            task.spawn(function()
                while on() do
                    task.wait()
                    local hum = X.hum()
                    local lim = F.SeaPanicHp or 25
                    if F.SeaPanic and hum and hum.Health > 0 and hum.Health < hum.MaxHealth * lim / 100 then
                        inPanic = true
                        local t0 = tick()
                        repeat
                            task.wait()
                            hum = X.hum()
                            local boat = X.myBoat()
                            if boat and boat.PrimaryPart and X.seated(boat) then
                                KT.status("PANIC: tron len cao tren thuyen")
                                local pp = boat.PrimaryPart
                                if pp.Position.Y < 300 then
                                    pp.CFrame = pp.CFrame + Vector3.new(0, math.min(15, 300 - pp.Position.Y), 0)
                                end
                            end
                        until not on() or not F.SeaPanic or not hum or not X.myBoat()
                            or hum.Health > hum.MaxHealth * math.min(lim + 25, 90) / 100
                            or tick() - t0 > 60
                        inPanic = false
                    end
                end
            end)

            X.each(on, function()
                local boat = X.myBoat()
                X.boatPrep(boat)
                if inPanic and boat then return end
                if not boat then
                    KT.status("mua thuyen")
                    X.buyBoat()
                    return
                end

                local plan, target
                for _, p in ipairs(plans) do
                    if F[p.flag] then
                        target = p.find(boat)
                        if target then plan = p break end
                    end
                end

                if not plan then
                    -- khong co muc tieu: lai thuyen di vong tim ca / thuyen dich
                    if X.seated(boat) then
                        local d = seaLevels[F.SeaLevel or "6"] or -42700
                        local ways = {
                            CFrame.new(d, 21, 500), CFrame.new(d - 3000, 21, 500),
                            CFrame.new(d - 3000, 21, 2000), CFrame.new(d, 21, -1000),
                        }
                        KT.status("lai thuyen tim muc tieu (diem " .. wp .. "/4)")
                        X.boatTp(boat, ways[wp])
                        if boat.PrimaryPart and (boat.PrimaryPart.Position - ways[wp].Position).Magnitude < 50 then
                            wp = wp % 4 + 1
                        end
                    else
                        KT.status("len thuyen")
                    end
                    return
                end

                X.boatStop()
                local hum = X.hum()
                if hum then hum.Sit = false end
                local part = target:FindFirstChild("HumanoidRootPart") or target.PrimaryPart
                if not part then return end

                if plan.kind == "fish" then
                    KT.status("danh " .. target.Name)
                    KT.topos(part.CFrame * (plan.off or CFrame.new(0, F.height or 35, 0)))
                    X.equipFarm()
                    X.haki()
                    X.click()
                    if plan.bring then X.bring(target) end
                    local th = target:FindFirstChildOfClass("Humanoid")
                    if plan.die and th and th.Health <= 0 then target:Destroy() end
                elseif plan.kind == "beast" then
                    KT.status("danh Sea Beast: " .. target.Name)
                    KT.topos(part.CFrame * CFrame.new(0, 40, 50))
                    X.cycleEquip()
                    X.haki()
                    X.click()
                    X.aim(part, F.SeaAim)
                    X.skills("Sea")
                else
                    KT.status("pha thuyen dich: " .. target.Name)
                    KT.topos(part.CFrame * CFrame.new(0, F.height or 35, 0))
                    X.cycleEquip()
                    X.haki()
                    local root = X.root()
                    if root and (root.Position - part.Position).Magnitude < 60 then
                        X.aim(part, F.SeaAim)
                        X.skills("Sea")
                    end
                    local hv = target:FindFirstChild("Humanoid")
                    if hv and hv.Value <= 0 then target:Destroy() end
                end
            end)
            X.boatStop()
        end)

        KT.Button(tSea, "Xoa thuyen cu", function()
            local boats = workspace:FindFirstChild("Boats")
            if not boats then return end
            for _, b in ipairs(boats:GetChildren()) do
                local owner = b:FindFirstChild("Owner")
                if owner and owner.Value and owner.Value.Name == plr.Name then b:Destroy() end
            end
        end)

        KT.Section(tSea, "Muc tieu Sea Beast")
        KT.Toggle(tSea, "Terrorshark", "SeaTerror", true)
        KT.Toggle(tSea, "Sea Beast", "SeaBeast", true)
        KT.Toggle(tSea, "Piranha", "SeaPiranha", true)
        KT.Toggle(tSea, "Fish Crew", "SeaCrew", true)
        KT.Toggle(tSea, "Shark", "SeaShark", true)
        KT.Toggle(tSea, "Pirate Brigade", "SeaBrigade", true)
        KT.Toggle(tSea, "Grand Brigade", "SeaGrand", true)
        KT.Toggle(tSea, "Fish Boat", "SeaFishBoat", true)

        KT.Section(tSeaC, "Combo Sea Beast / thuyen")
        KT.Toggle(tSeaC, "Aim ky nang", "SeaAim", true)
        KT.Toggle(tSeaC, "Skill Z", "SeaZ", true)
        KT.Toggle(tSeaC, "Skill X", "SeaX", true)
        KT.Toggle(tSeaC, "Skill C", "SeaC", true)
        KT.Toggle(tSeaC, "Skill V", "SeaV", true)
        KT.Toggle(tSeaC, "Skill F", "SeaF", false)

        KT.Section(tSea, "Cai dat Sea")
        KT.Toggle(tSea, "Panic (mau thap)", "SeaPanic", true)
        KT.Stepper(tSea, "Mau panic (%)", "SeaPanicHp", 20, 70, 5, 25)
        KT.Dropdown(tSea, "Sea level", "SeaLevel", {"1", "2", "3", "4", "5", "6", "inf"}, "6")
        KT.Stepper(tSea, "Toc do thuyen", "SeaBoatSpd", 100, 300, 10, 250)

        KT.Section(tSea, "NPC Sea Event")
        KT.Button(tSea, "Toi Shark Hunter", function() KT.TweenTo(CFrame.new(-16526, 108, 752)) end)
        KT.Button(tSea, "Toi Beast Hunter", function() KT.TweenTo(CFrame.new(-16281, 73, 263)) end)
        KT.Button(tSea, "Toi Spy", function() KT.TweenTo(CFrame.new(-16471, 528, 539)) end)
        KT.Button(tSea, "Dung bay", function() KT.CancelTween() end)

        ----------------------------------------------------------------
        -- TAB MIRAGE / RACE V4
        ----------------------------------------------------------------
        local tMir = KT.Tab("MIRAGE")
        X.statusLabel(tMir)
        KT.Section(tMir, "Mirage Island")
        local mirLbl = KT.Label(tMir, "Mirage: ... | Trang: ...")

        local moonMap = {
            ["http://www.roblox.com/asset/?id=9709149431"] = "100%",
            ["http://www.roblox.com/asset/?id=9709149052"] = "75%",
            ["http://www.roblox.com/asset/?id=9709143733"] = "50%",
            ["http://www.roblox.com/asset/?id=9709150401"] = "25%",
            ["http://www.roblox.com/asset/?id=9709149680"] = "15%",
        }
        local function mystic()
            local m = workspace:FindFirstChild("Map")
            return m and m:FindFirstChild("MysticIsland")
        end
        task.spawn(function()
            while task.wait(1) do
                pcall(function()
                    local sky = game:GetService("Lighting"):FindFirstChild("Sky")
                    local moon = sky and moonMap[sky.MoonTextureId] or "0%"
                    mirLbl.Text = "Mirage: " .. (mystic() and "DA XUAT HIEN" or "chua co") .. " | Trang: " .. moon
                end)
            end
        end)

        -- lai thuyen thang ve phia truoc (giu phim W) cho den khi thay Mirage
        KT.Mode(tMir, "Auto tim Mirage", "AutoMirage", function(on)
            local wDown = false
            X.each(on, function()
                if mystic() then
                    KT.Notify("Da thay Mirage Island!")
                    KT.status("da thay Mirage Island")
                    KT.setters.AutoMirage(false, true)
                    return
                end
                local boat = X.myBoat()
                X.boatPrep(boat)
                if not boat then
                    KT.noHold = false
                    KT.status("mua thuyen")
                    X.buyBoat()
                    return
                end
                if not X.seated(boat) then
                    KT.noHold = false
                    KT.status("len thuyen")
                    return
                end
                KT.noHold = true -- de thuyen tu chay bang vat ly, khong bi giu lai
                local seat = boat:FindFirstChild("VehicleSeat")
                if seat then seat.MaxSpeed = F.MirageSpeed or 350 end
                KT.status("dang lai thuyen tim Mirage...")
                VIM:SendKeyEvent(true, Enum.KeyCode.W, false, game)
                wDown = true
            end)
            KT.noHold = false
            if wDown then VIM:SendKeyEvent(false, Enum.KeyCode.W, false, game) end
        end)
        KT.Stepper(tMir, "Toc do thuyen (W)", "MirageSpeed", 100, 350, 10, 350)

        KT.Button(tMir, "Bay toi Mirage", function()
            local m = mystic()
            if not m then KT.Notify("Chua thay Mirage Island") return end
            KT.TweenTo(m:GetPivot() + Vector3.new(0, 150, 0))
        end)
        KT.Button(tMir, "Nui cao nhat", function()
            local m = mystic()
            if not m then KT.Notify("Chua thay Mirage Island") return end
            local best
            for _, p in ipairs(m:GetDescendants()) do
                if p:IsA("MeshPart") then
                    if p.MeshId == "rbxassetid://83190276951914" then best = p break end
                    if not best or p.Position.Y > best.Position.Y then best = p end
                end
            end
            if best then KT.TweenTo(best.CFrame * CFrame.new(0, 211.88, 0)) end
        end)
        KT.Button(tMir, "Bay toi Gear", function()
            local m = mystic()
            if not m then KT.Notify("Chua thay Mirage Island") return end
            for _, p in ipairs(m:GetChildren()) do
                if p:IsA("MeshPart") and p.Material == Enum.Material.Neon then
                    KT.TweenTo(p.CFrame)
                    return
                end
            end
            KT.Notify("Khong thay Gear tren dao")
        end)
        KT.Mode(tMir, "NPC Fruit Dealer", "TpDealer", function(on)
            X.each(on, function()
                local npcs = RS:FindFirstChild("NPCs")
                local d = npcs and npcs:FindFirstChild("Advanced Fruit Dealer")
                if d and d:IsA("Model") and d.PrimaryPart then
                    KT.status("bay toi Advanced Fruit Dealer")
                    KT.topos(CFrame.new(d.PrimaryPart.Position))
                else
                    KT.status("chua thay Advanced Fruit Dealer")
                    task.wait(1)
                end
            end)
        end)
        KT.Toggle(tMir, "Nhin trang", "LookMoon", false, function(on)
            if not on then return end
            task.spawn(function()
                while F.LookMoon do
                    pcall(function()
                        local cam = workspace.CurrentCamera
                        local dir = game:GetService("Lighting"):GetMoonDirection()
                        cam.CFrame = CFrame.lookAt(cam.CFrame.Position, cam.CFrame.Position + dir * 100)
                    end)
                    task.wait()
                end
            end)
        end)

        KT.Section(tMir, "Race V4")
        local TEMPLE = Vector3.new(28286.35546875, 14895.3017578125, 102.62469482421875)
        local function enterTemple()
            KT.Fire("requestEntrance", TEMPLE)
            task.wait(1)
        end
        KT.Button(tMir, "Vao Temple", enterTemple)
        KT.Button(tMir, "Keo can gat", function()
            enterTemple()
            KT.TweenTo(CFrame.new(28575.18, 14936.63, 72.32))
        end)
        KT.Button(tMir, "Kiem tra cua", function()
            local r = KT.Fire("CheckTempleDoor")
            KT.Notify("Cua Temple: " .. (r and "DA MO" or "CHUA MO"))
        end)
        KT.Button(tMir, "NPC mua Gear", function()
            enterTemple()
            KT.TweenTo(CFrame.new(28981.55, 14888.43, -120.25))
        end)
        KT.Button(tMir, "Mua Gear", function()
            KT.Fire("UpgradeRace", "Buy")
            KT.Notify("Da gui lenh mua Gear")
        end)
        local raceDoors = {
            Human   = CFrame.new(29221.82, 14890.98, -205.99),
            Skypiea = CFrame.new(28960.16, 14919.62, 235.04),
            Fishman = CFrame.new(28231.18, 14890.98, -211.64),
            Cyborg  = CFrame.new(28502.68, 14895.98, -423.73),
            Ghoul   = CFrame.new(28674.24, 14890.68, 445.43),
            Mink    = CFrame.new(29012.34, 14890.98, -380.15),
        }
        KT.Button(tMir, "Cua chung toc", function()
            local door = raceDoors[tostring(plr.Data.Race.Value)]
            if not door then KT.Notify("Khong nhan ra chung toc") return end
            enterTemple()
            KT.TweenTo(door)
        end)
        KT.Toggle(tMir, "Auto V3", "AutoV3", false, function(on)
            if not on then return end
            task.spawn(function()
                while F.AutoV3 do
                    pcall(function() RS.Remotes.CommE:FireServer("ActivateAbility") end)
                    task.wait(0.5)
                end
            end)
        end)
        KT.Toggle(tMir, "Auto V4 (Y)", "AutoV4", false, function(on)
            if not on then return end
            task.spawn(function()
                while F.AutoV4 do
                    pcall(function()
                        local c = plr.Character
                        local en = c and c:FindFirstChild("RaceEnergy")
                        local tr = c and c:FindFirstChild("RaceTransformed")
                        if en and tr and en.Value >= 1 and not tr.Value then X.key("Y") end
                    end)
                    task.wait(0.5)
                end
            end)
        end)

        -- thu thach theo chung toc
        local skyParts, starts, scanAt = nil, {}, 0
        KT.Mode(tMir, "Auto Trial", "AutoTrial", function(on)
            X.each(on, function()
                local race = tostring(plr.Data.Race.Value)
                if race == "Cyborg" then
                    KT.status("trial Cyborg: bay toi dich")
                    KT.topos(CFrame.new(28654, 14898.78, -30))
                elseif race == "Human" or race == "Ghoul" then
                    KT.status("trial " .. race .. ": diet quai")
                    X.killAura(1500)
                elseif race == "Mink" then
                    KT.status("trial Mink: bay toi diem xuat phat")
                    if tick() - scanAt > 3 then
                        scanAt, starts = tick(), {}
                        for _, p in ipairs(workspace:GetDescendants()) do
                            if p.Name == "StartPoint" and p:IsA("BasePart") then starts[#starts + 1] = p end
                        end
                    end
                    local p = starts[#starts]
                    if p then KT.topos(p.CFrame * CFrame.new(0, 10, 0)) end
                elseif race == "Skypiea" then
                    KT.status("trial Skypiea: bay toi dich")
                    local ok, parts = pcall(function() return workspace.Map.SkyTrial.Model:GetDescendants() end)
                    if ok then
                        for _, p in ipairs(parts) do
                            if p.Name == "snowisland_Cylinder.081" then KT.topos(p.CFrame) end
                        end
                    end
                elseif race == "Fishman" then
                    local folder = workspace:FindFirstChild("SeaBeasts")
                    local beast = folder and folder:FindFirstChild("SeaBeast1")
                    local hrp = beast and beast:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        KT.status("trial Fishman: danh Sea Beast")
                        KT.topos(hrp.CFrame * CFrame.new(0, 40, 50))
                        X.cycleEquip()
                        X.haki()
                        X.aim(hrp, true)
                        X.key("Z") X.key("X") X.key("C")
                        task.wait(0.2)
                    else
                        KT.status("trial Fishman: chua thay Sea Beast")
                    end
                else
                    KT.status("chung toc " .. race .. ": chua ho tro trial")
                    task.wait(1)
                end
            end)
        end)
    end
end
print("[Ktion] Phan 6 OK - SEA / MIRAGE")

--[[ KTION HUB v4 | PHAN 7 - BOSS, RAID, MASTERY
     Nguon: Redz Hub (danh sach boss + quest boss, raid, fam mastery) ]]
do
    local plr = game:GetService("Players").LocalPlayer
    local RS  = game:GetService("ReplicatedStorage")
    local X   = KT.X
    local F   = KT.flags

    ----------------------------------------------------------------
    -- TAB BOSS
    ----------------------------------------------------------------
    -- q = boss co quest (nhan quest roi moi danh); cf = cho NPC quest hoac noi boss xuat hien
    local function bq(cf, quest, n) return {q = true, cf = cf, quest = quest, n = n} end
    local function bp(cf) return {q = false, cf = cf} end
    local bossInfo = {
        -- Sea 1
        ["The Gorilla King"] = bq(CFrame.new(-1128, 6, -451), "JungleQuest"),
        ["Bobby"]            = bq(CFrame.new(-1131, 14, 4080), "BuggyQuest1"),
        ["Yeti"]             = bq(CFrame.new(1185, 106, -1518), "SnowQuest"),
        ["Vice Admiral"]     = bq(CFrame.new(-4807, 21, 4360), "MarineQuest2", 2),
        ["Swan"]             = bq(CFrame.new(5230, 4, 749), "ImpelQuest"),
        ["Chief Warden"]     = bq(CFrame.new(5230, 4, 749), "ImpelQuest", 2),
        ["Warden"]           = bq(CFrame.new(5230, 4, 749), "ImpelQuest", 1),
        ["Magma Admiral"]    = bq(CFrame.new(-5694, 18, 8735), "MagmaQuest"),
        ["Fishman Lord"]     = bq(CFrame.new(61350, 31, 1095), "FishmanQuest"),
        ["Wysper"]           = bq(CFrame.new(-7927, 5551, -637), "SkyExp1Quest"),
        ["Thunder God"]      = bq(CFrame.new(-7751, 5607, -2315), "SkyExp2Quest"),
        ["Cyborg"]           = bq(CFrame.new(6138, 10, 3939), "FountainQuest"),
        ["Saber Expert"]     = bp(CFrame.new(-1461, 30, -51)),
        ["The Saw"]          = bp(CFrame.new(-690, 15, 1583)),
        ["Greybeard"]        = bp(CFrame.new(-4807, 21, 4360)),
        -- Sea 2
        ["Diamond"]              = bq(CFrame.new(-1569, 199, -31), "Area1Quest"),
        ["Jeremy"]               = bq(CFrame.new(2316, 449, 787), "Area2Quest"),
        ["Fajita"]               = bq(CFrame.new(-2086, 73, -4208), "MarineQuest3"),
        ["Smoke Admiral"]        = bq(CFrame.new(-5078, 24, -5352), "IceSideQuest"),
        ["Awakened Ice Admiral"] = bq(CFrame.new(6473, 297, -6944), "FrostQuest"),
        ["Tide Keeper"]          = bq(CFrame.new(-3711, 77, -11469), "ForgottenQuest"),
        ["Don Swan"]             = bp(CFrame.new(2289, 15, 808)),
        ["Cursed Captain"]       = bp(CFrame.new(912, 186, 33591)),
        ["Darkbeard"]            = bp(CFrame.new(3695, 13, -3599)),
        ["Order"]                = bp(CFrame.new(-6300, 16, -4997)),
        -- Sea 3
        ["Longma"]               = bp(CFrame.new(-10218, 333, -9444)),
        ["Stone"]                = bq(CFrame.new(-1049, 40, 6791), "PiratePortQuest"),
        ["Beautiful Pirate"]     = bq(CFrame.new(5241, 23, 129), "DeepForestIsland2"),
        ["Island Empress"]       = bq(CFrame.new(5730, 602, 199), "AmazonQuest2"),
        ["Kilo Admiral"]         = bq(CFrame.new(2889, 424, -7233), "MarineTreeIsland"),
        ["Captain Elephant"]     = bq(CFrame.new(-13393, 319, -8423), "DeepForestIsland"),
        ["Cake Queen"]           = bq(CFrame.new(-710, 382, -11150), "IceCreamIslandQuest"),
        ["Dough King"]           = bp(CFrame.new(-2103, 70, -12165)),
        ["Cake Prince"]          = bp(CFrame.new(-2103, 70, -12165)),
        ["rip_indra True Form"]  = bp(CFrame.new(-5333, 424, -2673)),
        ["Soul Reaper"]          = bp(CFrame.new(-9529, 316, 6712)),
    }
    local bossLists = {
        [1] = {"Greybeard", "The Saw", "Saber Expert", "The Gorilla King", "Bobby", "Yeti", "Vice Admiral",
               "Warden", "Chief Warden", "Swan", "Magma Admiral", "Fishman Lord", "Wysper", "Thunder God", "Cyborg"},
        [2] = {"Darkbeard", "Cursed Captain", "Order", "Don Swan", "Diamond", "Jeremy", "Fajita",
               "Smoke Admiral", "Awakened Ice Admiral", "Tide Keeper"},
        [3] = {"Dough King", "Cake Prince", "rip_indra True Form", "Soul Reaper", "Stone", "Island Empress",
               "Kilo Admiral", "Captain Elephant", "Beautiful Pirate", "Cake Queen", "Longma"},
    }
    local list = bossLists[KT.Sea] or bossLists[1]

    local lastAbandon = 0
    -- danh 1 boss: nhan quest (neu co) -> danh; chua xuat hien thi cho o cho boss
    local function fightBoss(name)
        local info = bossInfo[name]
        local boss = X.enemy({name})
        if not boss then
            if info then
                KT.status("cho " .. name .. " xuat hien")
                KT.topos(info.cf)
            end
            return false
        end
        if X.questVisible() and not X.questHas(name) and tick() - lastAbandon > 3 then
            lastAbandon = tick()
            KT.Fire("AbandonQuest")
        end
        if info and info.q and F.BossQuest and not X.questVisible() then
            KT.status("nhan quest " .. name)
            KT.Fire("StartQuest", info.quest, info.n or 3)
            task.wait(0.4)
        else
            KT.status("danh boss " .. name)
            X.engage(boss, false)
        end
        return true
    end

    local tBoss = KT.Tab("BOSS")
    X.statusLabel(tBoss)
    KT.Section(tBoss, "Boss")
    KT.Mode(tBoss, "Fam boss", "FarmBoss", function(on)
        X.each(on, function()
            fightBoss(F.BossSel or list[1])
        end)
    end, {flag = "BossSel", values = list, default = list[1]})
    KT.Mode(tBoss, "Fam tat ca boss", "FarmAllBoss", function(on)
        local current
        X.each(on, function()
            -- chon boss con song dau tien trong danh sach
            if not (current and X.exists(current)) then
                current = nil
                for _, n in ipairs(list) do
                    if X.exists(n) then current = n break end
                end
            end
            if current then
                fightBoss(current)
            else
                KT.status("khong co boss nao xuat hien")
                task.wait(0.5)
            end
        end)
    end)
    KT.Toggle(tBoss, "Nhan quest boss", "BossQuest", true)
    KT.Button(tBoss, "Doi server", function() X.hop() end)

    ----------------------------------------------------------------
    -- TAB RAID (Sea 2 / Sea 3)
    ----------------------------------------------------------------
    if KT.Sea >= 2 then
        local tRaid = KT.Tab("RAID")
        X.statusLabel(tRaid)
        KT.Section(tRaid, "Raid")

        local chips = {}
        pcall(function()
            local Raids = require(RS.Raids)
            for _, group in ipairs({Raids.advancedRaids, Raids.raids}) do
                for _, v in pairs(group) do
                    if type(v) == "string" then chips[#chips + 1] = v end
                end
            end
        end)
        if #chips == 0 then
            chips = {"Flame", "Ice", "Quake", "Light", "Dark", "String", "Rumble", "Magma", "Buddha", "Sand", "Phoenix", "Dough"}
        end
        pcall(table.sort, chips)
        KT.Dropdown(tRaid, "Chon chip raid", "RaidChip", chips, chips[1])

        KT.Toggle(tRaid, "Mua chip", "BuyChip", false, function(on)
            if not on then return end
            task.spawn(function()
                while F.BuyChip do
                    if not X.tool("Special Microchip") then
                        KT.Fire("RaidsNpc", "Select", F.RaidChip)
                        task.wait(1)
                    end
                    task.wait(0.2)
                end
            end)
        end)

        KT.Mode(tRaid, "Auto Raid", "FarmRaid", function(on)
            local wo = workspace:WaitForChild("_WorldOrigin", 10)
            local locs = wo and wo:WaitForChild("Locations", 10)
            if not locs then error("khong thay _WorldOrigin.Locations") end
            local function island(i)
                local root = X.root()
                for _, v in ipairs(locs:GetChildren()) do
                    if v.Name == "Island " .. i and root and (v.Position - root.Position).Magnitude < 3000 then
                        return v
                    end
                end
            end
            -- thuc tinh trai sau raid + diet quai chay song song
            task.spawn(function()
                while on() do
                    pcall(function()
                        KT.Fire("Awakener", "Check")
                        KT.Fire("Awakener", "Awaken")
                    end)
                    task.wait(0.5)
                end
            end)
            task.spawn(function()
                while on() do
                    pcall(X.killAura, 1500)
                    task.wait(0.2)
                end
            end)
            X.each(on, function()
                if plr.PlayerGui.Main.Timer.Visible then
                    X.equipFarm()
                    local target
                    for i = 5, 1, -1 do
                        target = island(i)
                        if target then break end
                    end
                    if target then
                        KT.status("raid: bay toi " .. target.Name)
                        KT.topos(target.CFrame + Vector3.new(0, 70, 0))
                    else
                        KT.status("raid: cho dao xuat hien")
                    end
                elseif X.tool("Special Microchip") then
                    local any = false
                    for i = 1, 5 do
                        if island(i) then any = true end
                    end
                    if not any then
                        if not fireclickdetector then
                            KT.status("thieu fireclickdetector: hay tu bam nut bat dau raid")
                            task.wait(1)
                            return
                        end
                        KT.status("raid: bat dau")
                        pcall(function()
                            local btn
                            if KT.Sea == 2 then
                                btn = workspace.Map.CircleIsland.RaidSummon2.Button.Main.ClickDetector
                            else
                                btn = workspace.Map["Boat Castle"].RaidSummon2.Button.Main.ClickDetector
                            end
                            fireclickdetector(btn)
                        end)
                        task.wait(2)
                    end
                else
                    KT.status("raid: khong co chip (bat AUTO MUA CHIP)")
                    task.wait(0.5)
                end
            end)
        end)
    end

    ----------------------------------------------------------------
    -- TAB MASTERY
    ----------------------------------------------------------------
    local mq = {
        cf = CFrame.new(-16540, 56, 1051), npcs = {"Isle Champion", "Sun-kissed Warrior"},
        quest = "TikiQuest2", num = 2,
        path = {CFrame.new(-16521, 90, 1095), CFrame.new(-16891, 60, 1003),
                CFrame.new(-16521, 90, 1095), CFrame.new(-16891, 60, 1003)},
    }
    if KT.Sea == 1 then
        mq = {
            cf = CFrame.new(5258, 39, 4052), npcs = {"Galley Captain"}, quest = "FountainQuest", num = 2,
            path = {CFrame.new(5985, 70, 4790), CFrame.new(5472, 70, 4887)},
        }
    elseif KT.Sea == 2 then
        mq = {
            cf = CFrame.new(-3056, 240, -10145), npcs = {"Water Fighter"}, quest = "ForgottenQuest", num = 2,
            path = {CFrame.new(-3339, 290, -10412), CFrame.new(-3518, 290, -10419),
                    CFrame.new(-3536, 290, -10607), CFrame.new(-3345, 280, -10667)},
        }
    end

    local tMas = KT.Tab("MASTERY")
    X.statusLabel(tMas)
    KT.Section(tMas, "Fam Mastery")
    local masLbl = KT.Label(tMas, "Mastery: ...")
    task.spawn(function()
        while task.wait(1) do
            pcall(function()
                local tip = F.MasTool or "Blox Fruit"
                for _, src in ipairs({plr.Character, plr.Backpack}) do
                    if src then
                        for _, t in ipairs(src:GetChildren()) do
                            if t:IsA("Tool") and t.ToolTip == tip then
                                local lv = t:FindFirstChild("Level")
                                masLbl.Text = "Mastery " .. t.Name .. ": " .. (lv and tostring(lv.Value) or "?")
                                return
                            end
                        end
                    end
                end
                masLbl.Text = "Mastery: khong co vu khi loai " .. tip
            end)
        end
    end)

    KT.Mode(tMas, "Fam Mastery", "FarmMastery", function(on)
        X.each(on, function()
            local tool = F.MasTool or "Blox Fruit"
            local enemy = X.enemy(mq.npcs)
            if not X.questVisible() then
                KT.status("nhan quest mastery")
                X.startQuest(mq.quest, mq.num, mq.cf)
            elseif enemy and enemy:FindFirstChild("HumanoidRootPart") then
                local hum = enemy:FindFirstChildOfClass("Humanoid")
                local hrp = enemy.HumanoidRootPart
                if hum and hum.Health < hum.MaxHealth * (F.MasHp or 25) / 100 then
                    -- quai yeu roi: dung vu khi mastery + ky nang
                    KT.status("mastery: dung " .. tool)
                    KT.topos(X.above(hrp.CFrame))
                    X.equipTip(tool)
                    X.haki()
                    X.click()
                    X.bring(enemy, true)
                    X.aim(hrp, F.MasAim)
                    X.skills("Mas")
                else
                    -- danh bang melee cho quai yeu bot
                    KT.status("mastery: lam yeu quai bang Melee")
                    KT.topos(X.above(hrp.CFrame))
                    X.equipTip("Melee")
                    X.haki()
                    X.click()
                    X.bring(enemy, true)
                end
            else
                KT.status("mastery: tim quai")
                X.sweep(mq.path, function() return X.enemy(mq.npcs) ~= nil end, on)
            end
        end)
    end, {flag = "MasTool", values = {"Blox Fruit", "Sword", "Gun"}, default = "Blox Fruit", names = KT.ToolNames})
    -- ky nang mastery nam o tab Combo
    local tMasC = KT.Tab("COMBO MAS")
    KT.Section(tMasC, "Combo Mastery")
    KT.Toggle(tMasC, "Aim ky nang", "MasAim", true)
    KT.Toggle(tMasC, "Skill Z", "MasZ", true)
    KT.Toggle(tMasC, "Skill X", "MasX", true)
    KT.Toggle(tMasC, "Skill C", "MasC", true)
    KT.Toggle(tMasC, "Skill V", "MasV", true)
    KT.Toggle(tMasC, "Skill F", "MasF", false)
    KT.Stepper(tMasC, "Xai skill khi mau quai < (%)", "MasHp", 10, 90, 5, 25)
end
print("[Ktion] Phan 7 OK - BOSS / RAID / MASTERY")

--[[ KTION HUB v4 | PHAN 8 - QUEST & VAT PHAM
     Sea 1: Sang Sea 2, Saber, The Saw, Pole (Enel)
     Sea 2: Sang Sea 3, Don Swan, Bartilo, Rengoku, kiem huyen thoai, True Triple Katana,
            Race V2, Cursed Captain, Darkbeard, Law
     Sea 3: Elite Hunter + Yama, Cake Prince, Dough King, Rip Indra, Soul Reaper
     Nguon: Redz Hub ]]
do
    local plr = game:GetService("Players").LocalPlayer
    local X   = KT.X
    local F   = KT.flags

    local function lvl()
        local ok, v = pcall(function() return plr.Data.Level.Value end)
        return ok and v or 0
    end

    -- danh 1 con (hoac boss): thay thi danh, khong thi bay toi cho cho (neu co)
    local function hit(names, waitCf, bring)
        local e = X.enemy(names)
        if e then
            X.engage(e, bring)
            return true
        end
        if waitCf then KT.topos(waitCf) end
        return false
    end

    -- cong tac chay nen (chi gui lenh, khong di chuyen)
    local function pulse(t, text, flag, fn, delay)
        local gen = 0
        KT.Toggle(t, text, flag, false, function(on)
            if not on then return end
            gen = gen + 1
            local mine = gen
            task.spawn(function()
                while F[flag] and gen == mine do
                    pcall(fn)
                    task.wait(delay or 1)
                end
            end)
        end)
    end

    local lastHop = 0
    local function hopOnce()
        if tick() - lastHop > 20 then
            lastHop = tick()
            X.hop()
        end
    end

    local swanPts = {
        CFrame.new(778, 110, 1129), CFrame.new(1018, 110, 1128),
        CFrame.new(1020, 110, 1366), CFrame.new(1016, 110, 1115),
    }

    local tQ = KT.Tab("QUEST")
    X.statusLabel(tQ)

    ----------------------------------------------------------------
    -- SEA 1
    ----------------------------------------------------------------
    if KT.Sea == 1 then
        KT.Section(tQ, "Sea 2")
        KT.Mode(tQ, "Len Sea 2 (Lv700)", "AutoSecondSea", function(on)
            local ice = workspace:WaitForChild("Map", 20):WaitForChild("Ice", 20)
            X.each(on, function()
                if lvl() < 700 then
                    KT.status("can level 700 de sang Sea 2")
                    task.wait(1)
                    return
                end
                local door = ice:FindFirstChild("Door")
                local blocked = door and door.CanCollide and door.Transparency < 1
                if not X.tool("Key") and blocked then
                    KT.status("lay Key o thanh tra")
                    KT.topos(CFrame.new(4852, 6, 719))
                    if X.near(Vector3.new(4852, 6, 719), 5) then KT.Fire("DressrosaQuestProgress", "Detective") end
                elseif X.tool("Key") and blocked then
                    KT.status("mang Key toi cua bang")
                    X.equip("Key")
                    KT.topos(CFrame.new(1346, 37, -1329))
                elseif X.exists("Ice Admiral") and door and not door.CanCollide and door.Transparency > 0 then
                    KT.status("danh Ice Admiral")
                    hit({"Ice Admiral"})
                else
                    KT.status("sang Sea 2")
                    KT.topos(CFrame.new(1280, 27, -1380))
                    KT.Fire("TravelDressrosa")
                end
            end)
        end)

        KT.Section(tQ, "Saber")
        KT.Mode(tQ, "Saber (Lv>200)", "AutoSaber", function(on)
            local rich, sick = 0, 0
            task.spawn(function()
                while on() do
                    rich = KT.Fire("ProQuestProgress", "RichSon")
                    sick = KT.Fire("ProQuestProgress", "SickMan")
                    task.wait(0.5)
                end
            end)
            X.each(on, function()
                if lvl() <= 200 then
                    KT.status("can level > 200 de mo khoa Saber")
                    task.wait(1)
                    return
                end
                local char, bag = plr.Character, plr.Backpack
                local map = workspace.Map
                local plates = map.Jungle.QuestPlates
                local burnOpen = not map.Desert.Burn.Part.CanCollide
                if not map.Jungle.Final.Part.CanCollide then
                    KT.status("saber: danh Saber Expert")
                    hit({"Saber Expert"}, CFrame.new(-1461, 30, -51))
                elseif X.tool("Relic") then
                    KT.status("saber: dat Relic")
                    KT.topos(CFrame.new(-1408, 30, 3))
                    X.equip("Relic")
                elseif sick == 1 and rich == 0 and burnOpen then
                    KT.status("saber: danh Mob Leader")
                    hit({"Mob Leader"})
                elseif char:FindFirstChild("Cup") and not char.Cup.Handle:FindFirstChild("TouchInterest") then
                    KT.Fire("ProQuestProgress", "SickMan")
                elseif char:FindFirstChild("Cup") then
                    KT.status("saber: dua coc nuoc cho nguoi benh")
                    KT.topos(CFrame.new(1393, 37, -1324))
                elseif bag:FindFirstChild("Cup") then
                    X.equip("Cup")
                elseif burnOpen then
                    KT.status("saber: lay coc nuoc")
                    KT.topos(map.Desert.Cup.CFrame)
                elseif char:FindFirstChild("Torch") then
                    KT.status("saber: mang duoc toi cua")
                    KT.topos(CFrame.new(1113, 5, 4352))
                elseif bag:FindFirstChild("Torch") then
                    X.equip("Torch")
                elseif plates:FindFirstChild("Door") and plates.Door.CanCollide then
                    KT.status("saber: dap cac o san")
                    for i = 1, 5 do
                        local p = plates:FindFirstChild("Plate" .. i)
                        if p and p:FindFirstChild("Button") and p.Button.BrickColor ~= BrickColor.new("Camo") then
                            KT.topos(p.Button.CFrame)
                            break
                        end
                    end
                elseif plates:FindFirstChild("Door") then
                    KT.status("saber: lay duoc toi")
                    KT.topos(map.Jungle.Torch.CFrame)
                end
            end)
        end)

        KT.Section(tQ, "Boss vat pham")
        KT.Mode(tQ, "Kiem Saw", "AutoSaw", function(on)
            X.each(on, function()
                KT.status("danh The Saw")
                hit({"The Saw"}, CFrame.new(-690, 15, 1583))
            end)
        end)
        KT.Mode(tQ, "Pole V1", "AutoPole", function(on)
            X.each(on, function()
                KT.status("danh Thunder God")
                hit({"Thunder God"}, CFrame.new(-7739, 5657, -2289))
            end)
        end)
    end

    ----------------------------------------------------------------
    -- SEA 2
    ----------------------------------------------------------------
    if KT.Sea == 2 then
        KT.Section(tQ, "Sea 3")
        KT.Mode(tQ, "Len Sea 3 (Lv1500)", "AutoThirdSea", function(on)
            local prog = 0
            task.spawn(function()
                while on() do
                    prog = KT.Fire("ZQuestProgress", "Check")
                    KT.Fire("TravelZou")
                    task.wait(0.5)
                end
            end)
            X.each(on, function()
                if lvl() < 1500 then
                    KT.status("can level 1500 de sang Sea 3")
                    task.wait(1)
                    return
                end
                local rip, root = nil, X.root()
                for _, v in ipairs(workspace.Enemies:GetChildren()) do
                    local hrp = v:FindFirstChild("HumanoidRootPart")
                    if v.Name == "rip_indra" and hrp and root and (hrp.Position - root.Position).Magnitude <= 2000 then
                        rip = v
                        break
                    end
                end
                if rip then
                    KT.status("danh rip_indra")
                    X.engage(rip)
                elseif prog == 0 then
                    if X.near(Vector3.new(-1926, 13, 1738), 5) then
                        KT.status("bat dau quest Sea 3")
                        KT.Fire("ZQuestProgress", "Begin")
                        task.wait(2)
                    else
                        KT.status("di toi NPC quest Sea 3")
                        KT.topos(CFrame.new(-1926, 13, 1738))
                    end
                end
            end)
        end)

        KT.Section(tQ, "Don Swan / Bartilo")
        KT.Mode(tQ, "Don Swan", "AutoDonSwan", function(on)
            X.each(on, function()
                if not hit({"Don Swan"}) then
                    if F.HopDonSwan then
                        KT.status("khong co Don Swan: doi server")
                        hopOnce()
                    else
                        KT.status("cho Don Swan xuat hien")
                        KT.topos(CFrame.new(2272, 15, 759))
                    end
                else
                    KT.status("danh Don Swan")
                end
            end)
        end)
        KT.Toggle(tQ, "Don Swan doi sv", "HopDonSwan", false)

        KT.Mode(tQ, "Bartilo (Lv850)", "AutoBartilo", function(on)
            local step = 0
            task.spawn(function()
                while on() do
                    step = KT.Fire("BartiloQuestProgress", "Bartilo")
                    task.wait(0.5)
                end
            end)
            X.each(on, function()
                if lvl() < 850 then
                    KT.status("can level 850 de lam quest Bartilo")
                    task.wait(1)
                    return
                end
                if step == 0 then
                    if not X.questVisible() then
                        KT.status("bartilo: nhan quest Swan Pirate")
                        KT.Fire("StartQuest", "BartiloQuest", 1)
                        task.wait(0.5)
                    elseif not (X.questHas("Swan Pirate") or X.questHas("50")) then
                        KT.Fire("AbandonQuest")
                    else
                        local e = X.enemy({"Swan Pirate"})
                        if e then
                            KT.status("bartilo: danh Swan Pirate")
                            X.engage(e, false)
                        else
                            X.sweep(swanPts, function() return X.exists("Swan Pirate") end, on)
                        end
                    end
                elseif step == 1 then
                    KT.status("bartilo: danh Jeremy")
                    hit({"Jeremy"}, CFrame.new(2316, 449, 787), false)
                elseif step == 2 then
                    KT.status("bartilo: dap cac o san")
                    local plates = workspace.Map.Dressrosa:FindFirstChild("BartiloPlates")
                    if plates then
                        for i = 1, 8 do
                            local p = plates:FindFirstChild("Plate" .. i)
                            if p and p.Color.G ~= 1 then
                                KT.topos(p.CFrame)
                                break
                            end
                        end
                    end
                else
                    KT.status("bartilo: tien trinh " .. tostring(step))
                    task.wait(1)
                end
            end)
        end)

        KT.Section(tQ, "Kiem / vat pham")
        KT.Mode(tQ, "Rengoku", "AutoRengoku", function(on)
            X.each(on, function()
                if X.tool("Hidden Key") then
                    KT.status("rengoku: mang Hidden Key toi cua")
                    X.equip("Hidden Key")
                    KT.topos(CFrame.new(6571, 299, -6968))
                elseif X.tool("Library Key") then
                    KT.status("rengoku: mang Library Key toi cua")
                    X.equip("Library Key")
                    KT.topos(CFrame.new(6373, 293, -6839))
                elseif X.exists("Awakened Ice Admiral") then
                    KT.status("rengoku: danh Awakened Ice Admiral")
                    hit({"Awakened Ice Admiral"})
                else
                    KT.status("rengoku: fam quai lay chia khoa")
                    hit({"Arctic Warrior", "Snow Lurker"}, CFrame.new(5707, 28, -6402), true)
                end
            end)
        end)
        pulse(tQ, "Kiem huyen thoai", "AutoLegendary", function()
            for _, n in ipairs({"1", "2", "3"}) do KT.Fire("LegendarySwordDealer", n) end
        end, 1)
        pulse(tQ, "True Triple Katana", "AutoTTK", function()
            KT.Fire("MysteriousMan", "1")
            KT.Fire("MysteriousMan", "2")
        end, 1)

        KT.Section(tQ, "Race V2")
        KT.Mode(tQ, "Race V2", "AutoRaceV2", function(on)
            local prog = 0
            local spot = Vector3.new(-2777, 73, -3570)
            task.spawn(function()
                while on() do
                    prog = KT.Fire("Alchemist", "1")
                    task.wait(0.5)
                end
            end)
            X.each(on, function()
                if plr.Data.Race:FindFirstChild("Evolved") then
                    KT.status("da la Race V2")
                    task.wait(1)
                    return
                end
                if prog == 0 then
                    KT.status("race v2: nhan quest Alchemist")
                    if X.near(spot, 5) then
                        KT.Fire("Alchemist", "2")
                        task.wait(0.5)
                    else
                        KT.topos(CFrame.new(spot))
                    end
                elseif prog == 1 then
                    local bag, char = plr.Backpack, plr.Character
                    for i = 1, 3 do
                        local f = char:FindFirstChild("Flower " .. i)
                        if f then f.Parent = bag end
                    end
                    local f1, f2 = workspace:FindFirstChild("Flower1"), workspace:FindFirstChild("Flower2")
                    if not bag:FindFirstChild("Flower 1") and f1 and f1.Transparency ~= 1 then
                        KT.status("race v2: lay Flower 1")
                        KT.topos(f1.CFrame)
                    elseif not bag:FindFirstChild("Flower 2") and f2 and f2.Transparency ~= 1 then
                        KT.status("race v2: lay Flower 2")
                        KT.topos(f2.CFrame)
                    elseif not bag:FindFirstChild("Flower 3") then
                        local e = X.enemy({"Swan Pirate"})
                        if e then
                            KT.status("race v2: danh Swan Pirate lay Flower 3")
                            X.engage(e, false)
                        else
                            X.sweep(swanPts, function() return X.exists("Swan Pirate") end, on)
                        end
                    elseif not bag:FindFirstChild("Flower 1") and f1 then
                        KT.topos(f1.CFrame)
                    elseif not bag:FindFirstChild("Flower 2") and f2 then
                        KT.topos(f2.CFrame)
                    end
                elseif prog == 2 then
                    KT.status("race v2: tra qua")
                    if X.near(spot, 5) then
                        KT.Fire("Alchemist", "3")
                        task.wait(0.5)
                    else
                        KT.topos(CFrame.new(spot))
                    end
                else
                    KT.status("race v2: cho Alchemist")
                    task.wait(1)
                end
            end)
        end)

        KT.Section(tQ, "Boss Sea 2")
        KT.Mode(tQ, "Cursed Captain", "AutoCursedCaptain", function(on)
            X.each(on, function()
                KT.status("danh Cursed Captain")
                hit({"Cursed Captain"}, CFrame.new(912, 186, 33591))
            end)
        end)
        KT.Mode(tQ, "Darkbeard", "AutoDarkbeard", function(on)
            X.each(on, function()
                local d = X.enemy({"Darkbeard"})
                if d then
                    KT.status("danh Darkbeard")
                    X.engage(d)
                elseif X.tool("Fist of Darkness") then
                    KT.status("darkbeard: dat Fist of Darkness")
                    X.equip("Fist of Darkness")
                    KT.topos(CFrame.new(3779, 16, -3500))
                else
                    KT.status("darkbeard: cho xuat hien")
                    KT.topos(CFrame.new(3746, 13, -3632))
                end
            end)
        end)

        KT.Section(tQ, "Law")
        pulse(tQ, "Mua Law chip", "AutoLawChip", function()
            if not X.exists("Order") and not X.tool("Microchip") then
                KT.Fire("BlackbeardReward", "Microchip", "2")
            end
        end, 1)
        pulse(tQ, "Bat dau Law raid", "AutoLawRaid", function()
            if not X.exists("Order") and X.tool("Microchip") and fireclickdetector then
                fireclickdetector(workspace.Map.CircleIsland.RaidSummon.Button.Main.ClickDetector)
            end
        end, 1)
        KT.Mode(tQ, "Boss Law", "AutoLawBoss", function(on)
            X.each(on, function()
                KT.status("danh Order")
                hit({"Order"}, CFrame.new(-6300, 16, -4997))
            end)
        end)
    end

    ----------------------------------------------------------------
    -- SEA 3
    ----------------------------------------------------------------
    if KT.Sea == 3 then
        -- tim nhiem vu Elite dang hoat dong (theo ten quest tren man hinh)
        local function eliteName()
            for _, n in ipairs({"Diablo", "Deandre", "Urban"}) do
                if X.questHas(n) then return n end
            end
            return nil
        end
        local lastEliteAsk = 0

        KT.Section(tQ, "Elite Hunter / Yama")
        local eliteLbl = KT.Label(tQ, "Elite: ...")
        task.spawn(function()
            while task.wait(1) do
                pcall(function()
                    local p = KT.Fire("EliteHunter", "Progress")
                    local up = X.exists("Urban") or X.exists("Deandre") or X.exists("Diablo")
                    eliteLbl.Text = "Elite: " .. (up and "DA XUAT HIEN" or "chua xuat hien") .. " | tien do: " .. tostring(p)
                end)
            end
        end)
        KT.Mode(tQ, "Elite Hunter", "AutoElite", function(on)
            X.each(on, function()
                local npc = eliteName()
                if not npc and tick() - lastEliteAsk > 2 then
                    lastEliteAsk = tick()
                    task.spawn(function() KT.Fire("EliteHunter") end)
                end
                local boss = npc and X.enemy({npc})
                if boss then
                    KT.status("danh " .. npc)
                    X.engage(boss)
                elseif not (X.exists("Deandre") or X.exists("Diablo") or X.exists("Urban")) then
                    if F.HopElite then
                        KT.status("khong co Elite: doi server")
                        hopOnce()
                    else
                        KT.status("cho Elite xuat hien")
                        KT.topos(CFrame.new(-5119, 315, -2964))
                    end
                end
            end)
        end)
        KT.Toggle(tQ, "Elite doi sv", "HopElite", false)
        pulse(tQ, "Lay Yama (30 Elite)", "AutoYama", function()
            if tonumber(KT.Fire("EliteHunter", "Progress")) >= 30 and fireclickdetector then
                fireclickdetector(workspace.Map.Waterfall.SealedKatana.Handle.ClickDetector)
            end
        end, 1)

        KT.Section(tQ, "Boss Sea 3")
        KT.Mode(tQ, "Rip Indra", "AutoRipIndra", function(on)
            X.each(on, function()
                local b = X.enemy({"rip_indra True Form"})
                if b then
                    KT.status("danh rip_indra True Form")
                    X.engage(b)
                elseif X.tool("God's Chalice") then
                    KT.status("rip indra: dat God's Chalice")
                    X.equip("God's Chalice")
                    KT.topos(CFrame.new(-5561, 314, -2663))
                else
                    KT.status("rip indra: cho xuat hien")
                    KT.topos(CFrame.new(-5333, 424, -2673))
                end
            end)
        end)
        KT.Mode(tQ, "Soul Reaper", "AutoSoulReaper", function(on)
            X.each(on, function()
                local b = X.enemy({"Soul Reaper"})
                if b then
                    KT.status("danh Soul Reaper")
                    X.engage(b)
                elseif X.tool("Hallow Essence") then
                    KT.status("soul reaper: trieu hoi")
                    X.equip("Hallow Essence")
                    pcall(function() KT.topos(workspace.Map["Haunted Castle"].Summoner.Detection.CFrame) end)
                else
                    KT.status("soul reaper: chua co Hallow Essence")
                    KT.topos(CFrame.new(-9529, 316, 6712))
                end
            end)
        end)

        local cakeMobs = {"Head Baker", "Baking Staff", "Cake Guard", "Cookie Crafter"}
        local cakeSpot = CFrame.new(-2103, 70, -12165)
        KT.Section(tQ, "Cake Prince / Dough King")
        KT.Mode(tQ, "Cake Prince", "AutoCakePrince", function(on)
            task.spawn(function()
                while on() do
                    KT.Fire("CakePrinceSpawner")
                    task.wait(1)
                end
            end)
            X.each(on, function()
                if X.exists("Dough King") then
                    KT.status("danh Dough King")
                    hit({"Dough King"})
                elseif X.exists("Cake Prince") then
                    KT.status("danh Cake Prince")
                    hit({"Cake Prince"})
                else
                    KT.status("fam quai dao banh")
                    hit(cakeMobs, cakeSpot, true)
                end
            end)
        end)
        KT.Mode(tQ, "Dough King", "AutoDoughKing", function(on)
            local cocoa = ""
            task.spawn(function()
                while on() do
                    cocoa = tostring(KT.Fire("SweetChaliceNpc"))
                    if X.tool("Sweet Chalice") then KT.Fire("CakePrinceSpawner") end
                    task.wait(0.5)
                end
            end)
            X.each(on, function()
                local anyElite = X.exists("Urban") or X.exists("Deandre") or X.exists("Diablo")
                if X.tool("Red Key") then
                    KT.status("dough king: dung Red Key")
                    KT.Fire("CakeScientist", "Check")
                elseif X.exists("Dough King") then
                    KT.status("danh Dough King")
                    hit({"Dough King"})
                elseif X.tool("God's Chalice") and not X.tool("Sweet Chalice") then
                    if string.find(cocoa, "Where") then
                        KT.status("dough king: fam quai Cocoa")
                        hit({"Chocolate Bar Battler", "Cocoa Warrior"}, CFrame.new(400, 81, -12257), true)
                    end
                elseif anyElite and not X.tool("God's Chalice") and not X.tool("Sweet Chalice") then
                    local npc = eliteName()
                    if not npc and tick() - lastEliteAsk > 2 then
                        lastEliteAsk = tick()
                        task.spawn(function() KT.Fire("EliteHunter") end)
                    end
                    local boss = npc and X.enemy({npc})
                    if boss then
                        KT.status("dough king: danh " .. npc .. " lay Chalice")
                        X.engage(boss)
                    end
                else
                    KT.status("dough king: fam quai dao banh")
                    hit(cakeMobs, cakeSpot, true)
                end
            end)
        end)
    end
end
print("[Ktion] Phan 8 OK - QUEST / VAT PHAM")

--[[ KTION HUB v4 | PHAN 9 - CAI DAT NANG CAO
     Lay tu cai dat cua RedzHub / Vxeze / Banana / HovxrzGui.
     Hien o tab "Cai" (nhom Danh quai, Haki, Man hinh/FPS, Server/An toan, Thong bao).
     Da bo: mo khoa/ne anti-cheat cua game, Bypass TP, Invisible, level gia. ]]
do
    local Players         = game:GetService("Players")
    local RS              = game:GetService("ReplicatedStorage")
    local RunService      = game:GetService("RunService")
    local Lighting        = game:GetService("Lighting")
    local StarterGui      = game:GetService("StarterGui")
    local TeleportService = game:GetService("TeleportService")
    local VU              = game:GetService("VirtualUser")
    local plr             = Players.LocalPlayer
    local F               = KT.flags
    local X               = KT.X

    -- duong dan script de tu chay lai sau khi doi server (sua neu ban doi ten/ vi tri file)
    local RELOAD_URL = "https://raw.githubusercontent.com/phamhuud74-blip/Qq/main/Ktion_v4.lua"

    -- ham tien ich: vong lap chay khi cong tac bat (loi duoc ghi vao nhat ky, khong lam chet script)
    local function loopOn(flag, delay, fn)
        return function(on)
            if not on then return end
            task.spawn(function()
                while F[flag] do
                    local ok, err = pcall(fn)
                    if not ok then KT.Log(flag .. ": " .. tostring(err)) end
                    task.wait(type(delay) == "function" and delay() or delay)
                end
            end)
        end
    end
    local function getChar() return plr.Character end

    local t = KT.Tab("CAI DAT 2")

    ----------------------------------------------------------------
    KT.Section(t, "Danh quai")
    ----------------------------------------------------------------
    -- Auto click M1 (Redz / Vxeze)
    KT.Toggle(t, "Auto click M1", "AutoClick", false, loopOn("AutoClick", function() return F.ClickDelay or 0.18 end, function()
        VU:CaptureController()
        VU:Button1Down(Vector2.new(1280, 672))
        VU:Button1Up(Vector2.new(1280, 672))
    end))
    -- bo hoi chieu danh cua game (Vxeze: hook CombatUtil)
    local hooked = false
    local function installCombatHook()
        if hooked then return end
        if type(hookfunction) ~= "function" then
            KT.Log("Bo hoi chieu: executor thieu hookfunction")
            KT.Notify("Executor khong co hookfunction")
            return
        end
        local ok, util = pcall(function() return require(RS.Modules.CombatUtil) end)
        if not ok or type(util) ~= "table" then
            KT.Log("Bo hoi chieu: khong thay Modules.CombatUtil")
            return
        end
        local n = 0
        for name, ret in pairs({GetComboPaddingTime = 0, GetAttackCancelMultiplier = 0, CanAttack = true}) do
            local orig = util[name]
            if type(orig) == "function" then
                local old
                old = hookfunction(orig, function(...)
                    if F.CombatHook then return ret end
                    return old(...)
                end)
                n = n + 1
            end
        end
        hooked = n > 0
        KT.Log("Bo hoi chieu: da hook " .. n .. " ham")
    end
    KT.Toggle(t, "Bo hoi chieu", "CombatHook", false, function(on)
        if on then installCombatHook() end
    end)
    -- danh nhanh kieu cu (Redz / HovxrzGui: sua CombatFramework) + tang tam danh
    local CF_GIVEUP = 20   -- giay: neu suot ngan nay khong thay controller (vd chua cam vu khi) thi tu tat
    local function controller()
        local ps = plr:FindFirstChild("PlayerScripts")
        local mod = ps and ps:FindFirstChild("CombatFramework")
        if not mod then return nil end
        local up = debug.getupvalues(require(mod))
        local cf = up and up[2]
        return cf and cf.activeController
    end
    local function cfLoop(flag)
        return function(on)
            if not on then return end
            task.spawn(function()
                local failSince
                while F[flag] do
                    local ok, ac = pcall(controller)
                    if ok and ac then
                        failSince = nil
                        pcall(function()
                            if flag == "CfFast" then
                                ac.attacking = false
                                ac.timeToNextAttack = 0
                                ac.timeToNextBlock = 0
                                ac.increment = 3
                                ac.focusStart = 0
                                ac.blocking = false
                                if ac.humanoid then ac.humanoid.AutoRotate = true end
                                pcall(function() require(RS.Util.CameraShaker):Stop() end)
                            else
                                if ac.hitboxMagnitude ~= 60 then ac.hitboxMagnitude = 60 end
                            end
                        end)
                        task.wait()
                    else
                        failSince = failSince or tick()
                        if tick() - failSince >= CF_GIVEUP then
                            KT.Log(flag .. ": " .. CF_GIVEUP .. "s khong thay CombatFramework (da cam vu khi chua?) -> tu tat")
                            KT.Notify("Tuy chon khong dung duoc, da tat")
                            KT.setters[flag](false, true)
                            return
                        end
                        task.wait(0.5)
                    end
                end
            end)
        end
    end
    KT.Toggle(t, "Danh nhanh kieu 2", "CfFast", false, cfLoop("CfFast"))
    KT.Toggle(t, "Tang tam danh", "AttackRange", false, cfLoop("AttackRange"))
    KT.Toggle(t, "Quay quanh quai", "FarmSpin", false)
    KT.Toggle(t, "Bay len khi yeu", "LowHpUp", false)
    KT.Stepper(t, "Auto click: cho (giay)", "ClickDelay", 0.05, 1, 0.05, 0.18)
    KT.Stepper(t, "Bay len khi mau duoi (%)", "LowHpPct", 20, 90, 5, 30)

    ----------------------------------------------------------------
    KT.Section(t, "Haki / Nang luong")
    ----------------------------------------------------------------
    KT.Toggle(t, "Auto Ken", "AutoKen", false, function(on)
        pcall(function() RS.Remotes.CommE:FireServer("Ken", on and true or false) end)
        if not on then return end
        task.spawn(function()
            while F.AutoKen do
                pcall(function() RS.Remotes.CommE:FireServer("Ken", true) end)
                task.wait(1)
            end
        end)
    end)
    KT.Dropdown(t, "Buso stage", "BusoStage", {"0", "1", "2", "3", "4", "5"}, "1")
    KT.Button(t, "Doi Buso stage", function()
        local n = tonumber(F.BusoStage) or 1
        KT.Fire("ChangeBusoStage", n)
        KT.Notify("Buso stage " .. n)
    end)
    -- nang luong vo han (HovxrzGui): giu muc cao nhat da thay
    KT.Toggle(t, "Nang luong vo han", "InfEnergy", false, function(on)
        if not on then return end
        task.spawn(function()
            local conn, cur, peak
            while F.InfEnergy do
                pcall(function()
                    local c = getChar()
                    local e = c and c:FindFirstChild("Energy")
                    if e and e ~= cur then
                        if conn then conn:Disconnect() end
                        cur, peak = e, e.Value
                        conn = e.Changed:Connect(function(v)
                            if not F.InfEnergy then return end
                            if v < peak then e.Value = peak else peak = v end
                        end)
                    end
                end)
                task.wait(0.5)
            end
            if conn then conn:Disconnect() end
        end)
    end)
    KT.Toggle(t, "Tam Ken vo han", "InfKen", false, function(on)
        local vr = plr:FindFirstChild("VisionRadius")
        local old = vr and vr.Value
        if on and vr then
            task.spawn(function()
                while F.InfKen do
                    pcall(function() vr.Value = math.huge end)
                    task.wait(1)
                end
                if old then pcall(function() vr.Value = old end) end
            end)
        end
    end)

    ----------------------------------------------------------------
    KT.Section(t, "Man hinh / FPS")
    ----------------------------------------------------------------
    KT.Toggle(t, "Trang man hinh", "WhiteScreen", false, function(on)
        pcall(function() RunService:Set3dRenderingEnabled(not on) end)
    end)
    -- an quai (Vxeze): doi do trong suot, tat thi tra lai
    local function paintEnemies(v)
        local en = workspace:FindFirstChild("Enemies")
        if not en then return end
        for _, d in ipairs(en:GetDescendants()) do
            if d.ClassName == "MeshPart" or d.Name == "Head" or d.ClassName == "Decal" then
                d.Transparency = v
            elseif d.ClassName == "Accessory" and d:FindFirstChild("Handle") then
                d.Handle.Transparency = v
            end
        end
    end
    KT.Toggle(t, "An quai", "HideMon", false, function(on)
        if on then
            task.spawn(function()
                while F.HideMon do
                    pcall(paintEnemies, 1)
                    task.wait(0.5)
                end
                pcall(paintEnemies, 0)
            end)
        end
    end)
    KT.Toggle(t, "An chat", "HideChat", false, function(on)
        pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, not on) end)
    end)
    KT.Toggle(t, "An bang xep hang", "HideBoard", false, function(on)
        pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, not on) end)
    end)
    KT.Toggle(t, "Xoa suong mu", "NoFog", false, function(on)
        if on then
            task.spawn(function()
                while F.NoFog do
                    pcall(function() Lighting.FogEnd = 9e9 end)
                    task.wait(1)
                end
                pcall(function() Lighting.FogEnd = 2500 end)
            end)
        end
    end)
    local ncConn
    KT.Toggle(t, "Xuyen vat the", "NoClip", false, function(on)
        if ncConn then ncConn:Disconnect() ncConn = nil end
        if on then
            ncConn = RunService.Stepped:Connect(function()
                local c = getChar()
                if not c then return end
                for _, p in ipairs(c:GetDescendants()) do
                    if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
                end
            end)
        end
    end)
    local fpsNames = {["Mac dinh"] = 60, ["30"] = 30, ["60"] = 60, ["120"] = 120, ["240"] = 240, ["Khong gioi han"] = 0}
    local fpsDD = KT.Dropdown(t, "Gioi han FPS", "FpsCap", {"Mac dinh", "30", "60", "120", "240", "Khong gioi han"}, "Mac dinh", function(v)
        if type(setfpscap) == "function" then
            pcall(setfpscap, fpsNames[v] or 60)
        else
            KT.Notify("Executor khong ho tro dat FPS")
        end
    end)
    -- FPS boost: tat hieu ung, bong, texture (lam theo tung dot de khong dung may)
    KT.Button(t, "FPS Boost", function()
        task.spawn(function()
            pcall(function()
                Lighting.GlobalShadows = false
                settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
                local terrain = workspace:FindFirstChildOfClass("Terrain")
                if terrain then
                    terrain.WaterWaveSize = 0
                    terrain.WaterWaveSpeed = 0
                    terrain.WaterReflectance = 0
                end
                for _, e in ipairs(Lighting:GetChildren()) do
                    if e:IsA("BlurEffect") or e:IsA("SunRaysEffect") or e:IsA("ColorCorrectionEffect")
                        or e:IsA("BloomEffect") or e:IsA("DepthOfFieldEffect") then
                        e.Enabled = false
                    end
                end
            end)
            local n = 0
            for _, v in ipairs(workspace:GetDescendants()) do
                pcall(function()
                    if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Fire") or v:IsA("Smoke")
                        or v:IsA("Sparkles") or v:IsA("SpotLight") then
                        v.Enabled = false
                    elseif v:IsA("BasePart") then
                        v.Reflectance = 0
                        v.CastShadow = false
                    end
                end)
                n = n + 1
                if n % 400 == 0 then task.wait() end
            end
            KT.Notify("FPS Boost xong")
        end)
    end)
    -- che do AFK: gop trang man hinh + giam do hoa + FPS 30 de tiet kiem pin
    KT.Toggle(t, "Che do AFK", "AfkMode", false, function(on)
        if KT.setters.WhiteScreen then KT.setters.WhiteScreen(on) end
        if KT.setters.LowGfx then KT.setters.LowGfx(on) end
        fpsDD.Set(on and "30" or "Mac dinh")
    end)

    ----------------------------------------------------------------
    KT.Section(t, "Server / An toan")
    ----------------------------------------------------------------
    -- chong AFK (Redz / HovxrzGui): phan xu ly nam o loi, day chi la cong tac
    KT.Toggle(t, "Chong AFK", "AntiAFK", true)
    -- tu vao lai khi bi kick / mat ket noi (Vxeze)
    KT.Toggle(t, "Tu vao lai khi kick", "AutoRejoin", true)
    task.spawn(function()
        local ok, overlay = pcall(function()
            return game:GetService("CoreGui"):WaitForChild("RobloxPromptGui", 10):WaitForChild("promptOverlay", 10)
        end)
        if not ok or not overlay then
            KT.Log("Tu vao lai: khong thay RobloxPromptGui")
            return
        end
        overlay.ChildAdded:Connect(function(child)
            if F.AutoRejoin and child.Name == "ErrorPrompt" then
                KT.Log("Bi ngat ket noi -> vao lai server")
                for _ = 1, 5 do
                    pcall(function() TeleportService:Teleport(game.PlaceId, plr) end)
                    task.wait(8)
                end
            end
        end)
    end)
    -- tu chay lai script sau khi doi server / vao lai (can queue_on_teleport)
    local queued = false
    local function queueReload()
        if queued then return end
        if type(queue_on_teleport) ~= "function" then
            KT.Log("Tu chay lai: executor thieu queue_on_teleport")
            KT.Notify("Executor khong co queue_on_teleport")
            return
        end
        queued = true
        queue_on_teleport('getgenv().KtionReload = true; loadstring(game:HttpGet("' .. RELOAD_URL .. '"))()')
        KT.Log("Tu chay lai: da xep hang script cho lan chuyen server ke tiep")
    end
    local startReload = false
    pcall(function() startReload = getgenv and getgenv().KtionReload == true end)
    KT.Toggle(t, "Tu chay lai script", "AutoReload", startReload, function(on)
        if on then queueReload() end
    end)
    if startReload then queueReload() end
    -- doi server theo gio (Vxeze: sau 30 phut)
    KT.Toggle(t, "Doi server theo gio", "HopTimer", false, function(on)
        if not on then return end
        task.spawn(function()
            local t0 = tick()
            while F.HopTimer do
                task.wait(5)
                if tick() - t0 >= (F.HopMinutes or 30) * 60 then
                    KT.Log("Het " .. (F.HopMinutes or 30) .. " phut -> doi server")
                    KT.Notify("Het gio, dang doi server...")
                    pcall(X.hop)
                    t0 = tick() - (F.HopMinutes or 30) * 60 + 120   -- neu chua doi duoc thi thu lai sau 2 phut
                end
            end
        end)
    end)
    KT.Stepper(t, "Doi server sau (phut)", "HopMinutes", 10, 120, 10, 30)
    KT.Button(t, "Copy JobId", function()
        if type(setclipboard) == "function" then
            setclipboard(tostring(game.JobId))
            KT.Notify("Da copy JobId")
        else
            KT.Notify("Executor khong ho tro copy")
        end
    end)

    ----------------------------------------------------------------
    KT.Section(t, "Thong bao")
    ----------------------------------------------------------------
    KT.Toggle(t, "Bao khi co Fruit", "FruitNotify", false)
    workspace.ChildAdded:Connect(function(c)
        if F.FruitNotify and c:IsA("Tool") and string.find(c.Name, "Fruit", 1, true) then
            KT.Notify("Fruit xuat hien: " .. c.Name)
            KT.Log("Fruit xuat hien: " .. c.Name)
        end
    end)
end
print("[Ktion] Phan 9 OK - cai dat nang cao")


--[[ KTION HUB v4 | PHAN 10 - SAN BIEN (tab ngang "Bien")
     Gom chuc nang san bien cua 4 hub: thuyen, tim dao bang thuyen,
     Kitsune, Prehistoric, Leviathan / Frozen Dimension. Chi co o Sea 3.
     (Sea Beast / Terrorshark / Piranha / Fish Crew / Brigade o tab SEA va COMBO SEA, da chuyen vao tab nay) ]]
do
    local plr = game:GetService("Players").LocalPlayer
    local RS  = game:GetService("ReplicatedStorage")
    local VIM = game:GetService("VirtualInputManager")
    local X   = KT.X
    local F   = KT.flags

    if KT.Sea == 3 then
        -- tim dao / su kien theo ten (trong Map hoac _WorldOrigin.Locations)
        local function island(names)
            local map = workspace:FindFirstChild("Map")
            local wo = workspace:FindFirstChild("_WorldOrigin")
            local loc = wo and wo:FindFirstChild("Locations")
            for _, n in ipairs(names) do
                local a = map and map:FindFirstChild(n)
                if a then return a end
                local b = loc and loc:FindFirstChild(n)
                if b then return b end
            end
            return nil
        end
        local NAMES = {
            kitsune     = {"KitsuneIsland", "Kitsune Island"},
            prehistoric = {"PrehistoricIsland", "Prehistoric Island"},
            frozen      = {"FrozenDimension", "Frozen Dimension"},
            mirage      = {"MysticIsland", "Mirage Island"},
        }
        local function pivotOf(node)
            local ok, cf = pcall(function() return node:GetPivot() end)
            if ok then return cf end
            return nil
        end
        local function has(v) return v and "CO" or "chua" end

        local tBoat = KT.Tab("THUYEN")
        local tIsl  = KT.Tab("DAO SK")

        ----------------------------------------------------------------
        -- TAB THUYEN (Banana: chon / mua thuyen, vung san, tim dao bang thuyen)
        ----------------------------------------------------------------
        KT.Section(tBoat, "Thuyen")
        local boatLbl = KT.Label(tBoat, "Thuyen cua ban: ...")
        task.spawn(function()
            while task.wait(1) do
                pcall(function()
                    local b = X.myBoat()
                    boatLbl.Text = "Thuyen cua ban: " .. (b and b.Name or "khong co")
                end)
            end
        end)
        local boats = {
            "Beast Hunter", "Sleigh", "Miracle", "The Sentinel", "Guardian", "Lantern", "Dinghy",
            "PirateSloop", "PirateBrigade", "PirateGrandBrigade", "MarineGrandBrigade", "MarineBrigade", "MarineSloop",
        }
        KT.Dropdown(tBoat, "Chon thuyen", "BoatSel", boats, "Guardian")
        KT.Button(tBoat, "Mua thuyen da chon", function()
            if not X.near(X.boatDealer, 8) then
                KT.Notify("Dang bay toi NPC ban thuyen...")
                KT.TweenTo(CFrame.new(X.boatDealer))
            end
            KT.Fire("BuyBoat", F.BoatSel or "Guardian")
            KT.Notify("Da gui lenh mua thuyen: " .. tostring(F.BoatSel))
        end)
        KT.Button(tBoat, "Bay toi thuyen cua toi", function()
            local b = X.myBoat()
            local seat = b and b:FindFirstChild("VehicleSeat")
            if not seat then
                KT.Notify("Khong thay thuyen cua ban")
                return
            end
            KT.TweenTo(seat.CFrame)
        end)
        KT.Button(tBoat, "Toi vung san (Hunting Zone)", function()
            KT.TweenTo(CFrame.new(-16917.15, 7.76, 511.82))
        end)
        KT.Button(tBoat, "Dung bay", function() KT.CancelTween() end)
        KT.Stepper(tBoat, "Toc do thuyen (W)", "BoatMaxSpd", 100, 350, 10, 350)

        KT.Section(tBoat, "Tim dao bang thuyen")
        -- lai thuyen thang ve phia truoc (giu phim W) cho den khi thay dao
        local function sailRun(label, names, flag)
            return function(on)
                local wDown = false
                local lastClip = 0
                X.each(on, function()
                    if island(names) then
                        KT.Notify("Da thay " .. label .. "!")
                        KT.status("da thay " .. label)
                        KT.setters[flag](false, true)
                        return
                    end
                    local boat = X.myBoat()
                    if not boat then
                        KT.noHold = false
                        KT.status("mua thuyen")
                        X.buyBoat()
                        return
                    end
                    if not X.seated(boat) then
                        KT.noHold = false
                        KT.status("len thuyen")
                        return
                    end
                    KT.noHold = true -- de thuyen tu chay bang vat ly
                    local seat = boat:FindFirstChild("VehicleSeat")
                    if seat then
                        seat.MaxSpeed = F.BoatMaxSpd or 350
                        seat.CFrame = CFrame.new(seat.Position) * seat.CFrame.Rotation
                    end
                    if tick() - lastClip > 0.3 then
                        lastClip = tick()
                        for _, p in ipairs(boat:GetDescendants()) do
                            if p:IsA("BasePart") then p.CanCollide = false end
                        end
                        if plr.Character then
                            for _, p in ipairs(plr.Character:GetDescendants()) do
                                if p:IsA("BasePart") then p.CanCollide = false end
                            end
                        end
                    end
                    KT.status("dang lai thuyen tim " .. label .. "...")
                    VIM:SendKeyEvent(true, Enum.KeyCode.W, false, game)
                    wDown = true
                end)
                KT.noHold = false
                if wDown then VIM:SendKeyEvent(false, Enum.KeyCode.W, false, game) end
            end
        end
        KT.Mode(tBoat, "Auto tim Prehistoric", "FindPre", sailRun("Prehistoric Island", NAMES.prehistoric, "FindPre"))
        KT.Mode(tBoat, "Auto tim Leviathan (Frozen)", "FindFrozen", sailRun("Frozen Dimension", NAMES.frozen, "FindFrozen"))

        ----------------------------------------------------------------
        -- TAB DAO SK (su kien tren bien: Kitsune, Prehistoric, Leviathan)
        ----------------------------------------------------------------
        KT.Section(tIsl, "Trang thai dao")
        local stLbl = KT.Label(tIsl, "...")
        task.spawn(function()
            while task.wait(1) do
                pcall(function()
                    stLbl.Text = "Kitsune: " .. has(island(NAMES.kitsune)) .. " | Prehistoric: " .. has(island(NAMES.prehistoric))
                        .. "\nFrozen: " .. has(island(NAMES.frozen)) .. " | Mirage: " .. has(island(NAMES.mirage))
                end)
            end
        end)

        -- KITSUNE (Banana: ESP, bay toi dao, nhat Azure Ember)
        KT.Section(tIsl, "Kitsune")
        KT.Toggle(tIsl, "ESP dao Kitsune", "EspKitsune", false, function(on)
            if not on then return end
            task.spawn(function()
                local gui
                while F.EspKitsune do
                    pcall(function()
                        local node = island(NAMES.kitsune)
                        local root = X.root()
                        local part = node and (node:IsA("BasePart") and node or node.PrimaryPart
                            or node:FindFirstChildWhichIsA("BasePart", true))
                        if part and root then
                            if not gui or not gui.Parent then
                                gui = Instance.new("BillboardGui")
                                gui.Name = "KtKitsuneESP"
                                gui.AlwaysOnTop = true
                                gui.Size = UDim2.new(0, 200, 0, 40)
                                gui.StudsOffset = Vector3.new(0, 30, 0)
                                local l = Instance.new("TextLabel")
                                l.Name = "L"
                                l.Size = UDim2.new(1, 0, 1, 0)
                                l.BackgroundTransparency = 1
                                l.TextColor3 = Color3.fromRGB(80, 245, 245)
                                l.TextStrokeTransparency = 0.4
                                l.Font = Enum.Font.SourceSansBold
                                l.TextSize = 16
                                l.Parent = gui
                            end
                            gui.Adornee = part
                            gui.Parent = part
                            gui.L.Text = "Kitsune Island [" .. math.floor((part.Position - root.Position).Magnitude / 3) .. "m]"
                        end
                    end)
                    task.wait(0.5)
                end
                if gui then pcall(function() gui:Destroy() end) end
            end)
        end)
        KT.Button(tIsl, "Bay toi dao Kitsune", function()
            local node = island(NAMES.kitsune)
            if not node then
                KT.Notify("Chua thay dao Kitsune")
                return
            end
            local cf
            local act = node:FindFirstChild("ShrineActive")
            if act then
                for _, p in ipairs(act:GetDescendants()) do
                    if p:IsA("BasePart") and p.Name:find("NeonShrinePart") then
                        cf = p.CFrame
                        break
                    end
                end
            end
            cf = cf or pivotOf(node)
            if cf then KT.TweenTo(cf) end
        end)
        KT.Mode(tIsl, "Nhat Azure Ember", "CollectAzure", function(on)
            X.each(on, function()
                local root = X.root()
                local best, bd = nil, math.huge
                for _, f in ipairs(workspace:GetChildren()) do
                    if f.Name == "EmberTemplate" and f:FindFirstChild("Part") and root then
                        local d = (f.Part.Position - root.Position).Magnitude
                        if d < bd then best, bd = f.Part, d end
                    end
                end
                if best then
                    KT.status("nhat Azure Ember")
                    KT.topos(best.CFrame)
                else
                    KT.status("khong co Azure Ember")
                    task.wait(1)
                end
            end)
        end)

        -- PREHISTORIC ISLAND (Banana: bay toi, bao ve nui lua, diet golem, nhat xuong, nhat trung)
        KT.Section(tIsl, "Prehistoric Island")
        local function preCore()
            local map = workspace:FindFirstChild("Map")
            local pre = map and map:FindFirstChild("PrehistoricIsland")
            return pre and pre:FindFirstChild("Core")
        end
        local function preSkull()
            local core = preCore()
            local relic = core and core:FindFirstChild("PrehistoricRelic")
            return relic and relic:FindFirstChild("Skull")
        end
        KT.Button(tIsl, "Bay toi Prehistoric", function()
            local skull = preSkull()
            if skull then
                KT.TweenTo(CFrame.new(skull.Position))
                return
            end
            local node = island(NAMES.prehistoric)
            local cf = node and pivotOf(node)
            if cf then
                KT.TweenTo(cf + Vector3.new(0, 150, 0))
            else
                KT.Notify("Chua thay Prehistoric Island")
            end
        end)

        -- xoa dung nham (chi o may ban) de khong bi chay mau
        local function clearLava()
            local core = preCore()
            if not core then return end
            local il = core:FindFirstChild("InteriorLava")
            if il and il:IsA("Model") then il:Destroy() end
            for _, d in ipairs(core.Parent:GetDescendants()) do
                if d:IsA("BasePart") and d.Name:lower():find("lava") then d:Destroy() end
            end
        end
        -- tang da lua mau do (dang phun)
        local function redRock()
            local core = preCore()
            local rocks = core and core:FindFirstChild("VolcanoRocks")
            if not rocks then return nil end
            for _, m in ipairs(rocks:GetChildren()) do
                if m:IsA("Model") then
                    local r = m:FindFirstChild("volcanorock")
                    if r and r:IsA("MeshPart") then
                        local c = r.Color
                        if c == Color3.fromRGB(185, 53, 56) or c == Color3.fromRGB(185, 53, 57) then return r end
                    end
                end
            end
            return nil
        end
        -- cam vu khi theo loai roi bam Z X C V F
        local function useSkills(tip)
            local bp, ch = plr.Backpack, plr.Character
            if not ch then return end
            for _, t in ipairs(bp:GetChildren()) do
                if t:IsA("Tool") and t.ToolTip == tip then
                    t.Parent = ch
                    for _, k in ipairs({"Z", "X", "C", "V", "F"}) do
                        task.wait()
                        X.key(k)
                    end
                    t.Parent = bp
                    break
                end
            end
        end
        KT.Toggle(tIsl, "Dung Melee", "UseMelee", false)
        KT.Toggle(tIsl, "Dung Sword", "UseSword", false)
        KT.Toggle(tIsl, "Dung Gun", "UseGun", false)
        KT.Mode(tIsl, "Bao ve nui lua (Safe)", "DefendVolcano", function(on)
            local lastLava = 0
            X.each(on, function()
                X.haki()
                if tick() - lastLava > 2 then
                    lastLava = tick()
                    pcall(clearLava)
                end
                local rock = redRock()
                if rock then
                    KT.status("bao ve nui lua")
                    KT.topos(CFrame.new(rock.Position))
                    local root = X.root()
                    if root and (root.Position - rock.Position).Magnitude <= 3 then
                        if F.UseMelee then useSkills("Melee") end
                        if F.UseSword then useSkills("Sword") end
                        if F.UseGun then useSkills("Gun") end
                    end
                else
                    local skull = preSkull()
                    if skull then
                        KT.status("bay toi Prehistoric")
                        KT.topos(CFrame.new(skull.Position))
                    else
                        KT.status("chua thay Prehistoric Island")
                        task.wait(1)
                    end
                end
            end)
        end)
        KT.Toggle(tIsl, "Diet Golem / quai (aura)", "GolemAura", false, function(on)
            if not on then return end
            task.spawn(function()
                while F.GolemAura do
                    pcall(function() X.killAura(1500) end)
                    task.wait(0.2)
                end
            end)
        end)
        KT.Mode(tIsl, "Nhat xuong DinoBone", "CollectDinoBone", function(on)
            local cache, last = nil, 0
            X.each(on, function()
                if not (cache and cache.Parent) and tick() - last > 1 then
                    last = tick()
                    cache = nil
                    local root = X.root()
                    local bd = math.huge
                    for _, p in ipairs(workspace:GetDescendants()) do
                        if p:IsA("BasePart") and p.Name == "DinoBone" and root then
                            local d = (p.Position - root.Position).Magnitude
                            if d < bd then cache, bd = p, d end
                        end
                    end
                end
                if cache and cache.Parent then
                    KT.status("nhat DinoBone")
                    KT.topos(CFrame.new(cache.Position))
                else
                    KT.status("khong thay DinoBone")
                    task.wait(0.5)
                end
            end)
        end)
        KT.Mode(tIsl, "Nhat trung rong (Dragon Egg)", "CollectEgg", function(on)
            X.each(on, function()
                local core = preCore()
                local eggs = core and core:FindFirstChild("SpawnedDragonEggs")
                local list = eggs and eggs:GetChildren() or {}
                local root = X.root()
                local egg, bd = nil, math.huge
                for _, e in ipairs(list) do
                    if e:IsA("Model") and e.PrimaryPart and root then
                        local d = (e.PrimaryPart.Position - root.Position).Magnitude
                        if d < bd then egg, bd = e, d end
                    end
                end
                if egg then
                    KT.status("nhat trung rong")
                    KT.topos(egg.PrimaryPart.CFrame)
                    if root and (root.Position - egg.PrimaryPart.Position).Magnitude <= 3 then
                        VIM:SendKeyEvent(true, Enum.KeyCode.E, false, game)
                        task.wait(1.5)
                        VIM:SendKeyEvent(false, Enum.KeyCode.E, false, game)
                    end
                else
                    KT.status("khong co trung rong")
                    task.wait(1)
                end
            end)
        end)

        -- LEVIATHAN / FROZEN DIMENSION (Banana + Vxeze)
        KT.Section(tIsl, "Leviathan / Frozen Dimension")
        local chipLbl = KT.Label(tIsl, "Leviathan: ...")
        task.spawn(function()
            while task.wait(2) do
                pcall(function()
                    local r = KT.Fire("InfoLeviathan", "1")
                    local txt
                    if r == 5 then
                        txt = "Leviathan dang o ngoai bien"
                    elseif r == 0 or r == nil then
                        txt = "chua biet"
                    else
                        txt = "Mua: " .. tostring(r)
                    end
                    chipLbl.Text = "Leviathan: " .. txt
                end)
            end
        end)
        KT.Button(tIsl, "Mua Leviathan Chip", function()
            KT.Fire("InfoLeviathan", "2")
            KT.Notify("Da gui lenh mua Leviathan Chip")
        end)
        KT.Button(tIsl, "Bay toi Frozen Dimension", function()
            local node = island(NAMES.frozen)
            local cf = node and pivotOf(node)
            if cf then
                KT.TweenTo(cf)
            else
                KT.Notify("Chua thay Frozen Dimension")
            end
        end)
    end
end
print("[Ktion] Phan 10 OK - san bien")

KT.FinishUI()
KT.Log("v4.2 san sang | Sea " .. tostring(KT.Sea) .. " | danh nhanh " .. (KT.hasNet and "co" or "khong"))
KT.Notify("Ktion Hub v4.2 da san sang")
print("[Ktion] v4.2 san sang")
