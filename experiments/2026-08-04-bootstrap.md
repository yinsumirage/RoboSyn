# 仓库初始化、目录设计与 dual4090 只读快照

状态：已冻结

## 目标

建立 RoboSyn 参赛控制仓库，确认 dual4090 和已有 OpenPI 的当前状态；不安装环境、不下载
数据、不占用 GPU。

## 本地结果

- `E:\Desktop\RoboSyn`：初始化控制仓库和阶段计划。
- `E:\Desktop\RoboSynChallenge`：平台工作树从官方仓库浅克隆，`upstream/main` 为
  `56c4f4c8a77ae6004b64d92696cdf9c909761987`，工作树干净；用户 fork 创建后将其设为
  `origin`，这里不会再保留第二份官方工作树。
- 首次完整 clone 在 120 秒内没有收到对象；终止对应 Git 进程后，复用已有 `.git`，通过
  `fetch --depth=1 --filter=blob:none` 成功恢复，没有覆盖用户文件。

## 远端只读证据

执行本仓库 `scripts/remote_snapshot.sh`，时间为 `2026-08-04T01:49:33+08:00`：

- 主机 `node01`，内核 `5.15.0-186-generic`；
- 内存 123 GiB，`/data` 可用 9.5 TiB，根盘可用 396 GiB；
- 两张 `NVIDIA GeForce RTX 4090` 均报告 49,140 MiB 显存；GPU0 仅桌面相关占用，GPU1
  约 19 MiB、无 compute worker；
- GPU 间拓扑为 `PHB`，无 NVLink；
- 无 tmux；远端尚未创建新的 RoboSyn 项目目录；
- `/home/user/code/openpi` 工作树干净，分支 `arx-pi05`，commit
  `e298228ce71a9dc97d8e828b901213eab09ba500`；
- OpenPI 两个候选 Python 均为 3.11.15，`pi05_base` 约 12 GiB。

## 变更边界

初次快照只上传并执行了 `/tmp/robosyn-remote-snapshot.sh`，随后删除；该阶段无远端持久
变更、无 GPU 任务、无环境安装。本地新增平台工作树和本控制仓库文件。

## 目录与同步设计修订（2026-08-04）

远端所有新内容统一收进一个项目根，避免继续散落在 `/data` 顶层：

```text
/data/RoboSyn/
├── control/   # 本控制仓库
├── platform/  # 用户 fork 的平台工作树
├── data/      # 原始数据与转换副本
└── runs/      # 日志、checkpoint、视频与评测结果
```

保留两个 Git 仓库是为了分开变更频率和责任：`control/` 保存比赛规划、协议和跨平台运行
证据；`platform/` 跟随官方源码并承载实际 policy/adapter 改动。平台侧只有一个 clone，
通过 `origin` 与本地/远端同步，通过 `upstream` 拉取官方更新，不需要额外官方目录。

本次目录修订仍属于初始化里程碑，因此更新本记录，不新建第二篇实验文件。

随后执行并验证：

```bash
mkdir -p -- /data/RoboSyn/control /data/RoboSyn/platform /data/RoboSyn/data /data/RoboSyn/runs
```

远端 `/data/RoboSyn` 顶层恰好包含 `control/`、`platform/`、`data/`、`runs/` 四个空目录。
这是本轮唯一新增的远端持久状态；未 clone 仓库、未安装环境、未下载数据、未占用 GPU。

## Git 与 Docker 前置检查（2026-08-04）

本地同步关系：

- 控制仓库 `origin=https://github.com/yinsumirage/RoboSyn.git`，`main` 已推送；
- 平台仓库 `origin=https://github.com/yinsumirage/RoboSynChallenge.git`；
- 平台 `origin/main`、`upstream/main` 与本地 HEAD 均为
  `56c4f4c8a77ae6004b64d92696cdf9c909761987`。

dual4090 的 Docker Engine/Server 均为 29.2.1，`docker info` 显示 `nvidia` runtime 已注册，
当时 2 个容器均为 stopped。尚未运行具体 CUDA/比赛镜像，因此不能把 runtime 注册写成
GPU 容器 smoke 已通过。

远端 GitHub HTTPS 经现有代理不稳定：一次明确返回
`HTTP/2 stream 1 was not closed cleanly`，强制 HTTP/1.1 后仍长时间卡在
`git-remote-https`。未修改系统代理或全局 Git 配置。恢复路径为：

1. 控制仓库通过本地完整 Git bundle 上传；显式从 `origin/main` checkout 后，本地/远端
   均为 `fc59b3c831386f269af9f2c79bbf6ff3026b4233`；
2. 平台首次 bundle 来自浅克隆，缺少 merge parent `796f9b...`，远端拒绝 checkout；
3. 本地执行 `fetch --unshallow` 后共有 154 commits，再生成完整 bundle，远端成功展开
   2014 个工作树文件并固定为 `56c4f4c8...`；
4. dual4090 已有 GitHub SSH 身份 `Ashnne`，对两个用户仓库的 `ls-remote` 与实际 fetch
   均通过；远端 `origin`/`upstream` 随后切换为 SSH URL，两个仓库设置 `pull.ff=only`。

远端运行副本只用于 fetch/pull 和执行，不作为开发/推送来源。远端临时脚本和 bundle 已
删除；`data/`、`runs/` 仍为空，无环境安装、数据下载或 GPU 任务。

端到端同步以控制仓库 commit `93a622372fd6ab6ea47528abf131f20a2fb1c8b5` 验收：本地
push 到 GitHub 后，dual4090 通过 SSH 执行 `pull --ff-only origin main`，从 `fc59b3c`
快进到 `93a6223`；本地 HEAD、`origin/main` 和远端 HEAD 完全一致，远端工作树干净。

初始化里程碑至此冻结。下一篇记录从 EmbodiChain/容器安装和真实 `click_bell` headless
smoke 开始；该里程碑内的安装修复继续写在同一篇新记录，而不按每次命令拆分。

## 结论

机器资源足以开始 ACT 单任务闭环。π0.5 LoRA 的官方 `>46 GB` 建议在单卡 49,140 MiB
上理论可接近满足，但余量不足以凭规格判断，必须在 ACT 基线完成后单独做显存/吞吐 smoke。
