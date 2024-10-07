function colorMyPencils (color)
	color = color or "catppuccin"
	vim.cmd.colorscheme(color)
end

colorMyPencils()
