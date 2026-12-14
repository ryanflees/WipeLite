-- One More Wipe : Lite
-- Author: Lulucat
-- NGA ID: ryanflees
-- Copyright (c) 2026 Lulucat
-- https://github.com/ryanflees/WipeLite
-- SPDX-License-Identifier: MIT

local addon,W=...
local UI={}
W.ui=UI
W.title="One More Wipe : Lite"
local path="Interface\\AddOns\\"..addon.."\\Media\\Interface.tga"
local regions={
    logo={48,79,672,222}, knight={339,117,95,95},
    fill={0,386,126,126}, rim={128,386,126,126},
    check={256,386,64,64}, circle={324,386,64,64},
    dot={392,386,4,4}, square={400,386,4,4},
    consecrate={800,16,192,192},
    rainFall={800,224,96,64}, rainHit={904,224,96,64},
}
local white={1,1,1}
local gold={1,.79,.39}

function UI.place(obj,x,y,w,h)
    obj:SetPoint("TOPLEFT",x,-y)
    obj:SetSize(w,h)
    return obj
end

-- The two portraits have different widths. Share the title's top centre in
-- screen fractions, keeping any edge correction local to the current frame.
local defaultHeight
function UI.fitWindow(window)
    local width,height=UIParent:GetWidth(),UIParent:GetHeight()
    if width<=28 or height<=28 then return end
    -- Keep title controls at the same scale while the raid is folded.
    local scale=math.min(1,(width-28)/window.fullWidth,(height-28)/window.fullHeight)
    window:SetScale(scale)
    local pos=WipeLiteDB.settings.windowPosition
    local x,y=width/2,(height+math.min(defaultHeight,height-28))/2
    if type(pos)=="table" and type(pos.x)=="number" and type(pos.y)=="number"
        and pos.x>=0 and pos.x<=1 and pos.y>=0 and pos.y<=1 then
        x,y=width*pos.x,height*pos.y
    end
    local half=window.fullWidth*scale/2
    x=math.max(half,math.min(width-half,x))
    y=math.max(window:GetHeight()*scale,math.min(height,y))
    window:ClearAllPoints()
    window:SetPoint("TOP",UIParent,"BOTTOMLEFT",x/scale,y/scale)
end

local function saveWindowPosition(window)
    window:StopMovingOrSizing()
    -- Don't let WoW restore two independent positions from layout-local.txt.
    window:SetUserPlaced(false)
    local right,top=window:GetRight(),window:GetTop()
    if not right or not top then return end
    local scale=window:GetScale()
    WipeLiteDB.settings.windowPosition={
        x=(right-window:GetWidth()/2)*scale/UIParent:GetWidth(),
        y=math.min(1,top*scale/UIParent:GetHeight()),
    }
    UI.fitWindow(window)
end

-- The native frame owns the portrait, title bar, borders and close button.
-- A shorter inset is safe when the first row leaves room for the portrait.
function UI.window(name,w,h,top)
    top=top or 50
    local window=CreateFrame("Frame",name,UIParent,"PortraitFrameTemplate")
    window.fullWidth,window.fullHeight=w+10,h+top+6
    defaultHeight=defaultHeight or window.fullHeight
    window:SetSize(window.fullWidth,window.fullHeight)
    window:SetFrameStrata("DIALOG")
    window:SetClampedToScreen(true)
    window:SetTitle(W.title)
    window:SetPortraitToAsset("Interface\\Icons\\INV_Misc_Map_01")
    window:EnableMouse(true)
    window:SetMovable(true)
    window:SetUserPlaced(false)
    window:RegisterForDrag("LeftButton")
    window:SetScript("OnDragStart",window.StartMoving)
    window:SetScript("OnDragStop",saveWindowPosition)
    window:HookScript("OnShow",UI.fitWindow)
    window:HookScript("OnEvent",UI.fitWindow)
    window:RegisterEvent("UI_SCALE_CHANGED")
    window:RegisterEvent("DISPLAY_SIZE_CHANGED")
    tinsert(UISpecialFrames,name)
    UI.fitWindow(window)
    return window,UI.place(CreateFrame("Frame",nil,window,"InsetFrameTemplate"),5,top,w,h)
end

local function region(parent,x,y,w,h,u,v,sw,sh,layer,order,smooth)
    local obj=UI.place(parent:CreateTexture(nil,layer,nil,order or 0),x,y,w,h)
    obj:SetTexture(path,nil,nil,smooth and "LINEAR" or "NEAREST")
    obj:SetTexCoord(u/1024,(u+sw)/1024,v/512,(v+sh)/512)
    return obj
end

function UI.setRegion(pic,name)
    local r=regions[name]
    pic:SetTexCoord(r[1]/1024,(r[1]+r[3])/1024,r[2]/512,(r[2]+r[4])/512)
end

function UI.image(parent,name,x,y,w,h,color,layer,order,alpha)
    local r=regions[name]
    local t=region(parent,x,y,w,h,r[1],r[2],r[3],r[4],layer or "ARTWORK",order,
        name=="logo" or name=="knight" or name=="circle" or name=="check")
    t:SetVertexColor(unpack(color or white))
    if alpha then t:SetAlpha(alpha) end
    return t
end

-- Crop at the battlefield edges without moving the effect off its caster.
function UI.groundImage(pic,name,x,y,w,h,boundsW,boundsH)
    local r=regions[name]
    local left,top=math.max(0,x),math.max(0,y)
    local right,bottom=math.min(boundsW,x+w),math.min(boundsH,y+h)
    UI.place(pic,left,top,right-left,bottom-top)
    pic:SetTexCoord((r[1]+(left-x)*r[3]/w)/1024,(r[1]+(right-x)*r[3]/w)/1024,
        (r[2]+(top-y)*r[4]/h)/512,(r[2]+(bottom-y)*r[4]/h)/512)
end

-- Preserve the ten-pixel sprite borders specified by SPUM Free's import settings.
local function tint(self,r,g,b,a)
    for _,tex in ipairs(self) do
        tex:SetVertexColor(r,g,b)
        tex:SetAlpha(a or 1)
    end
end

function UI.panel(parent,name,x,y,w,h,c,layer,order,corner)
    local r=regions[name]
    local edge=corner or 5
    local src={0,10,116,126}
    local xs,ys={0,edge,w-edge,w},{0,edge,h-edge,h}
    local pieces={SetColorTexture=tint}
    for i=1,3 do
        for j=1,3 do
            if name~="rim" or i~=2 or j~=2 then
                pieces[#pieces+1]=region(parent,x+xs[i],y+ys[j],xs[i+1]-xs[i],ys[j+1]-ys[j],
                    r[1]+src[i],r[2]+src[j],src[i+1]-src[i],src[j+1]-src[j],layer,order)
            end
        end
    end
    pieces:SetColorTexture(unpack(c))
    return pieces
end

function UI.text(parent,x,y,w,h,value,color,font,align)
    local t=UI.place(parent:CreateFontString(nil,"OVERLAY",font or "GameFontNormal"),x,y,w,h)
    t:SetJustifyH(align or "CENTER")
    t:SetTextColor(unpack(color))
    W.bindText(t,value)
    return t
end

function UI.button(parent,x,y,w,h,title,fn,style)
    local b=UI.place(CreateFrame("Button",nil,parent),x,y,w,h)
    local primary=style=="primary"
    local rim=primary and gold or {.29,.37,.47}
    local body=primary and {.94,.62,.17} or {.12,.18,.25}
    local inset=style and 2 or 1
    b.rim=UI.panel(b,"fill",0,0,w,h,rim,"BACKGROUND",0,6)
    b.body=UI.panel(b,"fill",inset,inset,w-2*inset,h-2*inset,body,"BORDER",0,5)
    if style then
        UI.image(b,"square",4,2,w-8,2,white,"BORDER",1,primary and .34 or .11)
        UI.image(b,"square",4,h-5,w-8,3,{.15,.07,.02},"BORDER",1,.25)
    end
    b.label=UI.text(b,0,0,w,h,title,primary and {.15,.09,.04} or white,style and "GameFontNormalLarge")
    local glow=UI.panel(b,"fill",1,1,w-2,h-2,white,"HIGHLIGHT",0,6)
    glow:SetColorTexture(1,1,1,.12)
    if style then
        b:SetScript("OnMouseDown",function() b.label:SetPoint("TOPLEFT",0,-1) end)
        b:SetScript("OnMouseUp",function() b.label:SetPoint("TOPLEFT",0,0) end)
    end
    b:SetScript("OnClick",fn)
    return b
end
