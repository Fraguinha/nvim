local function detectable()
  local uname = (vim.uv or vim.loop).os_uname()
  if uname.sysname == "Darwin" or uname.sysname == "Windows_NT" then
    return true
  end
  if uname.release:match("WSL") or uname.release:match("orbstack") then
    return true
  end
  return vim.env.DBUS_SESSION_BUS_ADDRESS ~= nil or vim.env.DISPLAY ~= nil or vim.env.WAYLAND_DISPLAY ~= nil
end

local function follow_terminal()
  local current
  local function apply(dark)
    local name = dark and "catppuccin-mocha" or "catppuccin-latte"
    if name ~= current then
      current = name
      vim.cmd("colorscheme " .. name)
    end
  end

  vim.api.nvim_create_autocmd("TermResponse", {
    callback = function(ev)
      local sequence = ev.data and ev.data.sequence
      local r, g, b = (sequence or ""):match("\27%]11;rgb:(%x+)/(%x+)/(%x+)")
      if not r then
        return
      end
      local function channel(hex)
        return tonumber(hex:sub(1, 2), 16)
      end
      apply((299 * channel(r) + 587 * channel(g) + 114 * channel(b)) / 1000 <= 127)
    end,
  })

  local function query()
    vim.api.nvim_ui_send("\27]11;?\27\\")
  end
  query()
  vim.api.nvim_create_autocmd("FocusGained", { callback = query })
  local timer = (vim.uv or vim.loop).new_timer()
  timer:start(3000, 3000, vim.schedule_wrap(query))
end

if not detectable() then
  vim.api.nvim_create_autocmd("User", {
    pattern = "VeryLazy",
    once = true,
    callback = function()
      if #vim.api.nvim_list_uis() > 0 then
        follow_terminal()
      end
    end,
  })
end

return {
  {
    "f-person/auto-dark-mode.nvim",
    cond = detectable,
    opts = {
      set_dark_mode = function()
        vim.cmd("colorscheme catppuccin-mocha")
      end,
      set_light_mode = function()
        vim.cmd("colorscheme catppuccin-latte")
      end,
      update_interval = 3000,
      fallback = "dark",
    },
  },
}
