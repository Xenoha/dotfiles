return {
  "folke/snacks.nvim",
  priority = 1000,
  lazy = false,
  ---@type snacks.Config
  opts = {
    -- Core modules
    bigfile = { enabled = true },
    quickfile = { enabled = true },

    -- UI
    dashboard = {
      enabled = true,
      preset = {
        header = [[
  ███╗   ██╗███████╗ ██████╗ ██╗   ██╗██╗███╗   ███╗
  ████╗  ██║██╔════╝██╔═══██╗██║   ██║██║████╗ ████║
  ██╔██╗ ██║█████╗  ██║   ██║██║   ██║██║██╔████╔██║
  ██║╚██╗██║██╔══╝  ██║   ██║╚██╗ ██╔╝██║██║╚██╔╝██║
  ██║ ╚████║███████╗╚██████╔╝ ╚████╔╝ ██║██║ ╚═╝ ██║
  ╚═╝  ╚═══╝╚══════╝ ╚═════╝   ╚═══╝  ╚═╝╚═╝     ╚═╝]],
        keys = {
          { icon = " ", key = "e", desc = "New File", action = ":ene" },
          { icon = " ", key = "f", desc = "Find File", action = ":lua Snacks.picker.files()" },
          { icon = " ", key = "g", desc = "Find Text", action = ":lua Snacks.picker.grep()" },
          { icon = " ", key = "r", desc = "Recent Files", action = ":lua Snacks.picker.recent()" },
          { icon = "󰁯 ", key = "s", desc = "Restore Session", action = ":SessionRestore" },
          { icon = " ", key = "q", desc = "Quit", action = ":qa" },
        },
      },
      sections = {
        { section = "header" },
        { section = "keys", gap = 1, padding = 1 },
        { section = "startup" },
      },
    },
    indent = {
      enabled = true,
      char = "┊",
      animate = { enabled = false },
    },
    input = { enabled = true },
    notifier = {
      enabled = true,
      timeout = 3000,
    },
    scope = { enabled = true },
    scroll = { enabled = true },
    statuscolumn = { enabled = true },
    words = { enabled = true },
    dim = { enabled = true },
    zen = { enabled = true },

    -- Picker (replaces Telescope)
    picker = {
      enabled = true,
      sources = {
        files = { hidden = true },
      },
      win = {
        input = {
          keys = {
            ["<C-k>"] = { "list_up", mode = { "i", "n" } },
            ["<C-j>"] = { "list_down", mode = { "i", "n" } },
            ["<C-q>"] = { "qflist", mode = { "i", "n" } },
          },
        },
      },
    },
    explorer = { enabled = true },

    -- Git
    lazygit = { enabled = true },
    git = { enabled = true },
    gitbrowse = { enabled = true },

    -- Terminal
    terminal = { enabled = true },

    -- Utilities
    bufdelete = { enabled = true },
    rename = { enabled = true },
    scratch = { enabled = true },
    toggle = { enabled = true },
    debug = { enabled = true },
    profiler = { enabled = true },
  },
  keys = {
    -- Picker
    { "<leader>ff", function() Snacks.picker.files() end, desc = "Find files" },
    { "<leader>fr", function() Snacks.picker.recent() end, desc = "Recent files" },
    { "<leader>fs", function() Snacks.picker.grep() end, desc = "Grep (find string)" },
    { "<leader>fc", function() Snacks.picker.grep_word() end, desc = "Find word under cursor" },
    { "<leader>fb", function() Snacks.picker.buffers() end, desc = "Find buffers" },
    { "<leader>fh", function() Snacks.picker.help() end, desc = "Help pages" },
    { "<leader>fk", function() Snacks.picker.keymaps() end, desc = "Keymaps" },
    { "<leader>ft", "<cmd>TodoTelescope<cr>", desc = "Find Todos" },
    { "<leader>f/", function() Snacks.picker.grep_buffers() end, desc = "Grep open buffers" },
    { "<leader>fp", function() Snacks.picker.lazy() end, desc = "Search plugins" },
    { "<leader>fm", function() Snacks.picker.marks() end, desc = "Marks" },
    { "<leader>fj", function() Snacks.picker.jumps() end, desc = "Jumps" },
    { "<leader>fu", function() Snacks.picker.undo() end, desc = "Undo history" },
    { "<leader>f:", function() Snacks.picker.command_history() end, desc = "Command history" },
    { "<leader>fR", function() Snacks.picker.resume() end, desc = "Resume last picker" },
    { "<leader>ts", function() Snacks.picker.lsp_symbols() end, desc = "LSP workspace symbols" },

    -- Explorer
    { "<leader>fe", function() Snacks.explorer() end, desc = "File explorer" },

    -- Git
    { "<leader>lg", function() Snacks.lazygit() end, desc = "Open LazyGit" },
    { "<leader>gl", function() Snacks.picker.git_log() end, desc = "Git log" },
    { "<leader>gs", function() Snacks.picker.git_status() end, desc = "Git status" },
    { "<leader>gb", function() Snacks.git.blame_line() end, desc = "Git blame line" },
    { "<leader>gB", function() Snacks.gitbrowse() end, desc = "Open in browser" },

    -- Notifier
    { "<leader>nn", function() Snacks.notifier.show_history() end, desc = "Notification history" },
    { "<leader>nd", function() Snacks.notifier.hide() end, desc = "Dismiss notifications" },

    -- Terminal
    { "<leader>tt", function() Snacks.terminal() end, desc = "Toggle terminal", mode = { "n", "t" } },

    -- Scratch
    { "<leader>.", function() Snacks.scratch() end, desc = "Toggle scratch buffer" },
    { "<leader>S", function() Snacks.scratch.select() end, desc = "Select scratch buffer" },

    -- Bufdelete
    { "<leader>bd", function() Snacks.bufdelete() end, desc = "Delete buffer" },
    { "<leader>bD", function() Snacks.bufdelete.all() end, desc = "Delete all buffers" },

    -- Zen / Dim
    { "<leader>z", function() Snacks.zen() end, desc = "Zen mode" },
    { "<leader>Z", function() Snacks.dim() end, desc = "Dim (focus scope)" },

    -- Words (LSP references navigation)
    { "]]", function() Snacks.words.jump(1, true) end, desc = "Next reference", mode = { "n", "t" } },
    { "[[", function() Snacks.words.jump(-1, true) end, desc = "Prev reference", mode = { "n", "t" } },

    -- Debug
    { "<leader>dps", function() Snacks.debug.stats() end, desc = "Debug stats" },
  },
}
