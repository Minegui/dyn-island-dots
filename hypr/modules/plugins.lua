if hl.plugin.hyprglass then
	local hg = hl.plugin.hyprglass

	hg.config({
		default_theme = "light",
		default_preset = "glass",
		tint_color = 0x1d202122,

		xray = true,

		brightness = 0.9,
		dark = { brightness = 0.82 },
		light = { adaptive_boost = 0.5 },
	})

	hg.preset("glass", {
		inherits = "glass",
		blur_strength = 1.5,
		tint_color = 0x1d202144,
		contrast = 2.4,
		brightness = 0.9,
		edge_thickness = 0.10,
	})

	hg.preset("clear", {
		glass_opacity = 0.8,
		blur_strength = 1.5,
		dark = { brightness = 0.7 },
		light = { brightness = 1.2 },
	})

	hg.preset("contrasted", {
		inherits = "high_contrast",
		contrast = 1.2,
		adaptive_dim = 1.5,
		dark = { tint_color = 0x02142aa9 },
	})
end
