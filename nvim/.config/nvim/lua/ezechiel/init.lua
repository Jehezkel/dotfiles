require("ezechiel.lazy")
require("ezechiel.remap")
vim.o.termguicolors = true
local autocmd = vim.api.nvim_create_autocmd
autocmd('LspAttach', {
	desc = "Lsp actions",
	callback = function(e)
		local opts = { buffer = e.buf }
		vim.keymap.set("n", "K", function() vim.lsp.buf.hover() end, opts)
		--jumps
		vim.keymap.set("n", "gd", function() vim.lsp.buf.definition() end, opts)
		vim.keymap.set("n", "gi", function() vim.lsp.buf.implementation() end, opts)
		vim.keymap.set("n", "ge", function() vim.diagnostic.goto_next() end, opts)
		vim.keymap.set("n", "gE", function() vim.diagnostic.goto_prev() end, opts)
		vim.keymap.set("n", "gr", function() vim.lsp.buf.references() end, opts)
		--2 must haves
		vim.keymap.set("n", "<leader>rn", function() vim.lsp.buf.rename() end, opts)
		vim.keymap.set("n", "<leader>ca", function() vim.lsp.buf.code_action() end, opts)
		vim.keymap.set("n", "<leader>f", function() vim.lsp.buf.format({async=true}) end, opts)
		--possibly never used
		vim.keymap.set("n", "<leader>vws", function() vim.lsp.buf.workspace_symbol() end, opts)
		vim.keymap.set("n", "<leader>vd", function() vim.diagnostic.open_float() end, opts)
		vim.keymap.set("i", "<C-h>", function() vim.lsp.buf.signature_help() end, opts)
	end
})

vim.g.netrw_browse_split = 0
vim.g.netrw_banner = 0
vim.g.netrw_winsize = 25

local function create_new_file()
  local current_dir = vim.fn.expand('%:p:h')  -- Get the directory of the current file
  local new_file_name = vim.fn.input("New file name: ", current_dir .. "/", "file")  -- Prompt for new file name
  if new_file_name ~= "" then
    vim.cmd("edit " .. new_file_name)  -- Open the new file
  else
    print("No file name provided.")
  end
end
vim.keymap.set("n","<leader>nf", create_new_file)
