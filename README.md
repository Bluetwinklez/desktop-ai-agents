# Claude second-account launcher

Open a second Claude Desktop window, signed in to another account, next to your usual one. The launchers start the Claude Desktop app you already have with a separate data folder, so the two accounts' sessions and settings stay apart.

Nothing is cloned or installed: each launcher is a short script you can read before running.

## Use it

The scripts are in [`claude-ikinci-hesap/`](claude-ikinci-hesap/).

| Platform | Run | Notes |
| :--- | :--- | :--- |
| Windows | `windows-claude-hesap2.bat` | Calls the PowerShell script next to it. Finds the regular installer and the Microsoft Store (MSIX) version. |
| macOS | `mac-claude-hesap2.command` | Run `chmod +x mac-claude-hesap2.command` once, then double-click it. |

On first start, sign in with your second account in the new window. Your normal Claude shortcut keeps using your first account.

## Settings

- **Data folder:** `~/claude-hesap2` by default. Set `CLAUDE_HESAP2_DIR` to use another folder.
- Never point it at the folder your main profile uses.
- **Claude Code in a terminal** can do the same with its own setting: `CLAUDE_CONFIG_DIR=~/.claude-hesap2 claude`.

## If the second window does not open

Claude Desktop updates, MSIX packaging or its single-instance lock can stop a second window from opening. A separate data folder is not a security sandbox: both windows run under the same Windows or macOS user.

## More

- [Turkish instructions](claude-ikinci-hesap/README.md)
- [Security policy](SECURITY.md) · [Security audit](SECURITY_AUDIT.md)
- [MIT license](LICENSE)
