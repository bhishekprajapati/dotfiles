hl.config({
  layers = {
    allow_new_top_layers_over_existing_fullscreen = true, -- Set to false to make newly mapped top layers render below existing covering fullscreen window
  },
})

hl.layer_rule({
  name = "blur-rofi",
  match = { namespace = "^rofi$" },
  blur = true,
  ignore_alpha = 0.5,
})
