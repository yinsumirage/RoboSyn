# RoboSyn 协作约定

开始工作前先读 `README.md`、`docs/competition.md`、`docs/roadmap.md` 和最新的
`experiments/` 记录。

## 边界

- `RoboSyn` 保存计划、脚本、自研代码和可审计记录；官方平台使用同级独立仓库
  `RoboSynChallenge`。后者是用户 fork 的唯一工作树：`origin` 指向用户 fork，
  `upstream` 指向官方；不要再建一份官方工作树，也不要复制 OpenPI 源码。
- 远端项目统一放在 `/data/RoboSyn/`：控制仓库、平台、数据和运行产物分别使用
  `control/`、`platform/`、`data/`、`runs/`。原始/转换数据、checkpoint、视频和 runs
  不进 Git。
- 不提交密码、token、私钥、Hugging Face 凭据或带秘密的命令行。
- 不修改 dual4090 的网络、驱动、内核、启动项或其他项目环境。RoboSyn 依赖使用隔离
  容器/环境；安装前记录平台和依赖 commit。

## 远端操作

- 连接使用 `ssh dual4090`。一旦命令含变量、管道、循环、嵌套引号或多行逻辑，必须将
  LF Bash 脚本上传到明确的 `/tmp` 路径，执行后删除同一路径；不要重试复杂 one-liner。
- 运行前检查 GPU 进程、tmux、磁盘和目标路径。默认把两张卡作为独立 worker；没有
  吞吐证据时不启用跨卡模型并行或 DDP。
- 新实验必须使用新的 run root，不覆盖旧日志、状态或部分结果。失败修复使用 `r2/r3`
  或新目录。

## 实验记录粒度

- 一篇 `experiments/*.md` 对应一个里程碑、一个实验问题或一组协议一致的 runs，不对应
  每次小改动。
- 同一里程碑尚未收口时，环境修复、路径调整和补充验证继续更新同一篇记录，并保留日期
  小节；本次初始化阶段统一写入 `2026-08-04-bootstrap.md`。
- 只有目标、数据合同、评测协议或 run family 实质变化，或上一记录已经冻结，才新建文件。
- `runs/` 中的原始日志、status 和结果不可改写；总结记录在标记“已冻结”前可以持续补充。

## 完成定义

- 环境安装完成 = 隔离 import、依赖检查和真实 headless 仿真 smoke 均通过。
- 训练完成 = 退出码 0、checkpoint 可加载、日志无 OOM/NaN/Traceback。
- 评测完成 = 固定 seed 数量完整、成功数可复算、steps/time 有原始证据、视频可解码、
  无残留进程且 GPU 已释放。
- “命令已提交、tmux 已启动、loss 在下降”都不是完成。
