if vim.g.loaded_ai_assist then
  return
end
vim.g.loaded_ai_assist = true

vim.api.nvim_create_user_command("Ai", function()
  require("ai_assist").run()
end, { desc = "Run ai_assist with snacks.nvim UI" })
