-- One More Wipe : Lite
-- Author: Lulucat
-- NGA ID: ryanflees
-- Copyright (c) 2026 Lulucat
-- https://github.com/ryanflees/WipeLite
-- SPDX-License-Identifier: MIT

local addon,W=...
local D,ui,L=W.raid,W.ui,W.L
local text,place,button,bar=ui.text,ui.place,ui.button,D.bar
local floor,min,max,ceil=math.floor,math.min,math.max,math.ceil
local ink,navy,edge={.032,.048,.078},{.07,.105,.16},{.19,.26,.35}
local gold,cream,muted={1,.76,.31},{1,.94,.8},{.68,.76,.84}
local red,green={1,.38,.27},{.48,.92,.62}
local large="GameFontNormalLarge"
local function iconFor(item)
    if item.texture then return item.texture end
    local api=C_Spell and C_Spell.GetSpellTexture or GetSpellTexture
    if api then
        local ok,icon=pcall(api,item.icon)
        if ok and not (issecretvalue and issecretvalue(icon)) and icon and icon~=0 then
            item.texture=icon
            return icon
        end
    end
    local spec=D.classes[item.id]
    local fallback=item.fallback or spec and (spec.fallback or W.roster[item.id].icon)
    return "Interface\\Icons\\"..(fallback or "INV_Misc_Book_09")
end
local function iconText(item)
    return "|T"..iconFor(item)..":16|t "
end
local window,frame,run,battle,board,overlay,heading,subhead,number,clock,summary,remaining
local notice,banner,boss,bossHP,bossText,action,speedButton,total,group,progress,pullLabel
local menuButton,returnButton,status,statusText
local folded,foldButton,foldInfo=false,nil,nil
local boardTop,margin,gap=46,10,10
local sideX=margin+768+gap
local contentWidth=768+gap+204
local cards,cells,stats={},{},{}
local memberFocus,map,zoneTitle
local speed,paused,elapsed,paint,delay=1,false,0,0,0
local linger=0
local enter,refresh,update,lastHudTick
local function casualActive()
    if battle then return battle.casual end
    return WipeLiteDB.settings.casual
end
function W.refreshRaidTalents()
    if not run or not total then return end
    local active=casualActive()
    local n=active and 1 or 0
    for _,key in ipairs(run.history) do if D.cards[key].id==0 then n=n+1 end end
    total.label:SetText((active and iconText(D.cards.casual) or "")..L("全团天赋   × %d",n))
end
local function cardTip(item)
    if item.points then return L(item.tip,floor(item.points*run.zone.scale+.5)) end
    return L(item.tip)
end
local function tooltip(self)
    local id=self.class
    local c=D.classes[id]
    GameTooltip:SetOwner(self,"ANCHOR_LEFT")
    GameTooltip:SetText(L(c and c.name or "全团天赋"),unpack(c and c.color or gold))
    if c then
        GameTooltip:AddLine(iconText(c)..L(c.base).."  ·  "..L(c.tip),1,1,1,true)
    elseif id==0 and casualActive() then
        local item=D.cards.casual
        GameTooltip:AddLine(iconText(item)..L(item.name).."   "..cardTip(item),1,.84,.45,true)
    end
    for _,key in ipairs(D.pool) do
        local entry=D.cards[key]
        if entry.id==id and run.learned[key] and not (key=="magicWard" and run.learned.magicWardII) then
            local n=run.learned[key]
            GameTooltip:AddLine(iconText(entry)..L(entry.name)..(n>1 and " × "..n or "").."   "..cardTip(entry),.87,.84,.7,true)
        end
    end
    GameTooltip:Show()
end
local function leave() GameTooltip:Hide() end
local function roster()
    local side=place(CreateFrame("Frame",nil,frame),sideX,boardTop,204,448)
    ui.panel(side,"fill",0,0,204,448,navy,"BACKGROUND")
    text(side,10,5,72,30,"团队",gold,large,"LEFT")
    group=text(side,78,5,116,30,"",cream,nil,"RIGHT")
    for i=1,D.raidCap do
        local x,y=9+(i-1)%5*38,35+floor((i-1)/5)*28
        local cell={bg=bar(side,x,y,34,24,ink,"BORDER"),hp=bar(side,x+1,y+1,32,22,ink)}
        for j=1,2 do
            cell[j]=bar(side,x+8,y+11,18,2,muted,"OVERLAY")
            cell[j]:SetRotation(j==1 and .7854 or -.7854)
        end
        cell.value=-1
        cells[i]=cell
    end
    memberFocus=CreateFrame("Frame",nil,side)
    memberFocus:SetSize(36,26)
    ui.panel(memberFocus,"rim",0,0,36,26,gold,"OVERLAY",1)
    memberFocus:Hide()
    bar(side,9,149,186,1,edge)
    text(side,10,151,70,26,"职业",muted,nil,"LEFT")
    text(side,91,151,50,26,"伤害",muted,nil,"RIGHT")
    text(side,143,151,50,26,"治疗量",muted,nil,"RIGHT")
    for j,id in ipairs(D.order) do
        local row=place(CreateFrame("Button",nil,side),9,177+(j-1)*24,186,24)
        row.class=id
        row.title=text(row,1,0,82,24,"",D.classes[id].color,"GameFontNormalSmall","LEFT")
        row.damage=text(row,83,0,49,24,"",cream,"GameFontNormalSmall","RIGHT")
        row.heal=text(row,135,0,49,24,"",green,"GameFontNormalSmall","RIGHT")
        row:SetScript("OnEnter",tooltip)
        row:SetScript("OnLeave",leave)
        stats[id]=row
    end
    total=button(side,9,402,186,35,"",function() end)
    total.class=0
    total:SetScript("OnEnter",tooltip)
    total:SetScript("OnLeave",leave)
end
local function grid(i,id,hp,maximum)
    local c=cells[i]
    if c.id==id and c.value==hp and c.maximum==maximum then return end
    c.id,c.value,c.maximum=id,hp,maximum
    local color=id and D.classes[id].color or ink
    c.bg:SetColorTexture(color[1]*.26,color[2]*.26,color[3]*.26)
    if id and hp>0 then
        c.hp:SetColorTexture(unpack(color))
        c.hp:SetWidth(max(1,32*hp/maximum))
        c.hp:Show()
    else c.hp:Hide() end
    for j=1,2 do
        if id and hp==0 then c[j]:Show() else c[j]:Hide() end
    end
end
local function totalText(amount)
    local points=floor(amount+.5)
    if points==0 then return "–" end
    if points>=100000 then return floor(points/1000+.5).."k" end
    return tostring(points)
end
local function updateGrid()
    if battle then
        for i=1,battle.blue.size do
            local u=battle.blue.units[i]
            grid(i,u.id,u.hp,u.maxhp)
        end
    else
        local i=0
        for _,id in ipairs(D.order) do
            for j=1,run.count[id] do i=i+1; grid(i,id,1,1) end
        end
        for j=i+1,D.raidCap do grid(j,nil,nil) end
    end
    local live=battle and battle.alive or #run.party
    if group.live~=live then
        group.live=live
        group:SetText(live.." / "..D.raidCap)
    end
    for id=1,#D.classes do
        local row=stats[id]
        local s=battle and battle.stats[id]
        local d,h=s and s.damage or 0,s and s.heal or 0
        if row.d~=d then row.damage:SetText(totalText(d)); row.d=d end
        if row.h~=h then row.heal:SetText(totalText(h)); row.h=h end
    end
end
local function choose(self)
    D.choose(run,self.index)
    enter()
end
local function focusMember(self)
    if not self.slot then return end
    local n=self.slot-1
    memberFocus:SetPoint("TOPLEFT",8+n%5*38,-34-floor(n/5)*28)
    memberFocus:Show()
end
local function unfocusMember()
    memberFocus:Hide()
end
local function makeChoices()
    overlay=place(CreateFrame("Frame",nil,board),0,0,768,448)
    overlay:SetFrameLevel(board:GetFrameLevel()+14)
    bar(overlay,0,0,768,448,ink,"BACKGROUND"):SetAlpha(.78)
    heading=text(overlay,0,27,768,36,"",gold,large)
    subhead=text(overlay,0,63,768,28,"",muted)
    text(overlay,0,411,768,28,"悬停职业查看技能与天赋，悬停敌人数查看本波阵容。",muted)
    for i=1,3 do
        local c=button(overlay,37+(i-1)*238,110,218,293,"",choose)
        c.index=i
        c:SetScript("OnEnter",focusMember)
        c:SetScript("OnLeave",unfocusMember)
        c.label:ClearAllPoints()
        place(c.label,10,244,198,38)
        c.label:SetFontObject(GameFontNormalLarge)
        c.badge=text(c,9,9,200,30,"",gold)
        c.pic=D.portrait(c,25,-6,168,1,1)
        c.classIcon=place(c:CreateTexture(nil,"OVERLAY"),163,43,34,34)
        c.classIcon:SetTexture("Interface\\TargetingFrame\\UI-Classes-Circles")
        c.outline=bar(c,73,51,72,72,gold,"BORDER",2)
        c.icon=place(c:CreateTexture(nil,"ARTWORK"),76,54,66,66)
        c.icon:SetTexCoord(.06,.94,.06,.94)
        c.name=text(c,6,127,206,42,"",cream,large)
        c.tip=text(c,10,170,198,66,"",muted)
        bar(c,13,238,192,1,edge)
        cards[i]=c
    end
end
local function choices()
    local recruit=run.phase=="recruit"
    local enhance=run.phase=="enhance"
    heading:SetText(recruit and L("招募队员") or enhance and L("强化队员") or
        L("选择技能或天赋   ·   第 %d 次",#run.history+1))
    subhead:SetText(L(recruit and "选择一个职业加入团队，满 20 人后改为强化队员。" or
        enhance and "随机抽取 3 名队员，选 1 人强化至本局结束。悬停查看团队格位置。" or
        "每通过 2 波选择一次，本局已有和新加入的同职业队员共享。"))
    for i,key in ipairs(run.offers) do
        local c=cards[i]
        local item=run.phase=="draft" and D.cards[key]
        local roll=enhance and run.rolls[i]
        local id=recruit and key or enhance and roll.id or item.id
        c.slot=enhance and key or nil
        local spec=D.classes[id]
        local color=spec and spec.color or gold
        c.rim:SetColorTexture(unpack(color))
        c.body:SetColorTexture(unpack(navy))
        c.label:SetTextColor(unpack(color))
        c.badge:SetTextColor(unpack(color))
        if enhance then
            local current=run.bonus[key]
            local stat=roll.stat
            local label=stat=="hp" and "生命" or stat=="crit" and "暴击率" or stat=="armor" and "减伤" or
                (id==2 or id==4 or spec.caster) and "法术强度" or "攻击强度"
            local suffix=(stat=="crit" or stat=="armor") and "%" or ""
            local old=current and current[stat] or 0
            local scale=suffix=="" and run.zone.scale or 1
            -- Round cumulative totals so the advertised increase matches the preview.
            local before,after=floor(old*scale+.5),floor((old+roll.amount)*scale+.5)
            c.badge:SetText(L("%s  ·  第 %d 行 第 %d 列",L(spec.name),floor((key-1)/5)+1,(key-1)%5+1))
            c.name:SetText(L(label).." +"..(after-before)..suffix)
            c.tip:SetText(L("个人%s加成",L(label)).."\n+"..before..suffix.."  →  +"..after..suffix)
            c.label:SetText(roll.lucky and L("幸运强化") or L("强化"))
        elseif recruit then
            c.badge:SetText(L("%s   ·   已有 %d 人",L(spec.role),run.count[id]))
            c.name:SetText(L(spec.base))
            c.tip:SetText(L(spec.tip))
            c.label:SetText(L(spec.name))
        else
            c.badge:SetText(L(spec and spec.name or "全团").."   ·   "..L(item.spell and "技能" or "天赋"))
            c.name:SetText(L(item.name))
            c.tip:SetText(cardTip(item))
            local level=(run.learned[key] or 0)+1
            c.label:SetText(item.cap>1 and L("选择").."   "..level.." / "..item.cap or L("选择"))
        end
        local coords=spec and CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[spec.token]
        if coords then
            c.classIcon:SetTexCoord(unpack(coords))
            c.classIcon:Show()
        else c.classIcon:Hide() end
        if item then
            c.pic:Hide(); c.icon:SetTexture(iconFor(item)); c.icon:Show()
            c.outline:SetColorTexture(unpack(color)); c.outline:Show()
        else
            c.icon:Hide(); c.outline:Hide(); c.pic:Show()
            D.pose(c.pic,spec.model,0,1)
        end
    end
    overlay:Show()
end
local function enemyTip(self)
    GameTooltip:SetOwner(self,"ANCHOR_LEFT")
    GameTooltip:SetText(L("第 %d 波",run.wave),unpack(gold))
    local count=D.pullCount(run.wave)
    if count>1 then
        local sizes={}
        for i=1,count do sizes[i]=D.pullSize(run.wave,i) end
        GameTooltip:AddLine(L("分批进场    %s",table.concat(sizes," + ")),unpack(cream))
    end
    for id=7,16 do
        local count=0
        for i=1,D.total(run.wave) do if D.enemy(run.wave,i,run.zone)==id then count=count+1 end end
        if count>0 then
            local e=run.zone[id] or D.enemies[id]
            GameTooltip:AddLine(L(e[1]).." × "..count.."    "..L(e[2]),1,1,1,true)
        end
    end
    GameTooltip:Show()
end
local function hud()
    lastHudTick=battle and battle.tick
    updateGrid()
    local w=run.wave
    local left=battle and battle.total-battle.killed or D.total(w)
    if remaining.left~=left then remaining:SetText(L("本波剩余  %d",left)); remaining.left=left end
    local count=battle and battle.pulls or D.pullCount(w)
    local pull=battle and battle.pull or 0
    if pullLabel.index~=pull or pullLabel.count~=count then
        pullLabel.index,pullLabel.count=pull,count
        pullLabel:SetText(count==1 and "" or pull==0 and L("共 %d 批",count) or
            L("第 %d / %d 批",pull,count))
    end
    local time=battle and floor(battle.tick/10) or 0
    if clock.time~=time then
        clock:SetText(("%02d:%02d"):format(floor(time/60),time%60))
        clock.time=time
    end
    local chief=battle and battle.red.units[1]
    if chief and chief.boss and chief.hp>0 then
        local percent=ceil(100*chief.hp/chief.maxhp)
        if boss.id~=chief.id or boss.percent~=percent or boss.rage~=battle.rage then
            bossHP:SetWidth(max(1,370*chief.hp/chief.maxhp))
            bossText:SetText(L(chief.encounter[1]).."  "..percent.."%"..(battle.rage and "   ·   "..L("狂暴") or ""))
            boss.id,boss.percent,boss.rage=chief.id,percent,battle.rage
        end
        boss:Show()
    else boss:Hide() end
    local msg=battle and not battle.result and battle.messageUntil>battle.tick and battle.message or ""
    if notice.msg~=msg then
        notice:SetText(msg=="准备迎战第 %d 批" and L(msg,battle.pull+1) or L(msg))
        notice.msg=msg
    end
end

-- Use the first floor row. If occupied, shift toward the defeated side
-- or use the wall inside the map when there is no clear stretch of tiles.
local resultX,resultY,resultW,resultH=292,76,288,42
local returnWidth=180
local returnInset=(resultW-returnWidth)/2
local function finished()
    return run.phase=="victory" or run.phase=="wipe"
end
local function returnFromRaid()
    if finished() then
        W.showMenu("dungeon",run.unlocked or run.zone.id)
    else
        W.showMenu()
    end
end
local function showResult()
    local win=battle.result=="win"
    local side=win and battle.blue or battle.red
    local x,y,free=resultX,resultY,win and 0 or 768
    local occupied=false
    for i=1,side.size do
        local u=side.units[i]
        -- At the end of a run the return button also occupies part of the second row.
        if u.hp>0 and (u.row==1 or (finished() and u.row==2)) then
            local inset=u.row==1 and 0 or returnInset
            local current=D.location(u,battle.tick)
            local left,right=min(current,u.x)-32,max(current,u.x)+32
            if right>x+inset and left<x+resultW-inset then occupied=true end
            free=win and max(free,right) or min(free,left+inset)
        end
    end
    if occupied then
        x=win and free or free-resultW
        if x<0 or x+resultW>768 then x,y=resultX,8 end
    end
    if finished() then returnButton:Show() else returnButton:Hide() end
    banner:SetPoint("TOPLEFT",x,-y)
    banner:Show()
end

-- Sample only the raid's existing OnUpdate. The optional client metric also
-- includes other addon callbacks and has its own averaging window.
local profileFrame,profileText
local frames,seconds,frameMs,sim,peak=0,0,0,0,0
local nowMs=debugprofilestop or function() return (GetTimePreciseSec or GetTime)()*1000 end
local tick=D.tick
local function timedTick(b)
    local start=nowMs()
    D.tick(b)
    sim=sim+(nowMs()-start)
end
local function sample(self,dt)
    local start=nowMs()
    update(self,dt)
    if not battle or run.phase~="battle" then return end
    local cost=nowMs()-start
    frames,seconds,frameMs,peak=frames+1,seconds+dt,frameMs+cost,max(peak,cost)
    if seconds<.5 then return end
    local line=L("战斗 %.2f  界面 %.2f  峰值 %.2f ms  ·  飘字 %d",
        sim/frames,max(0,frameMs-sim)/frames,peak,D.numberCount)
    if GetFramerate then line=("%.0f FPS  ·  "):format(GetFramerate())..line end
    local metric=Enum and Enum.AddOnProfilerMetric
    if metric and metric.RecentAverageTime and C_AddOnProfiler and C_AddOnProfiler.GetAddOnMetric then
        local ok,value=pcall(C_AddOnProfiler.GetAddOnMetric,addon,metric.RecentAverageTime)
        if ok and type(value)=="number" and not (issecretvalue and issecretvalue(value)) then
            line=line.."  ·  "..L("插件 %.2f ms",value)
        end
    end
    profileText:SetText(line)
    frames,seconds,frameMs,sim,peak=0,0,0,0,0
end

local function syncUpdates()
    local active=window:IsShown() and battle and not paused and
        (run.phase=="battle" or run.phase=="result" or (not folded and linger<10))
    local enabled=not folded and WipeLiteDB.settings.performance and battle and run.phase=="battle"
    tick=enabled and timedTick or D.tick
    if enabled then profileFrame:Show() else profileFrame:Hide() end
    window:SetScript("OnUpdate",active and (enabled and sample or update) or nil)
end

local function foldCaption()
    foldButton.label:SetText(L(folded and "展开" or "折叠"))
    if not folded then return end
    local state=run.phase
    local prefix=L(run.zone.name).."   ·   "
    if finished() or state=="result" and not paused then
        local result=state=="victory" and L("%s通关",L(run.zone.name)) or
            prefix..L(state=="wipe" and "第 %d 波团队覆灭" or "第 %d 波胜利",run.wave)
        foldInfo:SetText(result)
        return
    end
    local status
    if paused then
        status=L(state=="result" and "结算已暂停" or "已暂停")
    elseif state=="battle" then
        foldInfo.left=battle.total-battle.killed
        status=L("自动战斗中").."   ·   "..L("%dx 倍速",speed).."   ·   "..L("本波剩余  %d",foldInfo.left)
    elseif state=="draft" then
        status=L("选择技能或天赋   ·   第 %d 次",#run.history+1)
    else
        status=L(state=="enhance" and "强化队员" or "招募队员")
    end
    foldInfo:SetText(prefix..L("第 %d / 50 波",run.wave).."   ·   "..status)
end

local function setFolded(value)
    folded=value
    if folded then
        leave()
        memberFocus:Hide()
        frame:Hide()
        window:SetSize(window.fullWidth,64)
        foldInfo:Show()
    else
        foldInfo:Hide()
        window:SetSize(window.fullWidth,window.fullHeight)
        -- A folded title bar can be dragged below the full board's lower limit.
        ui.fitWindow(window)
        frame:Show()
    end
    -- Keep the simulation and sound callback alive. Discard transient visuals
    -- so restoring the board never replays effects from earlier ticks.
    if battle and not paused then
        battle.effect=not folded and D.impact or nil
        D.resetView(battle,folded)
        if folded and battle.result then linger=10 end
        if not folded then D.render(battle,battle.tick+(battle.result and linger or elapsed*10)) end
    end
    if WipeLiteDB.settings.performance then W.applyProfile() end
    refresh()
end

local function makeFoldButton()
    -- PortraitFrame draws its border above normal content. Follow the native
    -- title's level rather than guessing an offset from the game window.
    local header=window.TitleContainer or window.CloseButton or window.NineSlice or window
    local title=CreateFrame("Frame",nil,header)
    title:SetSize(136,20)
    title:SetPoint("TOPRIGHT",window,"TOPRIGHT",-30,-3)
    title:SetFrameLevel(max(header:GetFrameLevel(),window.NineSlice and window.NineSlice:GetFrameLevel() or 0)+1)
    title:EnableMouse(false)
    foldButton=button(title,0,0,98,20,"",function() setFolded(not folded) end)
    foldButton.rim:SetColorTexture(.88,.63,.23)
    foldButton.body:SetColorTexture(.19,.105,.054)
    foldButton.label:SetTextColor(unpack(gold))
    -- Decorative divider only. Leave the space next to the native X inert.
    local bronze={.62,.42,.17}
    bar(title,104,10,9,1,bronze)
    bar(title,116,8,5,5,gold):SetRotation(math.pi/4)
    bar(title,124,10,9,1,bronze)
    foldInfo=text(window,60,29,window.fullWidth-120,28,"",cream)
    foldInfo:Hide()
    foldCaption()
end

function W.applyProfile()
    if not window then return end
    frames,seconds,frameMs,sim,peak=0,0,0,0,0
    if WipeLiteDB.settings.performance then profileText:SetText(L("正在采样…")) end
    syncUpdates()
end

refresh=function()
    foldCaption()
    if folded then
        syncUpdates()
        return
    end
    local state=run.phase
    local done=finished()
    local result=done or state=="result"
    local picking=state=="recruit" or state=="draft" or state=="enhance"
    if picking then choices() else overlay:Hide() end
    if result then
        showResult()
        local title=state=="victory" and L("%s通关",L(run.zone.name)) or
            L(state=="wipe" and "第 %d 波团队覆灭" or "第 %d 波胜利",run.wave)
        summary:SetText(L("%s  ·  存活 %d / %d",title,battle.alive,#run.party))
        summary:SetTextColor(unpack(state=="wipe" and red or gold))
    else banner:Hide() end
    if state=="victory" and run.unlocked then
        statusText:SetText(L("已解锁 D%02d",run.unlocked))
        status:Show()
    elseif paused then
        statusText:SetText(L(result and "结算已暂停" or "已暂停"))
        status:Show()
    else status:Hide() end
    menuButton.label:SetText(L(done and "副本列表" or "主菜单"))
    if picking or done then action:Hide(); speedButton:Hide()
    else
        action:Show()
        action.label:SetText(L(paused and "继续" or "暂停"))
        speedButton:Show()
    end
    speedButton.label:SetText(L("%dx 倍速",speed))
    number:SetText(L("第 %d / 50 波",run.wave))
    progress:SetWidth(contentWidth*run.wave/50)
    W.refreshRaidTalents()
    for id=1,run.classLimit do
        local row=stats[id]
        row.title:SetText(L(D.classes[id].name).." ×"..run.count[id])
        row:SetAlpha(run.count[id]>0 and 1 or .45)
    end
    hud()
    syncUpdates()
end
enter=function()
    memberFocus:Hide()
    if map.zone~=run.zone then
        map.zone=run.zone
        zoneTitle:SetText(L(run.zone.name))
        D.room(map,run.zone)
        local h,j=run.classLimit==5 and 42 or 24,0
        for _,id in ipairs(D.order) do
            local row=stats[id]
            if id<=run.classLimit then
                place(row,9,177+j*h,186,h)
                row.title:SetSize(82,h)
                row.damage:SetSize(49,h)
                row.heal:SetSize(49,h)
                row:Show()
                j=j+1
            else row:Hide() end
        end
    end
    elapsed,paint,delay,paused=0,0,0,false
    linger=0
    battle=run.phase=="battle" and D.start(run,not folded and D.impact or nil,W.raidSound,WipeLiteDB.settings.casual) or nil
    for i=#run.party+1,D.raidCap do grid(i,nil,nil) end
    WipeLiteDB.run=run.save
    D.resetView(battle,folded)
    if battle and WipeLiteDB.settings.performance then W.applyProfile() end
    if battle then
        if not folded then D.render(battle,0) end
        W.raidSound("start")
    end
    refresh()
end
local function announceClear(zone)
    if not IsInGuild or not IsInGuild() then return end
    if C_ChatInfo and C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown() then return end
    local send=C_ChatInfo and C_ChatInfo.SendChatMessage or SendChatMessage
    if send then
        send("["..W.title.."] "..L("我打通了 D%02d「%s」的全部 50 波！",zone.id,L(zone.name)),"GUILD")
    end
end
update=function(_,dt)
    if D.numberCount>0 then D.numberTime=D.numberTime+dt end
    -- Play out the last swing, hit and death without advancing the simulation.
    if not folded and battle.result and linger<10 then
        paint=paint+dt
        if paint>=.05 then
            linger=min(10,linger+paint*10)
            paint=0
            D.render(battle,battle.tick+linger)
            if linger>=10 and run.phase~="result" then syncUpdates() end
        end
    end
    if run.phase=="result" then
        delay=delay-min(dt,.25)
        if delay<=0 then D.nextWave(run); enter() end
        return
    end
    if run.phase~="battle" then return end
    -- Bound catch-up after frame stalls, independent of simulation speed.
    elapsed=elapsed+min(dt,.1)*speed
    paint=paint+dt
    while elapsed>=.1 do
        elapsed=elapsed-.1
        tick(battle)
        if battle.result then
            W.raidSound(battle.result=="wipe" and "defeat" or run.wave==50 and "victory" or "win")
            if battle.result=="win" then
                local best,id=WipeLiteDB.best,run.zone.id
                local unlock=run.wave==50 and id<#D.zones and best[id]~=50 and id==D.unlockedThrough(best)
                best[id]=max(best[id] or 0,run.wave)
                if unlock then run.unlocked=D.unlockedThrough(best) end
            end
            if battle.result=="wipe" or run.wave==50 then
                run.phase=battle.result=="wipe" and "wipe" or "victory"
                WipeLiteDB.run=nil
                -- Only on the transition, never on a redraw or a saved record.
                if run.phase=="victory" and WipeLiteDB.settings.guildAnnounce then
                    pcall(announceClear,run.zone)
                end
            else
                run.phase="result"
                delay=1.65
                run.save.wave=run.wave+1
            end
            paint=0
            if folded then linger=10 else D.render(battle,battle.tick) end
            refresh()
            return
        end
    end
    if folded then
        paint=0
        if foldInfo.left~=battle.total-battle.killed then foldCaption() end
        return
    end
    if paint>=1/20 then
        paint=paint%(1/20)
        D.render(battle,battle.tick+elapsed*10)
        if lastHudTick~=battle.tick then hud() end
    end
end
local function create()
    window,frame=ui.window("WipeLiteRaid",contentWidth+2*margin,boardTop+448+margin,36)
    makeFoldButton()
    window:HookScript("OnHide",function()
        if folded then setFolded(false) end
        window:SetScript("OnUpdate",nil)
        leave()
    end)
    -- Keep the native portrait clear. The controls share the wave header.
    zoneTitle=text(frame,60,4,133,32,"",gold,nil,"LEFT")
    number=text(frame,196,4,106,32,"",cream)
    clock=text(frame,302,4,86,32,"",muted,large)
    pullLabel=text(frame,397,4,104,32,"",gold)
    local enemies=place(CreateFrame("Button",nil,frame),510,4,144,32)
    remaining=text(enemies,0,0,144,32,"",red,nil,"RIGHT")
    enemies:SetScript("OnEnter",enemyTip)
    enemies:SetScript("OnLeave",leave)
    speedButton=button(frame,sideX-gap-100,4,100,32,"",function()
        speed=speed==4 and 1 or speed*2
        speedButton.label:SetText(L("%dx 倍速",speed))
    end)
    action=button(frame,sideX,4,94,32,"",function()
        paused=not paused
        refresh()
    end,"primary")
    menuButton=button(frame,sideX+102,4,102,32,"",returnFromRaid)
    bar(frame,margin,40,contentWidth,2,edge,"BACKGROUND",1)
    progress=bar(frame,margin,40,1,2,gold)
    board=place(CreateFrame("Frame",nil,frame),margin,boardTop,768,448)
    map=place(board:CreateTexture(nil,"BACKGROUND"),0,0,768,448)
    D.makeScene(board)
    profileFrame=place(CreateFrame("Frame",nil,board),4,420,760,24)
    profileFrame:SetFrameLevel(board:GetFrameLevel()+13)
    bar(profileFrame,0,0,760,24,ink,"BACKGROUND")
    profileText=text(profileFrame,0,0,760,24,"",cream)
    profileFrame:Hide()
    status=place(CreateFrame("Frame",nil,board),10,12,172,26)
    status:SetFrameLevel(board:GetFrameLevel()+11)
    bar(status,0,0,172,26,ink,"BACKGROUND")
    statusText=text(status,0,0,172,26,"",cream)
    boss=place(CreateFrame("Frame",nil,board),197,12,374,26)
    boss:SetFrameLevel(board:GetFrameLevel()+11)
    bar(boss,0,0,374,26,ink,"BACKGROUND")
    bossHP=bar(boss,2,2,370,22,{.64,.13,.08})
    bossText=text(boss,0,0,374,26,"",cream)
    notice=text(board,232,38,304,32,"",gold,large)
    banner=CreateFrame("Frame",nil,board)
    banner:SetSize(resultW,resultH)
    banner:SetFrameLevel(board:GetFrameLevel()+12)
    ui.panel(banner,"fill",0,0,resultW,resultH,gold,"BACKGROUND")
    ui.panel(banner,"fill",2,2,resultW-4,resultH-4,ink,"BORDER")
    summary=text(banner,0,0,resultW,resultH,"",gold,large)
    returnButton=button(banner,returnInset,resultH+10,returnWidth,42,"选择地下城",returnFromRaid,"primary")
    returnButton:Hide()
    makeChoices()
    roster()
end
function W.refreshRaidLanguage()
    if not run or not window then return end
    if WipeLiteDB.settings.performance then W.applyProfile() end
    zoneTitle:SetText(L(run.zone.name))
    remaining.left,pullLabel.count,boss.id,notice.msg=nil,nil,nil,nil
    refresh()
end
function W.hideRaid()
    if window and window:IsShown() then window:Hide(); return true end
end
function W.openRaid(resume,zoneId)
    -- Old saves remain resumable even if a previous dungeon is unfinished.
    if not resume and (not D.zones[zoneId or 1] or (zoneId or 1)>D.unlockedThrough(WipeLiteDB.best)) then return end
    if not window then create() end
    if not resume then
        run=D.new(math.random(1,1000000000),nil,zoneId)
        enter()
    elseif not run or run.save~=WipeLiteDB.run then
        run=D.restore(WipeLiteDB.run)
        if not run then WipeLiteDB.run=nil; W.showMenu(); return end
        enter()
    end
    window:Show()
    syncUpdates()
end
