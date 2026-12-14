-- One More Wipe : Lite
-- Author: Lulucat
-- NGA ID: ryanflees
-- Copyright (c) 2026 Lulucat
-- https://github.com/ryanflees/WipeLite
-- SPDX-License-Identifier: MIT

local _,W=...
local D={classes={},cards={},pool={},order={1,6,3,5,2,8,7,9,4}}
W.raid=D
-- Independent capacities for the raid and each enemy pull. Time is in 10 Hz ticks.
D.raidCap,D.enemyCap,D.pullDelay=20,30,15
local floor,min=math.floor,math.min

-- Class IDs are saved independently of the SPUM Free atlas columns.
local function class(id,color,role,base,tip,hp,power,delay,icon,token,name,model,fallback)
    D.classes[id]={name=name or W.roster[id].name,model=model or id,fallback=fallback,color=color,role=role,base=base,tip=tip,icon=icon,token=token,
        hp=hp,power=power,delay=delay}
end
class(1,{.78,.61,.43},"坦克","嘲讽","吸引敌人攻击，受到的伤害降低 25%。",285,17,12,355,"WARRIOR")
class(2,{.25,.78,.92},"法系输出","寒冰箭","远程攻击，延缓敌人的下一次行动。",106,34,15,116,"MAGE")
class(3,{1,.94,.41},"近战输出","邪恶攻击","从侧翼突袭，每次攻击积攒连击点。",148,17,8,1752,"ROGUE")
class(4,{1,1,1},"治疗","治疗术","优先治疗生命比例最低的队友。",114,32,14,2054,"PRIEST")
class(5,{.67,.83,.45},"远程输出","自动射击","从后排持续射击，优先集火前排。",125,23,11,75,"HUNTER")

class(6,{.96,.55,.73},"坦克","正义之怒","吸引敌人攻击，减伤 22%。每三击审判目标。",278,17,13,25780,"PALADIN")
class(7,{.18,.53,1},"混合","闪电箭 / 治疗波","有伤员时，随机施放治疗波或闪电箭。",124,30,15,403,"SHAMAN","萨满",16,"Spell_Nature_Lightning")
class(8,{.67,.54,.94},"法系输出","暗影箭","发射暗影箭，目标生命低于 35% 时额外造成 30% 伤害。",116,35,15,686,"WARLOCK","术士",17,"Spell_Shadow_ShadowBolt")
class(9,{1,.49,.04},"混合","愤怒 / 治疗之触","有伤员时，随机施放治疗之触或愤怒。",130,31,16,5176,"DRUID","德鲁伊",18,"Spell_Nature_AbolishMagic")
D.classes[1].tank,D.classes[6].tank=true,true
D.classes[7].caster,D.classes[8].caster,D.classes[9].caster=true,true,true

local function card(key,id,name,tip,icon,requires,cap)
    D.pool[#D.pool+1]=key
    D.cards[key]={key=key,id=id,name=name,tip=tip,icon=icon,requires=requires,
        cap=cap or 1,spell=requires==nil and not cap}
end
card("clap",1,"雷霆一击","震击最多 3 名敌人，推迟其下次攻击。",6343)
card("cleave",1,"顺劈斩","每两次普攻额外劈中一名敌人。",845)
card("block",1,"盾牌格挡","每 6 秒获得持续 3 秒的 40% 减伤。",2565)
card("slam",1,"盾牌猛击","每三次攻击猛击目标，造成三倍伤害。",23922)
card("snow",2,"暴风雪","落冰覆盖密集的 5 行，打击最多 8 个敌人并延缓其行动。",10)
card("fire",2,"火球术","每 4 秒发射火球，造成双倍伤害。",133)
card("sheep",2,"变形术","让一名非首领敌人停止行动 4 秒，受到伤害解除。",118)
card("blink",2,"闪现术","受控或被近战击中时解控，降低仇恨 3 秒。冷却 8 秒。",1953)
card("evis",3,"刺骨","消耗 3 个连击点，额外造成三倍攻击伤害。",2098)
card("slice",3,"切割","消耗 1 个连击点，接下来 6 秒攻击间隔缩短 30%。",5171)
card("kidney",3,"肾击","消耗 2 个连击点，击晕非首领目标 2.5 秒。",408)
card("shield",4,"真言术：盾","给受伤队友施加护盾，吸收 %d 点伤害。",17)
D.cards.shield.points=60
card("blast",4,"心灵震爆","治疗压力较低时攻击敌人，造成 %d 点伤害。",8092)
D.cards.blast.points=55
card("mend",4,"愈合祷言","治疗术额外弹向两名受伤队友，各恢复一半治疗量。",401859)
card("multi",5,"多重射击","一次射击最多命中 3 个目标，冷却 4 秒。",2643)
card("slow",5,"震荡射击","每三次射击推迟目标的下一次行动 0.6 秒。",5116)

-- Talent names follow Wipe's Pirate Chinese glossary. Icons use related Forever talents.
card("armor",1,"盾牌专精","战士额外减伤 10%。",12298,false,3)
card("storm",1,"雷霆领域","雷霆一击额外命中 2 个目标。",12287,"clap")
card("frost",2,"强化寒冰箭","寒冰箭伤害提高 35%。",11070,false,3)
card("winter",2,"冰川风暴","暴风雪伤害提高 60%。",11185,"snow")
card("combo",3,"额外连击","每两次攻击额外获得 1 个连击点，攻击提高 15%。",14156,false,2)
card("finish",3,"处决","刺骨的额外伤害翻倍。",14128,"evis")
card("grace",4,"强效治疗","牧师治疗量提高 25%。",14898,false,3)
card("ward",4,"强化真言术：盾","真言术：盾的吸收量翻倍。",14748,"shield")
card("aim",5,"鹰眼","猎人攻击提高 20%。",19498,false,3)
card("arrows",5,"更多箭矢","多重射击额外命中 2 个目标。",19461,"multi")
card("life",0,"强健体魄","全团生命上限提高 12%。",1243,false,5)
card("power",0,"磨利武器","全团伤害提高 10%。",6673,false,5)
card("haste",0,"战斗节奏","全团攻击和施法速度提高 10%。",12319,false,5)
card("guard",0,"加固护甲","每波开始时，全团获得 %d 点护盾。",465,false,5)
D.cards.guard.points=20
card("resolve",0,"临危不乱","全团受到的伤害降低 5%。",871,false,5)

card("consecrate",6,"奉献","每 5 秒对最多 5 个敌人造成神圣伤害。",26573)
card("holyShield",6,"神圣之盾","每 6 秒的前 3 秒额外减伤 35%，格挡时反击。",20925)
card("hammer",6,"制裁之锤","每 6 秒重击并击晕非首领目标 2 秒。",853)
card("devotion",6,"虔诚光环","圣骑士生命上限提高 18%。",465,false,3)
card("sanctity",6,"神圣之力","奉献伤害提高 60%。",20205,"consecrate")
card("chain",7,"闪电链","每 4 秒可让闪电箭最多命中 3 个目标。",421)
card("chainHeal",7,"治疗链","治疗波额外弹跳两次，每次恢复 60% 治疗量。",1064)
card("shock",7,"冰霜震击","每次攻击额外延缓敌人的下一次行动 0.5 秒。",8056)
card("tides",7,"潮汐掌握","萨满的伤害和治疗提高 18%。",16194,false,3)
card("overload",7,"闪电过载","闪电链额外命中两个目标。",421,"chain")
card("corrupt",8,"腐蚀术","暗影箭使目标接下来 3 秒每秒受到额外暗影伤害。",172)
card("rain",8,"火焰之雨","每 5 秒用火雨攻击最多 6 个目标。",5740)
card("drain",8,"吸取生命","暗影箭命中时回复伤害值的 40%。",689)
card("ruin",8,"灾变","术士法术伤害提高 18%。",17778,false,3)
card("decay",8,"强化腐蚀术","腐蚀术的每次伤害翻倍。",17810,"corrupt")
card("rejuv",9,"回春术","治疗之触在随后 3 秒内每秒额外恢复 25% 治疗量。",774)
card("moon",9,"月火术","愤怒在命中时额外造成 50% 伤害。",8921)
card("roots",9,"纠缠根须","每 6 秒可用愤怒缠住非首领 2 秒。",339)
card("balance",9,"自然平衡","德鲁伊的伤害和治疗提高 18%。",5176,false,3)
card("growth",9,"强化回春术","回春术同时施加给另一名伤员。",17111,"rejuv")

local beforeWardCount=#D.pool
card("magicWard",0,"魔法屏障 I","全团受到的魔法伤害降低 15%。",604,false)
card("magicWardII",0,"魔法屏障 II","全团魔法减伤从 15% 提高至 30%。",11426,"magicWard")

local beforeRebirthCount=#D.pool
card("rebirth",9,"复生","每名德鲁伊每波复活一名队友，恢复 50% 生命。优先坦克、治疗。",20484)
D.cards.rebirth.fallback="Spell_Nature_Reincarnation"

-- First offered as a pair. Only the unlearned talent can later roll at random.
local regularCount=#D.pool
-- Berserker Rage and Shieldsworn. Use the same native icons if spell data is unavailable.
card("gamble",0,"孤注一掷","全团伤害 +25%，最大生命 −15%。",18499,false,1)
D.cards.gamble.fallback="Spell_Nature_AncestralGuardian"
card("steady",0,"稳扎稳打","全团最大生命 +25%，伤害 −10%。",1328544,false,1)
D.cards.steady.fallback="Spell_Holy_GreaterBlessingOfSanctuary"

-- A settings talent has no random draw, draft slot or saved pick.
D.cards.casual={key="casual",id=0,name="峰哥的祝福",tip="全团伤害和最大生命值提高 30%。",texture=4226119}

-- Stable offers across reloads. Only player choices and the wave need saving.
local function draw(r,n)
    r.random=r.random*16807%2147483647
    return 1+floor(r.random*n/2147483647)
end
local function take(r,list)
    local i=draw(r,#list)
    local value=list[i]
    list[i]=list[#list]
    list[#list]=nil
    return value
end
-- Grid slots follow combat order. Once full, each slot belongs to one
-- permanent member, even if several of them share a class.
local function enhanceOffers(r)
    local pool={}
    for _,id in ipairs(D.order) do
        for j=1,r.count[id] do pool[#pool+1]=id end
    end
    local slots={}
    for i=1,#pool do slots[i]=i end
    for i=1,3 do
        local slot=take(r,slots)
        local id,roll=pool[slot],draw(r,3)
        local stat,amount
        if D.classes[id].tank then
            if roll==1 and (not r.bonus[slot] or r.bonus[slot].armor<75) then stat,amount="armor",3
            else stat,amount="hp",50 end
        elseif id==4 or id==7 or id==9 then
            if roll<=2 then stat,amount="power",9 else stat,amount="hp",25 end
        elseif roll==1 then stat,amount="power",(id==2 or id==8) and 9 or 8
        elseif roll==2 then stat,amount="crit",1
        else stat,amount="hp",(id==2 or id==8) and 25 or 30 end
        local lucky=draw(r,20)==1
        if lucky then amount=amount*2 end
        if stat=="armor" and r.bonus[slot] then amount=min(amount,75-r.bonus[slot].armor) end
        r.offers[i]=slot
        r.rolls[i]={id=id,stat=stat,amount=amount,lucky=lucky}
    end
end
local function offer(r,phase)
    r.phase=phase
    local o=r.offers
    if phase=="recruit" then
        local available={}
        for id=1,r.classLimit do
            if r.wave~=1 or id~=4 then available[#available+1]=id end
        end
        for i=1,3 do o[i]=take(r,available) end
    elseif phase=="enhance" then
        enhanceOffers(r)
    elseif phase=="draft" then
        local spells,talents={},{}
        local count=r.wave<r.save.wardFrom and beforeWardCount
            or r.wave<r.save.rebirthFrom and beforeRebirthCount or regularCount
        for j=1,count do
            local key=D.pool[j]
            local c=D.cards[key]
            if not r.save.missing[key] and (c.id==0 or r.count[c.id]>0) and (r.learned[key] or 0)<c.cap
                and (not c.requires or r.learned[c.requires]) then
                local list=c.spell and spells or talents
                list[#list+1]=key
            end
        end
        if r.wave>=r.save.pairFrom and r.learned.gamble~=r.learned.steady then
            talents[#talents+1]=r.learned.gamble and "steady" or "gamble"
        end
        for i=1,3 do
            local spell=i==1 and #spells>0 or i==2 and #talents==0
                or i==3 and draw(r,#spells+#talents)<=#spells
            o[i]=take(r,spell and spells or talents)
        end
        -- Offer the pair again after wave 20 only if both were skipped.
        if (r.wave==11 or r.wave==21) and r.wave>=r.save.tradeoffsFrom
            and not r.learned.gamble and not r.learned.steady then
            o[2],o[3]="gamble","steady"
        end
        for i=3,2,-1 do local j=draw(r,i); o[i],o[j]=o[j],o[i] end
    end
end
local function legacyProgress(r)
    local done=r.wave-1
    offer(r,done>0 and done%(done<25 and 3 or 2)==0 and "draft" or "battle")
end
local function memberChoice(r)
    offer(r,#r.party<D.raidCap and "recruit" or "enhance")
end
-- Only exclude an explicit negative lookup. Never depend on the player's
-- spellbook, asynchronous texture loading, or a different client after reload.
local function unavailable()
    local missing={}
    if C_Spell and C_Spell.DoesSpellExist then
        for key,c in pairs(D.cards) do
            if c.spell then
                local ok,exists=pcall(C_Spell.DoesSpellExist,c.icon)
                if ok and not (issecretvalue and issecretvalue(exists)) and exists==false then
                    missing[key]=true
                end
            end
        end
    end
    return missing
end
-- Unlocks are derived from account records. Earlier releases allowed any
-- dungeon, so keep out-of-order clears without skipping unfinished dungeons.
function D.unlockedThrough(best)
    for i=1,#D.zones-1 do
        if best[i]~=50 then return i end
    end
    return #D.zones
end

function D.new(seed,missing,zoneId)
    local zone=D.zones[zoneId or 1]
    local r={zone=zone,classLimit=zone.classLimit,save={version=3,tradeoffsFrom=1,wardFrom=1,pairFrom=1,rebirthFrom=1,zone=zone.id,seed=seed,wave=1,picks={},missing=missing or unavailable()},wave=1,random=seed,offers={},
        party={},count={0,0,0,0,0,0,0,0,0},learned={},history={},rolls={},bonus={}}
    offer(r,"recruit")
    return r
end
function D.choose(r,index)
    if r.phase~="recruit" and r.phase~="draft" and r.phase~="enhance" then return end
    local key=r.offers[index]
    if not key then return end
    local picks=r.save.picks
    picks[#picks+1]=index
    if r.phase=="recruit" then
        r.party[#r.party+1]=key
        r.count[key]=r.count[key]+1
        if r.legacy then legacyProgress(r) else offer(r,"battle") end
    elseif r.phase=="enhance" then
        local choice=r.rolls[index]
        local stats=r.bonus[key] or {hp=0,power=0,crit=0,armor=0}
        stats[choice.stat]=stats[choice.stat]+choice.amount
        r.bonus[key]=stats
        offer(r,"battle")
    else
        r.learned[key]=(r.learned[key] or 0)+1
        r.history[#r.history+1]=key
        if r.legacy or r.pendingLegacyDraft then
            r.pendingLegacyDraft=nil
            offer(r,"battle")
        else memberChoice(r) end
    end
end
function D.nextWave(r)
    r.wave=r.wave+1
    r.save.wave=r.wave
    if r.legacy then
        if r.wave<=25 then offer(r,"recruit") else legacyProgress(r) end
    elseif (r.wave-1)%2==0 then offer(r,"draft")
    else memberChoice(r) end
end
local function valid(n,limit)
    return type(n)=="number" and n>0 and n<=limit and n==floor(n)
end
local function replay(r,picks,wave,limit)
    local i=#r.save.picks+1
    while r.wave<=wave do
        if r.phase=="battle" then
            if r.wave==wave then break end
            D.nextWave(r)
        elseif i>limit then break
        else
            if not valid(picks[i],3) then return end
            D.choose(r,picks[i])
            i=i+1
        end
    end
    return r.wave==wave and i==limit+1
end
function D.restore(s)
    if type(s)~="table" or (s.version~=1 and s.version~=2 and s.version~=3) or not valid(s.seed,2147483646)
        or not valid(s.wave,50) or type(s.picks)~="table" or #s.picks>74 then return end
    if type(s.missing)~="table" then return end
    for key,value in pairs(s.missing) do
        if not D.cards[key] or not D.cards[key].spell or value~=true then return end
    end
    if s.version==3 and not valid(s.zone,#D.zones) then return end
    local r=D.new(s.seed,s.missing,s.version==3 and s.zone or 1)
    -- Saves only contain pick indices. Do not change any draft that an
    -- older build has already dealt, including the one still on screen.
    if s.tradeoffsFrom~=nil and not valid(s.tradeoffsFrom,s.wave+1) then return end
    r.save.tradeoffsFrom=s.tradeoffsFrom or s.wave+1
    if s.wardFrom~=nil and not valid(s.wardFrom,s.wave+1) then return end
    r.save.wardFrom=s.wardFrom or s.wave+1
    if s.pairFrom~=nil and not valid(s.pairFrom,s.wave+1) then return end
    r.save.pairFrom=s.pairFrom or s.wave+1
    if s.rebirthFrom~=nil and not valid(s.rebirthFrom,s.wave+1) then return end
    r.save.rebirthFrom=s.rebirthFrom or s.wave+1
    -- Replay the old prefix with its original offers, then switch schedules
    -- exactly once. Preserve the original pick history across future reloads.
    if s.version==1 or s.legacyWave then
        local wave=s.version==1 and s.wave or s.legacyWave
        local count=s.version==1 and #s.picks or s.legacyCount
        if not valid(wave,s.wave) or type(count)~="number" or not valid(count+1,#s.picks+1) then return end
        r.legacy=true
        if not replay(r,s.picks,wave,count) then return end
        r.legacy=nil
        r.save.legacyWave,r.save.legacyCount=wave,count
        while #r.party>D.raidCap do
            local id=table.remove(r.party)
            r.count[id]=r.count[id]-1
        end
        if r.phase=="draft" then r.pendingLegacyDraft=true
        elseif r.phase=="recruit" and #r.party==D.raidCap then memberChoice(r) end
    end
    if replay(r,s.picks,s.wave,#s.picks) then return r end
end

-- Keep the early single pulls intact. Once two packs reach 24 each,
-- spend the remaining growth on stats instead of extra bodies.
local packCap=24
local function normalCount(w)
    return w<=5 and w or floor(5+(w-5)*65/45+.5)
end
function D.total(w)
    if w==25 then return 13 end
    if w==50 then return 17 end
    return min(normalCount(w),2*packCap)
end
function D.enemyStats(w)
    local level=(w-1)/49
    local extra=w<50 and math.max(0,normalCount(w)-2*packCap) or 0
    return 63*(1+level*4.4)*(1+.014*extra),9*(1+level*4.2)*(1+.005*extra)
end
-- Distribute the remainder one at a time, largest pulls first.
function D.pullCount(w)
    return math.ceil(D.total(w)/D.enemyCap)
end
function D.pullSize(w,index)
    local total,count=D.total(w),D.pullCount(w)
    return floor(total/count)+(index<=total%count and 1 or 0)
end
D.enemies={
    [7]={"重甲卫兵","格挡部分伤害"},[8]={"矿坑盗匪","近战攻击"},
    [9]={"双斧狂徒","半血后狂暴"},[10]={"飞贼","绕过前排突袭"},
    [11]={"寒巫","寒冰减速"},[12]={"纵火贼","投掷火油弹"},
    [13]={"盗匪弓手","远程射击"},[14]={"盗匪祭司","治疗同伴"},
    [15]={"血斧寨主","碎甲重击、血色旋风、召集亲卫、狂暴",boss={hp=19800,power=132}},
    [16]={"矿坑监工","碎甲重击、血色旋风、狂暴",boss={hp=8800,power=88},model=7},
}
function D.enemy(w,i,zone)
    if w==25 and i==1 then return 16 end
    if w==50 and i==1 then return 15 end
    if zone and zone.id>1 then
        if w>=10 and i%5==0 then return zone.second end
        if w>=5 and i%4==0 then return zone.first end
    end
    if w>=20 and i%11==0 then return 14 end
    if w>=18 and i%9==0 then return 7 end
    if w>=15 and i%7==0 then return 11 end
    if w>=12 and i%5==0 then return 10 end
    if w>=9 and i%6==0 then return 12 end
    if w>=6 and i%3==0 then return 13 end
    if w>=5 and i%4==0 then return 9 end
    return 8
end


-- One shared timeline, with a distinct garrison and a pair of boss abilities.
-- The last boss inherits the lieutenant's ability in addition to its own.
D.abilities={
    crush={"碎甲重击","重击并延缓前排"},spin={"血色旋风","横扫全团"},
    ice={"霜冻新星","冻结多名队员",magic=true},fire={"熔岩飞溅","火雨打击六人",magic=true},
    drain={"汲血","吸取三名队员的生命",magic=true},guard={"铁壁","获得吸收盾"},
    bolt={"连环雷击","电击五人并延缓行动",magic=true},venom={"毒云","让五人持续失血",magic=true},
    hunt={"暗影突袭","突袭后排"},silence={"震耳咆哮","短暂击晕至多五名远程"},
    heal={"血祭","恢复自身和受伤部下的生命"},frenzy={"战争狂热","暂时加速全体敌人"},
}
D.chapters={"边境烽烟","荒野遗迹","诸王之争","长夜终局"}
-- Keep base stats and saved picks independent of dungeon progression.
-- A binary fraction keeps sums of scaled integer hits exact across long fights.
local finalFrostbolt=500
local function pointScale(depth)
    local factor=(finalFrostbolt/D.classes[2].power)^depth
    return floor(factor*65536+.5)/65536
end
D.zones={}
local function zone(name,room,r,g,b,first,second,mini,mModel,mSkill,final,fModel,fSkill)
    local id=#D.zones+1
    local z={id=id,classLimit=id==1 and 5 or #D.classes,name=name,room=room,tint={r,g,b},first=first,second=second}
    -- Both sides gain points through D20. Enemy-only bonuses stop at D2.
    z.scale=pointScale((id-1)/19)
    z.difficulty=id==1 and 0 or 1/19
    z[16]={mini,D.abilities[mSkill][1],model=mModel,skill=mSkill,extra="spin"}
    z[15]={final,D.abilities[fSkill][1],model=fModel,skill=fSkill,extra=id==1 and "spin" or mSkill}
    D.zones[id]=z
end
zone("失落矿坑",1,1,1,1,8,13,"矿坑监工",7,"crush","血斧寨主",15,"crush")
zone("霜骨墓窟",1,.78,.95,1,11,7,"守门人凛锤",19,"ice","白鬃公爵",31,"guard")
zone("烬火堡垒",3,1,.94,.84,12,9,"铸刃者",20,"fire","焦土将军",29,"frenzy")
D.zones[3][16].powerFactor=.95
zone("裂隙祭坛",4,.95,.74,1,14,11,"低语祭司",21,"drain","裂隙领主",32,"silence")
zone("黑帆船坞",2,.76,.93,1,13,10,"断桨船长",22,"hunt","怒潮提督",30,"bolt")
zone("棘冠林地",2,.72,1,.72,10,14,"荆棘守卫",24,"venom","枯枝先知",26,"heal")
zone("雷鸣断崖",1,.78,.83,1,9,11,"驭雷者",23,"bolt","断崖之拳",27,"crush")
zone("赤砂地牢",2,1,.82,.6,9,13,"黄沙斗士",22,"frenzy","赤砂暴君",20,"fire")
zone("雾港沉牢",1,.62,.91,.91,10,11,"溺亡卫士",30,"ice","雾港魅影",28,"hunt")
zone("暮藤神殿",4,.75,1,.8,14,10,"缚藤医师",26,"heal","棘刺女王",24,"venom")
zone("金誓修院",2,1,.94,.73,7,14,"守誓者",25,"guard","破誓大主教",21,"heal")
zone("铁砧深炉",3,1,.84,.66,7,12,"重锤督军",27,"crush","炉心铁卫",20,"guard")
zone("猩红回廊",4,1,.58,.67,10,9,"赤刃刺客",28,"hunt","血契亲王",15,"drain")
zone("风暴王庭",1,.7,.81,1,11,13,"闪雷使者",23,"bolt","天穹执政官",25,"silence")
zone("寒冕禁城",1,.75,1,1,7,11,"白狼骑士",31,"guard","寒冕之王",19,"ice")
zone("毒鳞水道",2,.63,.93,.66,10,13,"淬毒者",24,"venom","鳞甲统帅",30,"frenzy")
zone("残阳战垒",3,1,.71,.58,9,7,"残阳先锋",29,"frenzy","断日者",25,"crush")
zone("灰烬尖塔",3,1,.64,.87,12,14,"焚书者",21,"silence","灰烬女侯",28,"fire")
zone("永夜裂谷",4,.69,.69,1,11,12,"蚀月骑士",32,"drain","无光领主",21,"bolt")
zone("沉星王座",4,.84,.78,1,14,7,"群星守望者",19,"ice","长夜之王",32,"drain")
