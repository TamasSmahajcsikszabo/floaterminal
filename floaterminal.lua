local state = {
    floating = {
        buf = -1,
        win = -1,
    }
}


function OpenFloatingWindow(opts)
  opts = opts or {}
  local width = opts.width or math.floor(vim.o.columns * 0.8)
  local height = opts.height or math.floor(vim.o.lines * 0.8)

  -- Get editor dimensions
  local ui = vim.api.nvim_list_uis()[1]
  local win_width = ui.width
  local win_height = ui.height

  -- Default to 40% of the screen
  width = width or math.floor(win_width * 0.4)
  height = height or math.floor(win_height * 0.4)

  local row = math.floor((win_height - height) / 2)
  local col = math.floor((win_width - width) / 2)

  -- Create a scratch buffer (not listed)
  local buf = nil
  if vim.api.nvim_buf_is_valid(opts.buf) then
    buf = opts.buf
  else
    buf = vim.api.nvim_create_buf(false, true)
  end

  -- Open the floating window
  local win_opts = {
    relative = "editor",
    width = width,
    height = height,
    row = row,
    col = col,
    style = "minimal",
    border = "rounded"
  }

  local venv = os.getenv("VIRTUAL_ENV")
  if venv then
    local venv_name = venv:match("([^/]+)$")
    win_opts.title = " -{" .. venv_name .. "}- "
    win_opts.title_pos = "right"
  end

  local win = vim.api.nvim_open_win(buf, true, win_opts)

  return {buf = buf, win = win}
end



vim.api.nvim_create_user_command("Floaterminal", function()
    if not vim.api.nvim_win_is_valid(state.floating.win) then
      state.floating = OpenFloatingWindow { buf = state.floating.buf }
      if vim.bo[state.floating.buf].buftype ~= "terminal" then
        vim.cmd.term()
      end
    else
      vim.api.nvim_win_hide(state.floating.win)
    end
  end, {})
