local ollama = require("ai_assist.ollama")
local ui = require("ai_assist.ui")

local M = {}

M.config = {}

function M.setup(opts)
  M.config = vim.tbl_deep_extend("force", M.config, opts or {})
end

function M.run()
  ui.prompt_text({ prompt = "テスト" }, function(query)
    if not query then
      return
    end

    ollama.generate(query, function(err, text)
      if err then
        -- ui.show_text(err, "Ollama Error")
        vim.notify("Ollamaエラー: " .. err, vim.log.levels.ERROR)
        return
      end

      ui.show_text(text, "gemma2:9b")
    end)

  end)
end

return M
