--- LSP Utility Functions
---
--- This module provides utility functions for interacting with and configuring
--- Language Server Protocol (LSP) clients in Neovim. It includes functions for
--- dynamically toggling LSP settings, managing schema configurations, and
--- controlling LSP client behavior without requiring manual server restarts.
---
--- The module exports functions that can be used to:
--- - Toggle BasedPyright type checking modes and inlay hints dynamically
--- - Toggle YAML language server schema store settings
--- - Load project schema metadata for YAML validation
--- - Enable/disable PostgreSQL LSP client
---
--- Usage examples:
---   local lsp_utils = require("utils.lsp_utils")
---
---   -- Toggle BasedPyright settings (type checking + inlay hints)
---   lsp_utils.toggle_basedpyright_settings()
---   lsp_utils.toggle_basedpyright_settings({ silent = true })
---
---   -- Toggle YAML schema store
---   lsp_utils.toggle_yaml_schema_store()
---
---   -- Load additional YAML schemas
---   local schemas = lsp_utils.load_schema_file("/project/root/.yamlls.extra.json")
---
---   -- Toggle PostgreSQL LSP
---   lsp_utils.toggle_postgres()
---
--- @module 'utils.lsp_utils'

---@class LspToggleOpts
---@field silent? boolean

---@class YamlSchema
---@field name string
---@field description? string
---@field url string
---@field fileMatch string|string[]
---@field [string] any

--- @class LspUtils
--- @field toggle_basedpyright_settings fun(opts?: LspToggleOpts): nil Toggle BasedPyright type checking and inlay hints
--- @field toggle_yaml_schema_store fun(opts?: LspToggleOpts): nil Toggle YAML schema store setting
--- @field load_schema_file fun(file: string): YamlSchema[] Load schema metadata
--- @field toggle_postgres fun(opts?: LspToggleOpts): nil Toggle PostgreSQL LSP client
local M = {} ---@type LspUtils

--- Toggle typeCheckingMode for **basedpyright** without restart
--- @param opts? LspToggleOpts Optional configuration table
--- @return nil
function M.toggle_basedpyright_settings(opts)
  opts = opts or {}

  local client = vim.lsp.get_clients({ bufnr = 0, name = "basedpyright" })[1]
  if not client then
    vim.notify("BasedPyright LSP is not active", vim.log.levels.WARN)
    return nil
  end

  -- Guard settings shape a bit for luals
  ---@type table<string, any>
  local settings = client.settings
  settings.basedpyright = settings.basedpyright or {}
  settings.basedpyright.analysis = settings.basedpyright.analysis or {}

  local analysis = settings.basedpyright.analysis

  -- flip the mode
  analysis.typeCheckingMode = (analysis.typeCheckingMode == "basic") and "recommended" or "basic"

  -- push the change to the running server
  ---@diagnostic disable-next-line: param-type-mismatch
  client:notify("workspace/didChangeConfiguration", { settings = settings })

  if not opts.silent then
    vim.notify(
      ("BasedPyright: %s"):format(analysis.typeCheckingMode),
      vim.log.levels.INFO
    )
  end

  return nil
end

--- Toggle yamlls schemaStore.enable setting without restart
--- @param opts? LspToggleOpts Optional configuration table
--- @return nil
function M.toggle_yaml_schema_store(opts)
  opts = opts or {}

  local client = vim.lsp.get_clients({ bufnr = 0, name = "yamlls" })[1]
  if not client then
    vim.notify("YAML LSP is not active", vim.log.levels.WARN)
    return nil
  end

  ---@type table<string, any>
  local cfg = client.settings
  cfg.yaml = cfg.yaml or {}
  cfg.yaml.schemaStore = cfg.yaml.schemaStore or {}

  local store = cfg.yaml.schemaStore
  store.enable = not store.enable

  ---@diagnostic disable-next-line: param-type-mismatch
  client:notify("workspace/didChangeConfiguration", { settings = cfg })

  if not opts.silent then
    vim.notify(
      ("yamlls: yaml.schemaStore.enable = %s (applied live)"):format(tostring(store.enable)),
      vim.log.levels.INFO
    )
  end

  return nil
end

--- Read JSON schema metadata and resolve local paths relative to its file.
--- @param file string
--- @return YamlSchema[]
function M.load_schema_file(file)
  if not vim.uv.fs_stat(file) then
    return {}
  end

  local ok, entries = pcall(function()
    return vim.json.decode(table.concat(vim.fn.readfile(file), "\n"))
  end)
  if not ok or not vim.islist(entries) then
    vim.notify("Expected a JSON array in " .. file, vim.log.levels.WARN)
    return {}
  end

  local schemas = {}
  for i, schema in ipairs(entries) do
    if type(schema) ~= "table"
      or type(schema.name) ~= "string"
      or type(schema.url) ~= "string"
      or not (type(schema.fileMatch) == "string" or vim.islist(schema.fileMatch))
    then
      vim.notify(("Invalid schema entry %d in %s"):format(i, file), vim.log.levels.WARN)
    else
      if not schema.url:match("^%a[%w+.-]*:") and not vim.startswith(schema.url, "/") then
        local path = vim.fs.normalize(vim.fs.joinpath(vim.fs.dirname(file), schema.url), { expand_env = false })
        schema.url = vim.uri_from_fname(path)
      end
      table.insert(schemas, schema)
    end
  end

  return schemas
end

--- Toggle PostgreSQL LSP client enable/disable state
--- @param opts? LspToggleOpts Optional configuration table
--- @return nil
function M.toggle_postgres(opts)
  opts = opts or {}

  local name = "postgres_lsp"
  local enable = not vim.lsp.is_enabled(name)
  vim.lsp.enable(name, enable)

  if not opts.silent then
    vim.notify("Postgres LSP " .. (enable and "enabled" or "disabled"))
  end

  return nil
end

return M
