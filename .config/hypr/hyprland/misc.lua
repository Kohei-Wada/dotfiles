hl.config {
  misc = {
    force_default_wallpaper = 0,
    disable_hyprland_logo = false,
    mouse_move_enables_dpms = true,
    key_press_enables_dpms = true,
  },
}

hl.config {
  render = {
    -- Chrome fullscreen triggered an HDR switch and a modeset blackout on eDP-1
    cm_auto_hdr = 0,
  },
}

-- imv blocks in eglSwapBuffers waiting for frame callbacks on hidden workspaces, then misses ANR pings
hl.window_rule {
  name = "imv-render-unfocused",
  match = { class = "^imv$" },
  render_unfocused = true,
}
