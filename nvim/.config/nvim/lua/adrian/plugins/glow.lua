return {
  "ellisonleao/glow.nvim",
  cmd = "Glow",
  ft = { "markdown" },
  config = function()
    require("glow").setup({
      -- Style options
      style = "dark",
      width = 120,
      
      -- Window options
      border = "rounded",
      pager = false,
      
      -- Behavior
      width_ratio = 0.7,  -- width of the Glow window compared to nvim window
      height_ratio = 0.8,
    })
    
    -- Set up keymaps
    vim.keymap.set("n", "<leader>md", "<cmd>Glow<CR>", { desc = "Preview markdown with Glow" })
  end,
}
