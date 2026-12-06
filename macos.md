# Claude 安装与使用指南（Mac）

适用于 macOS 13 或更新版本。Apple 芯片和 Intel Mac 使用同一个 ZIP。准备自己的 Claude 账号和可用 HTTP 或 SOCKS5 代理。Mac 版在终端中运行。

[下载 Accio Magic Mac 部署包](https://github.com/jerryD-ai-dream/accio-magic-windows/releases/download/macos-v0.1.0/AccioMagic-macOS-0.1.0.zip) · [版本和 SHA-256](https://github.com/jerryD-ai-dream/accio-magic-windows/releases/tag/macos-v0.1.0)

## 把这段话发给 Codex

> 请按照这份 [Accio Magic Mac 部署指南](https://github.com/jerryD-ai-dream/accio-magic-windows/blob/main/macos.md) 帮我配置这台 Mac。先核对 macOS 版本、架构和下载包的 SHA-256，解压并安装 Accio，再告诉我这台 Mac 的安装标识。到了授权激活、输入代理密码和 Claude 登录时，提示我在本机完成。最后验证我选的 Claude 应用能否使用，并说清哪些出口已经验证。

## 部署顺序

1. 下载 ZIP，用终端运行 `shasum -a 256 AccioMagic-macOS-0.1.0.zip`，与对应 GitHub Release 的 SHA-256 核对，然后解压。

   ![Mac 第 1 步操作示意，下载、核对 ZIP 校验值并解压](images/mac-01.png)

2. 在终端进入解压目录，运行 `/bin/bash ./Install-Accio.command --install-only`。安装在当前 Mac 用户的资料目录，并创建「Accio Magic.command」启动器。安装后在终端运行下方命令打开菜单。如果系统策略拦截，停在这一步并记录提示。

   ~~~bash
   "$HOME/Library/Application Support/Accio Magic/bin/accio" menu
   ~~~

   ![Mac 第 2 步操作示意，在终端安装并打开助手菜单](images/mac-02.png)

3. 选「查看安装标识和授权」，把安装标识及「macOS」发给发码人。拿到 Mac 授权码后，选「激活」，在终端粘贴。输入时不会回显。

   ![Mac 第 3 步操作示意，菜单中的查看安装标识和激活选项](images/mac-03.png)

4. 选「验证代理出口」，填这台 Mac 实际可用的 HTTP 或 SOCKS5 代理。预期公网 IPv4 可留空。密码只用于本次检测，检测结果不显示账号或密码。

   ![Mac 第 4 步操作示意，选择代理类型并验证出口](images/mac-04.png)

5. 按需要打开 Claude 网页、桌面版或 Claude Code。在 Claude 界面自行登录。如果尚未安装，可以从 Accio 打开对应的官方下载或安装指导。 [Claude 桌面版](https://claude.com/download) · [Claude Code 安装说明](https://code.claude.com/docs/en/setup)

   ![Mac 第 5 步操作示意，从菜单打开所选 Claude 应用并登录](images/mac-05.png)

6. 浏览器可用 Accio 的「在默认浏览器测试出口」另测一次。桌面版和 Claude Code 的代理路径要从实际代理客户端的连接记录核对。Accio 的出口测试只能证明测试请求走了所填代理。

   ![Mac 第 6 步操作示意，分别核对默认浏览器和所用 Claude 应用的出口](images/mac-06.png)

关闭终端后，可从用户的「应用程序」目录打开「Accio Magic.command」，或再次执行上面的菜单命令。重复安装保留安装标识和授权。首次安装和启动还需要在真实 Mac 上验收。
