-- One More Wipe : Lite
-- Author: Lulucat
-- NGA ID: ryanflees
-- Copyright (c) 2026 Lulucat
-- https://github.com/ryanflees/WipeLite
-- SPDX-License-Identifier: MIT

local _,W=...
local D=W.raid
local min,max,floor,ceil=math.min,math.max,math.floor,math.ceil
-- Crypt has a 64 px wall and six playable rows. Fill from the middle out.
local tile,rows,guardRows=64,{3,4,2,5,1,6},{2,5,1,6}
local frontX=6*tile-tile/2
-- Two ticks to draw the bow or raise the staff, four in flight.
D.release,D.flight=2,6
-- One persistent simulation per client. 10 Hz fixed step, no timers per unit.
local function team(sign,capacity)
    local t={sign=sign,units={},live={},hurt={},tanks={},size=0,capacity=capacity}
    for i=1,capacity do t.units[i]={side=t,index=i,targets={false,false,false,false,false}} end
    return t
end
local battle={blue=team(1,D.raidCap),red=team(-1,D.enemyCap),stats={}}
for i=1,#D.classes do battle.stats[i]={} end

-- Resolve spell coefficients and rounding in base units, then settle both
-- teams' HP, shields, damage and healing in the same dungeon units.
local function reset(u,id,hp,power,delay,tick)
    u.id,u.maxhp,u.power,u.delay=id,floor(hp)*battle.scale,power,delay
    u.hp,u.shield,u.armor=u.maxhp,0,1
    u.action=tick+7+u.index%6
    u.death,u.attack,u.special,u.swing=nil,-100,false,nil
    u.hits,u.points,u.haste,u.stun,u.sleep,u.slow=0,0,0,0,0,0
    u.a,u.b,u.c,u.blink,u.lowThreat=0,0,0,0,0
    u.slowDelay,u.rush,u.dotLeft,u.hotLeft=0,0,0,0
    u.dotSource,u.hotSource,u.rootShot,u.encounter=nil,nil,false,nil
    u.damage,u.healing,u.stagger,u.absorb=0,0,0,0
    local enemy=u.side.sign<0 and D.enemies[id]
    u.elite,u.boss=false,enemy and enemy.boss~=nil or false
    u.model=enemy and (enemy.model or id) or D.classes[id].model
    u.melee=id==1 or id==3 or id==6 or (enemy and id<=10) or u.boss
    u.shots,u.duration=0,0
    u.enraged,u.rebirthUsed=false,false
    u.crit,u.ward=0,false
    -- Small, stable offsets within a tile. No per-frame random rolls.
    local k=u.index*41+id*13+u.side.sign*17+tick
    u.dx=u.boss and 0 or (k*k+3*k)%23-11
    u.dy=u.boss and 0 or (k*7+floor(k/11))%15-7
    -- Begin the wind-up before the scheduled first hit.
    if id==2 or id==5 or (not enemy and D.classes[id].caster) then u.action=u.action-D.flight end
    u.start=tick
end

-- Assign by spawn order, never by the compacted live target list. Dead slots
-- still count when the chief summons more guards into the same pull.
local function form(t)
    local front,back=0,0
    t.chief=t.size>0 and t.units[1].boss
    t.front=0
    for i=1,t.size do
        local u=t.units[i]
        local order,n=rows,back
        if u.melee then
            if u.hp>0 then t.front=t.front+1 end
            n=front
            if t.chief and not u.boss then order,n=guardRows,front-1 end
            front=front+1
        else
            back=back+1
        end
        u.row,u.col=order[n%#order+1],floor(n/#order)
    end
    -- Leave a gap behind the front line when space permits. Reserve the
    -- chief's reinforcement columns before either set of guards arrives.
    local rearCol=t.chief and 2 or max(ceil(back/#rows)-1,min(3,5-ceil(front/#rows)))
    t.rear=tile*(rearCol+.5)
end
function D.location(u,t)
    if u.death then t=min(t,u.death) end
    local left=u.move+u.duration-t
    if left<=0 or u.duration==0 then return u.x,u.y end
    local k=min(1,left/u.duration)
    return u.x+(u.fromX-u.x)*k,u.y+(u.fromY-u.y)*k
end
local function position(t,other,now)
    local approach=other.front==0 and not t.chief
    local offset=approach and 768-other.rear-tile or frontX
    for i=1,t.size do
        local u=t.units[i]
        if u.hp>0 then
            local x=(u.melee and offset or t.rear)-tile*u.col
            if u.boss then x=frontX-tile end
            local y=max(112,min(432,tile*(u.row+.75)+u.dy))
            if t.sign<0 then x=768-x end
            x=max(32,min(736,x+u.dx))
            local entering=u.start==now and (t.sign<0 or now==0)
            if u.x~=x or u.y~=y or entering then
                if not u.melee then
                    u.fromX,u.fromY,u.duration=x,y,0
                elseif entering then
                    u.fromX,u.fromY=x-t.sign*min(approach and 296 or 94,x-30,738-x),y
                    u.duration=approach and 22 or 6
                else
                    u.fromX,u.fromY=D.location(u,now)
                    u.duration=max(6,u.move+u.duration-now)
                end
                u.x,u.y,u.move=x,y,now
                if u.melee then
                    -- Finish the swing before advancing along the same row.
                    u.move=max(now,u.attack+5)
                    u.action=max(u.action,u.move+u.duration)
                end
            end
        end
    end
end

local function spawn(b,n)
    local red,w=b.red,b.wave
    local hp,power=D.enemyStats(w)
    local difficulty=b.zone.difficulty
    local bonus=difficulty*(w-1)/49
    hp,power=hp*(1+.18*bonus),power*(1+.13*bonus)
    for k=1,n do
        b.spawned=b.spawned+1
        local id=D.enemy(w,b.spawned,b.zone)
        red.size=red.size+1
        local u=red.units[red.size]
        local boss=D.enemies[id].boss
        if boss then
            local encounter=b.zone[id]
            local attack=boss.power*(1+.12*difficulty)*(encounter.powerFactor or 1)
            reset(u,id,boss.hp*(1+.16*difficulty),attack,15,b.tick)
            u.encounter=encounter
            u.model=u.encounter.model
            u.a,u.b=35,65
        else
            local elite=w>=5 and b.spawned%10==0
            local tough=id==7 and 1.4 or id>=10 and .8 or 1
            reset(u,id,hp*tough*(elite and 1.55 or 1),power*(elite and 1.25 or 1),
                id==9 and 12 or id>=11 and 19 or 16,b.tick)
            u.elite=elite
            if id==7 then u.armor=.72 end
        end
    end
    form(red)
    position(b.blue,red,b.tick)
    position(red,b.blue,b.tick)
end

local function startPull(b)
    b.pull=b.pull+1
    b.nextPack=nil
    b.red.size=0
    -- The chief summons guards at HP thresholds within one continuous encounter.
    spawn(b,b.wave==50 and 1 or D.pullSize(b.wave,b.pull))
end

-- Each snapshot is shared by both sides. Active lengths delimit pooled arrays.
-- Keep front liners first, sleeping targets last, and the weakest ally at hurt[1].
local function snapshot(t,tick)
    local alive,hurt,tanks,front,sleep=0,0,0,0,0
    local edge=0
    for i=1,t.size do
        local u=t.units[i]
        if u.hp>0 then
            if u.hp<u.maxhp then
                hurt=hurt+1
                local first=t.hurt[1]
                if hurt==1 or u.hp*first.maxhp<first.hp*u.maxhp then
                    t.hurt[hurt]=first
                    t.hurt[1]=u
                else t.hurt[hurt]=u end
            end
            if u.id==1 or u.id==6 then tanks=tanks+1; t.tanks[tanks]=u end
            if u.sleep>tick then
                sleep=sleep+1; t.live[t.capacity+1-sleep]=u
            else
                alive=alive+1
                if u.melee then
                    front=front+1
                    t.live[alive]=t.live[front]
                    t.live[front]=u
                else t.live[alive]=u end
                if u.row==1 then edge=edge+1 elseif u.row==6 then edge=edge-1 end
            end
        end
    end
    if alive==0 then
        for i=1,sleep do t.live[i]=t.live[t.capacity-sleep+i] end
        alive=sleep
    end
    -- Five of six rows: only the two outermost rows differ.
    t.cluster=edge>=0 and 3 or 4
    t.n,t.injured,t.ntanks,t.vanguard=alive,hurt,tanks,front
end

function D.start(r,effect,sound,casual)
    local b,s=battle,r.learned
    b.sound,b.contact,b.zone=sound,nil,r.zone
    b.scale=r.zone.scale
    -- Only outgoing damage and max HP change. Keep healing and absorbs
    -- based on unmodified spell power, including for future recruits.
    -- Snapshot the setting for both pulls. Toggling it never refills a live raid.
    b.casual=casual==true
    local casualFactor=b.casual and 1.30 or 1
    -- Offset the two talents in percentage points before other multipliers.
    local gamble,steady=s.gamble or 0,s.steady or 0
    local vitality=casualFactor*((100-15*gamble+25*steady)/100)
    local damage=casualFactor*((100+25*gamble-10*steady)/100)
    b.damageFactor=(1+.1*(s.power or 0))*damage
    b.magicTaken=s.magicWardII and .70 or s.magicWard and .85 or 1
    b.numbers=nil
    b.tick,b.wave,b.result,b.effect,b.skills=0,r.wave,nil,effect,s
    b.total,b.spawned,b.killed=D.total(r.wave),0,0
    b.pull,b.pulls=0,D.pullCount(r.wave)
    b.message,b.messageUntil,b.rage=nil,0,false
    -- From D3 onwards leave a healing window between the two specials,
    -- even when enrage shortens the boss's normal attack interval.
    local later=r.zone.id>=3
    -- Fold the late-wave adjustment into raid damage taken, including DoTs.
    local incoming=later and r.wave>25 and .95 or 1
    b.specialGap=later and 20 or 0
    b.rageMultiplier=later and 1.15 or 1.30
    b.spinFactor=later and .42 or .62
    b.red.size,b.blue.size,b.alive=0,0,#r.party
    for i=1,#D.classes do
        local stat=b.stats[i]
        stat.damage,stat.heal,stat.live=0,0,r.count[i]
    end
    for _,id in ipairs(D.order) do
        local c=D.classes[id]
        for i=1,r.count[id] do
            b.blue.size=b.blue.size+1
            local u=b.blue.units[b.blue.size]
            local bonus=r.bonus[b.blue.size]
            local base=c.power+(bonus and bonus.power or 0)
            local power=base*b.damageFactor
            if id==3 then power=power*(1+.15*(s.combo or 0)) end
            if id==5 then power=power*(1+.2*(s.aim or 0)) end
            local rank=id==7 and s.tides or id==8 and s.ruin or id==9 and s.balance or 0
            local hp=(c.hp+(bonus and bonus.hp or 0))*(1+.12*(s.life or 0))
            if id==6 then hp=hp*(1+.18*(s.devotion or 0)) end
            reset(u,id,hp*vitality,power*(1+.18*rank),
                max(1,floor(.5+c.delay/(1+.1*(s.haste or 0)))),0)
            u.shield=D.cards.guard.points*(s.guard or 0)*b.scale
            u.armor=incoming*(1-.05*(s.resolve or 0))*(id==1 and .75*(1-.1*(s.armor or 0)) or id==6 and .78 or 1)
            u.heal=base*(id==4 and 1+.25*(s.grace or 0) or 1+.18*rank)
            u.choice=(r.save.seed*101+r.wave*65537+u.index*65539)%2147483646+1
            u.spellBonus=base-c.power
            if bonus then
                u.armor=u.armor*(1-.01*bonus.armor)
                u.crit=bonus.crit
                u.roll=(r.save.seed+r.wave*7919+u.index*101)%2147483646+1
            end
            u.stat=b.stats[id]
        end
    end
    form(b.blue)
    startPull(b)
    return b
end

local function cue(b,key)
    if b.sound then b.sound(key) end
end
local function hit(b,u,v,amount,fx,stagger,contact)
    local tick=b.tick
    -- Blink sheds targeting priority. It neither moves the mage nor cancels damage.
    if v.id==2 and b.skills.blink and tick>=v.blink and
        (u.melee or stagger or v.stun>tick or v.sleep>tick or v.stagger>0) then
        v.blink,v.lowThreat=tick+80,tick+30
        v.stun,v.sleep,v.slow,v.stagger,stagger=0,0,0,0,nil
        v.action,v.slowDelay=max(tick,v.action-v.slowDelay),0
        cue(b,"blink")
        if b.effect then b.effect(u,v,"blink") end
    end
    if v.id==6 and b.skills.holyShield and tick%60<30 then
        amount=amount*.65
        local reflect=max(1,floor(v.power*.5*u.armor))*b.scale
        v.stat.damage=v.stat.damage+min(reflect,max(0,u.hp-u.damage))
        u.damage=u.damage+reflect
        cue(b,"block")
        if b.effect then b.effect(u,v,"block") end
    elseif v.id==1 and b.skills.block and tick%60<30 then
        amount=amount*.6
        cue(b,"block")
        if b.effect then b.effect(u,v,"block") end
    elseif u.melee and b.sound then
        -- Merge basic impacts at the next tick, in sync with the slash.
        if contact then cue(b,contact)
        elseif not u.special then b.contact=true end
    end
    if v.boss then stagger=nil end
    if u.crit>0 then
        u.roll=u.roll*16807%2147483647
        if u.roll%100<u.crit then amount=amount*2 end
    end
    local damage=max(1,floor(.5+amount*v.armor))*b.scale
    if u.stat then u.stat.damage=u.stat.damage+min(damage,max(0,v.hp-v.damage)) end
    v.damage=v.damage+damage
    if stagger and tick>=v.slow then
        v.stagger=max(v.stagger,stagger)
        v.slow=tick+18
    end
    if fx and b.effect then b.effect(u,v,fx) end
    return damage
end
-- Even at maximum haste a volley finishes before the next shot. Store up to
-- five targets per shooter. The FX pool can drop a visual without losing a hit.
local function shoot(b,u,v,amount,fx,stagger)
    u.shots=u.shots+1
    u.targets[u.shots]=v
    u.due,u.shotPower,u.shotSlow=b.tick+D.flight,amount,stagger
    if u.shots==1 then
        if fx==5 then
            u.releaseSound,u.hitSound="bow","arrow"
            cue(b,"draw")
        elseif fx==2 then
            u.releaseSound,u.hitSound=u.id==12 and u.special and "flame" or "fire","firehit"
        elseif u.stat and u.id==7 then
            u.releaseSound,u.hitSound=u.special and "chain" or "lightning","natureHit"
        elseif u.stat and u.id==8 then
            u.releaseSound,u.hitSound="blast","shadowHit"
        elseif u.stat and u.id==9 then
            u.releaseSound,u.hitSound="nature",b.skills.moon and "moon" or "wrathhit"
        elseif u.id==4 or u.id==14 then
            u.releaseSound,u.hitSound="blast","blasthit"
        else
            u.releaseSound,u.hitSound="cast","hit"
        end
    end
    if b.effect then b.effect(u,v,fx,true) end
end
local mend
local function periodic(u,v,now,amount)
    v.dotSource,v.dotPower,v.dotLeft=u,amount,3
    v.dotNext=now+10
end
local function land(b,side)
    for i=1,side.size do
        local u=side.units[i]
        if u.shots>0 and b.sound and b.tick==u.due-D.flight+D.release then
            for j=1,u.shots do
                if u.targets[j].hp>0 and u.targets[j].start<=u.due-D.flight then
                    cue(b,u.releaseSound)
                    break
                end
            end
        end
        if u.shots>0 and u.due<=b.tick then
            local landed=false
            for j=1,u.shots do
                local v=u.targets[j]
                if v.hp>0 and v.start<=u.due-D.flight then
                    local slowFx=u.id==5 and u.shotSlow and "slow" or nil
                    local amount=u.shotPower
                    if u.stat and u.id==8 and v.hp<v.maxhp*.35 then amount=amount*1.3 end
                    local dealt=hit(b,u,v,amount,slowFx,u.shotSlow)
                    landed=true
                    if u.stat and u.id==8 then
                        if b.skills.corrupt then
                            periodic(u,v,b.tick,u.power*(b.skills.decay and .6 or .3))
                            cue(b,"corrupt")
                        end
                        if b.skills.drain and u.hp>0 and mend(b,u,u,min(dealt,v.hp)/b.scale*.4) then cue(b,"drain") end
                    elseif u.rootShot and not v.boss then
                        v.stun=b.tick+20
                        cue(b,"roots")
                        if b.effect then b.effect(u,v,"stun") end
                    end
                end
            end
            if landed then
                cue(b,u.hitSound)
                if u.id==5 then
                    if u.special then cue(b,"multi") end
                    if u.shotSlow then cue(b,"slow") end
                end
            end
            u.shots=0
        end
    end
end
mend=function(b,u,v,amount)
    local n=min(floor(amount*max(0,min(1,(600-b.tick)/300)))*b.scale,max(0,v.maxhp-v.hp-v.healing))
    if n<b.scale then return end
    v.healing=v.healing+n
    if u.stat then u.stat.heal=u.stat.heal+n end
    if b.effect then b.effect(u,v,4) end
    return true
end
local function area(b,u,t,limit,amount,fx,delay,center,apply)
    apply=apply or hit
    local start=(u.index+u.hits)%t.n
    for i=1,t.n do
        local v=t.live[1+(start+i-1)%t.n]
        if not center or math.abs(v.row-center)<=2 then
            apply(b,u,v,amount,fx,delay)
            limit=limit-1
            if limit==0 then break end
        end
    end
end
local function rejuvenate(u,v,now)
    v.hotSource,v.hotPower,v.hotLeft,v.hotNext=u,u.heal*.25,3,now+10
end
-- Only scan when a ready Druid has a charge and the raid has casualties.
-- Team order puts both tank classes first. Prefer a Priest over other allies.
local function rebirth(b,u)
    local team,now=b.blue,b.tick
    if u.rebirthUsed or b.alive==team.size then return false end
    local v
    for i=1,team.size do
        local ally=team.units[i]
        if ally.death then
            if D.classes[ally.id].tank then v=ally; break end
            if not v or ally.id==4 then v=ally end
        end
    end
    if not v then return false end
    u.rebirthUsed,u.special=true,true
    -- Revive in place, retaining bonuses, cooldowns and any spent Rebirth.
    -- Claim the target now so another Druid cannot choose it this tick.
    v.x,v.y=D.location(v,now)
    v.duration,v.death,v.hp=0,nil,v.maxhp*.5
    v.stun,v.sleep,v.slow,v.slowDelay,v.lowThreat=0,0,0,0,0
    v.dotLeft,v.hotLeft,v.dotSource,v.hotSource=0,0,nil,nil
    v.attack,v.action=-100,now+v.delay
    b.alive,v.stat.live=b.alive+1,v.stat.live+1
    if v.melee then
        team.front=team.front+1
        position(team,b.red,now)
    end
    -- A new lifetime restores a faded actor and invalidates old incoming shots.
    v.start=now
    cue(b,"rebirth")
    if b.effect then b.effect(u,v,4) end
    if b.numbers then b.numbers(v,-floor(v.hp+.5),now) end
    return true
end
local function hybridHeal(b,u)
    local team,s=b.blue,b.skills
    if team.injured==0 or b.tick>=600 then return false end
    -- Independent deterministic rolls so reloads and visual settings do not change decisions.
    u.choice=u.choice*16807%2147483647
    if u.choice>1073741823 then return false end
    local ally
    for i=1,team.injured do
        local v=team.hurt[i]
        if v.hp+v.healing<v.maxhp then ally=v; break end
    end
    if not ally or not mend(b,u,ally,u.heal) then return false end
    cue(b,"restore")
    if u.id==7 and s.chainHeal then
        local left=2
        for i=1,team.injured do
            local v=team.hurt[i]
            if v~=ally and mend(b,u,v,u.heal*.6) then
                left=left-1
                if left==0 then break end
            end
        end
        if left<2 then cue(b,"chainheal") end
    elseif u.id==9 and s.rejuv then
        rejuvenate(u,ally,b.tick)
        cue(b,"rejuv")
        if s.growth then
            for i=1,team.injured do
                local v=team.hurt[i]
                if v~=ally then rejuvenate(u,v,b.tick); break end
            end
        end
    end
    return true
end
local function actHero(b,u,t)
    local s,now,p=b.skills,b.tick,u.power
    local v=t.live[1+(u.index-1)%min(7,t.vanguard>0 and t.vanguard or t.n)]
    local id=u.id
    u.special=false
    if id==1 then
        if u.hits==1 then cue(b,"taunt") end
        if s.clap and now>=u.a and t.n>1 then
            u.a,u.special=now+45,true
            cue(b,"clap")
            if b.effect then b.effect(u,u,"clap") end
            area(b,u,t,s.storm and 5 or 3,p,"thunder",5)
        else
            u.special=s.slam and u.hits%3==0
            cue(b,u.special and "special" or "swing")
            hit(b,u,v,u.special and p*3 or p,u.special and "slam" or 1,nil,u.special and "slam")
        end
        if s.cleave and t.n>1 and u.hits%2==0 then
            hit(b,u,t.live[v==t.live[1] and 2 or 1],p,1,nil,"cleave")
        end
    elseif id==2 then
        local sheep
        if s.sheep and now>=u.c and t.n>=3 then
            -- Several mages can act on the same snapshot.
            for i=t.n,1,-1 do
                local target=t.live[i]
                if not target.boss and target.sleep<=now and target.damage==0 then
                    sheep=target
                    break
                end
            end
        end
        if sheep then
            u.c,u.special=now+95,true
            sheep.sleep=now+40
            if b.effect then b.effect(u,sheep,"sheep") end
            cue(b,"sheep")
        elseif s.snow and now>=u.a and t.n>1 then
            u.a,u.special=now+55,true
            cue(b,"snow")
            area(b,u,t,8,p*(s.winter and 1.6 or 1),"snow",4,t.cluster)
        elseif s.fire and now>=u.b then
            u.b,u.special=now+40,true
            shoot(b,u,v,p*2,2)
        else shoot(b,u,v,p*(1+.35*(s.frost or 0)),3,3) end
    elseif id==3 then
        local impact="sinister"
        u.points=min(5,u.points+1+(u.hits%2==0 and (s.combo or 0) or 0))
        if s.slice and now>=u.haste then
            u.haste,u.points=now+60,u.points-1
            impact="slice"
        elseif s.kidney and not v.boss and u.points>=2 and now>=u.b then
            u.b,u.points,v.stun,u.special=now+80,u.points-2,now+25,true
            impact="kidney"
        elseif s.evis and u.points>=3 then
            u.points,u.special=u.points-3,true
            impact="evis"
            p=p+u.power*(s.finish and 6 or 3)
        end
        cue(b,"special")
        hit(b,u,v,p,impact=="kidney" and "stun" or impact=="evis" and "evis" or 1,nil,impact)
    elseif id==4 then
        local team=b.blue
        local n=team.injured
        local ally=team.hurt[1]
        if s.blast and now>=u.c and (n==0 or ally.hp>ally.maxhp*.75) then
            u.c,u.special=now+35,true
            shoot(b,u,v,(D.cards.blast.points+u.spellBonus)*b.damageFactor,3)
        elseif n==0 then
            u.action=now+3
            return
        else
            -- Spread simultaneous casts over allies already reserved for healing.
            for j=1,n do
                local other=team.hurt[j]
                if other.healing==0 and other.absorb==0 then ally=other; break end
            end
            if s.shield and now>=u.b and ally.shield+ally.absorb==0 and now<450 then
                u.b,u.special=now+55,true
                ally.absorb=(D.cards.shield.points+u.spellBonus)*(s.ward and 2 or 1)*b.scale
                ally.ward=true
                cue(b,"shield")
            else
                if mend(b,u,ally,u.heal) then cue(b,"heal") end
                if s.mend then
                    local left=2
                    local bounced=false
                    for j=1,n do
                        if team.hurt[j]~=ally then
                            if mend(b,u,team.hurt[j],u.heal*.5) then bounced=true end
                            left=left-1
                            if left==0 then break end
                        end
                    end
                    if bounced then cue(b,"mend") end
                end
            end
        end
    elseif id==5 then
        local slow=s.slow and u.hits%3==0 and 6 or nil
        if s.multi and t.n>1 and now>=u.a then
            u.a,u.special=now+40,true
            if b.effect then b.effect(u,u,"multi") end
            area(b,u,t,s.arrows and 5 or 3,p,5,slow,nil,shoot)
        else shoot(b,u,v,p,5,slow) end
    elseif id==6 then
        if u.hits==1 then cue(b,"taunt") end
        if s.consecrate and now>=u.a and t.n>1 then
            u.a,u.special=now+50,true
            cue(b,"consecrate")
            if b.effect then b.effect(u,u,"consecrate") end
            area(b,u,t,5,p*(s.sanctity and 1.6 or 1),2)
        elseif s.hammer and now>=u.b then
            u.b,u.special=now+60,true
            if not v.boss then v.stun=now+20 end
            hit(b,u,v,p*2,"stun",nil,"hammer")
        elseif u.hits%3==0 then
            u.special=true
            hit(b,u,v,p*2,2,nil,"judge")
        else
            cue(b,"swing")
            hit(b,u,v,p,1)
        end
    elseif id==8 then
        if s.rain and now>=u.a and t.n>1 then
            u.a,u.special=now+50,true
            area(b,u,t,6,p,"rain")
            cue(b,"rain")
        else shoot(b,u,v,p,3) end
    elseif not (id==9 and s.rebirth and rebirth(b,u)) and not hybridHeal(b,u) then
        if id==7 then
            local slow=s.shock and 5 or nil
            if s.chain and now>=u.a and t.n>1 then
                u.a,u.special=now+40,true
                area(b,u,t,s.overload and 5 or 3,p,3,slow,nil,shoot)
            else shoot(b,u,v,p,3,slow) end
        else
            u.rootShot=s.roots and now>=u.a and not v.boss
            if u.rootShot then u.a=now+60 end
            shoot(b,u,v,p*(s.moon and 1.5 or 1),3)
        end
    end
    u.attack=now
    u.action=now+(u.haste>now and floor(u.delay*.7) or u.delay)
end
local function announce(b,message)
    b.message,b.messageUntil=message,b.tick+16
end
local function preferThreat(t,v,now)
    if v.lowThreat<=now then return v end
    for i=1,t.n do
        local candidate=t.live[i]
        if candidate.lowThreat<=now then return candidate end
    end
    return v
end
local function freeze(b,u,v,p)
    v.stun=b.tick+12
    hit(b,u,v,p,3)
end
local function poison(b,u,v,p)
    periodic(u,v,b.tick,p)
    hit(b,u,v,p,3)
end
local function siphon(b,u,v,p)
    local damage=hit(b,u,v,p,3)
    mend(b,u,u,min(v.hp,damage)/b.scale*2)
end
local function bossCast(b,u,t,v,key,p)
    u.special=true
    local ability=D.abilities[key]
    announce(b,ability[1])
    -- Poison snapshots this reduced value for its initial hit and each tick.
    if ability.magic then p=p*b.magicTaken end
    if key=="spin" then
        cue(b,"whirl")
        area(b,u,t,D.raidCap,p*b.spinFactor,1)
    elseif key=="crush" then
        cue(b,"crush")
        hit(b,u,v,p*1.8,2,5,"crush")
    elseif key=="ice" then
        cue(b,"snow")
        area(b,u,t,6,p*.65,3,nil,nil,freeze)
    elseif key=="fire" then
        cue(b,"rain")
        area(b,u,t,6,p*.65,2)
    elseif key=="bolt" then
        cue(b,"chain")
        area(b,u,t,5,p*.85,"thunder",5)
    elseif key=="drain" then
        cue(b,"shadowHit")
        area(b,u,t,3,p*.75,3,nil,nil,siphon)
    elseif key=="guard" then
        cue(b,"shield")
        u.absorb=p*7*b.scale
        u.ward=true
    elseif key=="venom" then
        cue(b,"corrupt")
        area(b,u,t,5,p*.23,3,nil,nil,poison)
    elseif key=="hunt" then
        cue(b,"sinister")
        hit(b,u,preferThreat(t,t.live[t.n],b.tick),p*1.3,"evis")
    elseif key=="silence" then
        cue(b,"rage")
        local left=5
        for i=1,t.n do
            local target=t.live[1+(i+u.hits-1)%t.n]
            if not target.melee then
                target.stun=b.tick+10
                hit(b,u,target,p*.38,3)
                left=left-1
                if left==0 then break end
            end
        end
    elseif key=="heal" then
        cue(b,"restore")
        mend(b,u,u,p*6)
        for i=1,b.red.injured do
            local ally=b.red.hurt[i]
            if ally~=u then mend(b,u,ally,p*.5) end
        end
    elseif key=="frenzy" then
        cue(b,"blood")
        for i=1,b.red.n do b.red.live[i].rush=b.tick+45 end
        hit(b,u,v,p*1.25,1)
    end
end
local function actEnemy(b,u,t)
    local id,p,now=u.id,u.power,b.tick
    local index=u.index-1
    local v=t.live[1+index%min(7,t.vanguard>0 and t.vanguard or t.n)]
    if t.ntanks>0 and (index%3~=2 or u.boss) then v=t.tanks[1+index%t.ntanks] end
    v=preferThreat(t,v,now)
    local delay=u.delay
    u.attack,u.special=now,false
    if u.melee then cue(b,"swing") end
    if u.boss then
        if u.hp<.3*u.maxhp then
            if not b.rage then b.rage=true; announce(b,"狂暴"); cue(b,"rage") end
            delay,p=10,p*b.rageMultiplier
        end
        if now>=u.b then
            u.b=now+65
            u.a=max(u.a,now+b.specialGap)
            bossCast(b,u,t,v,u.encounter.extra,p)
        elseif now>=u.a then
            u.a=now+45
            u.b=max(u.b,now+b.specialGap)
            bossCast(b,u,t,v,u.encounter.skill,p)
        else hit(b,u,v,p,1) end
    elseif id==14 and b.red.injured>0 and now<600 then
        if mend(b,u,b.red.hurt[1],p*2) then cue(b,"heal") end
    elseif id==12 and u.hits%2==0 then
        u.special=true
        area(b,u,t,3,p*.9*b.magicTaken,2,nil,nil,shoot)
    elseif id==11 then shoot(b,u,v,p*b.magicTaken,3,4)
    elseif id==12 then shoot(b,u,v,p*b.magicTaken,2)
    elseif id==13 then shoot(b,u,v,p,5)
    elseif id==14 then shoot(b,u,v,p*b.magicTaken,3)
    elseif id==10 then hit(b,u,preferThreat(t,t.live[t.n],now),p,1)
    else
        if id==9 and u.hp*2<u.maxhp then
            delay=8
            if not u.enraged then cue(b,"rage"); u.enraged=true end
        end
        hit(b,u,v,p,1)
    end
    u.action=now+(u.rush>now and floor(delay*.65) or delay)
end

local function act(b,side,other,fn)
    for i=1,side.size do
        local u=side.units[i]
        if u.hp>0 and u.action<=b.tick and u.sleep<=b.tick and u.stun<=b.tick then
            u.hits=u.hits+1
            u.slowDelay=0
            fn(b,u,other)
        end
    end
end
local function settle(b,side)
    for i=1,side.size do
        local u=side.units[i]
        if u.hp>0 then
            if u.dotLeft>0 and u.dotNext<=b.tick then
                local n=max(1,floor(u.dotPower*u.armor+.5))*b.scale
                local stats=u.dotSource.stat
                if stats then stats.damage=stats.damage+min(n,max(0,u.hp-u.damage)) end
                u.damage=u.damage+n
                u.dotLeft,u.dotNext=u.dotLeft-1,b.tick+10
                if b.effect then b.effect(u.dotSource,u,"blast") end
            end
            if u.hotLeft>0 and u.hotNext<=b.tick then
                mend(b,u.hotSource,u,u.hotPower)
                u.hotLeft,u.hotNext=u.hotLeft-1,b.tick+10
            end
            local absorbed=min(u.damage,u.shield+u.absorb)
            u.shield=u.shield+u.absorb-absorbed
            -- One number per target and kind per simulation tick, after shields.
            if b.numbers then
                if u.damage>absorbed then
                    local points=floor(min(u.hp+u.healing,u.damage-absorbed)+.5)
                    if points>0 then b.numbers(u,points,b.tick) end
                end
                if u.healing>0 then b.numbers(u,-floor(u.healing+.5),b.tick) end
            end
            if u.shield==0 then u.ward=false end
            if u.damage>0 then u.sleep=0 end
            u.hp=min(u.maxhp,max(0,u.hp+u.healing-u.damage+absorbed))
            u.action=u.action+u.stagger
            u.slowDelay=u.slowDelay+u.stagger
            u.damage,u.healing,u.stagger,u.absorb=0,0,0,0
            if u.hp==0 then
                u.death=b.tick
                if u.melee then side.front=side.front-1 end
                if u.stat then
                    u.stat.live=u.stat.live-1
                    b.alive=b.alive-1
                else b.killed=b.killed+1 end
            end
        end
    end
end

function D.tick(b)
    if b.result then return end
    b.tick=b.tick+1
    if b.contact then cue(b,"strike"); b.contact=nil end
    if b.nextPack then
        if b.tick>=900 then b.result="wipe"
        elseif b.tick==b.nextPack then startPull(b) end
        return
    end
    local blueFront,redFront=b.blue.front,b.red.front
    snapshot(b.blue,b.tick); snapshot(b.red,b.tick)
    act(b,b.blue,b.red,actHero); act(b,b.red,b.blue,actEnemy)
    land(b,b.blue); land(b,b.red)
    settle(b,b.blue); settle(b,b.red)
    if b.alive==0 or b.tick>=900 then b.result="wipe"
    elseif b.killed==b.total then b.result="win"
    elseif b.wave==50 then
        local boss=b.red.units[1]
        if b.spawned==1 and boss.hp<=.75*boss.maxhp or b.spawned==9 and boss.hp<=.4*boss.maxhp then
            announce(b,"召集亲卫")
            cue(b,"rally")
            spawn(b,8)
        end
    elseif b.killed==b.spawned then
        for i=1,b.blue.size do b.blue.units[i].shots=0 end
        b.nextPack=b.tick+D.pullDelay
        b.message,b.messageUntil="准备迎战第 %d 批",b.nextPack
    end
    if b.result and b.contact then cue(b,"strike"); b.contact=nil end
    -- Ordinary deaths leave an empty tile. Only losing the entire opposing
    -- front line starts a straight advance. Units can pass through each other.
    if not b.result and not b.nextPack then
        if redFront>0 and b.red.front==0 then position(b.blue,b.red,b.tick) end
        if (blueFront==0)~=(b.blue.front==0) then position(b.red,b.blue,b.tick) end
    end
end
