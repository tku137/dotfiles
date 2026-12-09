return {
  root_markers = { { ".yamlls.extra.json", ".git" } },
  before_init = function(_, config)
    local root = config.root_dir or vim.fn.getcwd()
    local file = vim.fs.joinpath(root, ".yamlls.extra.json")
    local extra = require("utils.lsp_utils").load_schema_file(file)
    config.settings.yaml.schemas = require("schemastore").yaml.schemas({ extra = extra })
  end,
  settings = {
    yaml = {
      -- there is a toggle keymap in case the official
      -- schemastore validation clashes with your custom one
      schemaStore = {
        enable = true,
      },
    },
  },
}
