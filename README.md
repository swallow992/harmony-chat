# Harmony Chat

一个基于 HarmonyOS ArkTS 的局域网聊天工具示例项目。项目在原有 Harmony UI 工程基础上，补齐了登录注册、资料维护、联系人、私聊、群聊、动态圈、全局搜索、主题语言设置和本机/局域网中转通信能力，适合用于课程设计、移动端聊天工具原型和 HarmonyOS ArkTS 学习。

## 功能特性

- 账号体系：登录、注册、修改密码、退出登录。
- 个人资料：修改用户名、个性签名、联系地址，支持本机图片上传头像。
- 头像同步：个人页、我的页、联系人、动态圈和中转服务中的历史动态会同步更新头像。
- 联系人：搜索真实用户、发送好友申请、同意好友申请、删除联系人、备注/标签、重点联系人和黑名单。
- 消息：基于中转服务的单聊消息同步，支持文本和图片消息。
- 群聊：创建群聊、加入群聊、群消息同步和群会话展示。
- 动态圈：发布图文动态、点赞、显示点赞人、评论、删除评论、删除自己的动态。
- 在线用户：通过心跳和离线上报区分“在线用户”和“可添加用户”。
- 全局搜索：搜索会话、联系人、群聊和动态。
- 设置：主题切换、中文/英文切换、中转服务地址配置和连接测试。
- 本地隔离：聊天记录、会话、动态缓存和联系人元信息按当前账号隔离，切换账号不会继承上一账号数据。

## 技术栈

- HarmonyOS / ArkTS
- ArkUI Stage 模型
- RDB 本地账号数据库
- Preferences 本地缓存
- `@ohos/axios` 网络请求
- Node.js HTTP 中转服务
- `pinyin-pro` 联系人拼音分组
- `JhCommon` 通用 UI/工具模块

## 目录结构

```text
.
├── AppScope/                         应用级配置
├── entry/                            主业务模块
│   └── src/main/ets/
│       ├── common/                   用户、聊天、动态、中转服务等公共逻辑
│       ├── pages/chat/               聊天页面
│       ├── pages/login/              登录注册相关页面
│       ├── pages/one/                消息页
│       ├── pages/two/                联系人、好友、群聊页面
│       ├── pages/three/              动态、发现、动态圈页面
│       └── pages/four/               我的、资料、设置页面
├── JhCommon/                         通用组件和工具模块
├── scripts/
│   ├── chat-relay-server.mjs         Node.js 中转服务
│   ├── chat-relay-server.ps1         Windows 启动脚本
│   ├── build-hap.ps1                 本地 HAP 构建脚本
│   └── harmony-env.ps1               Harmony 构建环境脚本
├── build-profile.json5               Harmony 构建配置
├── oh-package.json5                  ohpm 依赖配置
└── hvigorfile.ts                     hvigor 构建入口
```

## 环境要求

- DevEco Studio
- HarmonyOS SDK
- Node.js 18 或更高版本
- Windows PowerShell

本项目已在本机通过以下命令完成 HAP 编译验证：

```powershell
$env:DEVECO_SDK_HOME = "E:\DevEco Studio\sdk"
& "E:\DevEco Studio\tools\hvigor\bin\hvigorw.bat" assembleHap
```

不同电脑的 DevEco 安装路径可能不同，请按自己的安装目录调整。

## 安装依赖

在 DevEco Studio 打开项目后，通常会自动同步 ohpm 依赖。也可以在 DevEco 的 Terminal 中执行：

```powershell
ohpm install
```

如果命令行没有 `ohpm`，请在 DevEco Studio 中执行 Sync，或把 DevEco 的 `tools/ohpm/bin` 加入 PATH。

## 启动中转服务

聊天、联系人、动态圈、头像上传和在线用户依赖本地中转服务。进入项目根目录后执行：

```powershell
powershell -ExecutionPolicy Bypass -File scripts\chat-relay-server.ps1 -HostName 0.0.0.0 -Port 8787
```

启动后服务会监听：

```text
http://<电脑局域网IP>:8787
```

常见地址选择：

- 同一台电脑两个本地项目互测：`http://127.0.0.1:8787`
- 模拟器/真机访问电脑服务：填写电脑对应网卡 IP，例如 `http://192.168.201.1:8787`
- 局域网其他设备访问：填写电脑在同一局域网中的 IPv4 地址

如果连接失败，请检查：

- 中转服务是否正在运行。
- App 设置页中的中转服务地址是否正确。
- Windows 防火墙是否允许 8787 端口。
- VPN 是否改变了当前可访问的网卡地址。
- 模拟器和电脑是否处于同一可访问网络。

## 本地测试流程

1. 启动中转服务。
2. 启动第一个项目实例，注册并登录用户 A。
3. 启动另一个项目实例或另一台设备，注册并登录用户 B。
4. 两端在设置页填写同一个中转服务地址并测试连接。
5. A 在“添加联系人”搜索 B，发送好友申请。
6. B 在“新联系人”中同意申请。
7. A/B 在联系人页打开对方资料，进入聊天页互发文本和图片消息。
8. 进入群聊页创建或加入群聊，测试群消息。
9. 进入动态圈发布图文动态，测试点赞、点赞人显示、评论和删除。
10. 修改头像并保存，返回“我的”页和“动态圈”检查头像是否同步更新。
11. 退出当前账号后注册新账号，确认不会继承旧账号会话和缓存。

## 中转服务数据

中转服务默认会在 `scripts/` 下生成运行数据和上传媒体文件：

```text
scripts/chat-relay-data.json
scripts/chat-relay-media/
```

这些文件属于本机运行数据，不建议提交到 Git 仓库。项目的 `.gitignore` 已默认忽略它们。

## 构建 HAP

如果本机 DevEco 安装在 `E:\DevEco Studio`，可执行：

```powershell
$env:DEVECO_SDK_HOME = "E:\DevEco Studio\sdk"
& "E:\DevEco Studio\tools\hvigor\bin\hvigorw.bat" assembleHap
```

构建产物默认位于：

```text
entry/build/default/outputs/default/entry-default-unsigned.hap
```

如果需要安装到真机，请在 DevEco Studio 中配置签名。

## 注意事项

- 请不要把 `oh_modules/`、`build/`、`.hvigor/`、`.idea/`、中转服务数据文件提交到仓库。
- 上传 GitHub 前建议确认 `scripts/chat-relay-data.json` 中没有个人测试账号、手机号或聊天内容。
- 上传头像和聊天图片会同步到中转服务的 `chat-relay-media/` 目录，云端部署时需要把该目录放在持久化磁盘中。
- 本项目是学习和课程设计用途的聊天工具原型，中转服务未实现生产级鉴权、加密传输和权限控制。

## 后续可扩展方向

- 云服务器部署中转服务。
- WebSocket 实时推送，减少轮询。
- 消息撤回、已读回执、离线消息状态。
- 群成员管理、群公告、群头像。
- 更完整的图片预览、视频和文件消息。
- 服务端鉴权、用户密码加密和 HTTPS。

## License

本项目保留原项目 MIT License。详见 [LICENSE](LICENSE)。
