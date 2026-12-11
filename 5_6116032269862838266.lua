--[[
    ProjectYielding / BFMain • Việt Hoá — Nút chuyển VI/EN gắn mép trái  (v6)
    Lớp dịch giao diện cho hub, KHÔNG sửa logic gốc của hub.

    v6 — thêm bộ DIỆT POPUP CREDITS:
      • Tự bấm "I know it! (Close Popup)" ngay khi popup credits của hub hiện ra,
        không bấm được thì ẩn luôn khung popup (chặn hiển thị).
      • Canh chừng liên tục: popup hiện lại lúc nào là tắt lúc đó.
      • Tắt trong Config.KillCreditsPopup = false nếu muốn popup hiện như cũ.
      • Im lặng mặc định; muốn thấy thông báo thì bật Config.KillCreditsToast = true.

    v5 — giữ nguyên toàn bộ phần dịch của v4.1 (từ điển 90 mục + 116 cụm,
    bộ thay theo nguyên cụm, cache, nhận diện hub, tự gắn lại UI):

      • BỎ thanh Dynamic nằm giữa màn hình.
      • Thay bằng MỘT nút nhỏ gắn mép trái màn hình: VI | EN.
          - VI  = dịch sang tiếng Việt
          - EN  = trả về chữ gốc của hub
      • Kéo lên/xuống để đổi vị trí dọc theo mép trái, tự lưu lại lần sau.
      • RightCtrl = đổi nhanh VI <-> EN
      • RightShift = ẩn nút (thu về một vạch nhỏ ở mép trái), bấm lại để hiện
      • Animation: trượt vào lúc mở, cục chọn trượt Back easing + squash,
        ripple khi bấm, viền sáng lên khi rê chuột, toast trượt ra.
        KHÔNG có hiệu ứng sáng chạy liên tục (giữ như yêu cầu v4.1).

    Nhận diện hub: quét mọi ScreenGui mới (theo tên hoặc theo từ khoá trong
    từ điển) nên không phụ thuộc tên GUI của bản loader nào.
--]]

local Players      = game:GetService('Players')
local CoreGui      = game:GetService('CoreGui')
local TweenService = game:GetService('TweenService')
local UIS          = game:GetService('UserInputService')

--====================== CONFIG ======================--
local Config = {
    StartInVietnamese = true,
    StartActive       = true,                          -- luôn theo dõi text của hub
    Hotkey            = Enum.KeyCode.RightControl,     -- đổi nhanh VI <-> EN
    HideKey           = Enum.KeyCode.RightShift,       -- ẩn / hiện nút

    Accent            = Color3.fromRGB(86, 226, 178),  -- màu VI (xanh ngọc)
    Accent2           = Color3.fromRGB(62, 176, 255),  -- màu VI (xanh dương)
    IdleColor         = Color3.fromRGB(92, 100, 130),  -- màu EN (xám)

    EdgeX             = 8,                             -- cách mép trái
    Width             = 108,
    Height            = 40,
    AnimSpeed         = 1,                             -- 0.6 = nhanh hơn, 1.4 = chậm hơn
    ShowToast         = true,

    SaveFile          = 'BFMainVietHoa_v5.txt',
    LoaderURL         = 'https://gitlab.com/zkay404-group/ProjectYielding/-/raw/main/BFMain',

    -- tự tắt / chặn popup "[Project Yielding] Credits Notice!" của hub
    KillCreditsPopup  = true,
    KillCreditsToast  = false,                         -- true = hiện toast mỗi lần tắt popup
    PopupFastScan     = 20,                            -- quét nhanh trong bao nhiêu giây đầu
    PopupSlowScan     = 2,                             -- sau đó quét mỗi N giây
}
--====================================================--

local SP = Config.AnimSpeed or 1

local playerGui = Players.LocalPlayer:WaitForChild('PlayerGui')
local env = getgenv and getgenv() or _G
if env.MoondietyTranslationCleanup then pcall(env.MoondietyTranslationCleanup) end
if env.MatrixTranslationCleanup then pcall(env.MatrixTranslationCleanup) end

local roots = { playerGui, CoreGui }
if gethui then
    local ok, h = pcall(gethui)
    if ok and h and h ~= CoreGui and h ~= playerGui then table.insert(roots, h) end
end


--====================== TỪ ĐIỂN ======================--
local dict = {
['Info And Status']='Thông tin và trạng thái', ['Farming']='Cày cuốc', ['Setting']='Cài đặt', ['Fishing']='Câu cá', ['Quest And Item']='Nhiệm vụ và vật phẩm', ['Sea Event']='Sự kiện biển', ['Volcano Event']='Sự kiện núi lửa', ['Mirage And Race']='Đảo bí ẩn và tộc', ['Stats And Esp']='Chỉ số và ESP', ['Fruit And Raid']='Trái ác quỷ và Raid', ['Local Player']='Nhân vật', ['Teleport']='Dịch chuyển', ['Shopping']='Cửa hàng', ['Miscellaneous']='Khác', ['Dojo']='Võ đường', ['Droco Trial']='Thử thách Draco', ['Volcano Crafting']='Chế tạo núi lửa', ['Prehistoric Island']='Đảo tiền sử', ['Mirage Island']='Đảo bí ẩn', ['FullMoon Status']='Trạng thái trăng tròn', ['Races V2 And V3']='Tộc V2 và V3', ['Trial Race V4']='Thử thách tộc V4', ['Stats']='Chỉ số', ['Stats Value']='Số điểm cộng', ['Fruit']='Trái ác quỷ', ['Stock Fruit']='Trái đang bán', ['Advance Fruit Stock']='Kho trái nâng cao', ['Normal Fruit Stock']='Kho trái thường', ['Error while retrieving data.']='Lỗi khi lấy dữ liệu.', ['Raid']='Đột kích', ['Dungeon']='Hầm ngục', ['Combat']='Chiến đấu', ['Quest Player']='Nhiệm vụ người chơi', ['Local Player Setting']='Cài đặt nhân vật', ['Sea']='Biển', ['Island']='Đảo', ['Portal']='Cổng', ['Shop']='Cửa hàng', ['Fighting Style']='Võ thuật', ['Accessories']='Phụ kiện', ['Weapon']='Vũ khí', ['Fragment']='Mảnh vỡ', ['Server']='Máy chủ', ['GUI']='Giao diện', ['Boost FPS']='Tăng FPS', ['Other']='Khác', ['ChangeBusoStage']='Đổi cấp Haki vũ trang', ['Turn on Time']='Bật thời gian đã chọn', ['Turn on increase Boats']='Bật tăng tốc thuyền', ['Turn on Low CPU']='Giảm tải CPU', ['Turn on Fast Mode']='Bật chế độ nhanh', ['Turn on RTX Mode']='Bật chế độ RTX', ['Turn on Full Bright']='Bật sáng tối đa', ['Remove Sky Fog']='Xóa sương mù', ['Rain Fruits (Client)']='Mưa trái ác quỷ (hiển thị cục bộ)', ['Set Pirate Team']='Chọn phe hải tặc', ['Set Marine Team']='Chọn phe hải quân', ['Unlock All Portals']='Mở tất cả cổng', ['Select Haki States']='Chọn cấp Haki', ['Turn on Walk on Water']='Bật đi trên nước', ['Turn on Ice Walk']='Bật đi trên băng', ['Disable Leader Board GUI']='Ẩn bảng xếp hạng', ['Redeem All Codes']='Nhập tất cả code', ['Rejoin Server']='Vào lại máy chủ', ['Hop Server']='Đổi máy chủ', ['Hop to Lowest Players']='Đổi sang máy chủ ít người nhất', ['Hop to Lowest Pings Server']='Đổi sang máy chủ ping thấp nhất', ['Input Job Id']='Nhập Job ID', ['Copy Job ID']='Sao chép Job ID', ['Open Awakenings Expert']='Mở chuyên gia thức tỉnh', ['Open Title Selection']='Mở chọn danh hiệu', ['Dash No Cooldown']='Lướt không hồi chiêu', ['Enable Fly']='Bật bay', ['Speed Fly Mode']='Tốc độ bay', ['Ignore Same Teams']='Bỏ qua cùng phe', ['Accept Allies']='Chấp nhận đồng minh', ['Get Fruit In Inventory Below 1M']='Lấy trái dưới 1 triệu trong kho', ['Kill Aura']='Tự diệt quái xung quanh', ['Change Transparency can see']='Điều chỉnh độ trong suốt để dễ nhìn', ['Swap Drago Race']='Đổi tộc Draco', ['Look Moon + Auto V3']='Nhìn trăng và tự bật V3', ['Talk With Stone']='Nói chuyện với phiến đá', ['All Players On Server']='Tất cả người chơi trong máy chủ', ['Aimbot Status']='Trạng thái tự ngắm', ['Aimbot Method Skills']='Tự ngắm kỹ năng', ['Aimbot Camera Closet Players']='Tự ngắm người gần camera', ['Instance Energy [ INF ]']='Năng lượng vô hạn', ['Instance Soru [ INF ]']='Soru vô hạn', ['Instance Mink V3 [ INF ]']='Mink V3 vô hạn', ['Instance Observation Range [ INF ]']='Tầm quan sát vô hạn'
}

local phrases = {
{'Prehistoric Island','Đảo tiền sử'}, {'Mirage Island','Đảo bí ẩn'}, {'Dragon Eggs','trứng rồng'}, {'Dino Bones','xương khủng long'}, {'Volcanic Magnet','nam châm núi lửa'}, {'Volcano Event','sự kiện núi lửa'}, {'Dragon Dojo','võ đường rồng'}, {'Advanced Fruit Dealer','đại lý trái nâng cao'}, {'Highest Point','điểm cao nhất'}, {'Mirage Chest','rương đảo bí ẩn'}, {'Race Doors','cửa tộc'}, {'Temple of Time','đền thời gian'}, {'Ancient Clock','đồng hồ cổ'}, {'Ancient One','người cổ đại'}, {'Legendary Sword','kiếm huyền thoại'}, {'Haki Color','màu Haki'}, {'Sea Event Island','đảo sự kiện biển'}, {'Advanced Dealer','đại lý nâng cao'}, {'Player Quest','nhiệm vụ người chơi'}, {'Select Players','người chơi đã chọn'}, {'Blox Fruit','trái ác quỷ'}, {'Refund Stats','đặt lại chỉ số'}, {'Reroll Race','đổi tộc ngẫu nhiên'}, {'Safe Mode','chế độ an toàn'}, {'Next Island','đảo tiếp theo'}, {'Raid Chip','chip Raid'}, {'Microchip Law','chip Law'}, {'Tween To','di chuyển đến'}, {'Tween to','di chuyển đến'}, {'Teleport To','dịch chuyển đến'}, {'Teleport to','dịch chuyển đến'}, {'Auto','Tự động'}, {'Select','Chọn'}, {'Upgrade','nâng cấp'}, {'Collect','thu thập'}, {'Find','tìm'}, {'Start','bắt đầu'}, {'Complete','hoàn thành'}, {'Train','luyện'}, {'Craft','chế tạo'}, {'Buy','mua'}, {'Kill','tiêu diệt'}, {'Store','cất'}, {'Drop','thả'}, {'Random','quay ngẫu nhiên'}, {'Travel','đến'}, {'Teleport','dịch chuyển'}, {'Tween','di chuyển'}, {'Status','trạng thái'}, {'Esp','ESP'}, {'Player','người chơi'}, {'Chest','rương'}, {'Fruit','trái ác quỷ'}, {'Flower','hoa'}, {'Berry','quả mọng'}, {'Island','đảo'}, {'Melee','võ thuật'}, {'Swords','kiếm'}, {'Sword','kiếm'}, {'Gun','súng'}, {'Defense','phòng thủ'}, {'Gear','bánh răng'}, {'Pull Lever','kéo cần gạt'}, {'Look At Moon','nhìn trăng'}, {'Awakening','thức tỉnh'}, {'Enable','bật'}, {'Get','lấy'}, {'Reset','đặt lại'}, {'False','Không'}, {'True','Có'}, {'Moon','Trăng'}, {'Next Night','Đêm tiếp theo'}, {'Sea','Biển'}, {'Exit','lối thoát'}, {'Spectate','quan sát'}, {'Aim Method','cách ngắm'}, {'Time','thời gian'}, {'Open','mở'}, {'Farm','cày'}, {'Boss','boss'}, {'Mastery','thông thạo'}, {'Level','cấp độ'}, {'Attack','tấn công'}, {'Skill','kỹ năng'}, {'Skills','kỹ năng'}, {'Fast','nhanh'}, {'Speed','tốc độ'}, {'Boat','thuyền'}, {'Fishing','câu cá'}, {'Quest','nhiệm vụ'}, {'Material','nguyên liệu'}, {'Chest','rương'}, {'Hop','đổi máy chủ'}, {'Health','máu'}, {'Distance','khoảng cách'}, {'Weapon','vũ khí'}, {'Refresh','làm mới'}, {'Stop','dừng'}, {'Enable','bật'}, {'Disable','tắt'}, {'Patch','vá'}, {'After','sau'}, {'When','khi'}, {'All','tất cả'}, {'Method','phương thức'}, {'Human','người'}, {'Angel','thiên thần'}, {'FishMan','người cá'}, {'Black Leg','Hắc Cước'}, {'ElectricClaw','Vuốt Điện'}, {'DragonTalon','Long Trảo'}, {'Fishman Karate','Karate Người Cá'}, {'Buso','Haki vũ trang'}, {'Ken','Haki quan sát'}, {'Geppo','nhảy trên không'}, {'Soru','lướt nhanh'}
}

-- bỏ cụm trùng + ưu tiên cụm dài thay trước
do
    local seen, list = {}, {}
    for _, p in ipairs(phrases) do
        if p[1] and p[1] ~= '' and not seen[p[1]] then
            seen[p[1]] = true
            table.insert(list, p)
        end
    end
    table.sort(list, function(a, b) return #a[1] > #b[1] end)
    phrases = list
end

local lowerDict = {}
for k, v in pairs(dict) do
    local lk = string.lower(k)
    if lowerDict[lk] == nil then lowerDict[lk] = v end
end

--====================== DỊCH =========================--
local active = Config.StartActive
local vietnamese = Config.StartInVietnamese
local collapsed = false
local tracked = setmetatable({}, { __mode = 'k' })
local connections = {}
local transCache = {}
local cacheCount = 0

local function connect(signal, fn)
    if not signal then return end
    local c = signal:Connect(fn)
    table.insert(connections, c)
    return c
end

local function isWordChar(c)
    return c ~= '' and c:match('[%w_]') ~= nil
end

-- thay nguyên cụm, không thay khi nằm giữa một từ khác
local function replaceWord(s, from, to)
    local out, i, n = {}, 1, #from
    while true do
        local a, b = string.find(s, from, i, true)
        if not a then break end
        local before = a > 1 and s:sub(a - 1, a - 1) or ''
        local after = b < #s and s:sub(b + 1, b + 1) or ''
        if not isWordChar(before) and not isWordChar(after) then
            out[#out + 1] = s:sub(i, a - 1)
            out[#out + 1] = to
        else
            out[#out + 1] = s:sub(i, b)
        end
        i = b + 1
    end
    out[#out + 1] = s:sub(i)
    return table.concat(out)
end

local function translate(s)
    if type(s) ~= 'string' or s == '' then return s end
    local hit = transCache[s]
    if hit then return hit end

    local out = dict[s] or lowerDict[string.lower(s)]
    if not out then
        out = s
        for _, p in ipairs(phrases) do
            if string.find(out, p[1], 1, true) then
                out = replaceWord(out, p[1], p[2])
            end
        end
    end

    if cacheCount > 4000 then
        transCache = {}
        cacheCount = 0
    end
    transCache[s] = out
    cacheCount = cacheCount + 1
    return out
end

local function isText(o)
    return o:IsA('TextLabel') or o:IsA('TextButton') or o:IsA('TextBox')
end

local function apply(o, r)
    if not active or not o.Parent then return end
    local v = vietnamese and translate(r.original) or r.original
    if o.Text ~= v then
        r.writing = true
        o.Text = v
        r.writing = false
    end
end

local function track(o)
    if not isText(o) or o:IsA('TextBox') or tracked[o] then return end
    local r = { original = o.Text }
    tracked[o] = r
    connect(o:GetPropertyChangedSignal('Text'), function()
        if not r.writing then
            r.original = o.Text
            apply(o, r)
        end
    end)
    apply(o, r)
end

local function applyAll()
    for o, r in pairs(tracked) do
        pcall(apply, o, r)
    end
end

local function restoreAll()
    for o, r in pairs(tracked) do
        if o.Parent then
            pcall(function()
                if o.Text ~= r.original then o.Text = r.original end
            end)
        end
    end
end

--====================== HÀM ANIMATION ================--
local function tween(obj, t, style, dir, props)
    if not obj then return nil end
    local tw = TweenService:Create(obj, TweenInfo.new((t or 0.25) * SP, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
end

local function ripple(btn, x, y, maxSize)
    if not btn then return end
    local r = Instance.new('Frame')
    r.AnchorPoint = Vector2.new(0.5, 0.5)
    r.Position = UDim2.fromOffset(x or btn.AbsoluteSize.X * 0.5, y or btn.AbsoluteSize.Y * 0.5)
    r.Size = UDim2.fromOffset(6, 6)
    r.BackgroundColor3 = Color3.new(1, 1, 1)
    r.BackgroundTransparency = 0.6
    r.BorderSizePixel = 0
    r.ZIndex = 7
    r.Parent = btn
    Instance.new('UICorner', r).CornerRadius = UDim.new(1, 0)
    local s = maxSize or 56
    TweenService:Create(r, TweenInfo.new(0.42 * SP, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Size = UDim2.fromOffset(s, s),
        BackgroundTransparency = 1,
    }):Play()
    task.delay(0.5, function()
        if r and r.Parent then r:Destroy() end
    end)
end

--====================== GIAO DIỆN ====================--
-- dọn UI của bản cũ nếu chạy lại (không đụng vào GUI của hub)
for _, root in ipairs(roots) do
    pcall(function()
        for _, obj in ipairs(root:GetChildren()) do
            if obj:IsA('ScreenGui') and (obj.Name == 'MoondietyVietHoaUI' or obj.Name == 'BFMainVietHoaUI') then
                pcall(function() obj:Destroy() end)
            end
        end
    end)
end

local gui = Instance.new('ScreenGui')
gui.Name = 'BFMainVietHoaUI'
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 100000
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local parented = pcall(function() gui.Parent = roots[#roots] end)
if not parented or not gui.Parent then gui.Parent = playerGui end

local function viewSize()
    local cam = workspace.CurrentCamera
    if cam then return cam.ViewportSize end
    return gui.AbsoluteSize
end

local DOCK_W = Config.Width
local DOCK_H = Config.Height
local PAD    = 4
local TAB_W  = math.floor((DOCK_W - PAD * 2) / 2)
local IND_H  = DOCK_H - PAD * 2
local EDGE_X = Config.EdgeX
local HIDE_X = -(DOCK_W + 12)

--====================== THÂN NÚT =====================--
local dock = Instance.new('Frame')
dock.Name = 'Dock'
dock.AnchorPoint = Vector2.new(0, 0.5)
dock.Size = UDim2.fromOffset(DOCK_W, DOCK_H)
dock.Position = UDim2.fromOffset(HIDE_X, 0)
dock.BackgroundColor3 = Color3.fromRGB(19, 21, 31)
dock.BorderSizePixel = 0
dock.ClipsDescendants = false
dock.ZIndex = 5
dock.Parent = gui
Instance.new('UICorner', dock).CornerRadius = UDim.new(0, math.floor(DOCK_H / 2))

local dockGrad = Instance.new('UIGradient')
dockGrad.Color = ColorSequence.new(Color3.fromRGB(33, 36, 52), Color3.fromRGB(14, 15, 23))
dockGrad.Rotation = 90
dockGrad.Parent = dock

local dockStroke = Instance.new('UIStroke')
dockStroke.Color = Color3.fromRGB(126, 140, 198)
dockStroke.Transparency = 0.45
dockStroke.Thickness = 1
dockStroke.Parent = dock

local dockScale = Instance.new('UIScale')
dockScale.Scale = 1
dockScale.Parent = dock

-- cục chọn trượt VI / EN
local ind = Instance.new('Frame')
ind.Name = 'Indicator'
ind.Position = UDim2.fromOffset(PAD, PAD)
ind.Size = UDim2.fromOffset(TAB_W, IND_H)
ind.BackgroundColor3 = Config.Accent
ind.BorderSizePixel = 0
ind.ClipsDescendants = true
ind.ZIndex = 2
ind.Parent = dock
Instance.new('UICorner', ind).CornerRadius = UDim.new(0, math.floor(IND_H / 2))

local indGrad = Instance.new('UIGradient')
indGrad.Color = ColorSequence.new(Config.Accent, Config.Accent2)
indGrad.Rotation = 12
indGrad.Parent = ind

local indStroke = Instance.new('UIStroke')
indStroke.Color = Color3.fromRGB(210, 235, 255)
indStroke.Transparency = 0.72
indStroke.Thickness = 1
indStroke.Parent = ind

-- lớp phủ xám của trạng thái EN (mờ dần cho mượt)
local indEn = Instance.new('Frame')
indEn.Name = 'EnSkin'
indEn.AnchorPoint = Vector2.new(0.5, 0.5)
indEn.Position = UDim2.fromScale(0.5, 0.5)
indEn.Size = UDim2.fromScale(1, 1)
indEn.BackgroundColor3 = Config.IdleColor
indEn.BorderSizePixel = 0
indEn.BackgroundTransparency = 1
indEn.ZIndex = 3
indEn.Parent = ind
Instance.new('UICorner', indEn).CornerRadius = UDim.new(1, 0)

local indEnGrad = Instance.new('UIGradient')
indEnGrad.Color = ColorSequence.new(Color3.fromRGB(104, 112, 142), Color3.fromRGB(62, 68, 94))
indEnGrad.Rotation = 12
indEnGrad.Parent = indEn

-- hai tab
local function makeTab(text, x)
    local b = Instance.new('TextButton')
    b.Size = UDim2.fromOffset(TAB_W, IND_H)
    b.Position = UDim2.fromOffset(x, PAD)
    b.BackgroundTransparency = 1
    b.Text = text
    b.TextSize = 13
    b.Font = Enum.Font.GothamBold
    b.TextColor3 = Color3.fromRGB(152, 162, 194)
    b.AutoButtonColor = false
    b.ClipsDescendants = true
    b.ZIndex = 4
    b.Parent = dock
    return b
end

local vi = makeTab('VI', PAD)
local en = makeTab('EN', PAD + TAB_W)

-- toast trượt ra bên phải nút
local toast = Instance.new('TextLabel')
toast.Name = 'Toast'
toast.AnchorPoint = Vector2.new(0, 0.5)
toast.Position = UDim2.new(1, -6, 0.5, 0)
toast.Size = UDim2.fromOffset(228, 34)
toast.BackgroundColor3 = Color3.fromRGB(13, 15, 23)
toast.BackgroundTransparency = 1
toast.BorderSizePixel = 0
toast.Text = ''
toast.TextSize = 12
toast.Font = Enum.Font.GothamMedium
toast.TextColor3 = Color3.fromRGB(230, 237, 255)
toast.TextTransparency = 1
toast.TextWrapped = true
toast.TextXAlignment = Enum.TextXAlignment.Left
toast.ZIndex = 9
toast.Parent = dock
Instance.new('UICorner', toast).CornerRadius = UDim.new(0, 12)
do
    local pad = Instance.new('UIPadding')
    pad.PaddingLeft = UDim.new(0, 10)
    pad.PaddingRight = UDim.new(0, 8)
    pad.Parent = toast
end

-- vạch nhỏ ở mép trái khi ẩn nút
local nub = Instance.new('TextButton')
nub.Name = 'Nub'
nub.AnchorPoint = Vector2.new(0, 0.5)
nub.Size = UDim2.fromOffset(12, 62)
nub.Position = UDim2.fromOffset(-3, 0)
nub.BackgroundColor3 = Config.Accent
nub.BorderSizePixel = 0
nub.Text = ''
nub.AutoButtonColor = false
nub.Visible = false
nub.ZIndex = 6
nub.Parent = gui
Instance.new('UICorner', nub).CornerRadius = UDim.new(0, 6)

local nubGrad = Instance.new('UIGradient')
nubGrad.Color = ColorSequence.new(Config.Accent, Config.Accent2)
nubGrad.Rotation = 90
nubGrad.Parent = nub

do
    local dot = Instance.new('Frame')
    dot.Size = UDim2.fromOffset(3, 16)
    dot.AnchorPoint = Vector2.new(0, 0.5)
    dot.Position = UDim2.new(0.5, 1, 0.5, 0)
    dot.BackgroundColor3 = Color3.new(1, 1, 1)
    dot.BackgroundTransparency = 0.35
    dot.BorderSizePixel = 0
    dot.ZIndex = 7
    dot.Parent = nub
    Instance.new('UICorner', dot).CornerRadius = UDim.new(1, 0)
end

--====================== MÀU / TRẠNG THÁI =============--
local function colorTo(o, col, t)
    if not o then return end
    TweenService:Create(o, TweenInfo.new((t or 0.2) * SP, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        TextColor3 = col,
    }):Play()
end

local function refreshTabs(instant)
    if instant then
        vi.TextColor3 = vietnamese and Color3.new(1, 1, 1) or Color3.fromRGB(152, 162, 194)
        en.TextColor3 = vietnamese and Color3.fromRGB(152, 162, 194) or Color3.new(1, 1, 1)
        vi.TextSize = vietnamese and 14 or 12
        en.TextSize = vietnamese and 12 or 14
    else
        colorTo(vi, vietnamese and Color3.new(1, 1, 1) or Color3.fromRGB(152, 162, 194), 0.2)
        colorTo(en, vietnamese and Color3.fromRGB(152, 162, 194) or Color3.new(1, 1, 1), 0.2)
        tween(vi, 0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { TextSize = vietnamese and 14 or 12 })
        tween(en, 0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { TextSize = vietnamese and 12 or 14 })
    end
end

local function popDock(scale)
    if not dockScale then return end
    TweenService:Create(dockScale, TweenInfo.new(0.1 * SP, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Scale = scale,
    }):Play()
    task.delay(0.12 * SP, function()
        if not dockScale or not dockScale.Parent then return end
        TweenService:Create(dockScale, TweenInfo.new(0.3 * SP, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Scale = 1,
        }):Play()
    end)
end

--====================== LƯU / ĐỌC TRẠNG THÁI =========--
local dockY = 200
local hidden = false

local function saveState()
    if not writefile then return end
    pcall(function()
        writefile(Config.SaveFile, table.concat({
            tostring(vietnamese), tostring(hidden), tostring(math.floor(dockY)),
        }, '|'))
    end)
end

local function loadState()
    if not (readfile and isfile) then return nil end
    local ok, data = pcall(function()
        if not isfile(Config.SaveFile) then return nil end
        return readfile(Config.SaveFile)
    end)
    if not ok or not data or data == '' then return nil end
    local viS, hiS, yS = string.match(data, '([^|]*)|([^|]*)|([^|]*)')
    if not viS then return nil end
    return viS == 'true', hiS == 'true', tonumber(yS)
end

--====================== TOAST ========================--
local toastTween
local toastToken = 0

local function showToast(msg)
    if not Config.ShowToast then return end
    toast.Text = msg
    toastToken = toastToken + 1
    local token = toastToken
    if toastTween then pcall(function() toastTween:Cancel() end) end

    toast.Position = UDim2.new(1, -10, 0.5, 0)
    toast.TextTransparency = 1
    toast.BackgroundTransparency = 1

    toastTween = TweenService:Create(toast, TweenInfo.new(0.28 * SP, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Position = UDim2.new(1, 10, 0.5, 0),
        TextTransparency = 0,
        BackgroundTransparency = 0.12,
    })
    toastTween:Play()

    task.delay(2.2, function()
        if token ~= toastToken then return end
        TweenService:Create(toast, TweenInfo.new(0.34 * SP, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            Position = UDim2.new(1, -6, 0.5, 0),
            TextTransparency = 1,
            BackgroundTransparency = 1,
        }):Play()
    end)
end

--====================== ĐỔI NGÔN NGỮ =================--
local indTween
local squashToken = 0

local function slideIndicator(v)
    local targetX = v and PAD or (PAD + TAB_W)
    if indTween then pcall(function() indTween:Cancel() end) end
    indTween = TweenService:Create(ind, TweenInfo.new(0.36 * SP, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Position = UDim2.fromOffset(targetX, PAD),
    })
    indTween:Play()

    -- squash & stretch dọc theo hướng trượt
    squashToken = squashToken + 1
    local token = squashToken
    TweenService:Create(ind, TweenInfo.new(0.12 * SP, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Size = UDim2.fromOffset(TAB_W + 10, IND_H - 4),
    }):Play()
    task.delay(0.14 * SP, function()
        if token ~= squashToken or not ind.Parent then return end
        TweenService:Create(ind, TweenInfo.new(0.26 * SP, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Size = UDim2.fromOffset(TAB_W, IND_H),
        }):Play()
    end)
end

local function setLang(v, silent)
    vietnamese = v
    active = true

    slideIndicator(v)
    TweenService:Create(indEn, TweenInfo.new(0.26 * SP, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        BackgroundTransparency = v and 1 or 0,
    }):Play()
    refreshTabs(false)
    applyAll()

    if not silent then
        popDock(v and 1.06 or 0.94)
        showToast(v and 'Đã chuyển sang Tiếng Việt' or 'Đã trả về chữ gốc')
    end
    saveState()
end

--====================== ẨN / HIỆN ====================--
local function anchorY(y)
    local view = viewSize()
    local half = DOCK_H * 0.5
    local minY = half + 10
    local maxY = math.max(minY, view.Y - half - 10)
    return math.clamp(y, minY, maxY)
end

local function setHidden(v, silent)
    hidden = v
    if v then
        nub.Position = UDim2.fromOffset(-3, dockY)
        nub.Visible = true
        nub.BackgroundTransparency = 1
        tween(nub, 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { BackgroundTransparency = 0 })
        tween(dock, 0.24 * SP, Enum.EasingStyle.Quad, Enum.EasingDirection.In, {
            Position = UDim2.fromOffset(HIDE_X, dockY),
        })
    else
        nub.Visible = true
        tween(nub, 0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { BackgroundTransparency = 1 })
        task.delay(0.2, function()
            if not hidden then nub.Visible = false end
        end)
        tween(dock, 0.36 * SP, Enum.EasingStyle.Back, Enum.EasingDirection.Out, {
            Position = UDim2.fromOffset(EDGE_X, dockY),
        })
    end
    if not silent and not v then showToast('Đã hiện lại nút VI/EN') end
    saveState()
end

--====================== KÉO LÊN / XUỐNG ===============--
local dragging  = false
local dragMoved = false
local dragStartY = 0
local dragOriginY = 0

local function startDrag(input)
    if input.UserInputType ~= Enum.UserInputType.MouseButton1
        and input.UserInputType ~= Enum.UserInputType.Touch then return end
    if hidden then return end
    dragging = true
    dragMoved = false
    dragStartY = input.Position.Y
    dragOriginY = dockY
end

connect(dock.InputBegan, startDrag)
connect(vi.InputBegan, startDrag)
connect(en.InputBegan, startDrag)

connect(UIS.InputChanged, function(input)
    if not dragging then return end
    if input.UserInputType ~= Enum.UserInputType.MouseMovement
        and input.UserInputType ~= Enum.UserInputType.Touch then return end
    local dy = input.Position.Y - dragStartY
    if math.abs(dy) > 4 then dragMoved = true end
    if dragMoved then
        dockY = anchorY(dragOriginY + dy)
        dock.Position = UDim2.fromOffset(EDGE_X, dockY)
        dockStroke.Transparency = 0.15
    end
end)

connect(UIS.InputEnded, function(input)
    if not dragging then return end
    if input.UserInputType ~= Enum.UserInputType.MouseButton1
        and input.UserInputType ~= Enum.UserInputType.Touch then return end
    dragging = false
    dockStroke.Transparency = 0.45
    if dragMoved then
        dockY = anchorY(dockY)
        tween(dock, 0.24 * SP, Enum.EasingStyle.Back, Enum.EasingDirection.Out, {
            Position = UDim2.fromOffset(EDGE_X, dockY),
        })
        saveState()
        task.delay(0.16, function() dragMoved = false end)
    end
end)

--====================== SỰ KIỆN ======================--
connect(vi.Activated, function()
    if dragMoved then return end
    ripple(vi, TAB_W * 0.5, IND_H * 0.5, 52)
    if vietnamese then return end
    setLang(true)
end)

connect(en.Activated, function()
    if dragMoved then return end
    ripple(en, TAB_W * 0.5, IND_H * 0.5, 52)
    if not vietnamese then return end
    setLang(false)
end)

connect(nub.Activated, function()
    setHidden(false)
end)

connect(vi.MouseEnter, function()
    if not vietnamese then colorTo(vi, Color3.fromRGB(224, 232, 255), 0.16) end
end)
connect(vi.MouseLeave, function()
    if not vietnamese then colorTo(vi, Color3.fromRGB(152, 162, 194), 0.16) end
end)
connect(en.MouseEnter, function()
    if vietnamese then colorTo(en, Color3.fromRGB(224, 232, 255), 0.16) end
end)
connect(en.MouseLeave, function()
    if vietnamese then colorTo(en, Color3.fromRGB(152, 162, 194), 0.16) end
end)

connect(dock.MouseEnter, function()
    tween(dockStroke, 0.2 * SP, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { Transparency = 0.18 })
end)
connect(dock.MouseLeave, function()
    tween(dockStroke, 0.28 * SP, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { Transparency = 0.45 })
end)

connect(UIS.InputBegan, function(input, processed)
    if processed then return end
    if input.KeyCode == Config.Hotkey then
        setLang(not vietnamese)
    elseif input.KeyCode == Config.HideKey then
        setHidden(not hidden)
    end
end)

--====================== NHẬN DIỆN HUB ================--
local targets = setmetatable({}, { __mode = 'k' })

local HINTS = { 'hub', 'moon', 'diety', 'beyond', 'yield', 'cheat', 'script', 'panel', 'menu', 'loader' }

local function nameLooksHub(root)
    local n = string.lower(root.Name)
    for _, k in ipairs(HINTS) do
        if string.find(n, k, 1, true) then return true end
    end
    return false
end

local function textLooksHub(root)
    local hits = 0
    for _, obj in ipairs(root:GetDescendants()) do
        if isText(obj) and not obj:IsA('TextBox') then
            local t = obj.Text
            if t ~= '' and (dict[t] or lowerDict[string.lower(t)]) then
                hits = hits + 1
                if hits >= 2 then return true end
            end
        end
    end
    return false
end

local function flashStroke()
    tween(dockStroke, 0.16 * SP, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { Transparency = 0.05 })
    task.delay(0.55, function()
        tween(dockStroke, 0.45 * SP, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { Transparency = 0.45 })
    end)
end

local function attachRoot(root)
    if not root or root == gui or root.Name == gui.Name then return end
    if root.Name == 'MatrixLanguageSwitch' then return end
    if targets[root] then return end
    if not (nameLooksHub(root) or textLooksHub(root)) then return end

    targets[root] = true
    for _, obj in ipairs(root:GetDescendants()) do
        if isText(obj) then track(obj) end
    end
    connect(root.DescendantAdded, function(obj)
        if isText(obj) then
            task.defer(function()
                if active and obj.Parent then track(obj) end
            end)
        end
    end)
    if active then applyAll() end
    showToast('Đã nhận diện hub: ' .. root.Name)
    flashStroke()
end

local function scan()
    for _, root in ipairs(roots) do
        pcall(function()
            for _, obj in ipairs(root:GetDescendants()) do
                if obj:IsA('ScreenGui') then attachRoot(obj) end
            end
        end)
    end
end

for _, root in ipairs(roots) do
    pcall(function()
        connect(root.DescendantAdded, function(obj)
            if obj:IsA('ScreenGui') then
                task.defer(function() attachRoot(obj) end)
            elseif isText(obj) then
                task.defer(function()
                    if not active or not obj.Parent then return end
                    local r = obj:FindFirstAncestorWhichIsA('ScreenGui')
                    if r and targets[r] then track(obj) end
                end)
            end
        end)
        for _, obj in ipairs(root:GetDescendants()) do
            if obj:IsA('ScreenGui') then attachRoot(obj) end
        end
    end)
end

-- quét lại vài lần đầu, lỡ GUI của hub dựng chậm
task.spawn(function()
    for _ = 1, 12 do
        task.wait(1.5)
        if not gui or not gui.Parent then break end
        pcall(scan)
    end
end)

--====================== DIỆT POPUP CREDITS ===========--
-- Hub ProjectYielding bật popup "[Project Yielding] Credits Notice!" mỗi lần load.
-- Bộ này tắt nó ngay: bấm nút "I know it! (Close Popup)" / "PY Server link copy"?
-- (chỉ bấm nút đóng), không bấm được thì ẩn khung popup luôn -> coi như bị chặn.
-- Đồng thời canh chừng, popup có hiện lại thì tắt tiếp.

local PK_ENABLED = Config.KillCreditsPopup ~= false
local PK_TOAST   = Config.KillCreditsToast == true   -- mặc định im lặng, muốn thấy thông báo thì bật
local pkRunning  = true
local pkKilled   = 0
local pkProcessed = setmetatable({}, { __mode = 'k' })
local pkHooked    = setmetatable({}, { __mode = 'k' })
local pkFired     = setmetatable({}, { __mode = 'k' })

-- chữ nhận diện popup (viết thường, so khớp kiểu "chứa")
local PK_TITLES = {
    'credits notice', 'credits notification', 'respect the credits',
    'py server link copy', 'please respect the credits',
}
-- nút đóng chắc chắn của popup
local PK_STRONG = { 'i know it', 'close popup', 'got it', 'i understand', 'i know' }
-- nút đóng chung chung, chỉ bấm khi đã xác định đúng khung popup
local PK_WEAK   = { 'close', 'đóng', 'ok', 'dismiss', 'continue', 'x' }

local function pkText(o)
    local ok, t = pcall(function() return o.Text end)
    if ok and type(t) == 'string' then return string.lower(t) end
    return ''
end

local function pkHas(list, s, exact)
    if type(s) ~= 'string' or s == '' then return false end
    for _, k in ipairs(list) do
        if exact then
            if s == k then return true end
        elseif string.find(s, k, 1, true) then
            return true
        end
    end
    return false
end

local function pkIsBtn(o)
    return o.ClassName == 'TextButton'
end

local function pkCountTexts(inst, cap)
    local n = 0
    local ok, list = pcall(function() return inst:GetDescendants() end)
    if not ok or type(list) ~= 'table' then return cap + 1 end
    for _, d in ipairs(list) do
        if d.ClassName == 'TextLabel' or d.ClassName == 'TextButton' then
            n = n + 1
            if n > cap then return n end
        end
    end
    return n
end

-- trong khung này có chữ đặc trưng của popup credits không
local function pkLooksPopup(inst)
    if not inst or inst == gui then return false end
    local ok, list = pcall(function() return inst:GetDescendants() end)
    if not ok or type(list) ~= 'table' then return false end
    for _, d in ipairs(list) do
        if d.ClassName == 'TextLabel' or d.ClassName == 'TextButton' then
            local t = pkText(d)
            if t ~= '' and (pkHas(PK_TITLES, t) or pkHas(PK_STRONG, t)) then return true end
        end
    end
    return false
end

-- tìm khung popup: đi ngược lên, lấy khung ngoài cùng còn "nhỏ" và đúng là popup
local function pkFindContainer(hit)
    local sg
    pcall(function() sg = hit:FindFirstAncestorWhichIsA('ScreenGui') end)
    local chain = {}
    local cur = hit.Parent
    local guard = 0
    while cur and cur ~= sg and not cur:IsA('ScreenGui') and not cur:IsA('PlayerGui') and guard < 12 do
        guard = guard + 1
        table.insert(chain, 1, cur)
        cur = cur.Parent
    end
    for _, c in ipairs(chain) do
        if c ~= gui and (c:IsA('Frame') or c:IsA('CanvasGroup') or c:IsA('ScrollingFrame')) then
            if pkCountTexts(c, 90) <= 90 and pkLooksPopup(c) then
                return c
            end
        end
    end
    if sg and sg ~= gui and pkCountTexts(sg, 90) <= 90 and pkLooksPopup(sg) then
        return sg
    end
    return nil
end

local function pkFindButton(container, loose)
    if not container then return nil end
    local ok, list = pcall(function() return container:GetDescendants() end)
    if not ok or type(list) ~= 'table' then return nil end
    for _, d in ipairs(list) do
        if pkIsBtn(d) then
            local t = pkText(d)
            if pkHas(PK_STRONG, t) then return d end
        end
    end
    if loose then
        for _, d in ipairs(list) do
            if pkIsBtn(d) then
                local t = pkText(d)
                if pkHas(PK_WEAK, t, true) then return d end
            end
        end
    end
    return nil
end

-- tìm dòng tiêu đề của popup trong một khung
local function pkFindTitle(container)
    if not container then return nil end
    local ok, list = pcall(function() return container:GetDescendants() end)
    if not ok or type(list) ~= 'table' then return nil end
    for _, d in ipairs(list) do
        if d.ClassName == 'TextLabel' or d.ClassName == 'TextButton' then
            local t = pkText(d)
            if t ~= '' and pkHas(PK_TITLES, t) then return d end
        end
    end
    return nil
end

-- ẩn khung popup (không xoá, để hub không lỗi logic)
local function pkHide(container)
    if not container or container == gui then return false end
    if container:IsA('ScreenGui') then
        if targets[container] then return false end
        local n = string.lower(container.Name or '')
        local named = string.find(n, 'credit', 1, true) or string.find(n, 'popup', 1, true)
                        or string.find(n, 'notice', 1, true) or string.find(n, 'notify', 1, true)
        if not named then return false end
        pcall(function() container.Enabled = false end)
        return true
    end
    pcall(function() container.Visible = false end)
    pcall(function() container.Active = false end)
    return true
end

-- bấm nút đóng: ưu tiên firesignal, không có thì click chuột thật
local function pkFire(btn)
    if not btn or not btn.Parent then return false end
    if pkFired[btn] then return false end   -- một nút chỉ bấm 1 lần, tránh bấm lặp
    local done = false
    if type(firesignal) == 'function' then
        if pcall(firesignal, btn.Activated) then done = true end
        if pcall(firesignal, btn.MouseButton1Click) then done = true end
    end
    if not done and type(mousemoveabs) == 'function' and type(mouse1click) == 'function' then
        done = pcall(function()
            local ap, sz = btn.AbsolutePosition, btn.AbsoluteSize
            mousemoveabs(ap.X + sz.X * 0.5, ap.Y + sz.Y * 0.5)
            task.wait(0.04)
            mouse1click()
        end)
    end
    if done then pkFired[btn] = true end
    return done and true or false
end

local function pkShown(inst)
    local cur = inst
    local guard = 0
    while cur and guard < 14 do
        guard = guard + 1
        local okv, v = pcall(function() return cur.Visible end)
        if okv and v == false then return false end
        local oke, e = pcall(function() return cur.Enabled end)
        if oke and e == false then return false end
        if cur:IsA('ScreenGui') then break end
        cur = cur.Parent
    end
    return true
end

local function pkGuard(container)
    if not container or pkHooked[container] then return end
    if container:IsA('ScreenGui') then return end
    pkHooked[container] = true
    local okSig, sig = pcall(function() return container:GetPropertyChangedSignal('Visible') end)
    if not okSig or not sig then return end
    connect(sig, function()
        if not pkRunning or not PK_ENABLED then return end
        task.defer(function()
            if not pkRunning or not container.Parent then return end
            local okv, v = pcall(function() return container.Visible end)
            if okv and v then
                pkHide(container)
                local b = pkFindButton(container, true)
                if b then pcall(pkFire, b) end
            end
        end)
    end)
end

local function pkResolve(hit, force)
    if not pkRunning or not PK_ENABLED then return end
    if not hit or not hit.Parent then return end

    local container = pkFindContainer(hit)
    local key = container or hit
    if not force and pkProcessed[key] then return end
    pkProcessed[key] = true

    local btn
    if pkIsBtn(hit) then
        local t = pkText(hit)
        if pkHas(PK_STRONG, t) then btn = hit end
    end
    if not btn and container then btn = pkFindButton(container, false) end

    -- chặn hiển thị ngay (kể cả khi nút đóng chưa dựng xong)
    if container and pkLooksPopup(container) then
        pkHide(container)
        pkGuard(container)
    end

    task.spawn(function()
        if btn then pcall(pkFire, btn) end
        task.wait(0.16)
        if container and container.Parent then
            local b2 = pkFindButton(container, true)
            if b2 then pcall(pkFire, b2) end
            task.wait(0.2)
            if container.Parent and pkShown(container) then
                pkHide(container)
            end
        end
        pkKilled = pkKilled + 1
        if PK_TOAST then
            if pkKilled == 1 then
                showToast('Đã tắt popup credits của hub')
            elseif pkKilled % 5 == 0 then
                showToast('Đã tắt popup credits (' .. pkKilled .. ' lần)')
            end
        end
    end)
end

local function pkCheck(obj)
    if not pkRunning or not PK_ENABLED or not obj or not obj.Parent then return end
    local cls = obj.ClassName
    if cls == 'TextLabel' or cls == 'TextButton' then
        local t = pkText(obj)
        if t ~= '' then
            if pkHas(PK_TITLES, t) then
                pkResolve(obj)
            elseif cls == 'TextButton' and pkHas(PK_STRONG, t) then
                pkResolve(obj)
            end
        end
    elseif obj:IsA('ScreenGui') and obj ~= gui then
        task.defer(function()
            if not pkRunning or not obj.Parent then return end
            local ok, list = pcall(function() return obj:GetDescendants() end)
            if not ok or type(list) ~= 'table' then return end
            for _, d in ipairs(list) do
                if d.ClassName == 'TextLabel' or d.ClassName == 'TextButton' then
                    local t = pkText(d)
                    if t ~= '' and (pkHas(PK_TITLES, t) or (d.ClassName == 'TextButton' and pkHas(PK_STRONG, t))) then
                        pkResolve(d)
                        return
                    end
                end
            end
        end)
    elseif obj:IsA('Frame') or obj:IsA('CanvasGroup') then
        -- khung popup được gắn vào cây (có executor chỉ bắn DescendantAdded cho khung ngoài)
        if pkCountTexts(obj, 90) <= 90 and pkLooksPopup(obj) then
            local hit = pkFindTitle(obj) or pkFindButton(obj, false) or obj
            pkResolve(hit, true)
        end
    end
end

if PK_ENABLED then
    -- 1) bắt ngay lúc popup được thêm vào cây GUI
    for _, root in ipairs(roots) do
        connect(root.DescendantAdded, function(obj) pkCheck(obj) end)
        pcall(function()
            for _, obj in ipairs(root:GetDescendants()) do pkCheck(obj) end
        end)
    end

    -- 2) quét định kỳ: lúc mới bật quét dày, sau đó thưa dần
    task.spawn(function()
        local t0 = os.clock()
        local fast = tonumber(Config.PopupFastScan) or 20
        local slow = tonumber(Config.PopupSlowScan) or 2
        while pkRunning do
            local elapsed = os.clock() - t0
            task.wait(elapsed < fast and 0.4 or slow)
            if not pkRunning then break end
            pcall(function()
                for _, root in ipairs(roots) do
                    for _, obj in ipairs(root:GetDescendants()) do
                        if obj.ClassName == 'TextButton' then
                            local t = pkText(obj)
                            if t ~= '' and pkHas(PK_STRONG, t) and pkShown(obj) then
                                pkResolve(obj, true)
                            end
                        end
                    end
                end
            end)
        end
    end)
end

--====================== DỌN DẸP ======================--
env.MoondietyTranslationCleanup = function()
    active = false
    pkRunning = false
    for _, c in ipairs(connections) do
        pcall(function() c:Disconnect() end)
    end
    connections = {}
    restoreAll()
    if gui then
        pcall(function() gui:Destroy() end)
        gui = nil
    end
end

--====================== KHỞI ĐỘNG ====================--
refreshTabs(true)

local savedVI, savedHidden, savedY = loadState()

dockY = anchorY(savedY or (viewSize().Y * 0.5))
dock.Position = UDim2.fromOffset(HIDE_X, dockY)
dockScale.Scale = 0.9

-- trượt vào từ mép trái
tween(dock, 0.52 * SP, Enum.EasingStyle.Back, Enum.EasingDirection.Out, {
    Position = UDim2.fromOffset(savedHidden and HIDE_X or EDGE_X, dockY),
})
tween(dockScale, 0.52 * SP, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Scale = 1 })

if savedVI ~= nil then
    setLang(savedVI, true)
else
    setLang(Config.StartInVietnamese, true)
end

if savedHidden then
    task.delay(0.1, function() setHidden(true, true) end)
end

-- canh lại khi đổi kích thước cửa sổ / xoay máy
if workspace.CurrentCamera then
    connect(workspace.CurrentCamera:GetPropertyChangedSignal('ViewportSize'), function()
        task.delay(0.1, function()
            dockY = anchorY(dockY)
            if not hidden then
                dock.Position = UDim2.fromOffset(EDGE_X, dockY)
            else
                nub.Position = UDim2.fromOffset(-3, dockY)
            end
        end)
    end)
end

-- tự gắn lại nếu bị gỡ
task.spawn(function()
    for _ = 1, 600 do
        if not gui or gui.Parent then break end
        task.wait(1)
        pcall(function() gui.Parent = playerGui end)
    end
end)

--====================== TẢI HUB ======================--
local success, err = pcall(function()
    loadstring(game:HttpGet(Config.LoaderURL))()
end)
if not success then warn('BFMain Hub: ' .. tostring(err)) end
