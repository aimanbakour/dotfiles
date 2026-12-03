-- Git worktrees: prefix+w switches to or creates one, prefix+W removes one.
--
-- Needs Remote Control on in Rex's settings, worktrunk (brew install worktrunk)
-- and the plugin, which is not kept in this repo:
--   git clone https://github.com/haxybaxy/rex-worktrunk ~/.config/rex/rex-worktrunk

-- Without the plugin, skip these keys rather than break the whole config.
local ok, worktrunk = pcall(require, "rex-worktrunk")
if not ok then return end

worktrunk.setup{
  base   = "@",      -- new branches start from the current one
  picker = "native", -- list in the command palette instead of fzf
}

rex.bind("ctrl+a>w", "worktree")
rex.bind("ctrl+a>shift+w", "worktree_remove")
