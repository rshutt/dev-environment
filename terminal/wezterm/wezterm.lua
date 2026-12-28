local wezterm = require("wezterm")
local config = wezterm.config_builder()

config.color_scheme = "OneDark (base16)"
config.font = wezterm.font_with_fallback({ "LiterationMono Nerd Font", "JetBrains Mono", "Symbols Nerd Font Mono" })
config.font_size = 24
config.enable_tab_bar = false

if wezterm.target_triple:find("windows", 1, true) then
  for _, domain in ipairs(wezterm.default_wsl_domains()) do
    if domain.distribution:match("^FedoraLinux") then
      config.default_domain = domain.name
      break
    end
  end
elseif wezterm.target_triple:find("darwin", 1, true) then
  config.native_macos_fullscreen_mode = true
end

return config
