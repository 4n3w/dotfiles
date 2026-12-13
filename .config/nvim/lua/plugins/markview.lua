return {
  "OXY2DEV/markview.nvim",
  -- markview lazy-loads itself, and asks not to be lazy-loaded by the plugin manager.
  lazy = false,
  dependencies = { "nvim-tree/nvim-web-devicons" },
  keys = {
    { "<leader>tm", "<cmd>Markview toggle<cr>", desc = "Toggle markdown render" },
    { "<leader>ts", "<cmd>Markview splitToggle<cr>", desc = "Toggle markdown split preview" },
  },
  config = function()
    -- The split preview is a scratch buffer, so :w there fails with E382.
    -- Make :w (and :W) in the preview save the file it is previewing instead.
    vim.api.nvim_create_autocmd("User", {
      pattern = "MarkviewSplitviewOpen",
      callback = function(event)
        local preview = event.data.preview_buffer

        local function write_source()
          local source = require("markview.state").get_splitview_source()
          if source and vim.api.nvim_buf_is_valid(source) then
            vim.api.nvim_buf_call(source, function() vim.cmd("write") end)
          end
        end

        vim.api.nvim_buf_create_user_command(preview, "W", write_source, {})
        vim.keymap.set("ca", "w", function()
          local typed_alone = vim.fn.getcmdtype() == ":" and vim.fn.getcmdline() == "w"
          return typed_alone and "W" or "w"
        end, { buffer = preview, expr = true })
      end,
    })
  end,
}
