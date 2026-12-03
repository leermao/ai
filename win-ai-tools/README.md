# Windows 一键安装 AI 工具

一次装好 11 个工具：Git for Windows（`git`）、PowerShell 7（`pwsh`）、Windows Terminal（`wt`）、Node.js LTS（`node`）、uv（`uv`）、GitHub CLI（`gh`）、magpie、Claude Code（`claude`）、Codex（`codex`）、Antigravity CLI（`agy`）和 Cursor（`cursor`）。脚本还会做两件事：

- 允许 PowerShell 运行脚本。不放开的话，在 PowerShell 里敲 `npm`、`npx` 会报错。
- 把每个工具所在的文件夹加进 PATH，这样在任何终端里都能直接敲命令。

## 怎么用

1. 把整个文件夹复制到 Windows 电脑上。`install.bat` 和 `install.ps1` 要放在同一个文件夹里。
2. 双击 `install.bat`。如果弹出「Windows 已保护你的电脑」，先点「更多信息」，再点「仍要运行」。
3. 等窗口里出现「安装结果」，就说明跑完了。然后关掉这个窗口，再打开一个新终端，就能直接用这些命令。

## 说明

- 要求 Windows 10 或更高版本，电脑要能联网，系统里要有 winget。Windows 11 自带 winget；Windows 10 要先在 Microsoft Store 装「应用安装程序」。
- 装 Git、PowerShell 7、Node.js、GitHub CLI 时，会弹出管理员确认窗口，点「是」。其余工具不需要管理员权限。
- 重复运行也没关系，而且可以拿来升级：Git、PowerShell 7、Node.js、uv、GitHub CLI、Claude Code、Codex 每次都会升级到最新版。Windows Terminal、magpie、agy、Cursor 会自己更新，已经装好的就跳过。
- 哪一项失败了，就按回车关掉窗口，再双击运行一次。
- magpie 装在 `%LOCALAPPDATA%\Programs\magpie\`，桌面和开始菜单里都有它的快捷方式。
- 每个工具装完后还要各自登录：magpie 打开应用后登录。`claude`、`codex`、`agy` 第一次运行时会带你登录。
