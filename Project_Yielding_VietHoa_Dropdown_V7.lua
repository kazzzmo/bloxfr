-- Project Yielding | Vietnamese / English UI localization
-- UI only. Does not modify gameplay logic. Remote loader is not audited.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local env = getgenv and getgenv() or _G
local CLEANUP = "YieldingLanguageCleanup"
if type(env[CLEANUP]) == "function" then pcall(env[CLEANUP]) end
-- Optional: set this to the exact ScreenGui name if auto-detection misses it.
local TARGET_GUI_NAME = ""
local roots = {playerGui}
local function addRoot(root)
    if typeof(root) ~= "Instance" then return end
    for _, old in ipairs(roots) do if old == root then return end end
    table.insert(roots, root)
end
pcall(function() addRoot(game:GetService("CoreGui")) end)
if type(gethui) == "function" then pcall(function() addRoot(gethui()) end) end
local dict = {
['Info And Status']='Thông tin và trạng thái', ['Farming']='Cày cuốc', ['Setting']='Cài đặt', ['Fishing']='Câu cá', ['Quest And Item']='Nhiệm vụ và vật phẩm', ['Sea Event']='Sự kiện biển', ['Volcano Event']='Sự kiện núi lửa', ['Mirage And Race']='Đảo bí ẩn và tộc', ['Stats And Esp']='Chỉ số và ESP', ['Fruit And Raid']='Trái ác quỷ và Raid', ['Local Player']='Nhân vật', ['Teleport']='Dịch chuyển', ['Shopping']='Cửa hàng', ['Miscellaneous']='Khác', ['Dojo']='Võ đường', ['Droco Trial']='Thử thách Draco', ['Volcano Crafting']='Chế tạo núi lửa', ['Prehistoric Island']='Đảo tiền sử', ['Mirage Island']='Đảo bí ẩn', ['FullMoon Status']='Trạng thái trăng tròn', ['Races V2 And V3']='Tộc V2 và V3', ['Trial Race V4']='Thử thách tộc V4', ['Stats']='Chỉ số', ['Stats Value']='Số điểm cộng', ['Fruit']='Trái ác quỷ', ['Stock Fruit']='Trái đang bán', ['Advance Fruit Stock']='Kho trái nâng cao', ['Normal Fruit Stock']='Kho trái thường', ['Error while retrieving data.']='Lỗi khi lấy dữ liệu.', ['Raid']='Đột kích', ['Dungeon']='Hầm ngục', ['Combat']='Chiến đấu', ['Quest Player']='Nhiệm vụ người chơi', ['Local Player Setting']='Cài đặt nhân vật', ['Sea']='Biển', ['Island']='Đảo', ['Portal']='Cổng', ['Shop']='Cửa hàng', ['Fighting Style']='Võ thuật', ['Accessories']='Phụ kiện', ['Weapon']='Vũ khí', ['Fragment']='Mảnh vỡ', ['Server']='Máy chủ', ['GUI']='Giao diện', ['Boost FPS']='Tăng FPS', ['Other']='Khác', ['ChangeBusoStage']='Đổi cấp Haki vũ trang', ['Turn on Time']='Bật thời gian đã chọn', ['Turn on increase Boats']='Bật tăng tốc thuyền', ['Turn on Low CPU']='Giảm tải CPU', ['Turn on Fast Mode']='Bật chế độ nhanh', ['Turn on RTX Mode']='Bật chế độ RTX', ['Turn on Full Bright']='Bật sáng tối đa', ['Remove Sky Fog']='Xóa sương mù', ['Rain Fruits (Client)']='Mưa trái ác quỷ (hiển thị cục bộ)', ['Set Pirate Team']='Chọn phe hải tặc', ['Set Marine Team']='Chọn phe hải quân', ['Unlock All Portals']='Mở tất cả cổng', ['Select Haki States']='Chọn cấp Haki', ['Turn on Walk on Water']='Bật đi trên nước', ['Turn on Ice Walk']='Bật đi trên băng', ['Disable Leader Board GUI']='Ẩn bảng xếp hạng', ['Redeem All Codes']='Nhập tất cả code', ['Rejoin Server']='Vào lại máy chủ', ['Hop Server']='Đổi máy chủ', ['Hop to Lowest Players']='Đổi sang máy chủ ít người nhất', ['Hop to Lowest Pings Server']='Đổi sang máy chủ ping thấp nhất', ['Input Job Id']='Nhập Job ID', ['Copy Job ID']='Sao chép Job ID', ['Open Awakenings Expert']='Mở chuyên gia thức tỉnh', ['Open Title Selection']='Mở chọn danh hiệu', ['Dash No Cooldown']='Lướt không hồi chiêu', ['Enable Fly']='Bật bay', ['Speed Fly Mode']='Tốc độ bay', ['Ignore Same Teams']='Bỏ qua cùng phe', ['Accept Allies']='Chấp nhận đồng minh', ['Get Fruit In Inventory Below 1M']='Lấy trái dưới 1 triệu trong kho', ['Kill Aura']='Tự diệt quái xung quanh', ['Change Transparency can see']='Điều chỉnh độ trong suốt để dễ nhìn', ['Swap Drago Race']='Đổi tộc Draco', ['Look Moon + Auto V3']='Nhìn trăng và tự bật V3', ['Talk With Stone']='Nói chuyện với phiến đá', ['All Players On Server']='Tất cả người chơi trong máy chủ', ['Aimbot Status']='Trạng thái tự ngắm', ['Aimbot Method Skills']='Tự ngắm kỹ năng', ['Aimbot Camera Closet Players']='Tự ngắm người gần camera', ['Instance Energy [ INF ]']='Năng lượng vô hạn', ['Instance Soru [ INF ]']='Soru vô hạn', ['Instance Mink V3 [ INF ]']='Mink V3 vô hạn', ['Instance Observation Range [ INF ]']='Tầm quan sát vô hạn',
}
local phrases = {
{'Prehistoric Island','Đảo tiền sử'}, {'Mirage Island','Đảo bí ẩn'}, {'Dragon Eggs','trứng rồng'}, {'Dino Bones','xương khủng long'}, {'Volcanic Magnet','nam châm núi lửa'}, {'Volcano Event','sự kiện núi lửa'}, {'Dragon Dojo','võ đường rồng'}, {'Advanced Fruit Dealer','đại lý trái nâng cao'}, {'Highest Point','điểm cao nhất'}, {'Mirage Chest','rương đảo bí ẩn'}, {'Race Doors','cửa tộc'}, {'Temple of Time','đền thời gian'}, {'Ancient Clock','đồng hồ cổ'}, {'Ancient One','người cổ đại'}, {'Legendary Sword','kiếm huyền thoại'}, {'Haki Color','màu Haki'}, {'Sea Event Island','đảo sự kiện biển'}, {'Advanced Dealer','đại lý nâng cao'}, {'Player Quest','nhiệm vụ người chơi'}, {'Select Players','người chơi đã chọn'}, {'Blox Fruit','trái ác quỷ'}, {'Refund Stats','đặt lại chỉ số'}, {'Reroll Race','đổi tộc ngẫu nhiên'}, {'Safe Mode','chế độ an toàn'}, {'Next Island','đảo tiếp theo'}, {'Raid Chip','chip Raid'}, {'Microchip Law','chip Law'}, {'Tween To','di chuyển đến'}, {'Tween to','di chuyển đến'}, {'Teleport To','dịch chuyển đến'}, {'Teleport to','dịch chuyển đến'}, {'Auto','Tự động'}, {'Select','Chọn'}, {'Upgrade','nâng cấp'}, {'Collect','thu thập'}, {'Find','tìm'}, {'Start','bắt đầu'}, {'Complete','hoàn thành'}, {'Train','luyện'}, {'Craft','chế tạo'}, {'Buy','mua'}, {'Kill','tiêu diệt'}, {'Store','cất'}, {'Drop','thả'}, {'Random','quay ngẫu nhiên'}, {'Travel','đến'}, {'Teleport','dịch chuyển'}, {'Tween','di chuyển'}, {'Status','trạng thái'}, {'Esp','ESP'}, {'Player','người chơi'}, {'Chest','rương'}, {'Fruit','trái ác quỷ'}, {'Flower','hoa'}, {'Berry','quả mọng'}, {'Island','đảo'}, {'Melee','võ thuật'}, {'Swords','kiếm'}, {'Sword','kiếm'}, {'Gun','súng'}, {'Defense','phòng thủ'}, {'Gear','bánh răng'}, {'Pull Lever','kéo cần gạt'}, {'Look At Moon','nhìn trăng'}, {'Awakening','thức tỉnh'}, {'Enable','bật'}, {'Get','lấy'}, {'Reset','đặt lại'}, {'False','Không'}, {'True','Có'}, {'Moon','Trăng'}, {'Next Night','Đêm tiếp theo'}, {'Sea','Biển'}, {'Exit','lối thoát'}, {'Spectate','quan sát'}, {'Aim Method','cách ngắm'}, {'Time','thời gian'}, {'Open','mở'}, {'Farm','cày'}, {'Boss','boss'}, {'Mastery','thông thạo'}, {'Level','cấp độ'}, {'Attack','tấn công'}, {'Skill','kỹ năng'}, {'Skills','kỹ năng'}, {'Fast','nhanh'}, {'Speed','tốc độ'}, {'Boat','thuyền'}, {'Fishing','câu cá'}, {'Quest','nhiệm vụ'}, {'Material','nguyên liệu'}, {'Chest','rương'}, {'Hop','đổi máy chủ'}, {'Health','máu'}, {'Distance','khoảng cách'}, {'Weapon','vũ khí'}, {'Refresh','làm mới'}, {'Stop','dừng'}, {'Enable','bật'}, {'Disable','tắt'}, {'Patch','vá'}, {'After','sau'}, {'When','khi'}, {'All','tất cả'}, {'Method','phương thức'}, {'Human','người'}, {'Angel','thiên thần'}, {'FishMan','người cá'}, {'Black Leg','Hắc Cước'}, {'ElectricClaw','Vuốt Điện'}, {'DragonTalon','Long Trảo'}, {'Fishman Karate','Karate Người Cá'}, {'Buso','Haki vũ trang'}, {'Ken','Haki quan sát'}, {'Geppo','nhảy trên không'}, {'Soru','lướt nhanh'},
}

-- Common UI labels and alternative spellings.
local extra = {
    ["Main"]="Chính", ["General"]="Chung", ["Settings"]="Cài đặt",
    ["Information"]="Thông tin", ["Info"]="Thông tin", ["Home"]="Trang chủ",
    ["Farm"]="Cày cuốc", ["Auto Farm"]="Tự động cày", ["Auto Farm Level"]="Tự động cày cấp",
    ["Auto Farm Nearest"]="Tự động cày quái gần nhất", ["Select Weapon"]="Chọn vũ khí",
    ["Select Mob"]="Chọn quái", ["Select Boss"]="Chọn boss", ["Select Material"]="Chọn nguyên liệu",
    ["Select Island"]="Chọn đảo", ["Auto Farm Chest"]="Tự động cày rương",
    ["Auto Farm Boss"]="Tự động cày boss", ["Auto Farm Material"]="Tự động cày nguyên liệu",
    ["Fast Attack"]="Đánh nhanh", ["Bring Mobs"]="Gom quái", ["Accept Quests"]="Nhận nhiệm vụ",
    ["UI Scale"]="Kích thước giao diện", ["Normal"]="Bình thường", ["Small"]="Nhỏ", ["Large"]="Lớn",
    ["Sea Events"]="Sự kiện biển", ["Race"]="Tộc", ["Races"]="Các tộc", ["Quests"]="Nhiệm vụ",
    ["Items"]="Vật phẩm", ["Materials"]="Nguyên liệu", ["Players"]="Người chơi",
    ["Fruits"]="Trái ác quỷ", ["Misc"]="Khác", ["Miscellaneous"]="Khác", ["Visuals"]="Hiển thị",
    ["Enabled"]="Đã bật", ["Disabled"]="Đã tắt", ["On"]="Bật", ["Off"]="Tắt",
    ["Search"]="Tìm kiếm", ["Search..."]="Tìm kiếm...", ["Close"]="Đóng", ["Cancel"]="Hủy",
    ["Confirm"]="Xác nhận", ["Save"]="Lưu", ["Loading..."]="Đang tải...", ["Refresh"]="Làm mới",
    ["Select"]="Chọn", ["None"]="Không có", ["Not Found"]="Không tìm thấy", ["Found"]="Đã tìm thấy",
    ["Status"]="Trạng thái", ["Full Moon"]="Trăng tròn", ["Kitsune Island"]="Đảo Kitsune",
    ["Frozen Dimension"]="Không gian băng giá", ["Auto Fishing"]="Tự động câu cá",
    ["Auto Sell Fish"]="Tự động bán cá", ["Select Fishing Rod"]="Chọn cần câu",
    ["Select Bait"]="Chọn mồi câu", ["Auto Buy Bait"]="Tự động mua mồi",
    ["Auto Random Fruit"]="Tự động quay trái", ["Auto Store Fruit"]="Tự động cất trái",
    ["Auto Collect Fruit"]="Tự động nhặt trái", ["Auto Start Raid"]="Tự động bắt đầu Raid",
    ["Auto Awakening"]="Tự động thức tỉnh", ["Auto Train V4"]="Tự động luyện V4",
    ["Auto Pull Lever"]="Tự động kéo cần gạt", ["Auto Complete Trial Race"]="Tự động hoàn thành thử thách tộc",
    ["Server Hop"]="Đổi máy chủ", ["Rejoin"]="Vào lại", ["Copy"]="Sao chép", ["Discord"]="Discord",
    ["Language"]="Ngôn ngữ", ["Theme"]="Giao diện", ["Notifications"]="Thông báo"
}
for k,v in pairs(extra) do dict[k]=v end
-- Longest phrases first, so e.g. Skills is handled before Skill.
table.sort(phrases,function(a,b) return #a[1]>#b[1] end)
local lowerDict={}
for k,v in pairs(dict) do lowerDict[string.lower(k)]=v end
local cache,cacheCount={},0
local function translate(s)
    if s=="" then return s end
    if cache[s] then return cache[s] end
    local out=dict[s] or lowerDict[string.lower(s)]
    if not out then
        out=s
        for _,p in ipairs(phrases) do
            local pat=p[1]:gsub("([^%w])","%%%1")
            out=out:gsub("%f[%w]"..pat.."%f[%W]",function() return p[2] end)
        end
    end
    if cacheCount>=1200 then table.clear(cache); cacheCount=0 end
    cache[s]=out; cacheCount=cacheCount+1
    return out
end
local active,vietnamese=true,true
local tracked,targets,connections,pending={},{},{},{}
local function connect(signal,fn)
    local c=signal:Connect(fn); table.insert(connections,c); return c
end
local function isText(o) return o:IsA("TextLabel") or o:IsA("TextButton") end
local function apply(o,r)
    if not active or not o.Parent then return end
    local v=vietnamese and translate(r.original) or r.original
    if o.Text~=v then r.writing=true; o.Text=v; r.writing=false end
end
local function untrack(o)
    local r=tracked[o]; if not r then return end
    if r.connection then r.connection:Disconnect() end
    tracked[o]=nil
end
local function track(o)
    if not active or not isText(o) or tracked[o] then return end
    local r={original=o.Text}; tracked[o]=r
    r.connection=o:GetPropertyChangedSignal("Text"):Connect(function()
        if not active or r.writing then return end
        local expected=vietnamese and translate(r.original) or r.original
        if o.Text==expected then return end
        r.original=o.Text; apply(o,r)
    end)
    apply(o,r)
end
local function attach(root)
    if not active or targets[root] then return end
    targets[root]=true
    connect(root.DescendantAdded,track)
    connect(root.DescendantRemoving,untrack)
    for _,o in ipairs(root:GetDescendants()) do track(o) end
end
local anchors={
    ["auto farm level"]=true,["select weapon"]=true,["sea event"]=true,
    ["fruit and raid"]=true,["quest and item"]=true,["auto farm"]=true,
    ["auto mastery"]=true,["auto farm boss"]=true,["auto farm chest"]=true,
    ["auto random fruit"]=true,["mirage and race"]=true,["stats and esp"]=true
}
local function branded(s)
    s=string.lower(s)
    return s:find("yielding",1,true)~=nil or s:find("project yielding",1,true)~=nil
end
local gui=Instance.new("ScreenGui")
gui.Name="YieldingLanguageSwitch"; gui.ResetOnSpawn=false; gui.IgnoreGuiInset=false; gui.DisplayOrder=1000
-- Respect Roblox's top bar and the device safe area.
gui.Parent=playerGui
local function inspect(root)
    if not active or not root.Parent or root==gui or targets[root] then return end
    if TARGET_GUI_NAME~="" then
        if root.Name==TARGET_GUI_NAME then attach(root) end
        return
    end
    if branded(root.Name) then attach(root); return end
    local seen,count={},0
    for _,o in ipairs(root:GetDescendants()) do
        if isText(o) then
            if branded(o.Text) then attach(root); return end
            local s=string.lower(o.Text)
            if anchors[s] and not seen[s] then seen[s]=true; count=count+1 end
        end
    end
    if count>=3 then attach(root) end
end
local function schedule(root)
    if not root or root==gui or targets[root] or pending[root] then return end
    pending[root]=true
    task.delay(.35,function() pending[root]=nil; inspect(root) end)
end
local function observe(o)
    if o:IsA("ScreenGui") then schedule(o)
    elseif isText(o) then schedule(o:FindFirstAncestorWhichIsA("ScreenGui")) end
end
-- Neon dropdown, upper-left safe area.
local function corner(parent,r)
    local c=Instance.new('UICorner',parent); c.CornerRadius=UDim.new(0,r); return c
end
local purple=Color3.fromRGB(180,85,255)
local white=Color3.fromRGB(248,245,255)
local function frame(parent,x,y,w,h,color,r)
    local f=Instance.new('Frame',parent); f.Position=UDim2.fromOffset(x,y); f.Size=UDim2.fromOffset(w,h); f.BackgroundColor3=color; f.BorderSizePixel=0; corner(f,r); return f
end
local function outline(parent,color,thickness,transparency)
    local s=Instance.new('UIStroke',parent); s.Color=color; s.Thickness=thickness; s.Transparency=transparency; return s
end
local function text(parent,value,x,y,w,h,size)
    local t=Instance.new('TextLabel',parent); t.Position=UDim2.fromOffset(x,y); t.Size=UDim2.fromOffset(w,h); t.BackgroundTransparency=1; t.Text=value; t.TextColor3=white; t.TextSize=size; t.Font=Enum.Font.GothamBold; return t
end
local function hit(parent)
    local b=Instance.new('TextButton',parent); b.Size=UDim2.fromScale(1,1); b.BackgroundTransparency=1; b.Text=''; b.AutoButtonColor=false; b.ZIndex=10; return b
end
local shell=frame(gui,10,8,156,38,Color3.fromRGB(28,24,43),11)
shell.Name='LanguageDropdown'; outline(shell,purple,2,.08)
local grad=Instance.new('UIGradient',shell); grad.Rotation=90; grad.Color=ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(175,155,220))
local icon=text(shell,'文 A',5,0,30,38,13)
local label=text(shell,'Tiếng Việt',36,0,94,38,13); label.TextXAlignment=Enum.TextXAlignment.Left
local arrow=text(shell,'⌄',132,0,20,38,19)
local button=hit(shell)
local panel=frame(gui,10,53,156,0,Color3.fromRGB(27,24,41),10)
panel.ClipsDescendants=true; panel.Visible=false; outline(panel,purple,1.5,.15)
local vi=frame(panel,4,4,148,32,Color3.fromRGB(119,42,211),7)
local en=frame(panel,4,40,148,32,Color3.fromRGB(39,35,55),7)
local viText=text(vi,'VI  •  Tiếng Việt',0,0,148,32,12)
local enText=text(en,'EN  •  English',0,0,148,32,12)
local viButton,enButton=hit(vi),hit(en)
local opened=false; local revision=0; local running={}
local function animate(o,d,properties,style)
    if running[o] then running[o]:Cancel() end
    local t=TweenService:Create(o,TweenInfo.new(d,style or Enum.EasingStyle.Quad,Enum.EasingDirection.Out),properties)
    running[o]=t; t:Play(); return t
end
local function cancelAnimations()
    for _,t in pairs(running) do t:Cancel() end
    table.clear(running)
end
local function setOpen(value)
    opened=value; revision=revision+1; local current=revision
    if value then panel.Visible=true end
    animate(arrow,.18,{Rotation=value and 180 or 0})
    animate(panel,.23,{Size=UDim2.fromOffset(156,value and 76 or 0),Position=UDim2.fromOffset(10,value and 53 or 48)},Enum.EasingStyle.Quart)
    if not value then task.delay(.24,function() if active and revision==current and not opened then panel.Visible=false end end) end
end
local function selectLanguage(value)
    if not active then return end
    if vietnamese~=value then
        vietnamese=value
        label.Text=value and 'Tiếng Việt' or 'English'
        label.TextTransparency=.65
        animate(label,.24,{TextTransparency=0})
        animate(vi,.2,{BackgroundColor3=value and Color3.fromRGB(119,42,211) or Color3.fromRGB(39,35,55)})
        animate(en,.2,{BackgroundColor3=not value and Color3.fromRGB(119,42,211) or Color3.fromRGB(39,35,55)})
        for o,r in pairs(tracked) do apply(o,r) end
    end
    setOpen(false)
end
connect(button.Activated,function() if active then setOpen(not opened) end end)
connect(viButton.Activated,function() selectLanguage(true) end)
connect(enButton.Activated,function() selectLanguage(false) end)
for _,root in ipairs(roots) do
    pcall(function()
        connect(root.DescendantAdded,observe)
        for _,o in ipairs(root:GetDescendants()) do if o:IsA("ScreenGui") then schedule(o) end end
    end)
end
env[CLEANUP]=function()
    active=false; cancelAnimations()
    for _,c in ipairs(connections) do c:Disconnect() end
    for o,r in pairs(tracked) do
        if r.connection then r.connection:Disconnect() end
        pcall(function() if o.Parent then o.Text=r.original end end)
    end
    table.clear(tracked); gui:Destroy(); env[CLEANUP]=nil
end
-- Dismiss only the Project Yielding credits notice through its own close button.
-- Keep the author credits and all other dialogs intact.
local creditsAttempted = setmetatable({}, {__mode = "k"})
local creditsQueued = false
local function originalText(o)
    return string.lower((tracked[o] and tracked[o].original) or o.Text)
end
local function visibleInTree(o)
    while o do
        if o:IsA("GuiObject") and not o.Visible then return false end
        if o:IsA("ScreenGui") and not o.Enabled then return false end
        o = o.Parent
    end
    return true
end
local function dismissCredits()
    if not active or type(firesignal) ~= "function" then return end
    for _,root in ipairs(roots) do
        pcall(function()
            for _,o in ipairs(root:GetDescendants()) do
                if isText(o) and originalText(o):find("i know it! (close popup)",1,true) then
                    local button = o:IsA("GuiButton") and o or o:FindFirstAncestorWhichIsA("GuiButton")
                    if button and not creditsAttempted[button] and visibleInTree(button) then
                        local parent = button.Parent
                        local confirmed = false
                        while parent and not parent:IsA("ScreenGui") do
                            for _,label in ipairs(parent:GetDescendants()) do
                                if isText(label) then
                                    local title = originalText(label)
                                    if title:find("project yielding",1,true) and title:find("credits notice",1,true) then
                                        confirmed = true; break
                                    end
                                end
                            end
                            if confirmed then break end
                            parent = parent.Parent
                        end
                        if confirmed then
                            creditsAttempted[button] = true
                            pcall(function() firesignal(button.Activated) end)
                            task.delay(.2,function()
                                if active and button.Parent and visibleInTree(button) then
                                    pcall(function() firesignal(button.MouseButton1Click) end)
                                end
                            end)
                        end
                    end
                end
            end
        end)
    end
end
local function queueCredits()
    if not active or creditsQueued then return end
    creditsQueued = true
    task.delay(.8,function()
        creditsQueued = false
        dismissCredits()
    end)
end
for _,root in ipairs(roots) do
    pcall(function()
        connect(root.DescendantAdded,function(o)
            if isText(o) then
                local value = originalText(o)
                if value:find("credits notice",1,true) or value:find("close popup",1,true) then queueCredits() end
            end
        end)
    end)
end
-- Bounded startup retries cover UI creation and delayed callback registration.
for _,delayTime in ipairs({1,3,6,12,20}) do
    task.delay(delayTime,dismissCredits)
end

-- Exact original link supplied by the user; executed only on the user's client.
local success,err=pcall(function()
    loadstring(game:HttpGet("https://raw.githubusercontent.com/bloxfruitsnokey/Redz/refs/heads/main/Aquamarine/v7.luau"))()
end)
if not success then warn("Project Yielding loader: "..tostring(err)) end
