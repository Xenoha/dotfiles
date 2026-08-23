return {
  "kosayoda/nvim-lightbulb",
  -- Removed FixCursorHold.nvim dependency as it's no longer needed in modern Neovim
  event = { "BufReadPost", "BufNewFile" },
  opts = {
    -- Show the lightbulb when code actions are available
    enabled = true,
    -- Show the lightbulb only in normal mode
    autocmd = { enabled = true },
    -- Don't show the lightbulb for specific filetypes
    ignore = {
      clients = {},
      filetypes = {},
    },
    -- Configure the appearance of the lightbulb sign
    sign = {
      enabled = true,
      priority = 10,
    },
    -- Don't show the lightbulb in virtual text
    virtual_text = {
      enabled = false,
      text = "💡",
      hl_mode = "replace",
    },
    -- Don't show the lightbulb in the status line
    status_text = {
      enabled = false,
      text = "💡",
      text_unavailable = ""
    },
    -- Don't show the lightbulb as a floating window
    float = {
      enabled = false,
      text = "💡",
      win_opts = {},
    },
  },
}
