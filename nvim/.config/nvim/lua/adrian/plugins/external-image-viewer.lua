return {
  "nvim-lua/plenary.nvim",
  config = function()
    -- Create an autocommand to open image files with external viewer
    vim.api.nvim_create_autocmd({"BufEnter", "BufWinEnter"}, {
      pattern = {"*.png", "*.jpg", "*.jpeg", "*.gif", "*.webp"},
      callback = function(ev)
        -- Close the buffer with the binary content
        vim.api.nvim_command('bdelete')
        
        -- Get the file path
        local file_path = ev.match
        
        -- Determine the OS and use appropriate command
        local os_name = vim.loop.os_uname().sysname
        local cmd
        
        if os_name == "Linux" then
          -- For Linux, try xdg-open first
          cmd = string.format("silent !xdg-open '%s' &", file_path)
        elseif os_name == "Darwin" then
          -- For macOS
          cmd = string.format("silent !open '%s' &", file_path)
        elseif os_name:find("Windows") then
          -- For Windows
          cmd = string.format("silent !start '%s'", file_path)
        else
          -- Fallback
          print("Unsupported OS for image viewing")
          return
        end
        
        -- Execute the command
        vim.api.nvim_command(cmd)
        
        -- Show a message
        vim.api.nvim_echo({{string.format("Opening %s with external viewer", file_path), "Normal"}}, false, {})
      end,
      desc = "Open image files with external viewer"
    })
    
    -- Create a command to view the current markdown file's images
    vim.api.nvim_create_user_command("ViewMarkdownImages", function()
      -- Get the current buffer content
      local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
      local image_paths = {}
      local current_dir = vim.fn.expand("%:p:h")
      
      -- Find all image references in markdown
      for _, line in ipairs(lines) do
        -- Match markdown image syntax ![alt](path)
        for path in line:gmatch("!%[.-%]%((.-)%)") do
          -- Handle relative paths
          if not path:match("^[/~]") and not path:match("^%a+://") then
            path = current_dir .. "/" .. path
          end
          
          -- Normalize the path
          path = vim.fn.fnamemodify(path, ":p")
          
          -- Add to the list if the file exists
          if vim.fn.filereadable(path) == 1 then
            table.insert(image_paths, path)
          end
        end
      end
      
      -- If no images found
      if #image_paths == 0 then
        vim.api.nvim_echo({{"No images found in this markdown file", "WarningMsg"}}, false, {})
        return
      end
      
      -- Create a temporary file with HTML to display all images
      local temp_file = vim.fn.tempname() .. ".html"
      local file = io.open(temp_file, "w")
      
      if file then
        file:write("<html><body style='background-color: #2d2d2d; color: #ddd;'>")
        file:write("<h1>Images in " .. vim.fn.expand("%:t") .. "</h1>")
        
        for _, path in ipairs(image_paths) do
          local filename = vim.fn.fnamemodify(path, ":t")
          file:write("<div style='margin: 20px 0;'>")
          file:write("<h3>" .. filename .. "</h3>")
          file:write("<img src='file://" .. path .. "' style='max-width: 100%; border: 1px solid #555;'>")
          file:write("</div>")
        end
        
        file:write("</body></html>")
        file:close()
        
        -- Open the HTML file with the default browser
        local os_name = vim.loop.os_uname().sysname
        local cmd
        
        if os_name == "Linux" then
          cmd = string.format("silent !xdg-open '%s' &", temp_file)
        elseif os_name == "Darwin" then
          cmd = string.format("silent !open '%s' &", temp_file)
        elseif os_name:find("Windows") then
          cmd = string.format("silent !start '%s'", temp_file)
        else
          print("Unsupported OS for image viewing")
          return
        end
        
        vim.api.nvim_command(cmd)
      else
        vim.api.nvim_echo({{"Failed to create temporary file", "ErrorMsg"}}, false, {})
      end
    end, {})
    
    -- Add a keymap for viewing markdown images
    vim.keymap.set("n", "<leader>im", "<cmd>ViewMarkdownImages<CR>", { desc = "View images in markdown" })
  end,
}
