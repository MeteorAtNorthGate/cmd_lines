# cmd_lines

PowerShell 自定义命令和 Windows 资源管理器地址栏别名。

仓库跟踪 `commands.ps1.example` 和 `explorer-aliases.json.example`。首次使用时，脚本复制示例并去掉 `.example` 后缀，生成实际执行或读取的文件；这两个本地文件已被 Git 忽略。

按本机情况修改 `commands.ps1` 和 `explorer-aliases.json`，例如代理地址、端口和程序路径。重复安装会保留已有文件，示例文件的更新也不会覆盖本地配置。

## PowerShell 配置

在仓库目录执行，将 `profile/` 下的模板安装到 Windows PowerShell 的用户配置目录：

```powershell
powershell.exe -ExecutionPolicy RemoteSigned -File .\install.ps1
```

首次安装会从 `commands.ps1.example` 生成本地的 `commands.ps1`；安装后的 profile 会加载这个本地文件。如果文件缺失，profile 在下次 PowerShell 启动时也会从示例重新生成。

示例里的 `127.0.0.1:7890` 仅供参考，请在 `commands.ps1` 中改成自己的代理地址和端口。之后修改函数会在新启动的 PowerShell 中生效，无需重新安装 profile。

`install.ps1 -Check` 只检查现有配置，不生成本地文件；缺少文件或已安装的 profile 需要更新时，退出码为 `1`。

## 资源管理器地址栏别名

`explorer-aliases.json.example` 提供“短名字 → 可执行文件路径”的示例：

```json
{
  "ps": "%SystemRoot%\\System32\\WindowsPowerShell\\v1.0\\powershell.exe"
}
```

在仓库目录执行一次安装，缺少 `explorer-aliases.json` 时会从示例复制生成：

```powershell
powershell.exe -ExecutionPolicy RemoteSigned -File .\install-explorer-aliases.ps1
```

之后在资源管理器中打开目标文件夹，按 `Alt+D`，输入 `ps` 并回车，即可在当前目录打开 Windows PowerShell。`Win+R` 中也可以使用这个别名。

脚本每次安装或检查时读取 JSON，展开 `%SystemRoot%` 等环境变量，并写入当前用户的 `HKCU\Software\Microsoft\Windows\CurrentVersion\App Paths`，无需管理员权限。启动别名时不需要读取 JSON，也不需要 PowerShell profile。

配置规则：

- 名称使用字母、数字、下划线或连字符，以字母或数字开头，不带 `.exe`。
- 值是 `.exe` 文件路径，支持环境变量；相对路径以 JSON 所在目录为基准。
- 值不包含命令行参数；这是直接注册程序入口的 App Paths 配置。
- 修改配置后重新安装即可同步；从 JSON 删除的旧别名也会清除。
- 已有的同名 App Paths 条目如果不属于本脚本，会报错并停止，保留原条目。
- 地址栏仍会匹配文件夹；如果短名字与可导航的文件夹重名，可以在 JSON 中换一个名字。

只检查是否与当前配置一致，不生成本地文件、不修改注册表；缺少配置或不一致时退出码为 `1`：

```powershell
.\install-explorer-aliases.ps1 -Check
```

使用另一个配置文件（会替换本脚本原先管理的整套别名）：

```powershell
.\install-explorer-aliases.ps1 -ConfigPath .\my-aliases.json
```

如果该配置文件不存在，脚本会尝试从对应的 `my-aliases.json.example` 生成。自定义文件名需自行加入 `.gitignore`。

清除本脚本安装的全部别名，包括已从 JSON 删除的旧别名：

```powershell
powershell.exe -ExecutionPolicy RemoteSigned -File .\install-explorer-aliases.ps1 -Remove
```

清除根据注册表中的 `CmdLinesOwner` 标记识别条目，不依赖 JSON，也不会删除其他工具注册的别名。
