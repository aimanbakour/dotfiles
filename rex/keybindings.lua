-- Key bindings on the ctrl+a prefix, carried over from tmux.

rex.bind("ctrl+a>r", "client.config.reload")
rex.bind("ctrl+a>s", "session.switch")

-- Tabs
rex.bind("ctrl+a>c", "client.tab.new")
rex.bind("ctrl+a>n", "client.tab.next")
rex.bind("ctrl+a>p", "client.tab.previous")
rex.bind("ctrl+a>,", "client.tab.rename")

-- ' and ^ go back to the previous pane, in any tab or session.
rex.bind("ctrl+a>'", "client.navigate.back")
rex.bind("ctrl+a>shift+6", "client.navigate.back")

-- Pane focus
rex.bind("ctrl+a>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+a>j", "pane.focus", { direction = "down" })
rex.bind("ctrl+a>k", "pane.focus", { direction = "up" })
rex.bind("ctrl+a>l", "pane.focus", { direction = "right" })

-- Pane resize
rex.bind("ctrl+a>shift+h", "pane.resize", { direction = "left" })
rex.bind("ctrl+a>shift+j", "pane.resize", { direction = "down" })
rex.bind("ctrl+a>shift+k", "pane.resize", { direction = "up" })
rex.bind("ctrl+a>shift+l", "pane.resize", { direction = "right" })

rex.bind("ctrl+a>x", "pane.close")
rex.bind("ctrl+a>z", "pane.zoom")

-- Copy mode: move, search and yank scrollback from the keyboard
rex.bind("ctrl+a>[", "pane.copy_mode.enter")
