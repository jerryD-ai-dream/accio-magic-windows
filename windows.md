# Claude 安装与使用指南（Windows）

适用于 Windows x64。Accio Magic 使用客户已有的 HTTP 或 SOCKS5 代理，提供安装、激活、出口验证和 Claude 启动入口。请在**要部署的电脑**上打开 Codex，准备你的 Claude 账号和可用代理，并联系 Accio 发码人。网页版、桌面版和 Claude Code 可以按需选择。

## 把这段话发给 Codex

> 请按照下面的 Accio Magic 客户部署指南，在这台 Windows 电脑上帮我完成配置。我想使用 Claude 网页版、桌面版或 Claude Code，请先让我选需要的组件。每一步以实际检查结果为准。需要我填代理密码、输入授权码或登录时，请停下来让我在本机操作。完成后告诉我哪些步骤通过、实际出口如何验证、还剩什么。
>
> Windows 部署指南 https://github.com/jerryD-ai-dream/accio-magic-windows/blob/main/windows.md

## 部署顺序

1. **下载**。把 [部署脚本](Deploy-Accio.ps1) 和 [Accio Magic 0.2.0 Windows x64 安装包](https://github.com/jerryD-ai-dream/accio-magic-windows/releases/download/v0.2.0/AccioMagic-Windows-x64-Test-0.2.0.msi) 放到同一目录。Codex 可以下载脚本原始文件，或克隆此仓库后把 MSI 下载到仓库根目录。请保留当前使用的 Windows 用户。

   ![Windows 第 1 步操作示意，将 MSI 和部署脚本放在同一目录](images/windows-01.png)

2. **检查电脑**。在这个目录打开 PowerShell，运行 `.\Deploy-Accio.ps1 -Action Status`。确认 AMD64、Windows 版本和 .NET Framework 检查通过。网页版无需安装额外的 Claude 应用。

   ![Windows 第 2 步操作示意，PowerShell 检查命令和关键结果](images/windows-02.png)

3. **安装助手**。运行 `.\Deploy-Accio.ps1 -Action InstallAccio`。脚本先校验 MSI 的 SHA-256，再启动安装。已装同版或更新版时跳过安装。成功后运行 `.\Deploy-Accio.ps1 -Action OpenAccio`，或从开始菜单打开 **Accio Magic Test**。这份测试 MSI 尚未做 Windows 代码签名。若系统管理策略阻止安装，请记录拦截信息。

   ![Windows 第 3 步操作示意，安装、核对版本并打开助手](images/windows-03.png)

4. **领码并激活**。未激活时，点「复制安装标识」，只把该标识发给 Accio 发码人。拿到码后，在助手里粘贴并点「激活」。等界面显示「已激活」再继续。脚本里的 `ActivationFilePresent` 仅表示有本地授权文件，以助手的校验为准。

   ![Windows 第 4 步操作示意，复制安装标识，输入授权码并查看激活结果](images/windows-04.png)

5. **配置并验出口**。在助手的「配置并验证代理」里，填入**这台电脑**实际可用的 HTTP 代理或 SOCKS5。用 Clash 时选择 HTTP 并核对混合端口。代理账号和密码直接填在助手中。填写预期公网 IPv4，点「验证出口」。记录是否一致，再保存配置。没有连通时，先核对代理是否已启动、地址和端口，修正后重试。

   ![Windows 第 5 步操作示意，选择代理类型，验证出口并保存配置](images/windows-05.png)

6. **安装所需组件**。网页直接从 Accio 打开。需要桌面版时运行 `.\Deploy-Accio.ps1 -Action InstallDesktop`，需要 Claude Code 时运行 `.\Deploy-Accio.ps1 -Action InstallCode`。脚本使用 WinGet 的 Anthropic 软件包并跳过已检测到的组件。若 WinGet 不可用，使用 [Claude 桌面版官方安装页](https://claude.com/download) 或 [Claude Code 官方安装说明](https://code.claude.com/docs/en/setup)。

   ![Windows 第 6 步操作示意，按需选择网页版、桌面版或 Claude Code](images/windows-06.png)

7. **登录和验收**。从 Accio 打开所选应用，客户在官方界面自行登录。在实际要使用的浏览器中可打开 [ipify](https://api.ipify.org/) 检查出口。对桌面版或 Claude Code，若要核实分流，使用当前代理客户端的连接记录核对该应用实际请求命中的规则和节点。能打开或登录只说明该应用可用。没有对应连接记录时，报告中把该应用的代理路径记为「未验证」。

   ![Windows 第 7 步操作示意，登录 Claude 并核对所用应用的实际出口](images/windows-07.png)

## 给 Codex 的执行顺序

- 先问客户要使用哪几个 Claude 入口。运行 `Status` 后再按顺序执行所需命令。已完成的步骤可跳过，重新运行 `Status` 可查看本机状态。
- 等客户在 Accio 界面完成激活、输入代理凭据并验证出口后，再继续安装和启动所选组件。遇到管理员或登录提示，由客户当场确认。
- 完成时分别报告 **Accio 安装版本、界面激活状态、代理出口比对、所选应用的启动和登录、该应用的代理路径是否已验证**。遇到阻塞，写清卡在哪一步及可见错误。日志留在本机，分享前遮住个人信息和凭据。

Accio 用所填代理进行测试。Claude 网页、桌面版和 Claude Code 由各自的网络设置决定实际出口。本指南使用已有代理和官方客户端。

MSI 的 SHA-256 为 `638B2C70C7DCDA9A1D3B129B17C05C6430C0DCAADCF61636959558F95B1B08D6`。
