# RoboSyn 协作约定

开始工作前先读 `README.md`、`docs/competition.md`、`docs/roadmap.md` 和最新的
`experience/` 记录。

## 边界

- `RoboSyn` 保存计划、脚本、自研代码和可审计记录；官方平台使用同级独立仓库
  `RoboSynChallenge`，不要嵌套 Git 仓库或复制 OpenPI 源码。
- 原始数据、转换数据、checkpoint、视频和 runs 不进 Git；远端分别放在
  `/data/robosyn_data` 和 `/data/robosyn_runs`。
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

## 完成定义

- 环境安装完成 = 隔离 import、依赖检查和真实 headless 仿真 smoke 均通过。
- 训练完成 = 退出码 0、checkpoint 可加载、日志无 OOM/NaN/Traceback。
- 评测完成 = 固定 seed 数量完整、成功数可复算、steps/time 有原始证据、视频可解码、
  无残留进程且 GPU 已释放。
- “命令已提交、tmux 已启动、loss 在下降”都不是完成。
