--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- See https://wiki.hypr.land/Configuring/Basics/Window-Rules/
-- and https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/

-- Example window rules that are useful

hl.window_rule({
	-- Ignore maximize requests from all apps. You'll probably like this.
	name = "suppress-maximize-events",
	match = { class = ".*" },

	suppress_event = "maximize",
})

hl.window_rule({
	-- Fix some dragging issues with XWayland
	name = "fix-xwayland-drags",
	match = {
		class = "^$",
		title = "^$",
		xwayland = true,
		float = true,
		fullscreen = false,
		pin = false,
	},
	no_focus = true,
})

hl.window_rule({
	-- prevent opacity stacking
	match = { class = "zen" },
	opacity = "1.0 override",
})

hl.window_rule({
	name = "spotify-music-workspace",
	match = { class = "Spotify" },
	workspace = "special:music",
})

hl.window_rule({
	name = "discord-workspace",
	match = { class = "vesktop" },
	workspace = "special:discord",
})

hl.window_rule({
	-- prevent opacity stacking
	match = { class = "foot.*" },
	opacity = "1.0 override",
})

hl.window_rule({
	-- prevent opacity stacking
	match = { class = "kitty.*" },
	opacity = "1.0 override",
})

hl.window_rule({
	-- prevent opacity stacking
	match = { class = "helium" },
	opacity = "1.0 override",
})

hl.window_rule({
	match = { class = "com.gabm.satty" },
	opacity = "1.0 override",
	float = true,
	center = true,
})

hl.window_rule({
	match = { fullscreen_state_client = 1 },
	opacity = "1.0 override",
})

hl.window_rule({ match = { float = true, xwayland = false }, center = true })

hl.layer_rule({
	name = "quickshell-blur-rule",
	match = { namespace = "quickshell.*" },
	blur = true,
	xray = false,
	ignore_alpha = 0.5,
})

hl.workspace_rule({
	workspace = "s[true]",
	gaps_out = 50,
	gaps_in = 5,
})
