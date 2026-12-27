local ollama = require("ai_assist.ollama")
local ui = require("ai_assist.ui")
local helper = require("ai_assist.ai_helper")

local M = {}

M.config = {}

function M.setup(opts)
  M.config = vim.tbl_deep_extend("force", M.config, opts or {})
  helper.setup()
end

function M.run()
  ui.prompt_text({ prompt = "テスト" }, function(query)
    ollama.generate(query, function(text)
      ui.show_text(text, "gemma2:9b")
    end)

  end)
end

function M.question()
  ui.prompt_text({ prompt = "質問" }, function(query)
    ollama.generate(query, function(text)
      ui.show_text(text, "質問の回答")
    end)

  end)
end

-- testと表示する

function M.translate_fn_name()
  helper.translate_fn_name()
end

function M.generate_fn()
  helper.generate_fn()
end

return M
