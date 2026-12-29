-- Extra autostart processes.
-- o.launch_on_start("my-service")

-- macOS-style auto-hide for the top bar (see desktop/bin/bar-autohide).
o.exec_on_start(os.getenv("HOME") .. "/.local/bin/bar-autohide")

-- Sticky notification while any program holds a camera open (see omarchy/bin/camera-watch).
o.exec_on_start(os.getenv("HOME") .. "/.local/bin/camera-watch")
