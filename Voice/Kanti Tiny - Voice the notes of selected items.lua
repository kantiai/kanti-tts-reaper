-- @noindex

local here = debug.getinfo(1, "S").source:sub(2):match("(.*[/\\])")
local kanti = dofile(here .. "kanti/kanti.lua")

local lines = {}
for i = 0, reaper.CountSelectedMediaItems(0) - 1 do
  local item = reaper.GetSelectedMediaItem(0, i)
  local _, note = reaper.GetSetMediaItemInfo_String(item, "P_NOTES", "", false)
  if note:match("%S") then
    lines[#lines + 1] = { text = note, pos = reaper.GetMediaItemInfo_Value(item, "D_POSITION") }
  end
end

if #lines == 0 then
  reaper.ShowMessageBox("Write a line in the notes of an item, select the item, and run this again.\n\n"
    .. "An empty item works too: Insert > Empty item, then double-click it.", "Kanti Tiny", 0)
else
  kanti.action("Kanti Tiny: voice item notes", function()
    local track = kanti.voice_track()
    for _, l in ipairs(lines) do kanti.insert(l.text, track, l.pos) end
  end)
end
