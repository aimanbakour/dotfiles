-- Claude and Antigravity plan limits in a floating pane on prefix+u.

local floating_pane = require("floating_pane")

local BOUNDS = { 0.2, 0.25, 0.6, 0.5 }

-- Rex's PATH may lack Homebrew, where node lives.
local SCRIPT = 'PATH="/opt/homebrew/bin:$PATH" node "$HOME/.config/rex/usage.mjs"'

rex.action{
  name  = "usage_popup",
  title = "Show Claude and Antigravity Usage",
  run   = function(ctx, args)
    floating_pane.run(ctx, SCRIPT, nil, BOUNDS)
  end,
}

rex.bind("ctrl+a>u", "usage_popup")
