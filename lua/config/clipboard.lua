vim.opt.clipboard = "unnamedplus"

vim.g.clipboard = {
  name = "OSC 52",
  copy = {
    ["+"] = require("vim.ui.clipboard.osc52").copy("+"),
    ["*"] = require("vim.ui.clipboard.osc52").copy("*"),
  },
  paste = {
    ["+"] = function()
      return { vim.fn.getreg(""), vim.fn.getregtype("") }
    end,
    ["*"] = function()
      return { vim.fn.getreg(""), vim.fn.getregtype("") }
    end,
  },
}

-- Copy URL's to the clipboard
vim.ui.open = function(uri, _)
  local ok, err = pcall(function()
    vim.fn.setreg("+", uri)
    vim.fn.setreg('"', uri)
  end)

  if ok then
    vim.notify("Copied URL to clipboard", vim.log.levels.INFO)
  else
    vim.notify("Failed to copy URL: " .. tostring(err), vim.log.levels.ERROR)
  end

  return {
    wait = function()
      return {
        code = ok and 0 or 1,
        signal = 0,
        stdout = "",
        stderr = ok and "" or tostring(err),
      }
    end,
    kill = function() end,
  }
end
