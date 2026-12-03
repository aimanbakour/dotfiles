-- Hide or show the toolbar (the tab bar) on prefix+b.

-- The app's own action cycles through always, on hover and hidden, so read the
-- saved setting to switch between just two. It is unset until first changed.
local function is_shown()
  local r = rex.exec({ "/usr/bin/defaults", "read", "com.superlogical.rex", "Workspace.toolbarBehavior" })
  local value = r and r.stdout and r.stdout:match("%S+")
  return value == nil or value:match("^always") ~= nil
end

rex.action{
  name  = "toolbar_toggle",
  title = "Hide or Show Toolbar",
  run   = function(ctx, args)
    rex.client.queue("client.setting.interface.toolbar.auto_hide_toolbar", {
      value = is_shown() and "hidden" or "always_show",
    })
  end,
}

rex.bind("ctrl+a>b", "toolbar_toggle")
