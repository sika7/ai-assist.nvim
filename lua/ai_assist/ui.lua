local M = {}

local function get_snacks()
  local ok, snacks = pcall(require, "snacks")
  if not ok then
    vim.notify("ai_assist: snacks.nvim is required", vim.log.levels.ERROR)
    return nil
  end
  return snacks
end

function M.prompt_text(opts, on_submit)
  local snacks = get_snacks()
  if not snacks then
    return
  end

  opts = opts or {}

  snacks.input.input({
    prompt = opts.prompt or "入力",
    default = opts.default or "",
    icon = "󰑕 ",
    b = { completion = false },
  }, function(input)
    -- Esc や Ctrl-C でキャンセルされると input は nil
    if not input then
      return
    end

    -- 空文字も「未入力（nil）」として扱う
    local trimmed = vim.trim(input)
    if trimmed == "" then
      return
    end

    if not trimmed then
      return
    end

    on_submit(trimmed)
  end)
end

function M.show_text(text, title)
  local ok, snacks = pcall(require, "snacks")
  if not ok then
    vim.notify("snacks.nvim が必要です", vim.log.levels.ERROR)
    return
  end

  snacks.win({
    position = "float",
    border = "rounded",
    title = title or "Result",
    width = 0.6,
    height = 0.5,
    text = text,
    ft = "markdown",
    wo = { wrap = true },
  })
end

return M
