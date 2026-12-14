--[[
    Matrix Hub • Việt Hoá Dynamic  —  Giao diện v3
    Lớp dịch giao diện cho hub, KHÔNG sửa logic gốc.

    v3 — sửa lỗi "mất nút Dynamic":
      • Có lại NÚT DYNAMIC riêng trên thanh: bật/tắt dịch ngay (DỊCH • BẬT / DỊCH • TẮT)
      • Nút thu nhỏ giờ là NÚT THẬT (bấm 1 phát là mở lại), không còn là nhãn chết
      • Thanh tự canh lại vào màn hình — không thể trôi ra ngoài rồi biến mất
      • RightShift: ẩn/hiện cả thanh (lỡ ẩn thì bấm lại là hiện)
      • Tự gắn lại UI nếu executor gỡ mất khi teleport / respawn

    Vẫn giữ: thanh VI/EN trượt, kéo thả, lưu vị trí + ngôn ngữ, toast,
    cache dịch, thay theo nguyên cụm từ.
--]]

local Players      = game:GetService('Players')
local CoreGui      = game:GetService('CoreGui')
local TweenService = game:GetService('TweenService')
local UIS          = game:GetService('UserInputService')

--====================== CONFIG ======================--
local Config = {
    StartInVietnamese = true,
    StartActive       = true,                          -- bật dịch ngay khi chạy
    Hotkey            = Enum.KeyCode.RightControl,     -- đổi nhanh VI <-> EN
    HideKey           = Enum.KeyCode.RightShift,       -- ẩn / hiện cả thanh
    Accent            = Color3.fromRGB(96, 126, 255),
    Accent2           = Color3.fromRGB(168, 92, 255),
    OnColor           = Color3.fromRGB(120, 255, 190),
    OffColor          = Color3.fromRGB(255, 130, 140),
    BarWidth          = 286,
    BarHeight         = 40,
    PillSize          = 42,
    SaveFile          = 'MatrixVietHoa_v3.txt',
    LoaderURL         = 'https://flowauth.net/v1/loaders/5815ee25fa80e922d7522d9274243234.lua',
}
--====================================================--

local playerGui = Players.LocalPlayer:WaitForChild('PlayerGui')
local env = getgenv and getgenv() or _G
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
        if not seen[p[1]] then
            seen[p[1]] = true
            list[#list + 1] = p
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
local targets = {}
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

--====================== GIAO DIỆN ====================--
local gui = Instance.new('ScreenGui')
gui.Name = 'MatrixVietHoaUI'
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 100000
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local parented = pcall(function() gui.Parent = roots[#roots] end)
if not parented or not gui.Parent then gui.Parent = playerGui end

-- halo phát sáng phía sau thanh
local glow = Instance.new('Frame')
glow.Name = 'Glow'
glow.Size = UDim2.new(1, 18, 1, 18)
glow.Position = UDim2.fromOffset(-9, -9)
glow.BackgroundColor3 = Config.Accent
glow.BackgroundTransparency = 0.9
glow.BorderSizePixel = 0
glow.ZIndex = 0
glow.Parent = gui
Instance.new('UICorner', glow).CornerRadius = UDim.new(0, 27)

local bar = Instance.new('Frame')
bar.Name = 'Bar'
bar.Size = UDim2.fromOffset(Config.BarWidth, Config.BarHeight)
bar.AnchorPoint = Vector2.new(0.5, 0)
bar.Position = UDim2.new(0.5, 0, 0, 10)
bar.BackgroundColor3 = Color3.fromRGB(20, 22, 32)
bar.BorderSizePixel = 0
bar.ClipsDescendants = false
bar.Parent = gui
Instance.new('UICorner', bar).CornerRadius = UDim.new(0, 21)

local barGradient = Instance.new('UIGradient')
barGradient.Color = ColorSequence.new(Color3.fromRGB(30, 33, 49), Color3.fromRGB(17, 18, 27))
barGradient.Rotation = 90
barGradient.Parent = bar

local barStroke = Instance.new('UIStroke')
barStroke.Color = Color3.fromRGB(112, 126, 182)
barStroke.Transparency = 0.5
barStroke.Thickness = 1
barStroke.Parent = bar

-- glow bám theo thanh
do
    local function syncGlow()
        local p = bar.AbsolutePosition
        local s = bar.AbsoluteSize
        glow.Position = UDim2.fromOffset(p.X - 9, p.Y - 9)
        glow.Size = UDim2.fromOffset(s.X + 18, s.Y + 18)
        glow.Visible = gui.Enabled and not collapsed
    end
    syncGlow()
    connect(bar:GetPropertyChangedSignal('AbsolutePosition'), syncGlow)
    connect(bar:GetPropertyChangedSignal('AbsoluteSize'), syncGlow)
end

-- cục trượt VI/EN
local indicator = Instance.new('Frame')
indicator.Name = 'Indicator'
indicator.Size = UDim2.fromOffset(58, 32)
indicator.Position = UDim2.fromOffset(24, 4)
indicator.BackgroundColor3 = Config.Accent
indicator.BorderSizePixel = 0
indicator.ZIndex = 2
indicator.Parent = bar
Instance.new('UICorner', indicator).CornerRadius = UDim.new(0, 16)

local indGradient = Instance.new('UIGradient')
indGradient.Color = ColorSequence.new(Config.Accent, Config.Accent2)
indGradient.Rotation = 0
indGradient.Parent = indicator

local indStroke = Instance.new('UIStroke')
indStroke.Color = Color3.fromRGB(180, 195, 255)
indStroke.Transparency = 0.75
indStroke.Thickness = 1
indStroke.Parent = indicator

-- tay nắm để kéo
local grip = Instance.new('TextButton')
grip.Name = 'Grip'
grip.Size = UDim2.fromOffset(14, 32)
grip.Position = UDim2.fromOffset(5, 4)
grip.BackgroundTransparency = 1
grip.Text = ''
grip.AutoButtonColor = false
grip.ZIndex = 4
grip.Parent = bar
for i = 1, 3 do
    local dot = Instance.new('Frame')
    dot.Size = UDim2.fromOffset(3, 3)
    dot.Position = UDim2.fromOffset(5, 9 + (i - 1) * 6)
    dot.BackgroundColor3 = Color3.fromRGB(125, 136, 170)
    dot.BorderSizePixel = 0
    dot.ZIndex = 4
    dot.Parent = grip
    Instance.new('UICorner', dot).CornerRadius = UDim.new(1, 0)
end

local function makeTab(text, x)
    local b = Instance.new('TextButton')
    b.Size = UDim2.fromOffset(58, 32)
    b.Position = UDim2.fromOffset(x, 4)
    b.BackgroundTransparency = 1
    b.Text = text
    b.TextSize = 14
    b.Font = Enum.Font.GothamBold
    b.TextColor3 = Color3.fromRGB(150, 160, 190)
    b.AutoButtonColor = false
    b.ZIndex = 3
    b.Parent = bar
    return b
end

local vi = makeTab('VI', 24)
local en = makeTab('EN', 84)

-- NÚT DYNAMIC: bật / tắt dịch
local dynamicBtn = Instance.new('TextButton')
dynamicBtn.Name = 'DynamicButton'
dynamicBtn.Size = UDim2.fromOffset(104, 32)
dynamicBtn.Position = UDim2.fromOffset(148, 4)
dynamicBtn.BackgroundColor3 = Color3.fromRGB(28, 34, 44)
dynamicBtn.BackgroundTransparency = 0.15
dynamicBtn.BorderSizePixel = 0
dynamicBtn.Text = 'DỊCH • BẬT'
dynamicBtn.TextSize = 12
dynamicBtn.Font = Enum.Font.GothamBold
dynamicBtn.TextColor3 = Config.OnColor
dynamicBtn.AutoButtonColor = false
dynamicBtn.ZIndex = 3
dynamicBtn.Parent = bar
Instance.new('UICorner', dynamicBtn).CornerRadius = UDim.new(0, 14)

local dynStroke = Instance.new('UIStroke')
dynStroke.Color = Config.OnColor
dynStroke.Transparency = 0.6
dynStroke.Thickness = 1
dynStroke.Parent = dynamicBtn

-- nút thu nhỏ
local collapseBtn = Instance.new('TextButton')
collapseBtn.Name = 'Collapse'
collapseBtn.Size = UDim2.fromOffset(26, 32)
collapseBtn.Position = UDim2.fromOffset(254, 4)
collapseBtn.BackgroundTransparency = 1
collapseBtn.Text = '-'
collapseBtn.TextSize = 22
collapseBtn.Font = Enum.Font.GothamBold
collapseBtn.TextColor3 = Color3.fromRGB(125, 136, 170)
collapseBtn.AutoButtonColor = false
collapseBtn.ZIndex = 3
collapseBtn.Parent = bar

-- nút tròn khi thu nhỏ (NÚT THẬT, bấm là mở lại)
local pill = Instance.new('TextButton')
pill.Name = 'PillButton'
pill.Size = UDim2.fromOffset(Config.PillSize, Config.PillSize)
pill.Position = UDim2.fromOffset(0, 0)
pill.BackgroundColor3 = Config.Accent
pill.BorderSizePixel = 0
pill.Text = 'VI'
pill.TextSize = 14
pill.Font = Enum.Font.GothamBold
pill.TextColor3 = Color3.new(1, 1, 1)
pill.AutoButtonColor = false
pill.Visible = false
pill.ZIndex = 5
pill.Parent = bar
Instance.new('UICorner', pill).CornerRadius = UDim.new(1, 0)

local pillGradient = Instance.new('UIGradient')
pillGradient.Color = ColorSequence.new(Config.Accent, Config.Accent2)
pillGradient.Rotation = 45
pillGradient.Parent = pill

local pillStroke = Instance.new('UIStroke')
pillStroke.Color = Color3.fromRGB(190, 205, 255)
pillStroke.Transparency = 0.55
pillStroke.Thickness = 1
pillStroke.Parent = pill

-- nhãn nhỏ báo trạng thái dịch dưới nút tròn
local pillDot = Instance.new('Frame')
pillDot.Size = UDim2.fromOffset(10, 10)
pillDot.AnchorPoint = Vector2.new(1, 1)
pillDot.Position = UDim2.new(1, 2, 1, 2)
pillDot.BackgroundColor3 = Config.OnColor
pillDot.BorderSizePixel = 0
pillDot.ZIndex = 6
pillDot.Visible = false
pillDot.Parent = bar
Instance.new('UICorner', pillDot).CornerRadius = UDim.new(1, 0)

local toast = Instance.new('TextLabel')
toast.Name = 'Toast'
toast.Size = UDim2.fromOffset(250, 26)
toast.AnchorPoint = Vector2.new(0.5, 0)
toast.Position = UDim2.new(0.5, 0, 1, 8)
toast.BackgroundColor3 = Color3.fromRGB(16, 18, 26)
toast.BackgroundTransparency = 1
toast.BorderSizePixel = 0
toast.Text = ''
toast.TextSize = 13
toast.Font = Enum.Font.GothamMedium
toast.TextColor3 = Color3.fromRGB(228, 234, 255)
toast.TextTransparency = 1
toast.ZIndex = 6
toast.Parent = bar
Instance.new('UICorner', toast).CornerRadius = UDim.new(0, 13)

local function refreshColors()
    if vietnamese then
        vi.TextColor3 = Color3.new(1, 1, 1)
        en.TextColor3 = Color3.fromRGB(150, 160, 190)
    else
        vi.TextColor3 = Color3.fromRGB(150, 160, 190)
        en.TextColor3 = Color3.new(1, 1, 1)
    end
end

local function refreshPill()
    if active then
        pill.Text = vietnamese and 'VI' or 'EN'
        pillDot.BackgroundColor3 = Config.OnColor
    else
        pill.Text = 'OFF'
        pillDot.BackgroundColor3 = Config.OffColor
    end
end

local function refreshDynamic()
    dynamicBtn.Text = active and 'DỊCH • BẬT' or 'DỊCH • TẮT'
    dynamicBtn.TextColor3 = active and Config.OnColor or Config.OffColor
    dynStroke.Color = active and Config.OnColor or Config.OffColor
    dynStroke.Transparency = active and 0.6 or 0.45
    dynamicBtn.BackgroundColor3 = active and Color3.fromRGB(28, 34, 44) or Color3.fromRGB(44, 28, 32)
end

--====================== LƯU / ĐỌC TRẠNG THÁI =========--
local function saveState()
    if not writefile then return end
    pcall(function()
        local p = bar.AbsolutePosition
        writefile(Config.SaveFile, string.format(
            '%s|%s|%s|%d|%d',
            vietnamese and 'vi' or 'en',
            active and 'on' or 'off',
            collapsed and 'mini' or 'full',
            math.floor(p.X),
            math.floor(p.Y)
        ))
    end)
end

local function loadState()
    if not (readfile and isfile) then return nil end
    local ok, data = pcall(function()
        if not isfile(Config.SaveFile) then return nil end
        return readfile(Config.SaveFile)
    end)
    if not ok or type(data) ~= 'string' then return nil end

    -- v3: lang|active|mode|x|y
    local lang, act, mode, x, y = data:match('^(%a+)|(%a+)|(%a+)|(%-?%d+)|(%-?%d+)$')
    if lang then
        return lang == 'vi', act == 'on', mode == 'mini', tonumber(x), tonumber(y)
    end
    -- v2: lang|x|y
    local l2, x2, y2 = data:match('^(%a+)|(%-?%d+)|(%-?%d+)$')
    if l2 then
        return l2 == 'vi', true, false, tonumber(x2), tonumber(y2)
    end
    return nil
end

--====================== CHUYỂN NGÔN NGỮ ==============--
local animation
local toastTween
local toastToken = 0

local function showToast(msg)
    toast.Text = msg
    toastToken = toastToken + 1
    local token = toastToken
    if toastTween then toastTween:Cancel() end
    toast.TextTransparency = 1
    toast.BackgroundTransparency = 1
    TweenService:Create(toast, TweenInfo.new(0.15), {
        TextTransparency = 0,
        BackgroundTransparency = 0.12,
    }):Play()
    task.delay(1.4, function()
        if token ~= toastToken then return end
        toastTween = TweenService:Create(toast, TweenInfo.new(0.35), {
            TextTransparency = 1,
            BackgroundTransparency = 1,
        })
        toastTween:Play()
    end)
end

local function switch(v, silent)
    vietnamese = v
    if animation then animation:Cancel() end
    animation = TweenService:Create(indicator, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Position = UDim2.fromOffset(v and 24 or 84, 4),
    })
    animation:Play()
    refreshColors()
    refreshPill()
    applyAll()
    if not silent then
        showToast(v and 'Đã chuyển sang Tiếng Việt' or 'Đã chuyển sang Tiếng Anh')
    end
    saveState()
end

local function setActive(v, silent)
    active = v
    refreshDynamic()
    refreshPill()
    if active then
        applyAll()
    else
        restoreAll()
    end
    if not silent then
        showToast(active and 'Đã bật dịch giao diện' or 'Đã tắt dịch giao diện')
    end
    saveState()
end

--====================== THU NHỎ / MỞ RỘNG ============--
local sizeTween

local function setCollapsed(v)
    collapsed = v
    grip.Visible = not v
    vi.Visible = not v
    en.Visible = not v
    dynamicBtn.Visible = not v
    collapseBtn.Visible = not v
    indicator.Visible = not v
    pill.Visible = v
    pillDot.Visible = v
    glow.Visible = gui.Enabled and not v
    refreshPill()
    if sizeTween then sizeTween:Cancel() end
    sizeTween = TweenService:Create(bar, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Size = v and UDim2.fromOffset(Config.PillSize, Config.PillSize)
            or UDim2.fromOffset(Config.BarWidth, Config.BarHeight),
    })
    sizeTween:Play()
    saveState()
end

--====================== KÉO THẢ + CANH MÀN HÌNH =====--
local dragging = false
local dragMoved = false
local dragStart
local dragOrigin

-- giữ thanh luôn nằm trong màn hình
local function clampBar()
    local view = gui.AbsoluteSize
    local size = bar.AbsoluteSize
    if view.X <= 0 or view.Y <= 0 then return end
    local p = bar.AbsolutePosition
    local nx = math.clamp(p.X, 0, math.max(0, view.X - size.X))
    local ny = math.clamp(p.Y, 0, math.max(0, view.Y - size.Y))
    if math.abs(nx - p.X) > 1 or math.abs(ny - p.Y) > 1 then
        bar.Position = UDim2.fromOffset(nx + size.X * 0.5, ny)
    end
end

local function startDrag(input)
    if input.UserInputType ~= Enum.UserInputType.MouseButton1
        and input.UserInputType ~= Enum.UserInputType.Touch then return end
    dragging = true
    dragMoved = false
    dragStart = input.Position
    local p = bar.AbsolutePosition
    dragOrigin = Vector2.new(p.X, p.Y)
end

connect(grip.InputBegan, startDrag)
connect(pill.InputBegan, startDrag)
connect(bar.InputBegan, function(input)
    if collapsed then startDrag(input) end
end)

connect(UIS.InputChanged, function(input)
    if not dragging then return end
    if input.UserInputType ~= Enum.UserInputType.MouseMovement
        and input.UserInputType ~= Enum.UserInputType.Touch then return end
    local delta = input.Position - dragStart
    if math.abs(delta.X) > 3 or math.abs(delta.Y) > 3 then dragMoved = true end
    if not dragMoved then return end

    local view = gui.AbsoluteSize
    local size = bar.AbsoluteSize
    local nx = math.clamp(dragOrigin.X + delta.X, 0, math.max(0, view.X - size.X))
    local ny = math.clamp(dragOrigin.Y + delta.Y, 0, math.max(0, view.Y - size.Y))
    bar.Position = UDim2.fromOffset(nx + size.X * 0.5, ny)
end)

connect(UIS.InputEnded, function(input)
    if not dragging then return end
    if input.UserInputType ~= Enum.UserInputType.MouseButton1
        and input.UserInputType ~= Enum.UserInputType.Touch then return end
    dragging = false
    if dragMoved then saveState() end
end)

--====================== SỰ KIỆN ======================--
connect(vi.Activated, function() switch(true) end)
connect(en.Activated, function() switch(false) end)
connect(dynamicBtn.Activated, function() setActive(not active) end)
connect(collapseBtn.Activated, function() setCollapsed(true) end)

-- bấm nút tròn = mở lại (không phụ thuộc kéo thả)
connect(pill.Activated, function()
    if not dragMoved then setCollapsed(false) end
end)

connect(vi.MouseEnter, function()
    if not collapsed and not vietnamese then vi.TextColor3 = Color3.fromRGB(210, 220, 250) end
end)
connect(vi.MouseLeave, refreshColors)
connect(en.MouseEnter, function()
    if not collapsed and vietnamese then en.TextColor3 = Color3.fromRGB(210, 220, 250) end
end)
connect(en.MouseLeave, refreshColors)
connect(dynamicBtn.MouseEnter, function()
    dynamicBtn.TextColor3 = Color3.new(1, 1, 1)
end)
connect(dynamicBtn.MouseLeave, refreshDynamic)
connect(collapseBtn.MouseEnter, function()
    collapseBtn.TextColor3 = Color3.fromRGB(220, 228, 255)
end)
connect(collapseBtn.MouseLeave, function()
    collapseBtn.TextColor3 = Color3.fromRGB(125, 136, 170)
end)

connect(UIS.InputBegan, function(input, processed)
    if processed then return end
    if input.KeyCode == Config.Hotkey then
        switch(not vietnamese)
    elseif input.KeyCode == Config.HideKey then
        gui.Enabled = not gui.Enabled
    end
end)

--====================== NHẬN DIỆN HUB ================--
local function identify(o)
    if not isText(o) or o:IsA('TextBox') then return end
    if not o.Parent then return end
    local root = o:FindFirstAncestorWhichIsA('ScreenGui')
    if not root or root == gui or root.Name == gui.Name then return end
    if root.Name == 'MatrixLanguageSwitch' then return end

    local s = string.lower(o.Text)
    local name = string.lower(root.Name)
    local isHub = string.find(s, 'matrix hub', 1, true)
        or string.find(s, 'matrixhub', 1, true)
        or string.find(name, 'matrix', 1, true)
        or s == 'matrix'
    if not isHub then return end
    if targets[root] then return end

    targets[root] = true
    for _, obj in ipairs(root:GetDescendants()) do
        track(obj)
    end
    connect(root.DescendantAdded, function(obj)
        if isText(obj) then
            task.defer(function()
                if active and obj.Parent then track(obj) end
            end)
        end
    end)
end

for _, root in ipairs(roots) do
    pcall(function()
        connect(root.DescendantAdded, function(obj)
            if isText(obj) then
                task.defer(function()
                    if active and obj.Parent then identify(obj) end
                end)
            end
        end)
        for _, obj in ipairs(root:GetDescendants()) do
            identify(obj)
        end
    end)
end

--====================== DỌN DẸP ======================--
env.MatrixTranslationCleanup = function()
    active = false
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
refreshColors()
refreshDynamic()
refreshPill()

local savedVI, savedActive, savedMini, savedX, savedY = loadState()

if savedX and savedY then
    bar.Position = UDim2.fromOffset(savedX + Config.BarWidth * 0.5, savedY)
else
    bar.Position = UDim2.new(0.5, 0, 0, -52)
    TweenService:Create(bar, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Position = UDim2.new(0.5, 0, 0, 10),
    }):Play()
end

if savedVI ~= nil then
    switch(savedVI, true)
else
    switch(Config.StartInVietnamese, true)
end

if savedActive ~= nil and savedActive ~= Config.StartActive then
    setActive(savedActive, true)
end

if savedMini then
    setCollapsed(true)
end

-- canh lại vị trí sau khi màn hình ổn định + tự gắn lại nếu bị gỡ
task.delay(0.6, function()
    pcall(clampBar)
end)
task.spawn(function()
    for _ = 1, 600 do
        if not gui or gui.Parent then break end
        task.wait(1)
        pcall(function() gui.Parent = playerGui end)
    end
end)
if workspace.CurrentCamera then
    connect(workspace.CurrentCamera:GetPropertyChangedSignal('ViewportSize'), function()
        task.delay(0.1, function() pcall(clampBar) end)
    end)
end

--====================== TẢI HUB ======================--
local success, err = pcall(function()
    loadstring(game:HttpGet(Config.LoaderURL))()
end)
if not success then warn('Matrix Hub: ' .. tostring(err)) end
