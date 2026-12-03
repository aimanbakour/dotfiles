-- Rex configuration (prefix ctrl+a, same as tmux).
-- Each file beside this one holds one concern; add new ones here.
-- Based on https://github.com/craftzdog/dotfiles/tree/master/dot_config/rex

-- Pressing the prefix twice sends a literal ctrl+a to the terminal.
rex.bind("ctrl+a>ctrl+a", "pane.send_key", { key = "ctrl+a" })

require("keybindings")
require("lazygit")
require("usage")
require("toolbar")
require("worktree")
