
local memoryView=getMemoryViewForm()
if not memoryView then return end

local hexView=memoryView.HexadecimalView
if not hexView then return end

local m=hexView.PopupMenu
-- The inline EZ GAME viewer has no legacy hex-view popup.
-- Leave this legacy action unregistered until a compatible menu is available.
if not m then return end
local mi=createMenuItem(m)
mi.Caption="Copy as text to clipboard"
mi.ImageIndex=15
mi.Shortcut="Ctrl+Alt+C"
mi.OnClick=function(sender)
  if hexView.HasSelection then
    local l=hexView.SelectionStop-hexView.SelectionStart+1
    local bytes=readBytes(hexView.SelectionStart, l,true)

    local s
    if (l>1) and (bytes[2]==0) then --widestring (todo: better detection, especially for those non-english languages)
      s=byteTableToWideString(bytes)
    else
      s=byteTableToString(bytes)
    end

    writeToClipboard(s)
  end
end



m.items.insert(memoryView.Cut1.MenuIndex,mi)