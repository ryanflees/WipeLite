-- One More Wipe : Lite
-- Author: Lulucat
-- NGA ID: ryanflees
-- Copyright (c) 2026 Lulucat
-- https://github.com/ryanflees/WipeLite
-- SPDX-License-Identifier: MIT

local addon, W = ...
local folder = "Interface\\AddOns\\"..addon.."\\Media\\"
local units, effects = folder.."SpumParts.tga", folder.."Effects.tga"
local floor, min, max = math.floor, math.min, math.max
local ink, panel, line = {0.044,0.060,0.086}, {0.082,0.105,0.141}, {0.21,0.26,0.32}
local white, muted, gold = {0.94,0.94,0.91}, {0.65,0.71,0.78}, {1,0.79,0.42}
local colors = {{0.29,0.78,1},{1,0.38,0.32}}
local names = {"蓝方","红方"}
local spellIDs = {871,133,2098,2061,19434,635}
local textureAPI = C_Spell and C_Spell.GetSpellTexture or GetSpellTexture
local frame, board, clock, info, blue, red, play, speedButton, result, resultBox
local teamButtons, cards, actors, impacts, missiles = {}, {}, {}, {}, {}
local team, chosen, speed, mode, battle = 1,1,1,"edit"
local elapsed, idle, renderTime, linger = 0,0,0,0
local hovered, ghost, selection, inspected, inspectedHP, fxLayer
local refresh, render, reset
local history = {}

local place,text,button,L=W.ui.place,W.ui.text,W.ui.button,W.L

local function fill(tex,color,alpha)
    tex:SetColorTexture(color[1],color[2],color[3],alpha or 1)
end

local function box(parent,x,y,w,h,color,alpha,layer,sub)
    local t=place(parent:CreateTexture(nil,layer or "BACKGROUND",nil,sub or 0),x,y,w,h)
    fill(t,color,alpha)
    return t
end

local function paint(b,c,active)
    fill(b.rim,active and c or line)
    fill(b.body,active and {c[1]*0.29,c[2]*0.29,c[3]*0.29} or panel)
    b.label:SetTextColor(unpack(active and c or white))
end

local function graphic(parent,path,layer,w,h,sub)
    local t=parent:CreateTexture(nil,layer,nil,sub or 0)
    t:SetSize(w,h)
    t:SetTexture(path,nil,nil,"NEAREST")
    return t
end

local function tooltip(owner,id,u)
    local s=W.roster[id]
    GameTooltip:SetOwner(owner,"ANCHOR_RIGHT")
    local icon=spellIDs[id] and textureAPI and textureAPI(spellIDs[id])
    GameTooltip:SetText("|T"..(icon or ("Interface\\Icons\\"..s.icon))..":20|t  "..L(s.name),unpack(gold))
    if u then
        local c=colors[u.team]
        GameTooltip:AddLine(L(names[u.team]).."   "..u.hp.." / "..s.hp,c[1],c[2],c[3])
    end
    GameTooltip:AddLine(L("生命 %d    攻击 %d    射程 %d 格",s.hp,s.power,s.range),1,1,1)
    GameTooltip:AddLine(L("攻击间隔 %.2f 秒",s.delay*W.step),0.7,0.77,0.84)
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine(L(s.skill),unpack(gold))
    GameTooltip:AddLine(L(s.tip),0.93,0.93,0.93,true)
    GameTooltip:Show()
end

local function hint()
    if mode=="edit" then
        info:SetText(L("左键放置或替换    /    右键移除"))
    elseif mode=="paused" then info:SetText(L("已暂停    /    继续或重置布阵"))
    elseif mode=="done" then info:SetText(L("重置后可调整阵容"))
    elseif battle.tick>=1200 then info:SetText(L("决战阶段    /    治疗失效"))
    elseif battle.tick>=600 then info:SetText(L("治疗衰减中    /    60 秒时失效"))
    else info:SetText(L("自动战斗中")) end
end

local function hover(c)
    hovered=c
    local u=battle.grid[(c.y-1)*W.cols+c.x]
    if u~=inspected or (u and u.hp~=inspectedHP) then
        if u then tooltip(c,u.id,u) else GameTooltip:Hide() end
        inspected,inspectedHP=u,u and u.hp
    end
    selection:Hide()
    ghost:Hide()
    if mode=="edit" then
        local x,y=(c.x-1)*64,c.y*64
        selection:SetPoint("TOPLEFT",x,-y)
        fill(selection,colors[team],0.21)
        selection:Show()
        if not u then
            ghost:SetPoint("TOPLEFT",x,-y)
            W.pose(ghost,chosen,team==1 and 1 or -1,"idle",0)
            ghost:Show()
        end
    end
end

local function unhover()
    hovered,inspected=nil,nil
    selection:Hide()
    ghost:Hide()
    GameTooltip:Hide()
end

local function replaceLayout(layout)
    history[#history+1]=WipeLiteDB.layout
    if #history>32 then table.remove(history,1) end
    WipeLiteDB.layout=layout
    reset()
end

local function edit(c,mouse)
    if mode~="edit" then return end
    local layout={unpack(WipeLiteDB.layout)}
    local slot=#layout+1
    for i,p in ipairs(layout) do
        if p[3]==c.x and p[4]==c.y then slot=i break end
    end
    if mouse=="RightButton" then
        if slot>#layout then return end
        table.remove(layout,slot)
    else
        if battle.count[team]>=W.cap and (not layout[slot] or layout[slot][2]~=team) then
            info:SetText(L("%s已满，最多 %d 个单位",L(names[team]),W.cap))
            return
        end
        layout[slot]={chosen,team,c.x,c.y}
    end
    replaceLayout(layout)
end

local function makeBoard()
    board=place(CreateFrame("Frame",nil,frame),16,64,768,448)
    local map=graphic(board,folder.."Crypt.tga","BACKGROUND",768,448)
    map:SetPoint("TOPLEFT")
    map:SetTexCoord(0,768/1024,0,448/2048)
    box(board,276,16,216,32,ink,0.94,"BORDER")
    info=text(board,276,16,216,32,"",white)
    for y=1,W.rows do
        for x=1,W.cols do
            local c=place(CreateFrame("Button",nil,board),(x-1)*64,y*64,64,64)
            c.x,c.y=x,y
            c:RegisterForClicks("LeftButtonUp","RightButtonUp")
            c:SetScript("OnClick",edit)
            c:SetScript("OnEnter",hover)
            c:SetScript("OnLeave",unhover)
        end
    end
    selection=box(board,0,0,64,64,white,0.2,"BORDER")
    fxLayer=place(CreateFrame("Frame",nil,board),0,0,768,448)
    fxLayer:SetFrameLevel(board:GetFrameLevel()+3)
    ghost=W.newRig(board,60)
    ghost:SetAlpha(0.58)
    ghost:Hide()
    selection:Hide()
    resultBox=place(CreateFrame("Frame",nil,board),224,221,320,70)
    resultBox:SetFrameLevel(board:GetFrameLevel()+5)
    box(resultBox,0,0,320,70,gold,0.9)
    box(resultBox,1,1,318,68,ink,1,"BORDER")
    result=text(resultBox,0,5,320,32,"",gold,"GameFontNormalLarge")
    text(resultBox,0,35,320,24,"点击「重置」返回开战前的布阵",muted)
    resultBox:Hide()
end

local function makeRoster()
    for i=1,2 do
        local side=i
        teamButtons[i]=button(frame,800+(i-1)*104,64,96,38,names[i],function()
            if mode=="edit" then team=side; refresh() end
        end)
    end
    text(frame,800,108,200,25,"英雄",gold,nil,"LEFT")
    text(frame,800,305,200,25,"山寨盗匪",gold,nil,"LEFT")
    for i,s in ipairs(W.roster) do
        local id=i
        local n=(i-1)%6
        local b=button(frame,800+n%2*104,137+floor(n/2)*56+(i>6 and 197 or 0),96,50,s.name,function()
            if mode=="edit" then chosen=id; refresh() end
        end)
        b.label:ClearAllPoints()
        place(b.label,39,0,56,50)
        local portrait=W.newRig(b,43)
        portrait:SetPoint("TOPLEFT",-10,16)
        W.pose(portrait,id,1,"idle",0)
        b:SetScript("OnEnter",function(self) tooltip(self,id) end)
        b:SetScript("OnLeave",function() GameTooltip:Hide() end)
        cards[i]=b
    end
end

local function makeActor()
    local a={}
    a.body=W.newRig(board,60)
    a.body.shadow=graphic(a.body,units,"BORDER",46,11,1)
    a.body.shadow:SetTexCoord(0,64/256,0,16/256)
    a.track=box(a.body,9,2,46,7,ink,1,"OVERLAY",1)
    a.hp=box(a.body,10,3,44,5,white,1,"OVERLAY",2)
    return a
end

local function position(u,t)
    local x,y=u.x,u.y
    local left=1-(t-u.moved)/u.s.move
    if left>0 then
        x=x+(u.oldX-x)*left
        y=y+(u.oldY-y)*left
    end
    return (x-1)*64,y*64
end

local function drawActor(i,u,t)
    local a=actors[i]
    if not a then a=makeActor(); actors[i]=a end
    if not u or (u.death and t-u.death>=20) then
        a.body:Hide()
        return
    end
    local x,y=position(u,u.death or t)
    W.animate(a.body,u,t,idle)
    if a.x~=x or a.y~=y or a.unit~=u then
        a.body:SetPoint("TOPLEFT",x,-y)
        a.x,a.y=x,y
    end
    if u.death then
        a.hp:Hide()
        a.track:Hide()
        a.body:SetAlpha(min(1,(20-t+u.death)/9))
        return
    end
    if a.unit~=u or a.health~=u.hp then
        if a.unit~=u then
            -- Sandbox IDs 7+ are enemies, even on the player's side.
            local hero=u.team==1 and u.id<=6 and W.raid.classes[u.id]
            fill(a.hp,hero and hero.color or colors[u.team])
        end
        a.hp:SetWidth(max(1,44*u.hp/u.s.hp))
        a.unit,a.health=u,u.hp
        a.body:Show()
        a.body:SetAlpha(1)
        a.hp:Show()
        a.track:Show()
    end
end

local function impact(u,amount,fx,face,source)
    local a
    for _,v in ipairs(impacts) do
        if not v.start then
            a=v
        elseif v.unit==u and (v.amount<0)==(amount<0) then
            if battle.tick-v.start<=5 then amount=amount+v.amount end
            a=v
            break
        end
    end
    if not a then
        if #impacts>=64 then return end
        a={pic=graphic(fxLayer,effects,"OVERLAY",52,52)}
        a.num=text(fxLayer,0,0,72,24,"",white,"GameFontNormalLarge")
        a.num:Hide()
        impacts[#impacts+1]=a
    end
    a.start,a.fx,a.face=battle.tick,fx,face
    a.unit,a.amount=u,amount
    a.x,a.y=position(u,battle.tick)
    if fx==1 then
        local x,y=position(source,battle.tick)
        a.pic:SetPoint("TOPLEFT",x+6+face*10,-y-9)
    else a.pic:SetPoint("TOPLEFT",a.x+6,-a.y-3) end
    a.number=WipeLiteDB.settings.combatNumbers
    if a.number then
        a.num:SetText(amount<0 and "+"..(-amount) or tostring(amount))
        a.num:SetTextColor(unpack(amount<0 and {0.42,1,0.48} or fx==1 and white or gold))
    end
    a.pic:Show()
end

local lengths={8,11,10,12}
local function drawEffects(t)
    local prefs=WipeLiteDB.settings
    local remaining=not prefs.combatNumbers and 0 or prefs.numberCap==0 and math.huge or prefs.numberCap
    for _,a in ipairs(impacts) do
        if a.start then
            local age=t-a.start
            if age>=16 then
                a.start=nil
                a.num:Hide()
                a.pic:Hide()
            else
                if age<9 then
                    local f=floor(age*lengths[a.fx]/9)
                    local l,r=(f*32+0.5)/512,(f*32+31.5)/512
                    if a.face<0 then l,r=r,l end
                    a.pic:SetTexCoord(l,r,((a.fx-1)*32+0.5)/256,(a.fx*32-0.5)/256)
                else a.pic:Hide() end
                if remaining>0 and a.number then
                    remaining=remaining-1
                    a.num:SetPoint("TOPLEFT",a.x+(a.amount<0 and 11 or -17),-a.y+15+age*1.3)
                    a.num:SetAlpha(min(1,(16-age)/6))
                    a.num:Show()
                else a.num:Hide() end
            end
        end
    end
    local n=0
    for _,hit in ipairs(battle.pending) do
        if t>=hit.start and t<hit.due and mode~="done" then
            n=n+1
            local dot=missiles[n]
            if not dot then
                dot=graphic(fxLayer,units,"ARTWORK",14,14,4)
                dot:SetTexCoord(64/256,80/256,0,16/256)
                missiles[n]=dot
            end
            local x,y=position(hit.source,t)
            local tx,ty=position(hit.target,t)
            local p=(t-hit.start)/(hit.due-hit.start)
            dot:SetPoint("TOPLEFT",x+25+(tx-x)*p,-y-25-(ty-y)*p)
            dot:SetVertexColor(unpack(hit.fx==2 and gold or hit.fx==3 and colors[1] or {0.36,1,0.45}))
            dot:Show()
        end
    end
    for i=n+1,#missiles do missiles[i]:Hide() end
end

render=function()
    local t=battle.tick+elapsed/W.step+linger
    for i=1,max(#actors,#battle.units) do drawActor(i,battle.units[i],t) end
    drawEffects(t)
    local s=floor(battle.tick*W.step)
    clock:SetText(("%02d:%02d"):format(floor(s/60),s%60))
    blue:SetText(L("蓝方").."   "..battle.count[1])
    red:SetText(battle.count[2].."   "..L("红方"))
end

refresh=function()
    for i,b in ipairs(teamButtons) do
        paint(b,colors[i],i==team)
        b:SetAlpha(mode=="edit" and 1 or 0.58)
    end
    for i,b in ipairs(cards) do
        paint(b,colors[team],chosen==i)
        b:SetAlpha(mode=="edit" and 1 or 0.58)
    end
    local titles={edit="开始战斗",paused="继续",running="暂停",done="再战一次"}
    play.label:SetText(L(titles[mode]))
    speedButton.label:SetText(L("%dx 倍速",speed))
    hint()
    if mode=="done" then
        result:SetText(battle.winner==0 and L("平局") or L("%s获胜",L(names[battle.winner])))
        result:SetTextColor(unpack(colors[battle.winner] or gold))
        resultBox:Show()
    else resultBox:Hide() end
    if hovered then hover(hovered) end
    render()
end

reset=function()
    battle=W.battle(WipeLiteDB.layout)
    battle.effect=impact
    battle.sound=W.raidSound
    mode,elapsed,linger="edit",0,0
    for _,a in ipairs(impacts) do
        a.start=nil
        a.pic:Hide()
        a.num:Hide()
    end
    refresh()
end

local function toggle()
    if mode=="done" then reset() end
    if battle.count[1]==0 or battle.count[2]==0 then
        info:SetText(L("请给蓝红双方各放至少一个单位"))
        return
    end
    mode=mode=="running" and "paused" or "running"
    refresh()
end

local function update(_,dt)
    if mode=="paused" then return end
    renderTime=renderTime+dt
    idle=idle+dt
    if mode=="running" then
        elapsed=elapsed+min(dt,0.25)*speed
        while elapsed>=W.step do
            elapsed=elapsed-W.step
            W.update(battle)
            if battle.tick==600 or battle.tick==1200 then hint() end
            if battle.winner then
                mode,elapsed="done",0
                refresh()
                return
            end
        end
    elseif mode=="done" then linger=min(20,linger+dt/W.step) end
    if renderTime>=(mode=="running" and 1/60 or 1/24) then
        renderTime=0
        render()
        if hovered and mode=="running" then hover(hovered) end
    end
end

local function scale()
    frame:SetScale(min(1, (UIParent:GetWidth()-12)/1016, (UIParent:GetHeight()-12)/590))
end

local function create()
    frame=CreateFrame("Frame","WipeLiteWindow",UIParent)
    frame:SetSize(1016,590)
    frame:SetPoint("CENTER")
    frame:SetFrameStrata("DIALOG")
    frame:SetClampedToScreen(true)
    frame:EnableMouse(true)
    frame:SetMovable(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart",frame.StartMoving)
    frame:SetScript("OnDragStop",frame.StopMovingOrSizing)
    frame:SetScript("OnHide",function()
        if mode=="running" then mode="paused"; refresh() end
        unhover()
    end)
    frame:SetScript("OnEvent",scale)
    frame:RegisterEvent("UI_SCALE_CHANGED")
    frame:RegisterEvent("DISPLAY_SIZE_CHANGED")
    scale()
    tinsert(UISpecialFrames,"WipeLiteWindow")
    W.ui.panel(frame,"fill",0,0,1016,590,ink,"BACKGROUND",0,10)
    W.ui.panel(frame,"rim",0,0,1016,590,line,"BACKGROUND",1,6)
    box(frame,16,52,984,1,line,1,"BORDER")
    text(frame,18,9,192,36,W.title,gold,"GameFontNormalLarge","LEFT")
    text(frame,214,9,110,36,"冰霜墓穴 / 沙盒",muted,nil,"LEFT")
    blue=text(frame,328,9,112,36,"",colors[1],"GameFontNormalLarge","RIGHT")
    clock=text(frame,448,9,120,36,"",white,"GameFontNormalLarge")
    red=text(frame,576,9,112,36,"",colors[2],"GameFontNormalLarge","LEFT")
    text(frame,704,9,134,36,"每方最多 12 人",muted,nil,"RIGHT")
    button(frame,854,11,100,30,"主菜单",function() W.showMenu() end)
    local close=CreateFrame("Button",nil,frame,"UIPanelCloseButton")
    close:SetPoint("TOPRIGHT",-10,-10)
    close:SetScript("OnClick",function() frame:Hide() end)
    makeBoard()
    makeRoster()
    button(frame,16,530,100,42,"示例布阵",function()
        replaceLayout(W.sample())
    end)
    button(frame,124,530,88,42,"清空",function()
        replaceLayout({})
    end)
    button(frame,220,530,80,42,"撤销",function()
        if mode=="edit" and #history>0 then
            WipeLiteDB.layout=table.remove(history)
            reset()
        elseif mode=="edit" then
            info:SetText(L("暂无可撤销的布阵操作"))
        end
    end)
    text(frame,300,530,190,42,"悬停看技能  /  90 秒平局",muted)
    speedButton=button(frame,490,530,100,42,"",function()
        speed=speed==4 and 1 or speed*2
        refresh()
    end)
    button(frame,598,530,100,42,"重置",function() reset() end)
    play=button(frame,706,530,294,42,"",toggle)
    fill(play.rim,gold)
    fill(play.body,{0.82,0.56,0.22})
    play.label:SetTextColor(unpack(ink))
    play.label:SetFontObject(GameFontNormalLarge)
    reset()
    frame:SetScript("OnUpdate",update)
end

function W.refreshSandboxNumbers()
    if frame and battle then drawEffects(battle.tick+elapsed/W.step+linger) end
end
function W.refreshSandboxLanguage()
    if frame and battle then refresh() end
end
function W.openSandbox()
    if not frame then create() else scale(); frame:Show() end
end

function W.hideSandbox()
    if frame and frame:IsShown() then
        frame:Hide()
        return true
    end
end
