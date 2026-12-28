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

local function error_notify(err)
  vim.notify("Ollamaエラー: " .. err, vim.log.levels.ERROR)
end

local function json_decode(data)
  local ok, decoded = pcall(vim.json.decode, data)
  if not ok or type(decoded) ~= "table" then
    error_notify("JSON解釈に失敗しました")
    return
  end

  if decoded.error then
    error_notify("Ollama error: " .. tostring(decoded.error))
    return
  end

  return decoded
end

local function api_request(message, callback)
  http.post_json("http://localhost:11434/api/generate", {
    model = "gemma2:9b",
    stream = false,
    keep_alive = "10m",
    prompt = message,
  }, 60000, function(res)
    local decoded = json_decode(res.body)
    callback(decoded)
  end,
  function (err)
    error_notify(err)
  end)
end

function M.init()
  -- 空のリクエストを投げアイドル状態にする
  api_request("", function () end)
end

function M.generate(message, callback)
  api_request(message, function (decoded)

    local content = extract_content(decoded)
    if not content then
      error_notify("本文が取得できませんでした: " .. vim.inspect(decoded))
      return
    end

    callback(content)
  end)
end

return M
