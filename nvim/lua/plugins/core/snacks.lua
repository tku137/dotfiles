-- Terminal Mappings
local function term_nav(key, direction)
  ---@param self snacks.terminal
  return function(self)
    if self:is_floating() then
      return "<c-" .. key .. ">"
    end
    vim.schedule(function()
      local navigator = package.loaded["tuios-nvim-navigator"]
      if navigator then
        navigator.navigate(direction)
      else
        vim.cmd.wincmd(key)
      end
    end)
  end
end

return {

  -- Snacks utils
  {
    "snacks.nvim",
    priority = 1000,
    lazy = false,
    opts = {
      bigfile = { enabled = true },
      quickfile = { enabled = true },
      picker = {
        enabled = true,
        win = {
          input = {
            keys = {
              ["<a-s>"] = { "edit_split", mode = { "i", "n" } },
              ["<a-v>"] = { "edit_vsplit", mode = { "i", "n" } },
            },
          },
        },
      },
      input = { enabled = true },
      terminal = {
        win = {
          keys = {
            nav_h = { "<C-h>", term_nav("h", "left"), desc = "Go to Left Window", expr = true, mode = "t" },
            nav_j = { "<C-j>", term_nav("j", "down"), desc = "Go to Lower Window", expr = true, mode = "t" },
            nav_k = { "<C-k>", term_nav("k", "up"), desc = "Go to Upper Window", expr = true, mode = "t" },
            nav_l = { "<C-l>", term_nav("l", "right"), desc = "Go to Right Window", expr = true, mode = "t" },
          },
        },
      },
      image = {
        enabled = true,
        doc = {
          inline = true,
          float = true,
          max_width = 50,
          max_height = 30,
        },
      },
    },
  },
}
