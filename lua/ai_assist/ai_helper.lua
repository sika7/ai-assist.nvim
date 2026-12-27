local ollama = require("ai_assist.ollama")

local M = {}

local function get_context()
  local bufnr = vim.api.nvim_get_current_buf()
  local ft = vim.bo[bufnr].filetype
  local row = vim.api.nvim_win_get_cursor(0)[1]
  local line = vim.api.nvim_get_current_line()
  local start_row = math.max(0, row - 15)
  local lines = vim.api.nvim_buf_get_lines(bufnr, start_row, row, false)
  return {
    bufnr = bufnr,
    row = row,
    ft = ft,
    line = line,
    context = table.concat(lines, "\n"),
  }
end

local function sanitize_fn_name(text)
  if not text then
    return ""
  end
  -- コードフェンスや前後の空白・改行を除去
  local s = text:gsub("```[%w_%-]*", ""):gsub("```", "")
  s = vim.trim(s)
  -- 最初の行だけ取り出し、改行・CRを消す
  s = (s:match("[^\r\n]+") or "")
  -- 識別子として使える文字以外（空白や記号）を削る（必要に応じて調整）
  s = s:match("[%a_][%w_]*") or s:gsub("[%s\r\n]", "")
  return s
end

local function strip_code_fence(text)
  if not text then
    return ""
  end
  local cleaned = vim.trim(text)
  -- 先頭の ```lang や ``` を除去
  cleaned = cleaned:gsub("^```[%w_%-]*[ \t]*\r?\n", "")
  -- 末尾の ``` を除去
  cleaned = cleaned:gsub("\r?\n?```[ \t]*$", "")
  return vim.trim(cleaned)
end

-- 非同期でAIに投げるラッパー（例: 自前スクリプトやCLI経由）
local function ask_ai(prompt, on_done)
  ollama.generate(prompt, function(text)
    on_done(text)
  end)
end

-- 1. カーソル行の日本語関数名 -> 英語関数名へリネーム/置換
function M.translate_fn_name()
  local ctx = get_context()
  local prompt = string.format(
    "Convert the Japanese function name in this %s line to idiomatic English. Return only the identifier.\nLine: %s",
    ctx.ft,
    ctx.line
  )

  ask_ai(prompt, function(raw_suggested)
    local ok, snacks = pcall(require, "snacks")
    if not ok then
      return
    end

    local suggested = sanitize_fn_name(raw_suggested)

    -- そのまま確定させたい場合は snacks.picker、微調整したい場合は snacks.input
    snacks.input({
      prompt = "English fn name: ",
      default = suggested,
    }, function(value)
      if not value or value == "" then
        return
      end
      -- 例: 現在の行内の日本語部分を置換（実際はTreesitterやパターンで絞る）
      local new_line = ctx.line:gsub("[%z\1-\127\194-\244][\128-\191]*", function(ch)
        return #ch > 1 and "" or ch
      end)
      -- ここでは分かりやすさ優先で先頭に差し込む例
      vim.api.nvim_set_current_line(value .. " " .. vim.trim(new_line))
    end)
  end)
end

-- 2. 日本語の説明/シグネチャから関数本体を生成してプレビュー→挿入
function M.generate_fn()
  local ctx = get_context()
  local prompt = string.format(
    "Write the %s function for this Japanese spec. Return code only.\nContext:\n%s",
    ctx.ft,
    ctx.context
  )

  ask_ai(prompt, function(code)
    code = strip_code_fence(code)
    local ok, snacks = pcall(require, "snacks")
    if not ok then
      return
    end

    local win = snacks.win({
      text = code,
      ft = ctx.ft,
      border = "rounded",
      title = " AI Function Draft (<CR>: insert, q: cancel) ",
      bo = {
        modifiable = false,
      },
      keys = {
        q = "close",
        ["<CR>"] = function(self)
          local lines = vim.split(code, "\n", { plain = true })
          local bufnr = ctx.bufnr
          local insert_row = math.min(ctx.row, vim.api.nvim_buf_line_count(bufnr))

          self:close()
          vim.schedule(function()
            if vim.api.nvim_buf_is_valid(bufnr) then
              vim.api.nvim_buf_set_lines(bufnr, insert_row, insert_row, false, lines)
            end
          end)
        end,
      },
    })
  end)
end

function M.setup(opts)
  opts = opts or {}
  local group = vim.api.nvim_create_augroup("AiHelper", { clear = true })
  vim.api.nvim_create_autocmd("FileType", {
    group = group,
    callback = function(ev)
      local map_opts = { buffer = ev.buf, silent = true }
      vim.keymap.set("n", opts.translate_key or "<leader>ar", M.translate_fn_name, map_opts)
      vim.keymap.set("n", opts.generate_key or "<leader>ag", M.generate_fn, map_opts)
    end,
  })
end

return M
