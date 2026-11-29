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

v.on_key({ "Left", "bracketleft" }, function() v.open("prev") end)
v.on_key({ "Right", "bracketright" }, function() v.open("next") end)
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

v.on_key({ "i", "Up", "plus", "equal" }, function() zoom(1.05) end)
v.on_key({ "o", "Down", "minus" }, function() zoom(1 / 1.05) end)
v.on_key("a", function() v.set_fix_scale("real") end)
v.on_key({ "0", "r" }, function() v.reset() end)
