-- One More Wipe : Lite
-- Author: Lulucat
-- NGA ID: ryanflees
-- Copyright (c) 2026 Lulucat
-- https://github.com/ryanflees/WipeLite
-- SPDX-License-Identifier: MIT

local addon, W = ...
local data = W.spum
local sheet = "Interface\\AddOns\\"..addon.."\\Media\\SpumParts.tga"
local floor, min, max = math.floor, math.min, math.max
local ul,ur,ll,lr = UPPER_LEFT_VERTEX,UPPER_RIGHT_VERTEX,LOWER_LEFT_VERTEX,LOWER_RIGHT_VERTEX

-- Equipment and pivot coordinates come directly from Unity SpriteRenderers.
local looks=data.looks
for _,parts in ipairs(looks) do
    for i,part in ipairs(parts) do
        local s=data.sprites[part[2]]
        local ppu=s[7]
        parts[i]={slot=part[1],sprite=s,r=part[3],g=part[4],b=part[5],
                  w=s[3]/ppu,h=s[4]/ppu,px=s[5]/ppu,py=s[6]/ppu}
    end
end
function W.newRig(parent,scale)
    local rig=CreateFrame("Frame",nil,parent)
    rig:SetSize(64,64)
    rig.pixels=scale
    rig.layers={}
    return rig
end

local function dress(rig,look,face)
    for i,p in ipairs(look) do
        local t=rig.layers[i]
        if not t then
            t=rig:CreateTexture(nil,"ARTWORK",nil,floor((i-1)/2)-7)
            t:SetTexture(sheet,nil,nil,"NEAREST")
            if t.SetSnapToPixelGrid then t:SetSnapToPixelGrid(false) end
            if t.SetTexelSnappingBias then t:SetTexelSnappingBias(0) end
            t:SetSize(64,64)
            t:SetPoint("TOPLEFT")
            rig.layers[i]=t
        end
        local s=p.sprite
        local l,r=s[1]/256,(s[1]+s[3])/256
        if face==1 then l,r=r,l end
        t:SetTexCoord(l,r,s[2]/256,(s[2]+s[4])/256)
        t:SetVertexColor(p.r,p.g,p.b)
        t:Show()
    end
    for i=#look+1,#rig.layers do rig.layers[i]:Hide() end
    rig.look,rig.face=look,face
end

-- The SPUM prefab faces left. Mirror both the origin and axes about the
-- character root, reversing UVs to keep the vertex winding unchanged.
local function transform(t,p,m,face,scale)
    local k=p.slot
    local a,b,c,d=m[k+2],m[k+3],m[k+4],m[k+5]
    local dx=(face==1 and p.w or 0)-p.px
    local x=32-face*scale*(m[k]+a*dx-c*p.py)
    local y=-57+scale*(m[k+1]+b*dx-d*p.py)
    local wx,wy=scale*p.w*a,-face*scale*p.w*b
    local hx,hy=-face*scale*p.h*c,scale*p.h*d
    if ul and t.SetVertexOffset then
        t:SetVertexOffset(ll,x,y+64)
        t:SetVertexOffset(lr,x+wx-64,y+wy+64)
        t:SetVertexOffset(ul,x+hx,y+hy)
        t:SetVertexOffset(ur,x+wx+hx-64,y+wy+hy)
    else
        -- Older UI builds can only rotate a rectangle about its center.
        local w,h=math.sqrt(wx*wx+wy*wy),math.sqrt(hx*hx+hy*hy)
        t:SetSize(w,h)
        t:SetPoint("TOPLEFT",x+(wx+hx-w)/2,y+(wy+hy+h)/2)
        t:SetRotation(math.atan2(wy,wx))
    end
end

function W.pose(rig,id,face,action,time)
    local look=looks[id]
    local clip=data.clips[action]
    local index=floor(max(0,time)*clip.fps)
    if action=="idle" or action=="run" or action=="stun" then
        index=index%(#clip-1)
    else index=min(index,#clip-1) end
    local pose=clip[index+1]
    if rig.look~=look or rig.face~=face then
        dress(rig,look,face)
    elseif rig.pose==pose then return end
    rig.pose=pose
    for i,p in ipairs(look) do
        transform(rig.layers[i],p,pose,face,rig.pixels)
    end
    if rig.shadow then
        rig.shadow:SetSize(46*pose[1],11*pose[1])
        rig.shadow:SetPoint("TOPLEFT",32-23*pose[1],-56+5.5*pose[1])
    end
end

function W.animate(rig,u,t,idle)
    local action,time="idle",idle+u.id*0.083
    local elapsed=(t-u.attack)*W.step
    if u.death then
        action,time="death",(t-u.death)*W.step
    elseif t-u.moved<u.s.move then
        action,time="run",t*W.step
    elseif u.motion then
        local name=u.motion
        -- Keep the sandbox's scheduled release while displaying a grounded cast.
        if u.id==2 and name=="skillMagic" then name="attackMagic" end
        local clip=data.clips[name]
        if elapsed<(#clip-1)/clip.fps then action,time=name,elapsed end
    end
    W.pose(rig,u.id,u.face,action,time)
end
