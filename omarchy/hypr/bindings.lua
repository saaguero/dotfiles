-- Keep only your personal keybinding overrides here. Add new bindings with
-- o.bind or replace defaults with o.rebind.

-- See current bindings and descriptions:
--   omarchy menu keybindings --print

-- To disable every Omarchy default binding, set this in
-- ~/.config/hypr/hyprland.lua before require("default.hypr.omarchy"), then add
-- only the bindings you want below:
--   omarchy_default_bindings = false

-- To disable only the preinstalled app/webapp bindings, set this in the same
-- place in ~/.config/hypr/hyprland.lua:
--   omarchy_preinstalled_bindings = false

-- Add a new binding. xdg-terminal-exec opens the default terminal.
-- o.bind("SUPER + SHIFT + R", "SSH", "xdg-terminal-exec -e ssh your-server")

-- Change an existing binding. o.rebind takes the same arguments as o.bind.
-- This example replaces the default file manager with Flea.
-- o.rebind("SUPER + SHIFT + F", "File manager", { launch = "flea" })

-- Disable a default binding without replacing it.
-- hl.unbind("SUPER + SHIFT + B")

-- Logitech MX Keys examples:
-- o.bind("SUPER + H", nil, "voxtype record toggle")
-- o.bind("SUPER + PERIOD", nil, { panel = "omarchy.emojis" })

-- Jump focus (and the cursor) to a monitor from the keyboard.
o.bind("SUPER + ALT + 1", "Focus main monitor (ASUS)", hl.dsp.focus({ monitor = "HDMI-A-1" }))
o.bind("SUPER + ALT + 2", "Focus vertical monitor (Samsung)", hl.dsp.focus({ monitor = "DP-3" }))

-- ---------------------------------------------------------------------------
-- Santi's layer on top of the Omarchy defaults (2026-12-23).
-- Source: dotfiles/omarchy/hypr/ (installed by dotsync). Edit it there.
-- HYPER is a single Kinesis key that sends all four modifiers, same as on the Mac.
-- ---------------------------------------------------------------------------
local HYPER = "SUPER + CTRL + ALT + SHIFT + "

-- Same trick as the Omarchy universal clipboard binds: send the key with
-- explicit mods so the physically held SUPER does not leak into it.
local function send_key(mods, key)
  return function()
    hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "down" }))
    hl.timer(function()
      hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "up" }))
    end, { timeout = 50, type = "oneshot" })
  end
end

local function window_is_terminal()
  local window = hl.get_active_window()
  for _, tag in ipairs(window and window.tags or {}) do
    if tag:gsub("%*$", "") == "terminal" then
      return true
    end
  end
  return false
end

-- In a terminal the Cmd chord is handed to Ghostty as it is: its cmd+... keybinds
-- (dotfiles/config/ghostty/config) turn it into tmux prefix keys, same as on
-- the Mac. Anywhere else `otherwise` runs.
local function terminal_or(mods, key, otherwise)
  local hand_over = send_key(mods, key)
  return function()
    if window_is_terminal() then
      hand_over()
    else
      otherwise()
    end
  end
end

-- Apps: focus the window if it exists, launch it otherwise.
-- Windows float and overlap (Mac style), so focusing one must also raise it.
local function focus_app(command)
  return command .. "; hyprctl eval 'hl.dispatch(hl.dsp.window.bring_to_top())'"
end
o.bind(HYPER .. "F", "Terminal (Ghostty)", focus_app("omarchy-launch-or-focus ghostty"))
o.bind(HYPER .. "A", "Browser (Vivaldi)", focus_app("omarchy-launch-or-focus vivaldi 'uwsm-app -- vivaldi'"))
o.bind(HYPER .. "E", "Obsidian", focus_app("omarchy-launch-or-focus obsidian"))
o.bind(HYPER .. "Y", "Focus YouTube", focus_app("omarchy-launch-or-focus-webapp YouTube https://www.youtube.com/"))

-- Streaming keys (OBS scenes, chapter marker) live with the streaming setup and
-- are loaded only on a machine that has that repo.
local streaming = os.getenv("HOME") .. "/projects/streaming-setup/desktop/omarchy/hypr/streaming.lua"
local streaming_file = io.open(streaming)
if streaming_file then
  streaming_file:close()
  dofile(streaming)
end

-- Windows, as on the Mac: HYPER + H/J/K/L puts the window on that half of the
-- monitor (again = next monitor that way), HYPER + M maximizes (again = back). Ctrl + Alt +
-- arrows / Enter do the same, for keyboards without the hyper key.
local SNAP = os.getenv("HOME") .. "/.local/bin/win-snap "
o.bind(HYPER .. "M", "Maximize window / put it back", SNAP .. "max")
o.bind(HYPER .. "H", "Window to left half", SNAP .. "left")
o.bind(HYPER .. "L", "Window to right half", SNAP .. "right")
o.bind(HYPER .. "K", "Window to top half", SNAP .. "up")
o.bind(HYPER .. "J", "Window to bottom half", SNAP .. "down")
o.rebind("CTRL + ALT + LEFT", "Window to left half", SNAP .. "left")
o.rebind("CTRL + ALT + RIGHT", "Window to right half", SNAP .. "right")
o.rebind("CTRL + ALT + UP", "Window to top half", SNAP .. "up")
o.rebind("CTRL + ALT + DOWN", "Window to bottom half", SNAP .. "down")
o.rebind("CTRL + ALT + Return", "Maximize window", SNAP .. "max")

-- Cmd + Tab as on the Mac: the window used just before, on whatever workspace it is
-- (Omarchy's Alt + Tab only walks the current workspace, and every app here tends to
-- sit alone on its own). Pressed again within a moment it walks further back.
-- This takes the place of Omarchy's next / previous workspace on these keys.
o.rebind("SUPER + TAB", "Switch to the previous window", SNAP .. "next")
o.rebind("SUPER + SHIFT + TAB", "Switch windows, the other way", SNAP .. "prev")
-- Every open window in a menu: type to filter, Enter to go there.
o.bind(HYPER .. "TAB", "Pick an open window", SNAP .. "pick")

-- Mac text navigation: Cmd + arrows move the caret, never the window focus
-- Shift extends the selection.
o.rebind("SUPER + LEFT", "Caret to line start", send_key("", "Home"))
o.rebind("SUPER + RIGHT", "Caret to line end", send_key("", "End"))
o.rebind("SUPER + UP", "Caret to document start", send_key("CTRL", "Home"))
o.rebind("SUPER + DOWN", "Caret to document end", send_key("CTRL", "End"))
o.rebind("SUPER + SHIFT + LEFT", "Select to line start", send_key("SHIFT", "Home"))
o.rebind("SUPER + SHIFT + RIGHT", "Select to line end", send_key("SHIFT", "End"))
o.rebind("SUPER + SHIFT + UP", "Select to document start (terminal: previous tmux session)",
  terminal_or("SUPER SHIFT", "Up", send_key("CTRL SHIFT", "Home")))
o.rebind("SUPER + SHIFT + DOWN", "Select to document end (terminal: next tmux session)",
  terminal_or("SUPER SHIFT", "Down", send_key("CTRL SHIFT", "End")))

-- Utilities.
o.bind("SUPER + SHIFT + C", "Clipboard manager", { panel = "omarchy.clipboard" })
o.bind("ALT + P", "Open projects folder", "uwsm-app -- folio " .. os.getenv("HOME") .. "/projects")
o.bind("ALT + F", "Open file manager (home)", "uwsm-app -- folio " .. os.getenv("HOME"))
o.bind("ALT + D", "Open downloads folder", "uwsm-app -- folio " .. os.getenv("HOME") .. "/Downloads")
o.bind(HYPER .. "P", "Pick a repo and open a terminal there",
  [[sh -c 'd=$(omarchy-menu-select Repo $(ls ~/projects)) && [ -n "$d" ] && omarchy-launch-terminal --dir="$HOME/projects/$d"']])

-- HYPER + C used to start a screen recording with no audio: too easy to hit.
hl.unbind("SUPER + SHIFT + CTRL + ALT + C")

-- No key cycles a workspace's layout (floating / scrolling / dwindle). Every
-- workspace floats here; one switched to a tiled layout by accident opens new
-- windows under the floating ones, where they cannot be raised. The layout can
-- still be changed with `omarchy-hyprland-workspace-layout-toggle floating`.
-- (SUPER + L is already the Mac-style Cmd+L below.)
hl.unbind("SUPER + ALT + L")
hl.unbind("XF86Display")

-- The bar cycles the layout too: a click on the active workspace's indicator.
-- So every workspace is held on floating, whatever asks for another layout (the
-- bar, a key, a saved state file). Remove this block to get the layouts back.
require("default.hypr.workspace-modes")
if o.workspace_mode ~= o.floating_only_mode then
  local set_mode = o.workspace_mode
  o.floating_only_mode = function(spec)
    if spec and spec.mode and spec.mode ~= "floating" then spec.mode = "floating" end
    if spec and spec.default and spec.default ~= "floating" then spec.default = "floating" end
    return set_mode(spec)
  end
  o.workspace_mode = o.floating_only_mode
end

-- ---------------------------------------------------------------------------
-- Mac-style Cmd + letter (2026-12-23). The Omarchy tiling binds on plain
-- SUPER + letter kept firing by accident, so those letters now do what they do
-- on the Mac: the app receives Ctrl + letter (new tab, close tab, find, ...).
-- In a terminal they reach Ghostty as Cmd + letter (tmux shortcuts).
-- ---------------------------------------------------------------------------
for _, key in ipairs({ "T", "W", "F", "L", "S", "O", "N", "R", "Z", "P" }) do
  o.rebind("SUPER + " .. key, "Mac-style Cmd+" .. key .. " (Ctrl+" .. key .. " in apps, tmux in terminals)",
    terminal_or("SUPER", key, send_key("CTRL", key)))
end
o.rebind("SUPER + SHIFT + T", "Reopen closed tab (terminal: tmux window picker)",
  terminal_or("SUPER SHIFT", "T", send_key("CTRL SHIFT", "T")))
o.rebind("SUPER + SHIFT + Z", "Redo", terminal_or("SUPER SHIFT", "Z", send_key("CTRL SHIFT", "Z")))

-- Four Omarchy launchers that sat on Mac chords (new terminal, file manager,
-- editor, Omawrite) are replaced everywhere: tmux shortcut in a terminal, the
-- Mac meaning (Ctrl + the same key) in apps. Files are on ALT + F / P / D.
o.rebind("SUPER + RETURN", "Cmd+Enter (terminal: zoom tmux pane)",
  terminal_or("SUPER", "Return", send_key("CTRL", "Return")))
o.rebind("SUPER + SHIFT + F", "Cmd+Shift+F (terminal: search scrollback)",
  terminal_or("SUPER SHIFT", "F", send_key("CTRL SHIFT", "F")))
o.rebind("SUPER + SHIFT + N", "Cmd+Shift+N (terminal: new named tmux session)",
  terminal_or("SUPER SHIFT", "N", send_key("CTRL SHIFT", "N")))
o.rebind("SUPER + SHIFT + W", "Cmd+Shift+W (terminal: kill tmux session)",
  terminal_or("SUPER SHIFT", "W", send_key("CTRL SHIFT", "W")))

-- Cmd + 1..9: tmux window N in a terminal, tab N anywhere else (the app receives
-- Ctrl + N), as on the Mac. They no longer switch workspaces: only workspace 1 of
-- each monitor is used, and landing on another one by accident was confusing.
for n = 1, 9 do
  o.rebind("SUPER + code:" .. tostring(n + 9), "Tab " .. n .. " (terminal: tmux window " .. n .. ")",
    terminal_or("SUPER", tostring(n), send_key("CTRL", tostring(n))))
end

-- Terminal-style Ctrl editing keys in every text box, same set as the Karabiner
-- rule "Ctrl Key Text Editing Mappings" on the Mac. Terminals and Obsidian keep
-- the real key (the bind re-sends it untouched).
local function key_state(mods, key, state)
  hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = state }))
end

-- Sends a list of { mods, key } chords one after another. The steps are 2 ms
-- apart so a select-then-delete pair lands inside one frame and the selection
-- is never drawn.
local function send_chords(chords)
  local at = 1
  for _, chord in ipairs(chords) do
    local down, up = at, at + 2
    hl.timer(function() key_state(chord[1], chord[2], "down") end, { timeout = down, type = "oneshot" })
    hl.timer(function() key_state(chord[1], chord[2], "up") end, { timeout = up, type = "oneshot" })
    at = at + 4
  end
end

local function window_keeps_ctrl_keys()
  if window_is_terminal() then
    return true
  end
  local window = hl.get_active_window()
  return window ~= nil and window.class == "obsidian"
end

local function edit_key(key, chords)
  return function()
    if window_keeps_ctrl_keys() then
      send_chords({ { "CTRL", key } })
    else
      send_chords(chords)
    end
  end
end

-- The selection is removed with Delete, never BackSpace: the bind can be held
-- with the physical BackSpace down, and a second press of a held key is lost.
local TO_LINE_START = { { "SHIFT", "Home" }, { "", "Delete" } }
local TO_LINE_END = { { "SHIFT", "End" }, { "", "Delete" } }

o.rebind("CTRL + A", "Caret to line start", edit_key("A", { { "", "Home" } }))
o.rebind("CTRL + E", "Caret to line end", edit_key("E", { { "", "End" } }))
o.rebind("CTRL + D", "Delete forward", edit_key("D", { { "", "Delete" } }))
o.rebind("CTRL + W", "Delete word back", edit_key("W", { { "CTRL", "BackSpace" } }))
o.rebind("CTRL + K", "Delete to line end", edit_key("K", TO_LINE_END))
o.rebind("CTRL + U", "Delete to line start", edit_key("U", TO_LINE_START))

-- Cmd + Backspace = Ctrl + U (delete to line start), as on the Mac.
o.rebind("SUPER + BackSpace", "Delete to line start", function()
  if window_is_terminal() then
    send_chords({ { "CTRL", "U" } })
  else
    send_chords(TO_LINE_START)
  end
end)

-- Tiling actions that lost their plain SUPER key (SUPER + Q still closes a window).
hl.unbind("SUPER + J")
hl.unbind("SUPER + M")
-- Float / split / layout toggles have no key for now (Santi uses HYPER + T/S/R
-- for other things on the Mac); they are still in the Omarchy menu.

-- Cmd + Shift + [ / ]: previous / next tab. Ctrl + PageUp/PageDown is what
-- Vivaldi/Chromium use on Linux. In a terminal: previous / next tmux window.
o.rebind("SUPER + SHIFT + bracketleft", "Previous tab", terminal_or("SUPER SHIFT", "bracketleft", send_key("CTRL", "Prior")))
o.rebind("SUPER + SHIFT + bracketright", "Next tab", terminal_or("SUPER SHIFT", "bracketright", send_key("CTRL", "Next")))
