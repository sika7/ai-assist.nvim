local ollama = require("ai_assist.ollama")
local ui = require("ai_assist.ui")

local M = {}

M.config = {}

function M.setup(opts)
  M.config = vim.tbl_deep_extend("force", M.config, opts or {})
end

function M.run()
  ui.prompt_text({ prompt = "テスト" }, function(query)
    ollama.generate(query, function(err, text)

      ui.show_text(text, "gemma2:9b")
    end)

  end)
end

function M.question()
  ui.prompt_text({ prompt = "質問" }, function(query)
    ollama.generate(query, function(err, text)

      ui.show_text(text, "質問の回答")
    end)

  end)
end


return M
