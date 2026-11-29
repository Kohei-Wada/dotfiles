-- imv-like keys, plus vim-style big moves (ctrl-u/d, w/b)
local v = swayimg.viewer
local STEP = 50

local function pan(dx, dy)
  local pos = v.get_position()
  v.set_abs_position(pos.x + dx, pos.y + dy)
end

local function big(axis)
  local size = swayimg.get_window_size()
  return math.floor((axis == "x" and size.width or size.height) / 2)
end

local function zoom(factor)
  v.set_abs_scale(v.scale * factor)
end

v.on_key("q", function() swayimg.exit() end)

v.on_key({ "Left", "bracketleft", "less", "Shift-less", "Shift-comma" }, function() v.open("prev") end)
v.on_key({ "Right", "bracketright", "greater", "Shift-greater", "Shift-period" }, function() v.open("next") end)
v.on_key("g", function() v.open("first") end)
v.on_key("Shift-g", function() v.open("last") end)

v.on_key("h", function() pan(STEP, 0) end)
v.on_key("l", function() pan(-STEP, 0) end)
v.on_key("j", function() pan(0, -STEP) end)
v.on_key("k", function() pan(0, STEP) end)

v.on_key("Ctrl-d", function() pan(0, -big("y")) end)
v.on_key("Ctrl-u", function() pan(0, big("y")) end)
v.on_key("w", function() pan(-big("x"), 0) end)
v.on_key("b", function() pan(big("x"), 0) end)

v.drag_button = "MouseLeft"

-- wheel zooms around the pointer (~8% per notch); Ctrl+wheel pans, Shift+wheel pans sideways
v.on_scroll(function(kmods, horizontal, vertical)
  horizontal, vertical = horizontal or 0, vertical or 0
  if kmods == "Ctrl" then
    pan(math.floor(-horizontal * STEP), math.floor(-vertical * STEP))
  elseif kmods == "Shift" then
    pan(math.floor(-(vertical + horizontal) * STEP), 0)
  elseif vertical ~= 0 then
    local m = swayimg.get_mouse_pos()
    v.set_abs_scale(v.scale * 1.08 ^ -vertical, m.x, m.y)
  end
end)

v.on_key({ "i", "Up", "plus", "equal" }, function() zoom(1.05) end)
v.on_key({ "o", "Down", "minus" }, function() zoom(1 / 1.05) end)
v.on_key("a", function() zoom(2) end)
v.on_key({ "0", "r" }, function() v.reset() end)

-- v: append the image-pixel point under the mouse to ~/.cache/swayimg/marks.jsonl for Claude
local MARKS = os.getenv("HOME") .. "/.cache/swayimg/marks.jsonl"

v.on_key("v", function()
  local m = swayimg.get_mouse_pos()
  local pos = v.get_position()
  local img = v.get_image()
  local x = math.floor((m.x - pos.x) / v.scale)
  local y = math.floor((m.y - pos.y) / v.scale)
  os.execute("mkdir -p " .. os.getenv("HOME") .. "/.cache/swayimg")
  local f = io.open(MARKS, "a")
  f:write(string.format('{"time":%d,"path":%q,"x":%d,"y":%d}\n', os.time(), img.path, x, y))
  f:close()
  os.execute(string.format("notify-send -a swayimg -t 1500 'mark' '%d, %d' &", x, y))
end)
