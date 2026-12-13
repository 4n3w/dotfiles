return {
  "nvim-treesitter/nvim-treesitter",
  -- "main" is an incompatible rewrite with no nvim-treesitter.configs module.
  branch = "master",
  -- markview wants to load before nvim-treesitter.
  dependencies = { "OXY2DEV/markview.nvim" },
  build = ":TSUpdate",
  -- Neovim 0.12 dropped the `all = false` option, so query handlers now get a
  -- list of nodes per capture. The frozen "master" branch still registers its
  -- predicates and directives expecting a single node, which breaks things
  -- like fenced code blocks in markdown. Hand those handlers one node again.
  init = function()
    local query = require("vim.treesitter.query")
    for _, name in ipairs({ "add_predicate", "add_directive" }) do
      local add = query[name]
      query[name] = function(handler_name, handler, opts)
        if type(opts) == "table" and opts.all == false then
          local single_node_handler = handler
          handler = function(match, ...)
            local single = {}
            for id, nodes in pairs(match) do
              single[id] = type(nodes) == "table" and nodes[#nodes] or nodes
            end
            return single_node_handler(single, ...)
          end
        end
        return add(handler_name, handler, opts)
      end
    end
  end,
  config = function()
    require("nvim-treesitter.configs").setup({
      ensure_installed = { "lua", "vim", "vimdoc", "javascript", "python", "bash", "json", "yaml" },
      auto_install = true,
      highlight = { enable = true },
      indent = { enable = true },
    })
  end,
}
