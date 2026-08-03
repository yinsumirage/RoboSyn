# RoboSyn Bench 赛题快照

本页依据用户提供的 2026-08-04 调研材料整理；它是当前规划输入，不代表本仓库已独立
复核所有线上规则。官方平台源码当前固定在 commit
`56c4f4c8a77ae6004b64d92696cdf9c909761987`。

## 正式任务

| 难度 | 任务 |
|---|---|
| Entry-level | `table_rearrangement`、`click_bell`、`water_pouring`、`handle_basket` |
| Mid-level | `items_handover`、`drawer_open_place`、`mixer_operating` |
| High-level | `item_assembly`、`manipulate_pipette`、`sample_loading` |

`open_pan` 存在于真实数据、配置和 ACT 文档中，但不在官网、报告十任务表或合成数据集合
中。在主办方书面确认前，它只作为额外资产，不进入正式平均分。

## 已知评测边界

- 泛化变量：3 种桌面背景、3 种灯光、已见/未见同类物体、2/4/8 个干扰物、3×3
  网格中的未见位置。
- 排名采用字典序：先成功率，再动作步数，再推理时间；没有公开加权总分公式。
- 报告基线为每任务 20 回合、10 任务、最多 1000 action steps，但正式隐藏评测是否沿用
  尚未确认。
- 当前通用 evaluator 计时整个 `policy.eval()`；OpenPI 路径采用另一计时口径，暂不可跨
  模型直接比较 latency。
- 本地评测只用于开发；初赛仿真和决赛真机分数由主办方运行提交物产生。

## 数据合同

| 数据 | 已报告发布量 | 体积 |
|---|---:|---:|
| 10 个正式任务 Sim | 10,000 episodes | 约 80.10 GiB |
| 11 个任务 Real（含 `open_pan`） | 660 episodes | 约 4.79 GiB |

以 `click_bell` 为例，Sim 是 25 FPS、14 维状态/动作，Real 是 10 FPS、32 维状态/动作。
因此 Sim/Real 不得直接 merge。合并前必须逐项核对 feature 名、维度、FPS、夹爪标定、
相机键和 LeRobot 2.1/3.0 版本。Depth、contact 和 outcome 字段也不得假设必然存在。

## 基线选择

| 路线 | 当前判断 |
|---|---|
| ACT | 训练/评测路径完整，5 项有 checkpoint；首选 |
| Diffusion Policy | 路径完整，但显存建议 `>24 GB`；ACT 后再做 matched 比较 |
| π0 / π0.5 | 集成存在，LoRA 建议 `>46 GB`；当前 49,140 MiB 单卡可能可跑但余量小 |
| Motus | 文档和实现未闭合，不进入初版 |

公开 ACT/DP checkpoint 当前仅覆盖 `click_bell`、`drawer_open_place`、
`mixer_operating`、`table_rearrangement`、`water_pouring`。

## 时间线

| 日期 | 事件 |
|---|---|
| 7 月 13 日–10 月 11 日 | 训练期 |
| 10 月 11–18 日 | 仿真初赛 |
| 10 月 18 日 | 公布决赛队伍 |
| 10 月 18 日–11 月 15 日 | 决赛模型更新 |
| 11 月 15 日 | 最终提交并开始真机评测 |
| 12 月上旬 | 颁奖与展示 |

## 提交合同

提交表单需要代码 URL、Hugging Face checkpoint URL、数据来源、依赖/运行说明和是否计入
排行榜。它不是 ZIP、Docker 或即时在线跑分。代码和权重必须长期可访问并固定 revision。

## 主要来源

- [比赛官网](https://robosyn-bench.net/#/home)
- [官方源码](https://github.com/EDEM-AI/RoboSynChallenge)
- [官方文档](https://edem-ai.github.io/RoboSynChallenge/html/)
- [合成数据集合](https://huggingface.co/collections/RoboSynChallenge/sim-data)
- [真实数据集合](https://huggingface.co/collections/RoboSynChallenge/real-data)
- [模型集合](https://huggingface.co/RoboSynChallenge/models)
