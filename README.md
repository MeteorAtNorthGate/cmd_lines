# cmd_lines

示例配置: `commands.ps1.example` 和 `explorer-aliases.json.example`，移除后缀后可正常使用。

## PowerShell 自定义命令

编辑 `commands.ps1` 自定义名称和命令即可，比如示例里的proxy_on。<br>
加载编辑完成的命令： `powershell.exe -ExecutionPolicy RemoteSigned -File .\install.ps1`。

## 资源管理器地址栏关联

编辑 `explorer-aliases.json` 配置“短名字 → .exe 路径”（不含参数）。<br>
加载编辑完成的命令：`powershell.exe -ExecutionPolicy RemoteSigned -File .\install-explorer-aliases.ps1`<br>
比如示例文件配置的是 地址栏输入 `ps` **→** 在当前目录打开 PowerShell。<br>
检查：`.\install-explorer-aliases.ps1 -Check`，只读。<br>
清除：`.\install-explorer-aliases.ps1 -Remove`，仅删除本脚本注册的条目。
