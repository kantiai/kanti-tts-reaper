-- @noindex
-- Kanti Tiny for REAPER: text in, a WAV item on a track out.

local M = { sample_rate = 24000, seed = 0x5EED1234 }
local windows = package.config:sub(1, 1) == "\\"
local here = debug.getinfo(1, "S").source:sub(2):match("(.*[/\\])")

local function exists(path)
  local f = io.open(path, "rb")
  if f then f:close() end
  return f ~= nil
end

-- ReaPack puts the program for this computer beside this file. From a copy of the repository it is in bin/.
local function find_program()
  local own = os.getenv("KANTI_BIN")
  if own and own ~= "" then return own end
  local exe = windows and "kanti-tts.exe" or "kanti-tts"
  if exists(here .. exe) then return here .. exe end
  local system = reaper and reaper.GetOS() or ""
  local folder = windows and "windows-x86_64"
    or system:find("arm64") and "darwin-arm64"
    or system:find("OSX") and "darwin-x86_64"
    or system:find("macOS") and "darwin-arm64"
    or "linux-x86_64"
  return here .. "bin/" .. folder .. "/" .. exe
end

local function quote(s)
  if windows then return '"' .. s:gsub('(\\*)"', '%1%1\\"'):gsub("(\\+)$", "%1%1") .. '"' end
  return "'" .. s:gsub("'", "'\\''") .. "'"
end

-- Writes TEXT as a 24 kHz mono WAV file.
function M.wav(text, path)
  text = (text or ""):gsub("%s+", " "):match("^%s*(.-)%s*$")
  if text == "" then error("There is no text to speak.", 0) end
  local program = find_program()
  if not exists(program) then error("The voice is missing: " .. program .. "\nInstall the package again in ReaPack.", 0) end
  local command = quote(program) .. " " .. quote(text) .. " " .. quote(path) .. string.format(" --seed 0x%X", M.seed)
  if windows then
    reaper.ExecProcess(command, 60000)
  else
    -- Downloaded files are not programs until they are marked as one.
    os.execute("chmod +x " .. quote(program) .. " && " .. command)
  end
  if not exists(path) then error("The voice could not write " .. path, 0) end
  return path
end

local function new_file(text)
  local dir = reaper.GetProjectPath() .. (windows and "\\" or "/")
  reaper.RecursiveCreateDirectory(dir, 0)
  local name = text:lower():gsub("[^a-z0-9]+", "-"):sub(1, 32):gsub("^%-+", ""):gsub("%-+$", "")
  local n = 1
  while exists(dir .. string.format("kanti-%s-%02d.wav", name, n)) do n = n + 1 end
  return dir .. string.format("kanti-%s-%02d.wav", name, n)
end

-- The first track named "Kanti Tiny", or a new one at the end.
function M.voice_track()
  local count = reaper.CountTracks(0)
  for i = 0, count - 1 do
    local track = reaper.GetTrack(0, i)
    local _, name = reaper.GetSetMediaTrackInfo_String(track, "P_NAME", "", false)
    if name == "Kanti Tiny" then return track end
  end
  reaper.InsertTrackAtIndex(count, true)
  local track = reaper.GetTrack(0, count)
  reaper.GetSetMediaTrackInfo_String(track, "P_NAME", "Kanti Tiny", true)
  return track
end

-- Speaks TEXT into a new item on TRACK at POSITION seconds.
function M.insert(text, track, position)
  local source = reaper.PCM_Source_CreateFromFile(M.wav(text, new_file(text)))
  local item = reaper.AddMediaItemToTrack(track)
  local take = reaper.AddTakeToMediaItem(item)
  reaper.SetMediaItemTake_Source(take, source)
  reaper.GetSetMediaItemTakeInfo_String(take, "P_NAME", text:gsub("%s+", " "), true)
  reaper.SetMediaItemInfo_Value(item, "D_POSITION", position)
  reaper.SetMediaItemInfo_Value(item, "D_LENGTH", (reaper.GetMediaSourceLength(source)))
  return item
end

-- Runs WORK as one undo step and shows a problem in a window.
function M.action(name, work)
  reaper.Undo_BeginBlock()
  local ok, problem = pcall(work)
  reaper.Undo_EndBlock(name, -1)
  reaper.Main_OnCommand(40047, 0) -- build missing peaks
  reaper.UpdateArrange()
  if not ok then reaper.ShowMessageBox(tostring(problem), "Kanti Tiny", 0) end
  return ok, problem
end

return M
