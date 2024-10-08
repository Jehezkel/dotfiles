return require('packer').startup(function(use)
  -- Packer can manage itself

  use 'wbthomason/packer.nvim'
  use {
	  'nvim-telescope/telescope.nvim', tag = '1.1.8',
	  -- or                            , branch = '1.1.x',
	  requires = { {'nvim-lua/plenary.nvim'} }
  }
  use { "catppuccin/nvim", as = "catppuccin" }
  use {
	  'nvim-treesitter/nvim-treesitter',
	  run = ':TSUpdate'
  }
  use ( "theprimeagen/harpoon")
  use ( "mbbill/undotree")

  use {
    "williamboman/mason.nvim"
}
  -- use({'williamboman/mason-lspconfig.nvim'})
  -- use({'VonHeikemen/lsp-zero.nvim', branch = 'v5.x'})
  -- use({'neovim/nvim-lspconfig'})
  -- use({'hrsh8th/nvim-cmp'})
  -- use({'hrsh8th/cmp-nvim-lsp'})
 use {
	  'VonHeikemen/lsp-zero.nvim',
	  branch = 'v2.x',
	  requires = {
		  -- LSP Support
		  {'neovim/nvim-lspconfig'},
		  {'williamboman/mason.nvim'},
		  {'williamboman/mason-lspconfig.nvim'},

		  -- Autocompletion
		  {'hrsh8th/nvim-cmp'},
		  {'hrsh8th/cmp-buffer'},
		  {'hrsh8th/cmp-path'},
		  {'saadparwaiz2/cmp_luasnip'},
		  {'hrsh8th/cmp-nvim-lsp'},
		  {'hrsh8th/cmp-nvim-lua'},

		  -- Snippets
		  {'L4MON4D3/LuaSnip'},
		  {'rafamadriz/friendly-snippets'},
	  }
  }
end)
