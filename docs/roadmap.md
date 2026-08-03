# 初版路线：先证明一条完整闭环

目标不是尽快占满两张 GPU，而是在最短时间内得到一个可审计的
`数据 → 训练 → checkpoint → wrapper → clear/random 评测 → 结论` 闭环。

## M0：规则和版本冻结

- [ ] 完成报名；成员名单提交前人工确认。
- [ ] 发送并保存[规则确认邮件](organizer-questions.md)的回复。
- [x] 本地官方平台固定为 `56c4f4c8a77ae6004b64d92696cdf9c909761987`。
- [x] 为本控制仓库配置 `origin`；为平台工作树配置
  `origin=用户 fork`、`upstream=官方仓库`。

门：任务数、提交限制、评分/计时和官方运行资源中的未知项有书面记录；不等待全部回复也可
做本地 smoke，但不据此承诺最终方案。

## M1：远端隔离环境与单 episode 仿真

- [x] 创建 `/data/RoboSyn/{control,platform,data,runs}`，将两个本地仓库分别同步到
  `control/` 和 `platform/`。
- [ ] 单独 clone `EmbodiChain` 并固定 `v0.2.3`；不改现有 OpenPI/Isaac/TRONCamp 环境。
- [ ] 优先使用官方 `dexforce/embodichain:ubuntu22.04-cuda12.8` 容器，镜像和 HTTP
   `extra-index-url` 先记录 digest/实际下载来源。
- [ ] 在物理 GPU1 上运行 import、Vulkan/headless 和
   `click_bell random --max_episodes 1` smoke。

已验证 Docker Engine 29.2.1 和 `nvidia` runtime 注册；这不等于比赛镜像内 GPU、Vulkan
或 headless 仿真已经通过。

门：真实退出码 0、保存一条 LeRobot 轨迹、日志和视频/渲染证据存在、GPU 释放。仅 import
通过不算完成。

## M2：官方 ACT checkpoint 评测闭环

1. 只下载 `ACT_sim_click_bell`。
2. 先各跑 1 个 `clear`、`random` episode，验证 checkpoint、14D action、三相机和视频。
3. 再固定 seed，各跑 5 个 episode；记录逐 episode success、env steps、
   `policy.eval()` 时间和视频。
4. 当前 evaluator 主要把指标打印到日志；第一轮先保存原始 stdout，不提前写结果框架。

门：两组 episode 数完整，成功数可从日志独立复算，视频可解码，无残留 tmux/PID。

## M3：单任务 ACT 训练闭环

1. 只下载 `Sim_click_bell`，先生成 schema 清单；Real 数据只检查，不合并。
2. GPU0 训练，GPU1 保留给稳定 checkpoint 的评测；首轮不做 DDP。
3. 先用少量 steps 验证数据读取、反向传播和 checkpoint 加载，再按实测吞吐决定正式
   80k steps 的 walltime。
4. 正式训练使用新 run root；保存代码 SHA、数据 revision、seed、命令、环境、loss、
   checkpoint 和退出码。
5. 对稳定 checkpoint 运行与 M2 完全相同的固定 seed 评测。

门：不仅训练结束，还要得到 clear/random 的实际 SR、steps、timing、诊断视频和结论。

## M4：十任务 ACT 基线

- 先扩展到已有官方 checkpoint 的 5 项，验证 task-specific wrapper/config。
- 再用各自 Sim 数据训练其余 5 项单任务 ACT。
- 每任务保持独立 manifest、run root 和结果，不把 `open_pan` 混入平均分。
- 等主办方明确汇总协议后再生成官方口径总表；此前同时保留逐任务结果。

门：10 项固定协议结果齐全；失败域能按任务、环境和 OOD 维度定位。

## M5：只对失败域增加复杂度

顺序固定为：

1. 针对 ACT 的具体失败域补 clear/random 合成数据；
2. 在同任务、同 seed、同评测协议下比较 Diffusion Policy；
3. ACT 十任务基线稳定后才评估 π0.5。

π0.5 的 go/no-go smoke 使用单张 49,140 MiB 卡，记录峰值 VRAM、吞吐和 OOM 余量；
两卡无 NVLink，不能把它们当作统一 98 GB 显存。现有
`/home/user/code/openpi@e298228c` 只能复用经接口、数据和权重格式验证的部分。

## run root 最低合同

```text
/data/RoboSyn/runs/<task>-<policy>-<stage>-YYYYMMDD-rN/
├── protocol.txt
├── manifests/
├── scripts/
├── logs/
├── status/
├── results/
└── artifacts/
```

失败 run 不覆盖；只修失败阶段并使用 `r2/r3`。任何“全流程完成”都必须以实际分数、
逐 episode 证据、诊断 trace、资源释放和明确结论收口。
