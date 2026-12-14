-- One More Wipe : Lite
-- Author: Lulucat
-- NGA ID: ryanflees
-- Copyright (c) 2026 Lulucat
-- https://github.com/ryanflees/WipeLite
-- SPDX-License-Identifier: MIT

local _, W = ...
local abs, max, min, floor = math.abs, math.max, math.min, math.floor
local cols, rows = 12, 6
W.cols, W.rows, W.cap, W.step = cols, rows, 12, 0.05
-- Contact / release on the 60 Hz source clips, expressed in 20 Hz combat ticks.
local releaseTicks={attackNormal=5,attackBow=6,attackMagic=7,skillNormal=6,skillBow=7,skillMagic=10}
local attackStyles={[2]="Magic",[4]="Magic",[5]="Bow",[11]="Magic",[12]="Magic"}

-- Roster indices are stable across saved layouts. Durations use 20 Hz ticks.
local function spec(name, icon, hp, power, range, delay, move, skill, tip, fx)
    return {name=name, icon=icon, hp=hp, power=power, range=range, delay=delay,
        move=move, skill=skill, tip=tip, fx=fx or 1}
end
W.roster = {
    spec("战士","Ability_Warrior_DefensiveStance",260,21,1,22,7,"盾墙","每次受到的伤害降低 25%。"),
    spec("法师","Spell_Fire_Fireball02",106,30,5,30,8,"火球术","每第 3 击对目标周围一格造成半额伤害。",2),
    spec("盗贼","Ability_Rogue_Eviscerate",136,15,1,13,4,"剔骨","每第 3 击造成双倍伤害。"),
    spec("牧师","Spell_Holy_FlashHeal",112,13,5,26,8,"快速治疗","为五格内损失至少 24 点生命的友军恢复 32 点，冷却 2.6 秒。",3),
    spec("猎人","Ability_Hunter_AimedShot",128,20,6,19,6,"瞄准射击","每第 4 击额外造成 25 点伤害。",3),
    spec("圣骑士","Spell_Holy_HolyBolt",213,20,1,25,7,"圣光术","三格内友军生命低于一半时恢复 40 点，冷却 5 秒。"),
    spec("寨主","INV_Axe_04",268,31,1,30,9,"震地","每第 3 击对身边其他敌人造成 20 点伤害。"),
    spec("斧匪","Ability_Racial_Berserk",187,23,1,23,7,"嗜血","每次攻击恢复自身 7 点生命。"),
    spec("狂徒","Ability_Racial_BloodRage",148,18,1,15,4,"狂怒","生命低于一半时攻击间隔缩短三分之一。"),
    spec("飞贼","Ability_BackStab",102,14,1,14,4,"补刀","攻击生命低于一半的目标时额外造成 10 点伤害。"),
    spec("寒巫","Spell_Frost_FrostBolt02",132,25,5,25,8,"寒冰箭","命中使敌人下次行动推迟 0.2 秒。",3),
    spec("纵火贼","Spell_Fire_FlameBolt",192,24,4,28,7,"火油弹","每第 2 击对目标周围一格造成 12 点伤害。",2),
}

function W.sample()
    -- Each entry is {roster index, side, column, row}.
    return {{2,1,2,2},{4,1,2,3},{5,1,2,5},{3,1,4,2},{1,1,4,3},{6,1,4,5},
            {8,2,9,2},{7,2,9,3},{9,2,9,5},{11,2,11,2},{10,2,11,4},{12,2,11,5}}
end

local function index(x,y) return (y-1)*cols+x end
local function distance(a,b) return max(abs(a.x-b.x), abs(a.y-b.y)) end
local function valid(v,limit)
    return type(v)=="number" and v>=1 and v<=limit and v==floor(v)
end

function W.battle(layout)
    if type(layout)~="table" or #layout>2*W.cap then return end
    local b = {tick=0, units={}, grid={}, count={0,0}, pending={}}
    for i=1,#layout do
        local p=layout[i]
        if type(p)~="table" or not valid(p[1],#W.roster) or not valid(p[2],2)
            or not valid(p[3],cols) or not valid(p[4],rows) then return end
        local id,team,x,y=p[1],p[2],p[3],p[4]
        local key=index(x,y)
        if b.grid[key] or b.count[team]>=W.cap then return end
        local s=W.roster[id]
        local u={id=id, team=team, x=x, y=y, s=s, hp=s.hp, face=team==1 and 1 or -1,
            ready=0, healReady=0, hits=0, attack=-100, moved=-100}
        b.units[i], b.grid[key]=u,u
        b.count[team]=b.count[team]+1
    end
    return b
end

local function targets(b,u)
    local enemy,ally,near,lowest=nil,nil,math.huge,1
    for _,v in ipairs(b.units) do
        if v.hp>0 then
            local d=distance(u,v)
            if v.team~=u.team then
                -- Squared distance breaks ties between targets in the same ring.
                local score=d*500+(u.x-v.x)^2+(u.y-v.y)^2
                if score<near then enemy,near=v,score end
            elseif b.tick<1200 and b.tick>=u.healReady and
                ((u.id==4 and d<=5 and v.s.hp-v.hp>=24) or (u.id==6 and d<=3 and v.hp*2<v.s.hp)) then
                local fraction=v.hp/v.s.hp
                if fraction<lowest then lowest,ally=fraction,v end
            end
        end
    end
    return enemy,ally
end

-- Breadth-first search stops at a free square from which any enemy is in range.
-- Prefer straight advances and never walk through an occupied square.
local directions={{1,0},{0,-1},{0,1},{1,-1},{1,1},{-1,0},{-1,-1},{-1,1}}
local function advance(b,u,enemy)
    local queue,seen={u},{[index(u.x,u.y)]=true}
    local head,step=1,nil
    local forward=enemy.x==u.x and u.face or (enemy.x>u.x and 1 or -1)
    while head<=#queue and not step do
        local cell=queue[head]
        head=head+1
        for _,dir in ipairs(directions) do
            local x,y=cell.x+dir[1]*forward,cell.y+dir[2]
            local key=index(x,y)
            if x>=1 and x<=cols and y>=1 and y<=rows and not seen[key] and not b.grid[key] then
                seen[key]=true
                local nextCell={x=x,y=y}
                nextCell.first=cell.first or nextCell
                queue[#queue+1]=nextCell
                for _,v in ipairs(b.units) do
                    if v.hp>0 and v.team~=u.team and distance(nextCell,v)<=u.s.range then
                        step=nextCell.first
                        break
                    end
                end
                if step then break end
            end
        end
    end
    u.ready=b.tick+u.s.move
    if not step then return end
    b.grid[index(u.x,u.y)]=nil
    u.oldX,u.oldY,u.moved=u.x,u.y,b.tick
    u.x,u.y=step.x,step.y
    if u.x~=u.oldX then u.face=u.x>u.oldX and 1 or -1 end
    b.grid[index(u.x,u.y)]=u
end

-- The sandbox has its own roster and attack timings. Use its existing hit
-- record for both release and impact so a missed shot has no impact sound.
local function sandboxSounds(b,u,hit,special)
    local id=u.id
    if hit.amount<0 then
        hit.impactSound=id==4 and "flash" or "holy"
    elseif id==5 then
        b.sound("draw")
        hit.releaseSound,hit.impactSound="bow",special and "slow" or "arrow"
    elseif id==2 or id==12 then
        hit.releaseSound,hit.impactSound="fire",id==12 and special and "flame" or "firehit"
    elseif id==11 then
        hit.releaseSound,hit.impactSound="cast","hit"
    elseif id==4 then
        hit.impactSound="smite"
    else
        b.sound(special and "special" or "swing")
        hit.impactSound="strike"
        if id==3 then hit.impactSound=special and "evis" or "sinister"
        elseif id==7 and special then hit.impactSound="clap"
        elseif id==10 and special then hit.impactSound="backstab"
        elseif id==9 and u.hp*2<u.s.hp and not u.enraged then
            u.enraged=true
            b.sound("rage")
        end
    end
end
local function act(b,u)
    local enemy,ally=targets(b,u)
    if not enemy then return end
    if not ally and distance(u,enemy)>u.s.range then
        advance(b,u,enemy)
        return
    end
    local v=ally or enemy
    if u.x~=v.x then u.face=u.x<v.x and 1 or -1 end
    u.attack=b.tick
    u.ready=b.tick+u.s.delay
    local amount,fx,splash=u.s.power,u.s.fx,0
    if ally then
        amount,fx=u.id==4 and -32 or -40,4
        u.healReady=b.tick+(u.id==4 and 52 or 100)
    else
        u.hits=u.hits+1
        if u.id==2 and u.hits%3==0 then splash=15
        elseif u.id==3 and u.hits%3==0 then amount=amount*2
        elseif u.id==5 and u.hits%4==0 then amount=amount+25
        elseif u.id==7 and u.hits%3==0 then splash=20
        elseif u.id==9 and u.hp*2<u.s.hp then u.ready=b.tick+10
        elseif u.id==10 and v.hp*2<v.s.hp then amount=amount+10
        elseif u.id==12 and u.hits%2==0 then splash=12 end
    end
    local special=ally or splash>0 or amount>u.s.power
    u.motion=(special and "skill" or "attack")..(ally and "Magic" or attackStyles[u.id] or "Normal")
    local release=b.tick+releaseTicks[u.motion]
    local flight=distance(u,v)>1 and 6 or 0
    local hit={source=u,target=v,amount=amount,fx=fx,splash=splash,
        start=release,due=release+flight}
    if b.sound then sandboxSounds(b,u,hit,special) end
    b.pending[#b.pending+1]=hit
end

-- Simultaneous hits are applied together, including lethal trades.
local function impact(b,hit)
    local u,v=hit.source,hit.target
    if v.hp<=0 then return end
    local function add(target,amount,fx)
        -- Prevent regeneration stalemates: healing tapers off from 30 to 60 s.
        if amount<0 and b.tick>600 then
            amount=-floor(-amount*max(0,1200-b.tick)/600+0.5)
            if amount==0 then return end
        end
        if amount>0 and target.id==1 then
            amount=floor(amount*0.75+0.5)
            if b.sound and not target.wall then target.wall=true; b.sound("wall") end
        end
        if b.sound then
            if target==v then b.sound(hit.impactSound)
            elseif u.id==8 and target==u then b.sound("blood") end
        end
        target.delta=(target.delta or 0)-amount
        if b.effect then b.effect(target,amount,fx,u.face,u) end
    end
    add(v,hit.amount,hit.fx)
    if u.id==8 and u.hp>0 and u.hp<u.s.hp then add(u,-7,4) end
    if u.id==11 then v.ready=max(v.ready,b.tick)+4 end
    if hit.splash>0 then
        local center=u.id==7 and u or v
        for _,other in ipairs(b.units) do
            if other~=v and other.hp>0 and other.team~=u.team and distance(center,other)<=1 then
                add(other,hit.splash,hit.fx)
            end
        end
    end
end

function W.update(b)
    if b.winner then return end
    b.tick=b.tick+1
    for i=#b.pending,1,-1 do
        local hit=b.pending[i]
        if b.sound and hit.releaseSound and hit.start==b.tick and hit.target.hp>0 then
            b.sound(hit.releaseSound)
        end
        if hit.due<=b.tick then
            impact(b,hit)
            table.remove(b.pending,i)
        end
    end
    for _,u in ipairs(b.units) do
        if u.delta then
            u.hp=max(0,min(u.s.hp,u.hp+u.delta))
            u.delta=nil
            if u.hp==0 then
                b.grid[index(u.x,u.y)]=nil
                b.count[u.team]=b.count[u.team]-1
                u.death=b.tick
            end
        end
    end
    if b.count[1]==0 or b.count[2]==0 or b.tick>=1800 then
        if b.count[1]==0 and b.count[2]>0 then b.winner=2
        elseif b.count[2]==0 and b.count[1]>0 then b.winner=1
        else b.winner=0 end
        return
    end
    for _,u in ipairs(b.units) do
        if u.hp>0 and u.ready<=b.tick then act(b,u) end
    end
end
