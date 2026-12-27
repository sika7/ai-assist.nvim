local M = {}

local function get_curl()
  local ok, curl = pcall(require, "plenary.curl")
  if not ok then
    return nil, "ai_assist: nvim-lua/plenary.nvim is required"
  end
  return curl, nil
end

function M.post_json(url, payload, timeout, callback, err_call)
  local curl, err_msg = get_curl()
  if not curl then
    callback(err_msg, nil)
    return
  end

  curl.post(url, {
    body = vim.json.encode(payload),
    headers = {
      content_type = "application/json",
    },
    timeout = timeout or 600000,
    callback = function(res)
      vim.schedule(function()
        if not res then
          err_call("レスポンスが空です")
          return
        end
        callback(nil, { status = res.status, body = res.body or "" })

        if res.status < 200 or res.status >= 300 then
          err_call(string.format("HTTP %d: %s", res.status, res.body))
          return
        end

      end)
    end,
  })
end

return M
