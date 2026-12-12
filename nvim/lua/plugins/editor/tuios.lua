return {
  "Tim4c/tuios-nvim-navigator",
  cond = function()
    return vim.env.TUIOS_PANE_ID ~= nil
  end,
  event = "UIEnter",
  opts = {
    keymaps = {
      left = "<C-h>",
      down = "<C-j>",
      up = "<C-k>",
      right = "<C-l>",
    },
  },
}
