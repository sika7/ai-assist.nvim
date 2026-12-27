local http = require("ai_assist.http")

local M = {}

local function extract_content(decoded)
  if type(decoded) ~= "table" then
    return nil
  end

  if type(decoded.response) == "string" and decoded.response ~= "" then
    return decoded.response
  end

  if type(decoded.message) == "table" and type(decoded.message.content) == "string" and decoded.message.content ~= "" then
    return decoded.message.content
  end

  return nil
end

function M.generate(message, callback)
  http.post_json("http://localhost:11434/api/generate", {
    model = "gemma2:9b",
    stream = false,
    -- keep_alive = "30m",
    prompt = message,
  }, 60000, function(err, res)

    if err then
      vim.notify("Ollamaエラー: " .. err, vim.log.levels.ERROR)
      callback(err, nil)
      return
    end

    if res.status < 200 or res.status >= 300 then
      callback(string.format("HTTP %d: %s", res.status, res.body), nil)
      return
    end

    local ok, decoded = pcall(vim.json.decode, res.body)
    if not ok or type(decoded) ~= "table" then
      callback("JSON解釈に失敗しました", nil)
      return
    end

    if decoded.error then
      callback("Ollama error: " .. tostring(decoded.error), nil)
      return
    end

    local content = extract_content(decoded)
    if not content then
      callback("本文が取得できませんでした: " .. vim.inspect(decoded), nil)
      return
    end

    callback(nil, content)
  end)
end

return M
