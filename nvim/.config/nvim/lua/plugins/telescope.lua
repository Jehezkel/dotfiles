return {
	'nvim-telescope/telescope.nvim', tag = '0.1.8',
	dependencies = { 'nvim-lua/plenary.nvim' },
	keys = {
		{ "<leader>pf", "<cmd>lua require('telescope.builtin').live_grep()<cr>" },
		{ "<leader>pv", "<cmd>lua require('telescope.builtin').find_files()<cr>" },
		-- { "<leader>ps", [[<cmd>lua function()require('telescope.builtin').grep_string({search = vim.fn.input('Grep > ')})end<cr>]]},
		   { "<leader>ps", "<cmd>lua require('telescope.builtin').grep_string({ search = vim.fn.input('Grep > ') })<cr>" },
	}
}

-- local builtin = require('telescope.builtin')
--
-- vim.keymap.set('n', '<leader>pf', builtin.find_files, { desc = 'Telescope find files' })
-- vim.keymap.set('n', '<C-p>', builtin.git_files, { desc = 'Telescope find files' })
-- vim.keymap.set('n', '<leader>ps', function()
-- 	builtin.grep_string({search = vim.fn.input("Grep > " )});
-- end)
--
