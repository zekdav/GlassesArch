if hl.plugin.hyprglass then
	local hg = hl.plugin.hyprglass
	hg.config({
		layers = {
			enabled = true,
		},
	})

	hg.layer("swaync")
	hg.layer("rofi")
	hg.layer("wofi")
	hg.layer("hl.plugin.scrolloverview")
end
