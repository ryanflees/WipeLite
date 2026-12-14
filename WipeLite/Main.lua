-- One More Wipe : Lite
-- Author: Lulucat
-- NGA ID: ryanflees
-- Copyright (c) 2026 Lulucat
-- https://github.com/ryanflees/WipeLite
-- SPDX-License-Identifier: MIT

local addon,W=...
local ui,L=W.ui,W.L
local prefix="|cffffcc66"..W.title.."|r "
local gold,cream,muted={1,.76,.31},{1,.93,.76},{.67,.74,.84}
local midnight,navy,slate={.035,.051,.086},{.066,.101,.161},{.135,.19,.27}
local defaultAngle=218
local menu,landing,options,mapButton,settings
local selector,primaryButton,newRun,confirm,startButton
local checks,guildChecks,casualRows,soundRows={},{},{},{}
local playWithVolume=C_Sound and C_Sound.PlaySound
local place,text,image,button=ui.place,ui.text,ui.image,ui.button

-- Forever 1.60.1.71346: spell 116 -> visual 13 -> kits 202 and 4991.
local defaultStartKit=8174
local openings={
    [8192]={kit=8192,file=568992,label="首次开中立旗"},
    [8174]={kit=8174,file=569200,label="联盟旗被拿起"},
    [3439]={kit=3439,file=566726,label="战场开场号角"},
    [8212]={kit=8212,file=568165,label="联盟争夺敌方据点"},
}
-- Delegate variant selection, volume and mute to the client's SFX channel.
local sounds={
    cast={kit=2559,file=569765,label="寒冰箭施放"},
    hit={kit=7,file=568542,label="寒冰箭命中"},
    start=openings[defaultStartKit],
    win={kit=8173,file=569543,label="联盟占领"},
    victory={kit=8455,file=569678,label="联盟战场胜利"},
    defeat={kit=847,file=567459,label="副本失败"},
}
-- Forever 1.60.1.71346: SpellVisualKitEffect (type 5) and SoundKitEntry.
-- Prefer short, one-shot casts and impacts. Avoid looping precast/missile kits.
local nextSound={}
local function cue(key,kit,file,label,gap,ambient)
    sounds[key]={kit=kit,file=file,label=label,gap=gap,ambient=ambient}
end
cue("swing",235,567938,"近战挥击",.20,true)
cue("strike",143,567880,"近战命中",.20,true)
cue("special",3091,569828,"技能挥击",.25,true)
cue("block",3263,567863,"盾牌格挡",.28)
cue("taunt",3216,568268,"嘲讽",2)
cue("clap",3090,569222,"雷霆一击",.65)
cue("cleave",3112,568227,"顺劈斩",.45)
cue("slam",42,567879,"盾牌猛击",.45)
cue("snow",7,568542,"暴风雪",.35)
cue("fire",1484,569764,"火球术施放")
cue("firehit",1507,569559,"火球术命中")
cue("sheep",1372,569526,"变形术",1)
cue("blink",3226,569735,"闪现术",.8)
cue("sinister",5530,569227,"邪恶攻击",.3,true)
cue("evis",3133,567983,"刺骨")
cue("slice",349040,568227,"切割",.65)
cue("kidney",3323,569110,"肾击",.55)
cue("heal",1432,569570,"治疗术",.55)
cue("shield",39,569738,"真言术：盾",.65)
cue("blast",2560,569766,"心灵震爆施放")
cue("blasthit",3086,569220,"心灵震爆命中")
cue("mend",10066,569611,"愈合祷言",.65)
cue("draw",1144,567677,"拉弓",.45,true)
cue("bow",1146,567674,"放箭",.25,true)
cue("arrow",4296,567672,"箭矢命中",.25,true)
cue("multi",3071,569491,"多重射击",.45)
cue("slow",3333,569631,"震荡射击",.45)
-- Additional Forever spell casts and one-shot impacts. Avoid the drain loop.
cue("judge",1270,569768,"审判",.35)
cue("hammer",3329,569344,"制裁之锤",.55)
cue("consecrate",2562,569763,"奉献",.65)
cue("lightning",348052,569767,"闪电箭",.3)
cue("chain",305443,566735,"闪电链",.6)
-- Forever maps Wrath and Lightning Bolt to the same cast file and hit kit.
-- Use short druid nature variants here, without a looping missile sound.
cue("nature",230351,1661243,"愤怒",.3)
cue("wrathhit",230359,1687845,"愤怒命中",.32)
cue("natureHit",1506,7948300,"自然法术命中",.32)
cue("restore",1482,568917,"自然治疗",.48)
-- Forever 1064 -> visual 195424 -> target kit 3170. Chain Heal shares
-- Heal's impact (and its rate limit), separate from Prayer of Mending.
cue("chainheal",1432,569570,"治疗链",.55)
-- Rebirth 20484 -> visual 344 -> impact kit 70 -> Resurrection.ogg.
cue("rebirth",37,568667,"复生",.1)
cue("rejuv",3229,569594,"回春术",.6)
-- Moonfire 8921 -> visual 1263 -> target kit 3293. The classic impact
-- is 5734 (MoonFireImpact.ogg), not the quiet secondary layer 304138.
cue("moon",5734,569023,"月火术",.5)
cue("roots",2579,568636,"纠缠根须",.7)
cue("shadowHit",743,568670,"暗影箭命中",.32)
cue("drain",743,568670,"吸取生命",.55)
cue("corrupt",1501,568208,"腐蚀术",.65)
cue("rain",3181,568138,"火焰之雨",.7)
-- Custom enemy abilities and the legacy sandbox use matching native effects.
cue("flame",3077,568641,"火油弹",.65)
cue("whirl",5674,568519,"血色旋风",.5)
cue("crush",3218,569098,"碎甲重击",.5)
cue("rally",3222,569236,"召集亲卫",1)
cue("rage",3113,568028,"狂暴",1)
cue("flash",1434,569419,"快速治疗",.55)
cue("holy",1430,569383,"圣光术",.55)
cue("wall",3660,568510,"盾墙",1)
cue("blood",3134,568003,"嗜血",.6)
cue("backstab",355809,569059,"补刀",.45)
cue("smite",44,569402,"神圣攻击",.35)
local priority={rebirth=true,block=true,whirl=true,crush=true,rally=true,rage=true}
local budget,last=6,0
local function volumePercent(value)
    return math.max(0,math.min(100,math.floor((tonumber(value) or 100)/5+.5)*5))
end

local function syncSound()
    local enabled,volume=settings.raidSound,settings.soundVolume
    for _,row in ipairs(soundRows) do
        if enabled then row.check:Show() else row.check:Hide() end
        local canPreview=enabled and (not playWithVolume or volume>0)
        row.preview:SetEnabled(canPreview)
        row.preview:SetAlpha(canPreview and 1 or .45)
        local slider=row.slider
        if slider and playWithVolume then
            row.volume:SetAlpha(enabled and 1 or .45)
            slider:SetEnabled(enabled)
            if slider:GetValue()~=volume then slider:SetValue(volume) end
            row.percent:SetText(volume.."%")
            if volume>0 then
                row.fill:SetWidth(slider:GetWidth()*volume/100)
                row.fill:Show()
            else row.fill:Hide() end
        elseif row.volume then row.volume:Hide() end
    end
end

local function setSoundEnabled(enabled)
    settings.raidSound=enabled
    syncSound()
end

local function playSound(sound)
    local volume=settings.soundVolume
    if playWithVolume and volume==0 then return end
    -- Forever 1.60.1 supports a per-play override. Keep the kit's original
    -- mix at the default setting and never change a shared sound channel.
    if playWithVolume and (volume<100 or not PlaySound) then
        local ok,played=pcall(playWithVolume,sound.kit,"SFX",false,false,nil,volume<100 and volume/100 or nil)
        if ok then return played end
        -- Older clients may reject the extra argument. Fall back once.
        playWithVolume=nil
        syncSound()
    end
    if PlaySound then return PlaySound(sound.kit,"SFX") end
    if PlaySoundFile then return PlaySoundFile(sound.file,"SFX") end
    return false
end
function W.raidSound(phase)
    if not settings or not settings.raidSound or (playWithVolume and settings.soundVolume==0) then return end
    local sound=sounds[phase]
    if phase~="start" and phase~="win" and phase~="victory" and phase~="defeat" then
        local now=GetTime()
        if now<(nextSound[sound.kit] or 0) then return end
        -- A real-time budget is shared across both teams, even at 4x speed.
        -- Reserve the last two slots for skills. Blocks, Rebirth and boss cues bypass it.
        if not priority[phase] then
            budget=math.min(6,budget+(now-last)*12)
            last=now
            -- Moonfire may borrow one slot from the next refill. Its own
            -- half-second cooldown still merges simultaneous druid hits.
            local threshold=sound.ambient and 3 or (phase=="moon" and 0 or 1)
            if budget<threshold then return end
            budget=budget-1
        end
        nextSound[sound.kit]=now+(sound.gap or .35)
    end
    playSound(sound)
end
local function previewSound(sound)
    if playWithVolume and settings.soundVolume==0 then return end
    if not playSound(sound) then
        print(prefix..L("%s声音未播放，请检查游戏音效设置。",L(sound.label)))
    end
end
local function soundCommand(arg,choice)
    if arg=="on" or arg=="off" then
        setSoundEnabled(arg=="on")
        print(prefix..L(settings.raidSound and "战斗音效已开启" or "战斗音效已关闭"))
    elseif arg=="start" and choice~="" then
        local sound=openings[tonumber(choice)]
        if not sound then
            print(prefix.."/wipel sound start [8192 / 8174 / 3439 / 8212]")
            return
        end
        settings.startKit=sound.kit
        sounds.start=sound
        print(prefix..L("已设置开场音效 · %s (%d)",L(sound.label),sound.kit))
        previewSound(sound)
    elseif openings[tonumber(arg)] then
        previewSound(openings[tonumber(arg)])
    elseif sounds[arg] then
        previewSound(sounds[arg])
    elseif arg=="" or arg=="wrath" then
        local wrath=arg=="wrath"
        previewSound(wrath and sounds.nature or sounds.cast)
        C_Timer.After((W.raid.flight-W.raid.release)/10,function()
            previewSound(wrath and sounds.wrathhit or sounds.hit)
        end)
    else
        print(prefix.."/wipel sound [start / win / victory / defeat / wrath / moon / rebirth / chainheal / mend / cast / hit / swing / strike / block / draw / bow / arrow / on / off]")
    end
end

local function positionButton()
    if not mapButton then return end
    local theta=math.rad(settings.angle)
    local x,y=math.cos(theta),math.sin(theta)
    if GetMinimapShape and GetMinimapShape()=="SQUARE" then
        local length=math.max(math.abs(x),math.abs(y))
        x,y=x/length,y/length
    end
    mapButton:ClearAllPoints()
    mapButton:SetPoint("CENTER",Minimap,"CENTER",x*(Minimap:GetWidth()/2+4),y*(Minimap:GetHeight()/2+4))
end

local function applySettings()
    for _,check in ipairs(checks) do
        if settings.showMinimap then check:Show() else check:Hide() end
    end
    for _,check in ipairs(guildChecks) do
        if settings.guildAnnounce then check:Show() else check:Hide() end
    end
    for _,row in ipairs(casualRows) do
        if settings.casual then row.check:Show() else row.check:Hide() end
    end
    if mapButton then
        if settings.showMinimap then
            positionButton()
            mapButton:Show()
        else mapButton:Hide() end
    end
end

local function toggleButton()
    settings.showMinimap=not settings.showMinimap
    applySettings()
end

local function drag()
    local x,y=Minimap:GetCenter()
    if not x then return end
    local cx,cy=GetCursorPosition()
    local scale=Minimap:GetEffectiveScale()
    settings.angle=math.deg(math.atan2(cy/scale-y,cx/scale-x))%360
    positionButton()
end

local function toggleWindow()
    if W.hideSandbox() or W.hideRaid() then return end
    if menu and menu:IsShown() then menu:Hide() else W.showMenu() end
end

local function createMapButton()
    if mapButton or not Minimap then return end
    local b=CreateFrame("Button","WipeLiteMinimapButton",Minimap)
    mapButton=b
    b:SetSize(34,34)
    b:SetFrameStrata("MEDIUM")
    b:SetFrameLevel(Minimap:GetFrameLevel()+10)
    b:RegisterForClicks("LeftButtonUp","RightButtonUp")
    b:RegisterForDrag("LeftButton")
    image(b,"circle",0,0,34,34,midnight,"BACKGROUND")
    image(b,"circle",1,1,32,32,gold,"BORDER")
    image(b,"circle",3,3,28,28,navy,"BORDER",1)
    image(b,"knight",6,6,22,22)
    image(b,"circle",1,1,32,32,cream,"HIGHLIGHT",0,.23)
    b:SetScript("OnClick",function(_,mouse)
        if mouse=="RightButton" then W.showMenu("settings") else toggleWindow() end
    end)
    b:SetScript("OnDragStart",function(self)
        GameTooltip:Hide()
        self:SetScript("OnUpdate",drag)
    end)
    local function stop(self) self:SetScript("OnUpdate",nil) end
    b:SetScript("OnDragStop",stop)
    b:SetScript("OnHide",stop)
    b:SetScript("OnEnter",function(self)
        GameTooltip:SetOwner(self,"ANCHOR_LEFT")
        GameTooltip:SetText(W.title,unpack(gold))
        GameTooltip:AddLine(L("左键打开或关闭    右键设置"),1,1,1)
        GameTooltip:AddLine(L("按住左键沿小地图拖动"),unpack(muted))
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave",function() GameTooltip:Hide() end)
    Minimap:HookScript("OnSizeChanged",positionButton)
    applySettings()
end

-- Both settings pages edit the same persistent values. Additional options go here.
local languageButtons={}
local function highlightLanguage()
    for _,b in ipairs(languageButtons) do
        local selected=b.language==settings.language
        b.rim:SetColorTexture(unpack(selected and gold or slate))
        b.label:SetTextColor(unpack(selected and gold or cream))
    end
end
local function toggleRow(parent,x,y,label,onClick,width)
    width=width or 396
    local row=place(CreateFrame("Button",nil,parent),x,y,width,42)
    ui.panel(row,"fill",0,0,width,42,slate,"BACKGROUND")
    ui.panel(row,"fill",2,2,width-4,38,navy,"BORDER")
    ui.panel(row,"fill",16,8,26,26,gold,"ARTWORK",0)
    ui.panel(row,"fill",18,10,22,22,midnight,"ARTWORK",1)
    row.check=image(row,"check",20,12,18,18,gold,"ARTWORK",2)
    row.label=text(row,54,0,math.min(204,width-60),42,label,cream,nil,"LEFT")
    row:SetScript("OnClick",onClick)
    return row
end
local function setCasual(enabled)
    for _,row in ipairs(casualRows) do row.prompt:Hide() end
    settings.casual=enabled
    applySettings()
    W.refreshRaidTalents()
end
local function makeCasualControl(parent,x,y)
    local item=W.raid.cards.casual
    local prompt=CreateFrame("Frame",nil,parent)
    prompt:SetPoint("TOPLEFT",0,0)
    prompt:SetPoint("BOTTOMRIGHT",0,0)
    prompt:SetFrameLevel(parent:GetFrameLevel()+10)
    prompt:EnableMouse(true)
    prompt:Hide()
    parent:HookScript("OnHide",function() prompt:Hide() end)
    local shade=prompt:CreateTexture(nil,"BACKGROUND")
    shade:SetPoint("TOPLEFT",0,0)
    shade:SetPoint("BOTTOMRIGHT",0,0)
    shade:SetColorTexture(0,0,0,.72)
    local box=place(CreateFrame("Frame",nil,prompt),x,y-28,396,224)
    ui.panel(box,"fill",0,0,396,224,gold,"BACKGROUND")
    ui.panel(box,"fill",2,2,392,220,navy,"BORDER")
    place(box:CreateTexture(nil,"ARTWORK"),178,14,40,40):SetTexture(item.texture)
    text(box,8,60,380,28,"真的要做休闲玩家吗？",gold,"GameFontNormalLarge")
    text(box,16,91,364,34,item.tip,cream)
    text(box,16,125,364,38,"常驻全团天赋，在下一波开始时生效。",muted,"GameFontNormalSmall")
    button(box,38,172,154,36,"取消",function() prompt:Hide() end)
    button(box,204,172,154,36,"确认开启",function() setCasual(true) end,"primary")
    local row=toggleRow(parent,x,y,"我是休闲玩家",function()
        GameTooltip:Hide()
        if settings.casual then setCasual(false) else prompt:Show() end
    end)
    row.label:SetWidth(286)
    row.prompt=prompt
    place(row:CreateTexture(nil,"ARTWORK"),352,7,28,28):SetTexture(item.texture)
    row:SetScript("OnEnter",function(self)
        GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
        GameTooltip:SetText(L(item.name),unpack(gold))
        GameTooltip:AddLine(L(item.tip),1,1,1,true)
        GameTooltip:AddLine(L("常驻全团天赋，在下一波开始时生效。"),muted[1],muted[2],muted[3],true)
        GameTooltip:Show()
    end)
    row:SetScript("OnLeave",function() GameTooltip:Hide() end)
    casualRows[#casualRows+1]=row
end
local function makeSoundControls(parent,x,y)
    local row=toggleRow(parent,x,y,"战斗音效",function() setSoundEnabled(not settings.raidSound) end)
    row.preview=button(row,266,4,116,34,"试听",function() previewSound(sounds.cast) end)
    soundRows[#soundRows+1]=row
    if playWithVolume then
        local line=place(CreateFrame("Frame",nil,parent),x,y+48,396,32)
        row.volume=line
        text(line,0,0,86,32,"音量",cream,nil,"LEFT")
        row.percent=text(line,340,0,56,32,"",gold,nil,"RIGHT")
        local slider=place(CreateFrame("Slider",nil,line),94,0,238,32)
        row.slider=slider
        slider:SetOrientation("HORIZONTAL")
        slider:SetMinMaxValues(0,100)
        slider:SetValueStep(5)
        slider:SetObeyStepOnDrag(true)
        slider:EnableMouse(true)
        image(slider,"square",0,13,238,6,slate,"BACKGROUND")
        row.fill=image(slider,"square",0,13,238,6,gold,"ARTWORK")
        local thumb=slider:CreateTexture(nil,"OVERLAY")
        thumb:SetColorTexture(unpack(cream))
        thumb:SetSize(12,22)
        slider:SetThumbTexture(thumb)
        slider:SetScript("OnValueChanged",function(_,value)
            local percent=volumePercent(value)
            if percent==settings.soundVolume then return end
            settings.soundVolume=percent
            syncSound()
        end)
    end
    syncSound()
end
local combatRows={}
local function syncCombat()
    for _,row in ipairs(combatRows) do
        if settings.combatNumbers then row.check:Show() else row.check:Hide() end
        if settings.performance then row.perf.check:Show() else row.perf.check:Hide() end
        for _,b in ipairs(row.caps) do
            local selected=b.limit==settings.numberCap
            b:SetEnabled(settings.combatNumbers)
            b:SetAlpha(settings.combatNumbers and 1 or .4)
            b.rim:SetColorTexture(unpack(selected and gold or slate))
            b.label:SetTextColor(unpack(selected and gold or cream))
        end
    end
end
local function setNumbers(enabled,limit)
    settings.combatNumbers=enabled
    if limit then settings.numberCap=limit end
    W.raid.configureNumbers()
    W.refreshSandboxNumbers()
    syncCombat()
end
local function setPerformance(enabled)
    settings.performance=enabled
    W.applyProfile()
    syncCombat()
end
local function toggleNumbers() setNumbers(not settings.combatNumbers) end
local function togglePerformance() setPerformance(not settings.performance) end
local function makeCombatControls(parent,x,y)
    local row=toggleRow(parent,x,y,"战斗数字",toggleNumbers,194)
    row.perf=toggleRow(parent,x+202,y,"性能统计",togglePerformance,194)
    text(parent,x,y+48,82,36,"同屏上限",cream,nil,"LEFT")
    row.caps={}
    for i,cap in ipairs({20,40,80,0}) do
        local b=button(parent,x+86+(i-1)*79,y+48,73,36,cap==0 and "不限" or tostring(cap),
            function(self) setNumbers(true,self.limit) end)
        b.limit=cap
        row.caps[i]=b
    end
    combatRows[#combatRows+1]=row
    syncCombat()
end
local function repositoryLink(parent,x,y)
    local url="https://github.com/ryanflees/WipeLite"
    text(parent,x,y,82,28,"GitHub",cream,nil,"LEFT")
    local box=place(CreateFrame("EditBox",nil,parent),x+86,y,310,28)
    ui.panel(box,"fill",0,0,310,28,slate,"BACKGROUND")
    ui.panel(box,"fill",1,1,308,26,midnight,"BORDER")
    box:SetAutoFocus(false)
    box:SetFontObject("GameFontNormalSmall")
    box:SetJustifyH("CENTER")
    box:SetTextColor(.51,.82,1)
    box:SetText(url)
    box:SetScript("OnMouseUp",function(self)
        self:SetFocus()
        self:HighlightText()
    end)
    box:SetScript("OnTextChanged",function(self,userInput)
        if userInput then self:SetText(url); self:HighlightText() end
    end)
    box:SetScript("OnEditFocusLost",function(self) self:HighlightText(0,0) end)
    local function release(self) self:ClearFocus() end
    box:SetScript("OnEscapePressed",release)
    box:SetScript("OnEnterPressed",release)
    box:SetScript("OnHide",release)
    box:SetScript("OnEnter",function(self)
        GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
        GameTooltip:SetText(L("点击选中地址，按 %s 复制。",IsMacClient and IsMacClient() and "Cmd+C" or "Ctrl+C"))
        GameTooltip:Show()
    end)
    box:SetScript("OnLeave",function() GameTooltip:Hide() end)
end
local function makeControls(parent,x,y)
    local row=toggleRow(parent,x,y,"显示小地图按钮",toggleButton)
    checks[#checks+1]=row.check
    button(row,266,4,116,34,"重置位置",function()
        settings.angle=defaultAngle
        positionButton()
    end)
    row:SetScript("OnEnter",function(self)
        GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
        GameTooltip:SetText(L("显示小地图按钮"),unpack(gold))
        GameTooltip:AddLine(L("左键打开主菜单，右键打开设置。拖动可调整按钮位置。"),1,1,1)
        GameTooltip:AddLine(L("隐藏按钮后，输入 |cffffce65/wipel settings|r 可重新开启。"),unpack(muted))
        GameTooltip:Show()
    end)
    row:SetScript("OnLeave",function() GameTooltip:Hide() end)
    local guild=toggleRow(parent,x,y+48,"通关后向公会通报",function()
        settings.guildAnnounce=not settings.guildAnnounce
        applySettings()
    end)
    guild.label:SetWidth(328)
    guildChecks[#guildChecks+1]=guild.check
    makeCasualControl(parent,x,y+96)
    makeSoundControls(parent,x,y+144)
    local numberY=y+(playWithVolume and 230 or 192)
    makeCombatControls(parent,x,numberY)
    local languageY=numberY+90
    text(parent,x,languageY,82,36,"语言",cream,nil,"LEFT")
    -- Keep language codes readable even on clients missing a particular script.
    for i,key in ipairs({"auto","en","ko","zh"}) do
        local b=button(parent,x+86+(i-1)*79,languageY,73,36,key=="auto" and "自动" or key:upper(),
            function(self) W.setLanguage(self.language) end)
        b.language=key
        languageButtons[#languageButtons+1]=b
    end
    repositoryLink(parent,x,languageY+40)
    highlightLanguage()
    applySettings()
end

local function registerOptions()
    if not ((Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory)
        or InterfaceOptions_AddCategory) then return end
    local page=CreateFrame("Frame","WipeLiteOptionsPanel",UIParent)
    page:Hide()
    page.name=W.title
    text(page,20,14,380,40,page.name,gold,"GameFontNormalLarge","LEFT")
    makeControls(page,20,66)
    if Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory then
        local category=Settings.RegisterCanvasLayoutCategory(page,page.name)
        Settings.RegisterAddOnCategory(category)
    else InterfaceOptions_AddCategory(page) end
end

local function star(parent,x,y,r,color)
    image(parent,"dot",x-r,y-1,2*r,2,color,"BORDER")
    image(parent,"dot",x-1,y-r,2,2*r,color,"BORDER")
    if r>4 then image(parent,"dot",x-2,y-2,4,4,cream,"BORDER",1) end
end

local function wordmark(parent)
    image(parent,"logo",120,26,420,139)
    image(parent,"square",208,185,78,1,slate,"BORDER")
    image(parent,"square",374,185,78,1,slate,"BORDER")
    text(parent,286,172,88,26,"L I T E",gold,"GameFontNormalLarge")
end

local function buildLanding(content)
    landing=place(CreateFrame("Frame",nil,content),0,0,660,486)
    for _,s in ipairs({{62,86,5},{111,124,3},{161,71,2},{204,103,4},{115,48,2},
        {65,197,2},{182,255,3},{97,246,5},{54,286,2}}) do
        local c=s[3]>=4 and gold or {.33,.52,.68}
        star(landing,s[1],s[2],s[3],c)
        star(landing,660-s[1],s[2],s[3],c)
    end
    wordmark(landing)
    local heroes={}
    for _,entry in ipairs({{2,79,335},{5,159,335},{1,119,397},
                           {4,552,335},{3,512,397}}) do
        local id,x,y=unpack(entry)
        image(landing,"circle",x-28,y-9,56,13,midnight,"BORDER",0,.93)
        local rig=W.newRig(landing,85)
        rig:SetPoint("TOPLEFT",x-32,57-y)
        local face=x<330 and 1 or -1
        W.pose(rig,id,face,"idle",id*.1)
        heroes[#heroes+1]={rig,id,face}
    end
    local clock,last=0,0
    landing:SetScript("OnUpdate",function(_,dt)
        clock=clock+dt
        if clock-last<1/24 then return end
        last=clock
        for _,hero in ipairs(heroes) do
            W.pose(hero[1],hero[2],hero[3],"idle",clock+hero[2]*.1)
        end
    end)
    local function startGame() W.showMenu("dungeon") end
    primaryButton=button(landing,210,221,240,48,"继续游戏",function()
        if not WipeLiteDB.run then return startGame() end
        menu:Hide()
        W.openRaid(true)
    end,"primary")
    startButton=button(landing,210,276,240,44,"开始新游戏",startGame,"secondary")
    button(landing,210,328,240,44,"设置",function() W.showMenu("settings") end,"secondary")
    button(landing,210,380,240,44,"关闭",function() menu:Hide() end,"secondary")
    text(landing,210,433,240,22,"作者 Lulucat",gold)
    image(landing,"square",124,444,132,1,slate,"BORDER")
    image(landing,"square",404,444,132,1,slate,"BORDER")
    text(landing,200,455,260,20,W.title.."    ·    v0.5.30",muted,"GameFontNormalSmall")
end

local selected,selectZone=1,nil
local function buildSelector(content)
    local D=W.raid
    selector=place(CreateFrame("Frame",nil,content),0,0,660,486)
    text(selector,24,12,220,34,"选择地下城",gold,"GameFontNormalLarge","LEFT")
    text(selector,250,12,386,34,"50 波     ·     20 人团队     ·     自动战斗",muted,nil,"RIGHT")
    local tabs,rows={},{}
    local function highlight(b,active)
        b.rim:SetColorTexture(unpack(active and gold or slate))
        b.body:SetColorTexture(unpack(active and slate or midnight))
        b.label:SetTextColor(unpack(active and gold or cream))
    end
    for i,title in ipairs(D.chapters) do
        local first=(i-1)*5+1
        tabs[i]=button(selector,24+(i-1)*155,54,147,38,title,function() selectZone(first) end,"secondary")
    end
    for i=1,5 do
        local row=button(selector,24,106+(i-1)*52,220,46,"",function(self) selectZone(self.zoneId) end)
        row.label:ClearAllPoints()
        place(row.label,8,0,157,46)
        row.label:SetJustifyH("LEFT")
        row.record=text(row,165,0,49,46,"",muted,nil,"RIGHT")
        rows[i]=row
    end
    ui.panel(selector,"fill",256,106,378,254,slate,"BACKGROUND")
    ui.panel(selector,"fill",258,108,374,250,midnight,"BORDER")
    local room=place(selector:CreateTexture(nil,"ARTWORK"),258,108,374,110)
    local shade=place(selector:CreateTexture(nil,"ARTWORK",nil,1),258,108,374,110)
    shade:SetColorTexture(.02,.03,.06,.55)
    local portrait=D.portrait(selector,268,80,156,15,-1)
    portrait:SetDrawLayer("ARTWORK",2)
    local name=text(selector,430,112,196,48,"",gold,"GameFontNormalLarge","LEFT")
    local classes=text(selector,430,160,196,28,"",cream,nil,"LEFT")
    local scale=text(selector,430,188,196,24,"",gold,"GameFontNormalSmall","LEFT")
    local mid=text(selector,272,224,346,27,"",cream,nil,"LEFT")
    local midTip=text(selector,272,251,346,26,"",muted,nil,"LEFT")
    local final=text(selector,272,286,346,27,"",gold,nil,"LEFT")
    local finalTip=text(selector,272,313,346,26,"",muted,nil,"LEFT")
    confirm=text(selector,14,365,632,36,"",gold)
    selectZone=function(id)
        local zone=D.zones[id]
        selected=id
        local unlocked=D.unlockedThrough(WipeLiteDB.best)
        local chapter=math.ceil(id/5)
        for i,b in ipairs(tabs) do highlight(b,i==chapter) end
        for i,b in ipairs(rows) do
            local n=(chapter-1)*5+i
            local best=WipeLiteDB.best[n] or 0
            b.zoneId=n
            b.label:SetText(("D%02d   %s"):format(n,L(D.zones[n].name)))
            b:SetAlpha((n<=unlocked or n==id) and 1 or .6)
            b.record:SetText(n>unlocked and L("锁定") or best==50 and L("通关") or best>0 and L("%d 波",best) or "–")
            b.record:SetTextColor(unpack(n<=unlocked and best==50 and gold or muted))
            highlight(b,n==id)
        end
        D.room(room,zone)
        -- Crop the room preview instead of stretching its floor tiles.
        local y=(zone.room-1)*512
        room:SetTexCoord(0,.75,y/2048,(y+226)/2048)
        D.pose(portrait,zone[15].model,0,1)
        name:SetText(L(zone.name))
        scale:SetText(L("数值倍率 ×%.2f",zone.scale))
        classes:SetText(L(id==1 and "5 个初始职业" or "全部 9 个职业"))
        local function describe(label,tip,wave,unit)
            local ability=D.abilities[unit.skill]
            label:SetText(L("%d 波   %s   ·   %s",wave,L(unit[1]),L(ability[1])))
            tip:SetText(L(wave==25 and "%s，带领 12 名部下" or "%s，分两次召集亲卫",L(ability[2])))
        end
        describe(mid,midTip,25,zone[16])
        describe(final,finalTip,50,zone[15])
        newRun.confirmed=false
        local available=id<=unlocked
        newRun:SetEnabled(available)
        newRun:SetAlpha(available and 1 or .5)
        if not available then
            newRun.label:SetText(L("尚未解锁"))
            confirm:SetText(L("依次通关至 D%02d「%s」后解锁。",id-1,L(D.zones[id-1].name)))
            return
        end
        newRun.label:SetText(L("进入副本"))
        confirm:SetText(id==1 and L("从第 2 个地下城起，开放圣骑士、萨满、术士和德鲁伊。") or
            L("常见敌人    %s    ·    %s",L(D.enemies[zone.first][1]),L(D.enemies[zone.second][1])))
    end
    newRun=button(selector,337,408,220,50,"进入副本",function(self)
        if selected>D.unlockedThrough(WipeLiteDB.best) then return end
        local save=WipeLiteDB.run
        if save and not self.confirmed then
            self.confirmed=true
            self.label:SetText(L("确认重新开始"))
            confirm:SetText(L("将替换「%s」第 %d 波的进度。",L(D.zones[save.zone or 1].name),save.wave))
            return
        end
        menu:Hide()
        W.openRaid(false,selected)
    end,"primary")
    button(selector,103,408,220,50,"返回主菜单",function() W.showMenu() end,"secondary")
end

local function buildMenu()
    local content
    menu,content=ui.window("WipeLiteMenu",660,486)
    buildLanding(content)
    buildSelector(content)
    options=place(CreateFrame("Frame",nil,content),0,0,660,486)
    image(options,"square",132,29,134,1,slate,"BORDER")
    image(options,"square",394,29,134,1,slate,"BORDER")
    text(options,270,13,120,32,"设置",gold,"GameFontNormalLarge")
    makeControls(options,132,47)
    button(options,210,441,240,36,"返回主菜单",function() W.showMenu() end,"secondary")
end

function W.showMenu(page,zoneId)
    W.hideSandbox()
    W.hideRaid()
    if not menu then buildMenu() end
    landing:Hide(); options:Hide(); selector:Hide()
    if page=="settings" then options:Show()
    elseif page=="dungeon" then
        selectZone(zoneId or W.raid.unlockedThrough(WipeLiteDB.best))
        selector:Show()
    else
        primaryButton.label:SetText(L(WipeLiteDB.run and "继续游戏" or "开始新游戏"))
        primaryButton:SetPoint("TOPLEFT",210,WipeLiteDB.run and -221 or -262)
        if WipeLiteDB.run then startButton:Show() else startButton:Hide() end
        landing:Show()
    end
    menu:Show()
end

function W.refreshLanguage()
    highlightLanguage()
    if menu then
        primaryButton.label:SetText(L(WipeLiteDB.run and "继续游戏" or "开始新游戏"))
        if selector:IsShown() then selectZone(selected) end
    end
    W.refreshRaidLanguage()
    W.refreshSandboxLanguage()
end

local loader=CreateFrame("Frame")
loader:RegisterEvent("ADDON_LOADED")
loader:SetScript("OnEvent",function(self,event,name)
    if event=="PLAYER_LOGIN" then
        self:UnregisterEvent(event)
        createMapButton()
        positionButton()
        registerOptions()
        return
    end
    if name~=addon then return end
    self:UnregisterEvent(event)
    if type(WipeLiteDB)~="table" then WipeLiteDB={} end
    if type(WipeLiteDB.best)~="table" then WipeLiteDB.best={} end
    for i=1,#W.raid.zones do
        local n=WipeLiteDB.best[i]
        if type(n)~="number" or n<1 or n>50 or n~=math.floor(n) then WipeLiteDB.best[i]=nil end
    end
    if not W.raid.restore(WipeLiteDB.run) then WipeLiteDB.run=nil end
    if not W.battle(WipeLiteDB.layout) then WipeLiteDB.layout=W.sample() end
    if type(WipeLiteDB.settings)~="table" then WipeLiteDB.settings={} end
    settings=WipeLiteDB.settings
    settings.combatNumbers=settings.combatNumbers~=false
    local cap=settings.numberCap
    if cap~=0 and cap~=20 and cap~=40 and cap~=80 then settings.numberCap=40 end
    settings.performance=settings.performance==true
    if not W.setLanguage(settings.language) then W.setLanguage("auto") end
    sounds.start=openings[settings.startKit] or openings[defaultStartKit]
    settings.showMinimap=settings.showMinimap~=false
    settings.guildAnnounce=settings.guildAnnounce~=false
    settings.casual=settings.casual==true
    settings.raidSound=settings.raidSound~=false
    settings.soundVolume=volumePercent(settings.soundVolume)
    settings.angle=(tonumber(settings.angle) or defaultAngle)%360
    SLASH_WIPELITE1="/wipel"
    SLASH_WIPELITE2="/wipelite"
    SlashCmdList.WIPELITE=function(msg)
        local cmd,arg,choice=(msg or ""):lower():match("^%s*(%S*)%s*(%S*)%s*(%S*)")
        if cmd=="settings" or cmd=="设置" then W.showMenu("settings")
        elseif cmd=="lang" then
            if not W.setLanguage(arg) then
                print(prefix.."/wipel lang [auto / en / ko / zh]  ("..W.language..")")
            end
        elseif cmd=="numbers" then
            if arg=="on" or arg=="off" then setNumbers(arg=="on")
            elseif arg=="20" or arg=="40" or arg=="80" then setNumbers(true,tonumber(arg))
            elseif arg=="unlimited" then setNumbers(true,0)
            else print(prefix.."/wipel numbers [on / off / 20 / 40 / 80 / unlimited]") end
        elseif cmd=="perf" then
            if arg=="" then togglePerformance()
            elseif arg=="on" or arg=="off" then setPerformance(arg=="on")
            else print(prefix.."/wipel perf [on / off]") end
        elseif cmd=="sound" then soundCommand(arg,choice)
        elseif cmd=="minimap" then toggleButton()
        elseif cmd=="sandbox" then
            if menu then menu:Hide() end
            W.hideRaid()
            W.openSandbox()
        else toggleWindow() end
    end
    createMapButton()
    self:RegisterEvent("PLAYER_LOGIN")
    print(prefix..L("输入 /wipel 打开主菜单"))
end)
