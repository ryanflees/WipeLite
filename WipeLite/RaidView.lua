-- One More Wipe : Lite
-- Author: Lulucat
-- NGA ID: ryanflees
-- Copyright (c) 2026 Lulucat
-- https://github.com/ryanflees/WipeLite
-- SPDX-License-Identifier: MIT

local addon,W=...
local D,ui=W.raid,W.ui
local folder="Interface\\AddOns\\"..addon.."\\Media\\"
local floor,max,min=math.floor,math.max,math.min
local place=ui.place
local ink={.035,.05,.08}
local red={.94,.28,.2}
local gold={1,.72,.23}
local actors,fx,snow,rain={},{},{},{}
local previousEnemies=0
-- Even a synchronized pull fires at most 33 hostile missiles (D18, wave 22).
-- Ranged enemies cannot fire again before their last impact fades.
local generalSlots,incomingSlots=16,36
local nextFx,nextIncoming,scene=0,0,nil
local lengths={8,11,10,12}
-- The lower half of Effects.tga contains the individual Pack.cs spell cells.
local function sprite(pic,index,flip)
    local x,y=index%8*64,128+floor(index/8)*64
    local l,r=(x+.5)/512,(x+63.5)/512
    if flip then l,r=r,l end
    pic:SetTexCoord(l,r,(y+.5)/256,(y+63.5)/256)
end
-- Cell, display size and height above the unit's feet.
local bursts={
    sheep={3,58,21},blink={5,62,18},clap={6,104,7},thunder={7,50,16},
    stun={8,26,53},block={9,33,22},blast={11,60,18},multi={12,52,22},
    slow={13,42,16},slam={14,54,18},evis={15,56,17},
}
local function bar(parent,x,y,w,h,c,layer,order)
    local t=place(parent:CreateTexture(nil,layer or "ARTWORK",nil,order or 0),x,y,w,h)
    t:SetColorTexture(unpack(c))
    return t
end
D.bar=bar
local function graphic(parent,path,layer)
    local t=parent:CreateTexture(nil,layer)
    t:SetTexture(folder..path..".tga",nil,nil,"NEAREST")
    return t
end
local function pose(pic,id,row,face)
    local l,r=(id-1)/32,id/32
    if face==1 then l,r=r,l end
    pic:SetTexCoord(l,r,row/32,(row+1)/32)
end
function D.room(map,zone)
    local top=(zone.room-1)*512
    map:SetTexture(folder.."Crypt.tga",nil,nil,"NEAREST")
    map:SetTexCoord(0,.75,top/2048,(top+448)/2048)
    map:SetVertexColor(unpack(zone.tint))
end
function D.portrait(parent,x,y,size,id,face)
    local t=place(graphic(parent,"Raid","ARTWORK"),x,y,size,size)
    pose(t,id,0,face)
    return t
end
D.pose=pose

local function actor(parent)
    local f=CreateFrame("Frame",nil,parent)
    f:SetSize(64,64)
    f:Hide()
    f.pic=graphic(f,"Raid","ARTWORK")
    f.status=graphic(f,"Effects","OVERLAY")
    f.shadow=ui.image(f,"circle",10,51,44,10,ink,"BACKGROUND",0,.7)
    f.base=bar(f,0,0,36,5,ink,"OVERLAY")
    f.hp=bar(f,1,1,34,3,ink,"OVERLAY",1)
    return f
end
local function initActor(f,u)
    local size=u.boss and 264 or u.elite and 124 or 96
    local width=u.boss and 100 or u.elite and 44 or 34
    place(f.pic,32-size/2,56-size*52/64,size,size)
    place(f.shadow,32-size*.2,56-size*.05,size*.4,size*.1)
    place(f.base,31-width/2,50-size*.4,width+2,5)
    place(f.hp,32-width/2,51-size*.4,width,3)
    f.hp:SetColorTexture(unpack(u.stat and D.classes[u.id].color or u.elite and gold or red))
    f.base:Hide(); f.hp:Hide()
    f.status:Hide(); f.pic:Show()
    f.mark=nil
    f.barShown=false
    f:SetAlpha(1)
    f:SetFrameLevel(scene:GetFrameLevel()+2+u.row)
    f.width,f.size,f.health,f.row,f.born=width,size,nil,nil,u.start
    f:Show()
end
local function draw(f,u,t)
    if u.death and t-u.death>=8 then
        if f:IsShown() then f:Hide() end
        return
    end
    if f.born~=u.start then initActor(f,u) end
    local moving=t>=u.move and t<u.move+u.duration
    local x,y=D.location(u,t)
    local age=t-u.attack
    local mark
    if not u.death then
        if u.sleep>t then mark=2 elseif u.ward then mark=4 end
    end
    if mark~=f.mark then
        f.mark=mark
        if mark==2 then f.pic:Hide() else f.pic:Show() end
        if mark then
            sprite(f.status,mark,mark==2)
            if mark==2 then place(f.status,7,10,50,50)
            else place(f.status,2,7,60,60) end
            f.status:Show()
        else f.status:Hide() end
    end
    local row
    if u.death then
        row=8+floor(t-u.death)
        f:SetAlpha(min(1,(8-t+u.death)/4))
    elseif u.stun>t or u.sleep>t then row=16+floor(t)%4
    elseif age<5 then
        -- Mage skill frames include a jump. Use the standing cast for all mage spells.
        row=(u.special and u.id~=2 and 26 or 20)+floor(age*1.2)
    elseif moving then row=4+floor(t*1.2)%4
    else row=floor(t*.8+u.index)%4 end
    if f.row~=row then
        pose(f.pic,u.model,row,u.side.sign)
        f.row=row
        local visible=not u.death and not u.boss and (row<27 or row>30)
        if f.barShown~=visible then
            if visible then f.base:Show(); f.hp:Show() else f.base:Hide(); f.hp:Hide() end
            f.barShown=visible
        end
    end
    x,y=floor(x+.5),floor(y+.5)
    if f.lastX~=x or f.lastY~=y then
        f:SetPoint("TOPLEFT",x-32,56-y)
        f.lastX,f.lastY=x,y
    end
    if f.health~=u.hp then
        f.health=u.hp
        f.hp:SetWidth(max(1,floor(f.width*u.hp/u.maxhp)))
    end
end

-- Deduplicate repeated casts on a target, but keep separate budgets for
-- ice and fire. Both reuse a single texture for the fall and the impact.
local function drop(pool,v,tick)
    local slot
    for i=1,#pool do
        local a=pool[i]
        if not a.target or tick>=a.finish then slot=slot or a
        elseif a.target==v then return end
    end
    if not slot then return end
    slot.start=tick+(v.index*3%5)*.5
    slot.target,slot.landed=v,false
    slot.pic:Hide()
    if pool==rain then
        -- Match the Unity prefab's 0.35–0.55 s fall and 0.25 s impact.
        slot.fall=3.5+(v.index%5)*.5
        slot.finish=slot.start+slot.fall+2.5
        slot.width=54+(v.index%4)*6
        ui.setRegion(slot.pic,"rainFall")
        slot.pic:SetSize(slot.width,slot.width*2/3)
    else
        slot.fall,slot.finish=4,slot.start+7
        sprite(slot.pic,0,v.index%2==0)
        slot.pic:SetSize(58,58)
    end
end
local function shower(pool,t)
    for i=1,#pool do
        local a=pool[i]
        if a.target then
            local age=t-a.start
            if t>=a.finish then
                a.pic:Hide()
                a.target=nil
            elseif age>=0 then
                local x,y=D.location(a.target,min(t,a.start+a.fall))
                if age<a.fall then
                    local k=age/a.fall
                    local height=min(118,y-54)
                    if pool==rain then
                        a.pic:SetPoint("TOPLEFT",x-a.width/2,a.width/3+12-y+height*(1-k))
                        a.pic:SetAlpha(.5+.3*k)
                    else
                        a.pic:SetPoint("TOPLEFT",x-29+12*(1-k),49-y+height*(1-k*k))
                        a.pic:SetAlpha(.65+.35*k)
                    end
                elseif pool==rain then
                    if not a.landed then ui.setRegion(a.pic,"rainHit"); a.landed=true end
                    local k=(age-a.fall)/2.5
                    local size=40+56*k*(2-k)
                    a.pic:SetSize(size,size*2/3)
                    a.pic:SetPoint("TOPLEFT",x-size/2,size/3+8-y)
                    a.pic:SetAlpha(.76*(1-k))
                else
                    if not a.landed then sprite(a.pic,1); a.landed=true end
                    local k=(age-4)/3
                    local size=42+32*k
                    a.pic:SetSize(size,size)
                    a.pic:SetPoint("TOPLEFT",x-size/2,size/2+14-y)
                    a.pic:SetAlpha(1-k)
                end
                a.pic:Show()
            end
        end
    end
end

-- Consecration is a single ground decal per cast, independent of the five
-- impact slots. Nearby casts refresh a ring instead of stacking brightness.
local rings={}
local function ringAlpha(age)
    return .55*min(.25+age*.375,1,(10-age)/7)
end
local function consecrate(u,tick)
    local x,y=D.location(u,tick)
    local slot
    for i=1,#rings do
        local a=rings[i]
        if not a.start or tick-a.start>=10 then
            slot=slot or a
        elseif (x-a.x)^2+(y-a.y)^2<32^2 then
            slot=a
            break
        end
    end
    if not slot then return end
    slot.start,slot.x,slot.y=tick,x,y
    ui.groundImage(slot.pic,"consecrate",x-88,y-48,176,96,768,448)
    slot.pic:SetAlpha(ringAlpha(0))
    slot.pic:Show()
end
local function ground(t)
    for i=1,#rings do
        local a=rings[i]
        if a.start then
            local age=t-a.start
            if age>=10 then
                a.start=nil
                a.pic:Hide()
            else
                a.pic:SetAlpha(ringAlpha(age))
            end
        end
    end
end

-- The slash art already curves to the right of its pivot. Anchor it to the
-- attacker once per swing, even for cleaves and the chief's whirlwind.
function D.impact(u,v,kind,projectile)
    local b=D.current
    if not b then return end
    if kind=="snow" then drop(snow,v,b.tick); return end
    if kind=="rain" then drop(rain,v,b.tick); return end
    if kind=="consecrate" then consecrate(u,b.tick); return end
    local incoming=projectile and u.side.sign<0
    if not incoming and not bursts[kind] and not u.special and (u.index+u.hits)%2==0 and b.alive>10 then return end
    if kind==1 then
        if u.swing==b.tick then return end
        u.swing=b.tick
    end
    local a
    if incoming then
        nextIncoming=nextIncoming%incomingSlots+1
        a=fx[generalSlots+nextIncoming]
    else
        nextFx=nextFx%generalSlots+1
        a=fx[nextFx]
    end
    a.kind,a.face=kind,u.side.sign
    a.start=b.tick+(projectile and D.flight or kind==1 and 1 or 0)
    a.pic:Hide(); a.missile:Hide()
    a.pic:SetAlpha(1)
    a.burst=bursts[kind] or (projectile and (u.hitSound=="blasthit" or u.hitSound=="shadowHit") and bursts.blast)
    a.target=nil
    local size=48
    if kind==1 then
        local x,y=D.location(u,b.tick)
        local scale=u.boss and 2.5 or u.elite and 1.25 or 1
        size=44*scale
        a.x,a.y=x+a.face*9*scale,y-17*scale
    else
        a.x,a.y=D.location(v,b.tick)
        a.x,a.y=a.x-(v.boss and 27 or 0),a.y-(v.boss and 29 or a.burst and a.burst[3] or 18)
    end
    local tint=u.stat and projectile and u.id
    local r,g,blue=1,1,1
    if tint==7 then r,g=.45,.88
    elseif tint==8 then g=.52
    elseif tint==9 then r,blue=.5,.38 end
    if projectile then
        a.missile:SetVertexColor(r,g,blue)
        a.target=v
        a.sx,a.sy=D.location(u,b.tick)
        a.sx,a.sy=a.sx+a.face*16,a.sy-19
        a.trail,a.radius=a.missile,22
        if kind==2 or a.burst then
            sprite(a.missile,kind==2 and 10 or 11)
        else
            local l=kind==5 and 452 or 404
            a.missile:SetTexCoord(l/512,(l+48)/512,0,48/256)
        end
        a.missile:SetRotation(math.atan2(a.sy-a.y,a.x-a.sx))
    end
    if a.burst then size=a.burst[2]; sprite(a.pic,a.burst[1],a.face<0) end
    a.pic:SetSize(size,size)
    a.pic:SetPoint("TOPLEFT",a.x-size/2,size/2-a.y)
    a.pic:SetVertexColor(r,kind==1 and u.special and .65 or g,kind==1 and u.special and .28 or blue)
end
local function effects(t)
    for i=1,#fx do
        local a=fx[i]
        if a.start then
            local age=t-a.start
            if age>=4 or (a.kind==5 and age>=0) or
                (a.target and (a.target.start>a.start-D.flight or (a.target.death and a.target.death<a.start))) then
                a.start=nil
                a.missile:Hide(); a.pic:Hide()
            elseif age<0 then
                if a.target and age>=D.release-D.flight then
                    local v=a.target
                    local x,y=D.location(v,t)
                    local k=-age/(D.flight-D.release)
                    x,y=x-(v.boss and 27 or 0),y-(v.boss and 29 or 18)
                    a.trail:SetPoint("TOPLEFT",x+(a.sx-x)*k-a.radius,a.radius-y-(a.sy-y)*k)
                    a.trail:Show()
                end
            else
                if a.target then
                    a.trail:Hide()
                    local v=a.target
                    local x,y=D.location(v,a.start)
                    local half=a.burst and a.burst[2]/2 or 24
                    a.pic:SetPoint("TOPLEFT",x-half-(v.boss and 27 or 0),half-y+(v.boss and 29 or 18))
                    a.target=nil
                end
                if a.burst then
                    a.pic:SetAlpha(min(1,(4-age)/2.5))
                else
                    local f=floor(age*lengths[a.kind]/4)
                    local l,r=(f*32+.5)/512,(f*32+31.5)/512
                    if a.face<0 then l,r=r,l end
                    a.pic:SetTexCoord(l,r,((a.kind-1)*32+.5)/256,(a.kind*32-.5)/256)
                end
                a.pic:Show()
            end
        end
    end
end
-- Only the active prefix is animated. Expired labels swap with the last
-- active slot and remain available across pulls, waves and new runs.
local numbers,numberLayer={},nil
local lifetime=.6
local limit=40
local suspended=false
D.numberCount,D.numberTime=0,0
local function reserveNumber()
    local label=ui.text(numberLayer,0,0,72,22,"",gold,"GameFontNormalLarge")
    label:SetShadowColor(0,0,0,1)
    label:SetShadowOffset(1,-1)
    label:Hide()
    numbers[#numbers+1]={label=label}
end
local function floatNumber(u,amount,tick)
    if D.numberCount>=limit then return end
    local i=D.numberCount+1
    if not numbers[i] then reserveNumber() end
    D.numberCount=i
    local slot=numbers[i]
    local x,y=D.location(u,tick)
    slot.x=max(0,min(696,floor(x-36+(amount<0 and 13 or -6))))
    slot.y=max(28,floor(y-(u.boss and 100 or u.elite and 70 or 54)))
    slot.start,slot.amount,slot.ally=D.numberTime,amount,u.stat~=nil
    slot.fresh=true
end
local function recycle(i)
    local slot=numbers[i]
    slot.label:Hide()
    numbers[i],numbers[D.numberCount]=numbers[D.numberCount],slot
    D.numberCount=D.numberCount-1
end
function D.configureNumbers()
    local prefs=WipeLiteDB.settings
    limit=not prefs.combatNumbers and 0 or prefs.numberCap==0 and math.huge or prefs.numberCap
    while D.numberCount>limit do recycle(D.numberCount) end
    if numberLayer then
        local capacity=limit==math.huge and 40 or limit
        while #numbers<capacity do reserveNumber() end
        if D.current then D.current.numbers=not suspended and limit>0 and floatNumber or nil end
    end
end
local function drawNumbers()
    for i=D.numberCount,1,-1 do
        local slot=numbers[i]
        local age=D.numberTime-slot.start
        if age>=lifetime then
            recycle(i)
        else
            local label=slot.label
            if slot.fresh then
                if slot.amount<0 then
                    label:SetText("+"..(-slot.amount))
                    label:SetTextColor(.46,1,.52)
                else
                    label:SetText(tostring(slot.amount))
                    if slot.ally then label:SetTextColor(1,.44,.32)
                    else label:SetTextColor(1,.87,.38) end
                end
                label:SetAlpha(1)
                label:Show()
                slot.fresh=false
            end
            label:SetPoint("TOPLEFT",slot.x,floor(age*44)-slot.y)
            if age>.4 then label:SetAlpha((lifetime-age)*5) end
        end
    end
end

function D.makeScene(board)
    scene=board
    local layer=place(CreateFrame("Frame",nil,board),0,0,768,448)
    layer:SetFrameLevel(board:GetFrameLevel()+10)
    numberLayer=place(CreateFrame("Frame",nil,board),0,0,768,448)
    numberLayer:SetFrameLevel(board:GetFrameLevel()+11)
    D.configureNumbers()
    for i=1,6 do
        local pic=ui.image(board,"consecrate",0,0,176,96,nil,"BORDER",-1)
        pic:Hide()
        rings[i]={pic=pic}
    end
    for i=1,D.raidCap+D.enemyCap do actors[i]=actor(board) end
    for i=1,generalSlots+incomingSlots do
        local pic=graphic(layer,"Effects","OVERLAY")
        pic:SetSize(48,48)
        local missile=graphic(layer,"Effects","ARTWORK")
        missile:SetSize(44,44)
        fx[i]={pic=pic,missile=missile}
    end
    for i=1,12 do snow[i]={pic=graphic(layer,"Effects","ARTWORK")} end
    for i=1,8 do
        local pic=ui.image(layer,"rainFall",0,0,60,40,nil,"ARTWORK")
        pic:Hide()
        rain[i]={pic=pic}
    end
end
function D.resetView(b,hidden)
    suspended=hidden
    while D.numberCount>0 do recycle(D.numberCount) end
    D.numberTime=0
    D.current=b
    if b then b.numbers=not suspended and limit>0 and floatNumber or nil end
    previousEnemies=0
    for _,a in ipairs(rings) do a.start=nil; a.pic:Hide() end
    for _,f in ipairs(actors) do f:Hide(); f.born=nil end
    for _,a in ipairs(fx) do a.start=nil; a.target=nil; a.pic:Hide(); a.missile:Hide() end
    for _,a in ipairs(snow) do a.target=nil; a.pic:Hide() end
    for _,a in ipairs(rain) do a.target=nil; a.pic:Hide() end
end
function D.render(b,t)
    for i=1,b.blue.size do draw(actors[i],b.blue.units[i],t) end
    for i=1,b.red.size do draw(actors[D.raidCap+i],b.red.units[i],t) end
    for i=b.red.size+1,previousEnemies do
        actors[D.raidCap+i]:Hide()
    end
    previousEnemies=b.red.size
    ground(t)
    effects(t)
    shower(snow,t)
    shower(rain,t)
    if D.numberCount>0 then drawNumbers() end
end
