# RoboSyn

RoboSyn Bench 参赛控制仓库。这里保存计划、协议、运行脚本和实验事实；官方平台源码、
OpenPI、大型数据、checkpoint 和运行产物保持独立。

## 当前决定

- 首个闭环：`click_bell` + 官方 ACT checkpoint + `clear/random` 本地评测。
- 首个训练闭环：只用同构的官方 Sim 数据训练单任务 ACT，再做固定 seed 评测。
- 在 schema 对齐前不合并 Sim/Real；`open_pan` 暂不计入正式 10 项。
- ACT 十任务基线稳定前不把 DP、π0.5 或额外合成数据放到主线。
- 本地结果只用于开发，正式分数由主办方运行提交物产生。

## 仓库入口

- [赛题事实与未决规则](docs/competition.md)
- [分阶段路线与完成门](docs/roadmap.md)
- [给主办方的确认邮件](docs/organizer-questions.md)
- [实验记录索引](experience/README.md)
- [dual4090 只读快照脚本](scripts/remote_snapshot.sh)

## 工作区拓扑

| 位置 | 用途 |
|---|---|
| `E:\Desktop\RoboSyn` | 本控制仓库；本地开发事实来源 |
| `E:\Desktop\RoboSynChallenge` | 官方平台浅克隆；`upstream` 指向官方仓库 |
| `/data/RoboSyn` | 远端控制仓库，后续由本地私有 `origin` 同步 |
| `/data/RoboSynChallenge` | 远端官方平台运行克隆 |
| `/data/robosyn_data` | 数据和转换副本，不进 Git |
| `/data/robosyn_runs` | 日志、checkpoint、视频和评测结果，不进 Git |
| `/home/user/code/openpi` | 已有 OpenPI 仓库，保持独立，后续只复用经验证的资产 |

当前仓库只创建已有明确用途的 `docs/`、`scripts/` 和 `experience/`。等第一段自研代码
出现时再创建 `src/` 和对应检查，不预建空框架。

## 当前状态（2026-08-04）

- 官方平台本地固定在 `56c4f4c8a77ae6004b64d92696cdf9c909761987`。
- dual4090 只读检查通过；两张卡均报告 `49140 MiB`，GPU1 当时空闲。
- 远端尚无 `/data/RoboSyn` 或 `/data/RoboSynChallenge`。
- 尚未安装 RoboSyn 环境、下载比赛数据、启动训练或产出本地分数。
