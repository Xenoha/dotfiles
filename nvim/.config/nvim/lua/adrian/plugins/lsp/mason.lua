return {
	'williamboman/mason.nvim',
	dependencies = {
		'williamboman/mason-lspconfig.nvim',
		'WhoIsSethDaniel/mason-tool-installer.nvim',
	},
	config = function()
		-- import mason
		local mason = require 'mason'

		-- enable mason and configure icons
		mason.setup {
			ui = {
				icons = {
					package_installed = '✓',
					package_pending = '➜',
					package_uninstalled = '✗',
				},
			},
		}

		-- import mason-lspconfig
		local mason_lspconfig = require 'mason-lspconfig'

		mason_lspconfig.setup {
			-- list of servers for mason to install (using mason-lspconfig server names)
			ensure_installed = {
				'html',
				'cssls',
				'tailwindcss',
				'svelte',
				'lua_ls',
				'graphql',
				'emmet_ls',
				'prismals',
				'pyright',
				'biome', -- Add back for TS/JSON files (custom config excludes Vue)
				'ts_ls', -- TypeScript server
				-- Keep 'vue_ls' removed to prevent auto-configuration
			},
			-- DISABLE automatic installation to prevent auto-configuration with defaults
			automatic_installation = false,
			-- mason-lspconfig 2.x auto-enables installed servers via vim.lsp.enable()
			-- (the modern 0.11+ path — no manual vim.lsp.enable list needed). Our
			-- per-server vim.lsp.config(...) customizations in lspconfig.lua merge on
			-- top of nvim-lspconfig's shipped lsp/ defaults. Exclude vue_ls: we drive
			-- Vue through ts_ls + the @vue/typescript-plugin, not the standalone server.
			automatic_enable = {
				exclude = { 'vue_ls' },
			},
		}

		local mason_tool_installer = require 'mason-tool-installer'

		mason_tool_installer.setup {
			ensure_installed = {
				'prettier', -- Formatter
				'stylua', -- Lua formatter
				'biome', -- JS/TS formatter and linter
				'vue-language-server', -- vue language server
			},
			auto_update = true,
			run_on_start = true,
		}
	end,
}
