# Run once in a new project session with its initial shell in workspace 1.
EnableTiling

SwitchWorkspace 1
Action layout_bsp
Action rename_workspace
Press "ctrl+u C o d e enter"
RenameWindow "Neovim"
Split vertical
RenameWindow "Shell"
FocusWindow "Neovim"
Run "nvim ."

SwitchWorkspace 2
Action layout_scrolling
Action rename_workspace
Press "ctrl+u A g e n t s enter"
NewWindow "Codex"
NewWindow "Claude"
FocusWindow "Codex"

SwitchWorkspace 3
Action layout_bsp
Action rename_workspace
Press "ctrl+u R e m o t e enter"
NewWindow "SSH"

SwitchWorkspace 4
Action layout_bsp
Action rename_workspace
Press "ctrl+u M o n i t o r enter"
NewWindow "Logs"

SwitchWorkspace 1
FocusWindow "Neovim"
TerminalMode
