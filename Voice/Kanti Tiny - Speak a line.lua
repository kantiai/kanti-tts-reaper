-- @description Kanti Tiny: offline text to speech
-- @version 1.0.1
-- @author Kanti AI
-- @link
--   Hear the voice https://kantiai.com/?utm_source=reapack&utm_medium=listing
--   Source code https://github.com/kantiai/kanti-tts-reaper
-- @screenshot https://raw.githubusercontent.com/kantiai/kanti-tts-reaper/main/preview.png
-- @about
--   # Kanti Tiny: offline text to speech
--
--   Type a line and it is on your track. A small English voice that speaks offline, 254 KB.
--
--   Good for scratch narration, game dialogue, timing a script before the actor comes, and voice cues.
--
--   - **Kanti Tiny - Speak a line**: type a sentence. The take lands at the edit cursor.
--   - **Kanti Tiny - Voice the notes of selected items**: write lines in item notes, select the items, and every line is spoken at its place.
--
--   You get a 24 kHz mono WAV file in your project folder. No account, no API key and no network request when it speaks. English only.
--
--   Hear it in your browser first: https://kantiai.com/?utm_source=reapack&utm_medium=listing
-- @provides
--   [main] Kanti Tiny - Voice the notes of selected items.lua
--   [nomain] kanti/kanti.lua
--   [nomain darwin-arm64] kanti/bin/darwin-arm64/kanti-tts > kanti/kanti-tts
--   [nomain darwin64] kanti/bin/darwin-x86_64/kanti-tts > kanti/kanti-tts
--   [nomain linux64] kanti/bin/linux-x86_64/kanti-tts > kanti/kanti-tts
--   [nomain linux-aarch64] kanti/bin/linux-aarch64/kanti-tts > kanti/kanti-tts
--   [nomain win64] kanti/bin/windows-x86_64/kanti-tts.exe > kanti/kanti-tts.exe
--   [nomain windows-arm64ec] kanti/bin/windows-x86_64/kanti-tts.exe > kanti/kanti-tts.exe
-- @changelog First release

local here = debug.getinfo(1, "S").source:sub(2):match("(.*[/\\])")
local kanti = dofile(here .. "kanti/kanti.lua")

local ok, line = reaper.GetUserInputs("Kanti Tiny", 1, "Line to speak:,extrawidth=420,separator=|", "Take two, rolling.")
if ok then
  kanti.action("Kanti Tiny: speak a line", function()
    local track = reaper.GetSelectedTrack(0, 0) or kanti.voice_track()
    local pos = reaper.GetCursorPosition()
    local item = kanti.insert(line, track, pos)
    reaper.SetEditCurPos(pos + reaper.GetMediaItemInfo_Value(item, "D_LENGTH"), true, false)
  end)
end
