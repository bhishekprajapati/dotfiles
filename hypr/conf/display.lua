hl.monitor({
  output = "",
  mode = "highrr",
  position = "auto",
  scale = "auto",
})

-- ThinkPad 14" 1920x1200 panel: auto picks 1.5, which is too large.
hl.monitor({
  output = "desc:Lenovo Group Limited 0x9156",
  mode = "highrr",
  position = "auto",
  scale = 1.25,
})
