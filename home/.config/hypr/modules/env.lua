-- Session identity
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")

-- Cursor. The theme is installed in Phase 5; until then the default cursor is used.
-- Check the exact name later with: ls /usr/share/icons | grep -i catppuccin
hl.env("XCURSOR_THEME", "catppuccin-mocha-dark-cursors")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-- Toolkits: ask Qt and GTK to use Wayland, fall back to X11 when needed.
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")              -- theme chosen in Phase 5
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "1")
hl.env("GDK_BACKEND", "wayland,x11,*")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")       -- Discord, VS Code, etc. use Wayland

-- NVIDIA (RTX 4050). These two come from the Hyprland wiki.
hl.env("LIBVA_DRIVER_NAME", "nvidia")                -- video acceleration via libva-nvidia-driver
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")        -- GLX apps (XWayland) use the NVIDIA driver

-- Optional, only if Electron apps flicker with hardware video decode:
-- hl.env("NVD_BACKEND", "direct")

-- OPTION A (battery saver, advanced): render the desktop on the AMD iGPU and use
-- the NVIDIA GPU only on demand. Uncomment AFTER reading section 2.7, and put the
-- iGPU first. The paths below are an example; yours may be swapped.
-- hl.env("AQ_DRM_DEVICES", "/dev/dri/card1:/dev/dri/card0")
