-- Conjure: interactive evaluation for Clojure. Start `lein repl` in the project
-- and Conjure connects to it through .nrepl-port.
return {
  "Olical/conjure",
  ft = { "clojure" },
  init = function()
    -- Conjure reads these when it loads, so they go in init, not config.
    -- Only attach to Clojure. Conjure's own default list has about 20
    -- filetypes (lua, python, javascript, rust, ...), and once loaded it starts
    -- REPLs and adds <localleader> mappings in every one of them.
    vim.g["conjure#filetypes"] = { "clojure" }
    -- Plain gd for go-to-definition. The default is <localleader>gd, and
    -- localleader is Space here, so it would shadow fugitive's <leader>gd.
    vim.g["conjure#mapping#def_word"] = { "gd" }
    -- Don't try to start a babashka nREPL when none is running.
    vim.g["conjure#client#clojure#nrepl#connection#auto_repl#enabled"] = false
  end,
  config = function()
    -- Disable the HUD (floating log window) if you find it noisy
    -- vim.g["conjure#log#hud#enabled"] = false

    -- Wrap long lines in the log buffer
    vim.g["conjure#log#wrap"] = true
  end,
}
