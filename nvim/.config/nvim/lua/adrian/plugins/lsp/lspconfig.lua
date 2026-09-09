return {
	-- LSP configuration using native vim.lsp (Neovim 0.11+/0.12).
	-- We drive config with vim.lsp.config/vim.lsp.enable, but STILL depend on
	-- nvim-lspconfig: on modern Neovim it is no longer a framework — it just ships
	-- the `lsp/<server>.lua` data files (default `cmd` + `root_markers`) that
	-- `vim.lsp.config` merges with. Without it, our configs have no `cmd`/root and
	-- servers never start (nothing attaches → no hover, biome LSP unavailable).
	-- NOTE: keyed on nvim-lspconfig (NOT mason.nvim) so this spec doesn't merge
	-- with mason.lua's mason.nvim spec and drop this file's config().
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

		local keymap = vim.keymap -- for conciseness

		vim.api.nvim_create_autocmd('LspAttach', {
			group = vim.api.nvim_create_augroup('UserLspConfig', {}),
			callback = function(ev)
				-- Buffer local mappings.
				local opts = { buffer = ev.buf, silent = true }

				opts.desc = 'Show LSP references'
				keymap.set('n', 'gR', function() Snacks.picker.lsp_references() end, opts)

				opts.desc = 'Go to declaration'
				keymap.set('n', 'gD', vim.lsp.buf.declaration, opts)

				opts.desc = 'Show LSP definitions'
				keymap.set('n', 'gd', function() Snacks.picker.lsp_definitions() end, opts)

				opts.desc = 'Show LSP implementations'
				keymap.set('n', 'gi', function() Snacks.picker.lsp_implementations() end, opts)

				opts.desc = 'Show LSP type definitions'
				keymap.set('n', 'gt', function() Snacks.picker.lsp_type_definitions() end, opts)

				opts.desc = 'See available code actions'
				keymap.set({ 'n', 'v' }, '<leader>ca', vim.lsp.buf.code_action, opts)

				opts.desc = 'Smart rename'
				keymap.set('n', '<leader>rn', vim.lsp.buf.rename, opts)

				opts.desc = 'Show buffer diagnostics'
				keymap.set('n', '<leader>D', function() Snacks.picker.diagnostics_buffer() end, opts)

				opts.desc = 'Show line diagnostics'
				keymap.set('n', '<leader>d', vim.diagnostic.open_float, opts)

				opts.desc = 'Go to previous diagnostic'
				keymap.set('n', '[d', function() vim.diagnostic.jump({ count = -1 }) end, opts)

				opts.desc = 'Go to next diagnostic'
				keymap.set('n', ']d', function() vim.diagnostic.jump({ count = 1 }) end, opts)

				opts.desc = 'Show documentation for what is under cursor'
				keymap.set('n', 'K', vim.lsp.buf.hover, opts)

				opts.desc = 'Restart LSP'
				keymap.set('n', '<leader>rs', ':LspRestart<CR>', opts)
			end,
		})

		-- used to enable autocompletion (assign to every lsp server config)
		local capabilities = blink_cmp.get_lsp_capabilities()

		-- Set consistent offset encoding to prevent conflicts
		capabilities.offsetEncoding = { 'utf-16' }

		-- Configure diagnostic signs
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

		-- Helper: find root directory by matching file patterns
		local function find_root(bufnr, root_files)
			local fname = vim.api.nvim_buf_get_name(bufnr)
			local root = vim.fs.dirname(vim.fs.find(root_files, { path = fname, upward = true })[1])
			return root
		end

		-----------------------------------------------------------
		-- Server configurations
		-----------------------------------------------------------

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

		-- Explicitly disable vue_ls to prevent conflicts with ts_ls + Vue plugin
		vim.lsp.config('vue_ls', {
			enabled = false,
			autostart = false,
			filetypes = {},
		})

		vim.lsp.config('biome', {
			capabilities = capabilities,
			filetypes = { 'astro', 'css', 'graphql', 'html', 'javascript', 'javascriptreact', 'json', 'jsonc', 'svelte', 'typescript', 'typescriptreact', 'vue' },
			workspace_required = true,
			root_dir = function(bufnr, on_dir)
				local root = find_root(bufnr, { 'biome.json', 'biome.jsonc' })
				on_dir(root)
			end,
		})

		vim.lsp.config('svelte', {
			capabilities = capabilities,
			on_attach = function(client)
				vim.api.nvim_create_autocmd('BufWritePost', {
					pattern = { '*.js', '*.ts' },
					callback = function(ctx)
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
					diagnostics = {
						globals = { 'vim' },
					},
					completion = {
						callSnippet = 'Replace',
					},
				},
			},
		})

		-- Previously orphaned servers (installed by Mason but never configured)
		vim.lsp.config('html', {
			capabilities = capabilities,
			filetypes = { 'html', 'templ' },
		})

		vim.lsp.config('cssls', {
			capabilities = capabilities,
			filetypes = { 'css', 'scss', 'less' },
		})

		vim.lsp.config('tailwindcss', {
			capabilities = capabilities,
			filetypes = { 'html', 'css', 'scss', 'javascript', 'javascriptreact', 'typescript', 'typescriptreact', 'svelte', 'vue' },
		})

		vim.lsp.config('prismals', {
			capabilities = capabilities,
			filetypes = { 'prisma' },
		})

		vim.lsp.config('pyright', {
			capabilities = capabilities,
			filetypes = { 'python' },
		})

		-- Server ENABLING is handled by mason-lspconfig's `automatic_enable` (2.x,
		-- modern 0.11+ path). We only DEFINE/customize configs here via
		-- vim.lsp.config(...); those merge on top of nvim-lspconfig's shipped lsp/
		-- defaults (cmd + root_markers) and are then enabled by mason-lspconfig.
	end,
}
