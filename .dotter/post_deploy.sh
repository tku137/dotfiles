#!/bin/bash
# post_deploy.sh is rendered as a Handlebars template by dotter.
# Sections are conditionally included based on which packages are selected
# in local.toml, using the dotter.packages built-in variable.
# Section headers and warnings are always shown. Tool stdout is suppressed; errors are not.

# Make mise-installed tools (shims) available without shell activation.
# Dotter runs hooks via sh/bash without sourcing user shell configs.
export PATH="$HOME/.local/share/mise/shims:$HOME/.local/bin:$PATH"

{{#if dotter.packages.fish}}
echo "[fish]"
if ! command -v fish &>/dev/null; then
  echo "  WARNING: fish not found."
else
  if fish -c "type -q fisher"; then
    echo "  Updating plugins via fisher..."
    fish -c "fisher update" 2>&1 >/dev/null
  else
    echo "  Bootstrapping fisher and installing plugins..."
    fish -c "curl -sL https://git.io/fisher | source && fisher update" 2>&1 >/dev/null
  fi
fi
{{/if}}

{{#if dotter.packages.starship}}
echo "[starship]"
{{#if (is_executable "mise")}}
echo "  Installing starship via mise..."
mise --quiet use -g starship@latest 2>&1 >/dev/null
# Remove cached init script so it regenerates with the correct binary path
rm -f "$HOME/.cache/starship_init.fish"
{{else}}
echo "  WARNING: mise not found, starship not installed. See https://starship.rs/"
{{/if}}
{{/if}}

{{#if dotter.packages.tools}}
echo "[tools]"
{{#if (is_executable "mise")}}
echo "  Installing tools..."
mise --quiet use -g bat@latest fd@latest fzf@latest ripgrep@latest zoxide@latest 2>&1 >/dev/null
if [ "$(uname -s)" = "Darwin" ]; then
  if command -v brew &>/dev/null; then
    echo "  Installing eza via brew..."
    brew install eza 2>&1 >/dev/null
  else
    echo "  WARNING: brew not found, eza skipped."
  fi
else
  echo "  Installing eza via mise..."
  mise --quiet use -g eza@latest 2>&1 >/dev/null
fi
# btop: no native macOS binary available anymore, install OS-specific
if [ "$(uname -s)" = "Darwin" ]; then
  if command -v brew &>/dev/null; then
    echo "  Installing btop via brew..."
    brew install btop 2>&1 >/dev/null
  else
    echo "  WARNING: brew not found, btop skipped."
  fi
else
  echo "  Installing btop via mise (github backend)..."
  mise --quiet use -g github:aristocratos/btop@latest 2>&1 >/dev/null
fi
if command -v bat &>/dev/null; then
  echo "  Rebuilding bat cache..."
  bat cache --build 2>&1 >/dev/null
else
  echo "  WARNING: bat not available, cache rebuild skipped."
fi
{{else}}
echo "  WARNING: mise not found, skipping tool installation."
{{/if}}
{{/if}}

# WARNING: this mise tool list is mirrored in nvim/README.md, update both!
{{#if dotter.packages.nvim}}
echo "[nvim]"
{{#if (is_executable "mise")}}
echo "  Installing neovim via mise..."
mise --quiet use -g neovim@latest 2>&1 >/dev/null
echo "  Installing node runtime via mise..."
mise --quiet use -g node@latest 2>&1 >/dev/null
echo "  Installing python runtime via mise..."
mise --quiet use -g python@latest 2>&1 >/dev/null
echo "  Installing tool prerequisites via mise..."
mise --quiet use -g ruff@latest pipx:basedpyright@latest lua-language-server@latest marksman@latest npm:vscode-langservers-extracted@latest npm:emmet-ls@latest npm:@tailwindcss/language-server@latest npm:@angular/language-server@latest npm:jsonlint@latest npm:yaml-language-server@latest github:Myriad-Dreamin/tinymist@latest github:latex-lsp/texlab@latest npm:fish-lsp@latest npm:@postgrestools/postgrestools@latest npm:sql-language-server@latest npm:@vtsls/language-server@latest stylua@latest npm:@fsouza/prettierd@latest github:typstyle-rs/typstyle@latest taplo@latest pipx:sqlfluff@latest npm:@biomejs/biome@latest npm:eslint_d@latest pipx:debugpy@latest npm:live-server@latest npm:typescript@latest pipx:ipython@latest tree-sitter@latest github:anomalyco/opencode@latest lazygit@latest 2>&1 >/dev/null
{{else}}
echo "  mise not found, skipping tool prerequisites."
{{/if}}
{{/if}}

{{#if dotter.packages.tmux}}
echo "[tmux]"
{{#if (is_executable "mise")}}
echo "  Installing tmux via mise..."
mise --quiet use -g tmux@latest 2>&1 >/dev/null
echo "  Installing tpack..."
mise --quiet use -g github:tmuxpack/tpack@latest 2>&1 >/dev/null
if command -v tpack &>/dev/null; then
  echo "  Installing plugins via tpack..."
  # swallow tmux-powerkit download errors (vibe-coded stuff...), it works anyways
  tmux start-server \; \
    source-file "$HOME/.config/tmux/tmux.conf" \; \
    run-shell "tpack install" \; \
    kill-server 2>&1 >/dev/null || true
else
  echo "  tpack not available, skipping plugin install (will run on first tmux launch)."
fi
{{else}}
echo "  mise not found, skipping tmux setup."
{{/if}}
{{/if}}

{{#if dotter.packages.ghostty}}
echo "[ghostty]"
if ! command -v ghostty &>/dev/null; then
  echo "  WARNING: ghostty not found."
fi
{{/if}}

{{#if dotter.packages.zellij}}
echo "[zellij]"
{{#if (is_executable "mise")}}
echo "  Installing zellij via mise..."
mise --quiet use -g zellij@latest 2>&1 >/dev/null
{{else}}
echo "  WARNING: mise not found, skipping zellij installation."
{{/if}}
{{/if}}

{{#if dotter.packages.tuios}}
echo "[tuios]"
if command -v tuios &>/dev/null; then
  for cli in opencode codex claude; do
    if command -v "$cli" &>/dev/null; then
      integration="$cli"
      if [ "$cli" = claude ]; then
        integration=claude-code
      fi
      echo "  Installing the $integration integration and skill..."
      if ! tuios integration install "$integration" >/dev/null; then
        echo "  WARNING: TUIOS integration install failed for $integration." >&2
      fi
    fi
  done
else
  echo "  WARNING: tuios not found, skipping agent integrations."
fi
{{/if}}

{{#if (is_executable "mise")}}
echo "[mise] Pruning old versions..."
mise --quiet prune --yes 2>&1 >/dev/null
{{/if}}
