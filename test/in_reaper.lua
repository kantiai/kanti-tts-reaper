-- Runs inside the real REAPER as Scripts/__startup.lua. The CI job sets KANTI_REPO and KANTI_RESULT.
local repo, result = os.getenv("KANTI_REPO"), os.getenv("KANTI_RESULT")
local index = os.getenv("KANTI_INDEX") -- set: install through ReaPack first
local log = {}
local function say(s) log[#log + 1] = s end
local function finish(status)
  local f = io.open(result, "w")
  f:write(table.concat(log, "\n"), "\n", status, "\n")
  f:close()
end

local function lines(path)
  local t = {}
  for l in io.lines(path) do
    local s = l:gsub("\r", "")
    if s ~= "" then t[#t + 1] = s end
  end
  return t
end

local function checksum(path)
  local f = assert(io.open(path, "rb"))
  local pcm = f:read("a"):sub(45)
  f:close()
  local h = 2166136261
  for i = 1, #pcm do h = ((h ~ pcm:byte(i)) * 16777619) & 0xFFFFFFFF end
  return #pcm // 2, h
end

local function run(folder)
  local project = os.getenv("KANTI_PROJECT")
  if project and project ~= "" then reaper.Main_SaveProjectEx(0, project, 0) end
  local kanti = dofile(folder .. "kanti/kanti.lua")
  local want = lines(repo .. "/test/expected.txt")
  local tmp = result .. ".wav"
  for i, text in ipairs(lines(repo .. "/test/sentences.txt")) do
    os.remove(tmp)
    local n, h = checksum(kanti.wav(text, tmp))
    assert(string.format("%d %d %d", i, n, h) == want[i], "sentence " .. i .. " is different")
  end
  say("50 of 50 sentences match, sample for sample")

  -- Action 1, with the answer of the input window filled in.
  local ask = reaper.GetUserInputs
  reaper.GetUserInputs = function(_, _, _, default) return true, default end
  dofile(folder .. "Kanti Tiny - Speak a line.lua")
  reaper.GetUserInputs = ask
  assert(reaper.CountTracks(0) == 1 and reaper.CountMediaItems(0) == 1, "speak a line made no item")
  assert(reaper.GetCursorPosition() > 1, "the cursor did not move to the end of the line")

  -- Action 2: two notes on one track become two takes at the same places.
  reaper.InsertTrackAtIndex(1, true)
  reaper.SelectAllMediaItems(0, false)
  for i, note in ipairs({ "The door is open. \"Go\", she said.", "It's behind you!" }) do
    local item = reaper.AddMediaItemToTrack(reaper.GetTrack(0, 1))
    reaper.SetMediaItemInfo_Value(item, "D_POSITION", i * 4)
    reaper.SetMediaItemInfo_Value(item, "D_LENGTH", 3)
    reaper.GetSetMediaItemInfo_String(item, "P_NOTES", note, true)
    reaper.SetMediaItemSelected(item, true)
  end
  dofile(folder .. "Kanti Tiny - Voice the notes of selected items.lua")
  local track = reaper.GetTrack(0, 0)
  assert(reaper.CountTracks(0) == 2 and reaper.CountTrackMediaItems(track) == 3, "notes: wrong number of items")
  for i = 0, 2 do
    local item = reaper.GetTrackMediaItem(track, i)
    local source = reaper.GetMediaItemTake_Source(reaper.GetActiveTake(item))
    assert(reaper.GetMediaSourceSampleRate(source) == 24000)
    say(string.format("item at %.1f s, %.2f s long", reaper.GetMediaItemInfo_Value(item, "D_POSITION"), reaper.GetMediaItemInfo_Value(item, "D_LENGTH")))
  end
  assert(reaper.GetMediaItemInfo_Value(reaper.GetTrackMediaItem(track, 2), "D_POSITION") == 8)
  reaper.Undo_DoUndo2(0)
  assert(reaper.CountTrackMediaItems(track) == 1, "one undo did not take the notes back")
  reaper.Undo_DoRedo2(0)
  reaper.Main_OnCommand(40295, 0) -- zoom to the project
  local file = reaper.GetMediaSourceFileName(reaper.GetMediaItemTake_Source(reaper.GetActiveTake(reaper.GetTrackMediaItem(track, 0))))
  say("file: " .. file)
  assert(not project or file:find("Jürgen", 1, true), "the file is not in the project folder")
  say("REAPER " .. reaper.GetAppVersion())
end

local started, folder = os.time(), repo .. "/Voice/"
if index and index ~= "" then
  folder = reaper.GetResourcePath() .. "/Scripts/Kanti AI/Voice/"
  local ok, why = reaper.ReaPack_AddSetRepository("Kanti AI", index, true, 1)
  if not ok then say("ReaPack: " .. tostring(why)) return finish("FAIL") end
  reaper.ReaPack_ProcessQueue(true)
end
local function wait()
  local f = io.open(folder .. "kanti/kanti-tts", "rb") or io.open(folder .. "kanti/bin/linux-x86_64/kanti-tts", "rb")
  if not f then
    if os.time() - started > 90 then say("ReaPack did not install the package") return finish("FAIL") end
    return reaper.defer(wait)
  end
  f:close()
  if index and index ~= "" then say("installed by ReaPack from " .. index) end
  local ok, why = xpcall(run, debug.traceback, folder)
  if not ok then say(tostring(why)) end
  finish(ok and "PASS" or "FAIL")
end
wait()
