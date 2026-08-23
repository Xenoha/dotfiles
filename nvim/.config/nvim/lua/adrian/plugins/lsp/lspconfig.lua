return {
	'neovim/nvim-lspconfig',
	event = { 'BufReadPre', 'BufNewFile' },
	dependencies = {
		'williamboman/mason.nvim',
		'williamboman/mason-lspconfig.nvim',
		'saghen/blink.cmp',
		{ 'antosha417/nvim-lsp-file-operations', config = true },
		{
			'folke/lazydev.nvim',
			ft = 'lua',
			opts = {
				library = {
					-- Load luvit types when the `vim.uv` word is found
					{ path = '${3rd}/luv/library', words = { 'vim%.uv' } },
				},
			},
		},
	},
	config = function()
		-- import blink.cmp for capabilities
		local blink_cmp = require 'blink.cmp'
		-- import lspconfig util for root_dir functions
		local util = require 'lspconfig.util'

		local keymap = vim.keymap -- for conciseness

		vim.api.nvim_create_autocmd('LspAttach', {
			group = vim.api.nvim_create_augroup('UserLspConfig', {}),
			callback = function(ev)
				-- Buffer local mappings.
				-- See `:help vim.lsp.*` for documentation on any of the below functions
				local opts = { buffer = ev.buf, silent = true }

				-- set keybinds
				opts.desc = 'Show LSP references'
				keymap.set('n', 'gR', '<cmd>Telescope lsp_references<CR>', opts) -- show definition, references

				opts.desc = 'Go to declaration'
				keymap.set('n', 'gD', vim.lsp.buf.declaration, opts) -- go to declaration

				opts.desc = 'Show LSP definitions'
				keymap.set('n', 'gd', '<cmd>Telescope lsp_definitions<CR>', opts) -- show lsp definitions

				opts.desc = 'Show LSP implementations'
				keymap.set('n', 'gi', '<cmd>Telescope lsp_implementations<CR>', opts) -- show lsp implementations

				opts.desc = 'Show LSP type definitions'
				keymap.set('n', 'gt', '<cmd>Telescope lsp_type_definitions<CR>', opts) -- show lsp type definitions

				opts.desc = 'See available code actions'
				keymap.set({ 'n', 'v' }, '<leader>ca', vim.lsp.buf.code_action, opts) -- see available code actions, in visual mode will apply to selection

				opts.desc = 'Smart rename'
				keymap.set('n', '<leader>rn', vim.lsp.buf.rename, opts) -- smart rename

				opts.desc = 'Show buffer diagnostics'
				keymap.set('n', '<leader>D', '<cmd>Telescope diagnostics bufnr=0<CR>', opts) -- show  diagnostics for file

				opts.desc = 'Show line diagnostics'
				keymap.set('n', '<leader>d', vim.diagnostic.open_float, opts) -- show diagnostics for line

				opts.desc = 'Go to previous diagnostic'
				keymap.set('n', '[d', function() vim.diagnostic.jump({ count = -1 }) end, opts) -- jump to previous diagnostic in buffer

				opts.desc = 'Go to next diagnostic'
				keymap.set('n', ']d', function() vim.diagnostic.jump({ count = 1 }) end, opts) -- jump to next diagnostic in buffer

				opts.desc = 'Show documentation for what is under cursor'
				keymap.set('n', 'K', vim.lsp.buf.hover, opts) -- show documentation for what is under cursor

				opts.desc = 'Restart LSP'
				keymap.set('n', '<leader>rs', ':LspRestart<CR>', opts) -- mapping to restart lsp if necessary
			end,
		})

		-- used to enable autocompletion (assign to every lsp server config)
		local capabilities = blink_cmp.get_lsp_capabilities()

		-- Set consistent offset encoding to prevent conflicts
		capabilities.offsetEncoding = { 'utf-16' }

		-- Configure diagnostic signs using the modern approach
		vim.diagnostic.config {
			signs = {
				text = {
					[vim.diagnostic.severity.ERROR] = ' ',
					[vim.diagnostic.severity.WARN] = ' ',
					[vim.diagnostic.severity.HINT] = '󰠠 ',
					[vim.diagnostic.severity.INFO] = ' ',
				},
			},
		}

		vim.lsp.config('ts_ls', {
			capabilities = capabilities,
			init_options = {
				plugins = {
					{
						name = '@vue/typescript-plugin',
						location = vim.fn.stdpath 'data' .. '/mason/packages/vue-language-server/node_modules/@vue/language-server/node_modules/@vue/typescript-plugin',
						languages = { 'vue' },
					},
				},
			},
			filetypes = { 'javascript', 'javascriptreact', 'typescript', 'typescriptreact', 'vue' },
			settings = {
				typescript = {
					tsserver = {
						useSyntaxServer = false,
					},
					inlayHints = {
						enabled = true,
						exclude = { 'vue' },
						includeInlayParameterNameHints = 'all',
						includeInlayParameterNameHintsWhenArgumentMatchesName = true,
						includeInlayFunctionParameterTypeHints = true,
						includeInlayVariableTypeHints = true,
						includeInlayVariableTypeHintsWhenTypeMatchesName = true,
						includeInlayPropertyDeclarationTypeHints = true,
						includeInlayFunctionLikeReturnTypeHints = true,
						includeInlayEnumMemberValueHints = true,
					},
				},
			},
		})

		--vim.lsp.config('vtsls', {
		--	filetypes = { 'vue' },
		--})

		--vim.lsp.config('vue_ls', {
		--	init_options = {
		--		vue = {
		--			hybridMode = false,
		--		},
		--	},
		--	settings = {
		--		typescript = {
		--			inlayHints = {
		--				enabled = true,
		--				exclude = { 'vue' },
		--				enumMemberValues = {
		--					enabled = true,
		--				},
		--				functionLikeReturnTypes = {
		--					enabled = true,
		--				},
		--				propertyDeclarationTypes = {
		--					enabled = true,
		--				},
		--				parameterTypes = {
		--					enabled = true,
		--					suppressWhenArgumentMatchesName = true,
		--				},
		--				variableTypes = {
		--					enabled = true,
		--				},
		--			},
		--		},
		--	},
		--})

		-- Explicitly disable vue_ls to prevent conflicts with ts_ls + Vue plugin
		vim.lsp.config('vue_ls', {
			enabled = false,
			autostart = false,
			filetypes = {}, -- Remove all filetypes
		})

		vim.lsp.config('biome', {
			capabilities = capabilities,
			filetypes = { 'astro', 'css', 'graphql', 'html', 'javascript', 'javascriptreact', 'json', 'jsonc', 'svelte', 'typescript', 'typescriptreact', 'vue' },
			workspace_required = true,
			root_dir = function(bufnr, on_dir)
				local fname = vim.api.nvim_buf_get_name(bufnr)
				local root_files = { 'biome.json', 'biome.jsonc' }
				root_files = util.insert_package_json(root_files, 'biome', fname)
				local root_dir = vim.fs.dirname(vim.fs.find(root_files, { path = fname, upward = true })[1])
				on_dir(root_dir)
			end,
		})

		vim.lsp.config('svelte', {
			capabilities = capabilities,
			on_attach = function(client)
				vim.api.nvim_create_autocmd('BufWritePost', {
					pattern = { '*.js', '*.ts' },
					callback = function(ctx)
						-- Here use ctx.match instead of ctx.file
						client.notify('$/onDidChangeTsOrJsFile', { uri = ctx.match })
					end,
				})
			end,
		})

		vim.lsp.config('graphql', {
			capabilities = capabilities,
			filetypes = { 'graphql', 'gql', 'svelte', 'typescriptreact', 'javascriptreact' },
		})

		vim.lsp.config('emmet_ls', {
			capabilities = capabilities,
			filetypes = { 'html', 'typescriptreact', 'javascriptreact', 'css', 'sass', 'scss', 'less', 'svelte', 'vue' },
		})

		vim.lsp.config('lua_ls', {
			capabilities = capabilities,
			settings = {
				Lua = {
					-- make the language server recognize "vim" global
					diagnostics = {
						globals = { 'vim' },
					},
					completion = {
						callSnippet = 'Replace',
					},
				},
			},
		})

		vim.lsp.enable { 'lua_ls', 'graphql', 'emmet_ls', 'svelte', 'ts_ls', 'biome' }
	end,
}
