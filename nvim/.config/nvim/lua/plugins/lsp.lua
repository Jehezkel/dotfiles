return {
	"neovim/nvim-lspconfig",
	dependencies = {
		"williamboman/mason.nvim",
		"williamboman/mason-lspconfig.nvim",
		"hrsh7th/cmp-nvim-lsp",
		"hrsh7th/cmp-buffer",
		"hrsh7th/cmp-path",
		"hrsh7th/cmp-cmdline",
		"hrsh7th/nvim-cmp",
		"L3MON4D3/LuaSnip",
		"saadparwaiz1/cmp_luasnip",
		"j-hui/fidget.nvim",
	},

	config = function()
		local cmp = require('cmp')
		local cmp_lsp = require("cmp_nvim_lsp")
		local capabilities = vim.tbl_deep_extend(
			"force",
			{},
			vim.lsp.protocol.make_client_capabilities(),
			cmp_lsp.default_capabilities())

		require("fidget").setup({})
		require("mason").setup()
		require("mason-lspconfig").setup({
			ensure_installed = {
				"lua_ls",
				"gopls",
				"angularls",
			},
			handlers = {
				function(server_name) -- default handler (optional)
					require("lspconfig")[server_name].setup {
						capabilities = capabilities
					}
				end,

				zls = function()
					local lspconfig = require("lspconfig")
					lspconfig.zls.setup({
						root_dir = lspconfig.util.root_pattern(".git", "build.zig", "zls.json"),
						settings = {
							zls = {
								enable_inlay_hints = true,
								enable_snippets = true,
								warn_style = true,
							},
						},
					})
					vim.g.zig_fmt_parse_errors = 0
					vim.g.zig_fmt_autosave = 0
				end,
				["lua_ls"] = function()
					local lspconfig = require("lspconfig")
					lspconfig.lua_ls.setup {
						capabilities = capabilities,
						settings = {
							Lua = {
								runtime = { version = "Lua 5.1" },
								diagnostics = {
									globals = { "bit", "vim", "it", "describe", "before_each", "after_each" },
								}
							}
						}
					}
				end,
				-- ["angularls"] = function()
				-- 	local lspconfig = require("lspconfig")
				-- 	local project_library_path = "/Users/ezechiel/.nvm/versions/node/v20.13.1/lib"
				-- 	local cmd = { "ngserver", "--stdio", "--tsProbeLocations", project_library_path,
				-- 		"--ngProbeLocations", project_library_path }
				--
				--
				-- 	lspconfig.angularls.setup {
				-- 		filetypes = { "typescript", "html", "typescriptreact", "htmlangular" },
				-- 		cmd = cmd,
				-- 		capabilities = capabilities,
				-- 		root_dir = lspconfig.util.root_pattern("angular.json", ".git"), -- Define Angular project root
				-- 		on_new_config = function(new_config, new_root_dir)
				-- 			new_config.cmd = cmd
				-- 		end,
				-- 		on_attach = function(client, bufnr)
				-- 			-- Optional: Custom key mappings for Angular projects
				-- 			local bufopts = { noremap = true, silent = true, buffer = bufnr }
				-- 			vim.keymap.set("n", "<leader>o",
				-- 				":Telescope lsp_document_symbols<CR>", bufopts)
				-- 		end,
				-- 		settings = {
				-- 			angular = {
				-- 				-- Example: Add any Angular-specific settings here
				-- 				provideInlayHints = true,
				-- 			},
				-- 		},
				-- 	}
				-- end,
			}
		})

		local cmp_select = { behavior = cmp.SelectBehavior.Select }

		cmp.setup({
			snippet = {
				expand = function(args)
					require('luasnip').lsp_expand(args.body) -- For `luasnip` users.
				end,
			},
			mapping = cmp.mapping.preset.insert({
				['<C-k>'] = cmp.mapping.select_prev_item(cmp_select),
				['<C-j>'] = cmp.mapping.select_next_item(cmp_select),
				['<Tab>'] = cmp.mapping.confirm({ select = true }),
				["<C-Space>"] = cmp.mapping.complete(),
			}),
			sources = cmp.config.sources({
				{ name = 'nvim_lsp' },
				{ name = 'luasnip' }, -- For luasnip users.
			}, {
				{ name = 'buffer' },
			})
		})

		vim.diagnostic.config({
			-- update_in_insert = true,
			float = {
				focusable = false,
				style = "minimal",
				border = "rounded",
				source = "always",
				header = "",
				prefix = "",
			},
		})
	end
}
