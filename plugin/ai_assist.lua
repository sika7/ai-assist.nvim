local Ai = require("ai_assist")

if vim.g.loaded_ai_assist then
  return
end
vim.g.loaded_ai_assist = true

vim.api.nvim_create_user_command("Ai", function()
  Ai.run()
end, { desc = "Run ai_assist with snacks.nvim UI" })

vim.api.nvim_create_user_command("AiQuestion", function()
  Ai.question()
end, { desc = "AIに単発で質問する" })

vim.api.nvim_create_user_command("AiTranslateFnName", function()
  Ai.translate_fn_name()
end, { desc = "日本語を英語に翻訳する" })

vim.api.nvim_create_user_command("AiGenerateFn", function()
  Ai.generate_fn()
end, { desc = "日本語の指示文から関数を生成する" })

Ai.setup({})

