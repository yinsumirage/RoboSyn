# 仓库初始化与 dual4090 只读快照

## 目标

建立 RoboSyn 参赛控制仓库，确认 dual4090 和已有 OpenPI 的当前状态；不安装环境、不下载
数据、不占用 GPU。

## 本地结果

- `E:\Desktop\RoboSyn`：初始化控制仓库和阶段计划。
- `E:\Desktop\RoboSynChallenge`：官方仓库浅克隆，`upstream/main` 为
  `56c4f4c8a77ae6004b64d92696cdf9c909761987`，工作树干净。
- 首次完整 clone 在 120 秒内没有收到对象；终止对应 Git 进程后，复用已有 `.git`，通过
  `fetch --depth=1 --filter=blob:none` 成功恢复，没有覆盖用户文件。

## 远端只读证据

执行本仓库 `scripts/remote_snapshot.sh`，时间为 `2026-08-04T01:49:33+08:00`：

- 主机 `node01`，内核 `5.15.0-186-generic`；
- 内存 123 GiB，`/data` 可用 9.5 TiB，根盘可用 396 GiB；
- 两张 `NVIDIA GeForce RTX 4090` 均报告 49,140 MiB 显存；GPU0 仅桌面相关占用，GPU1
  约 19 MiB、无 compute worker；
- GPU 间拓扑为 `PHB`，无 NVLink；
- 无 tmux；远端尚无 `/data/RoboSyn` 或 `/data/RoboSynChallenge`；
- `/home/user/code/openpi` 工作树干净，分支 `arx-pi05`，commit
  `e298228ce71a9dc97d8e828b901213eab09ba500`；
- OpenPI 两个候选 Python 均为 3.11.15，`pi05_base` 约 12 GiB。

## 变更边界

远端只上传并执行了 `/tmp/robosyn-remote-snapshot.sh`，随后删除；无远端持久变更、无 GPU
任务、无环境安装。本地新增官方平台浅克隆和本控制仓库文件。

## 结论

机器资源足以开始 ACT 单任务闭环。π0.5 LoRA 的官方 `>46 GB` 建议在单卡 49,140 MiB
上理论可接近满足，但余量不足以凭规格判断，必须在 ACT 基线完成后单独做显存/吞吐 smoke。
