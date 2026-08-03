#!/usr/bin/env bash
set -Eeuo pipefail

echo '# host'
hostname
date -Is
uname -srmo

echo '# resources'
uptime
free -h
df -h / /data
nvidia-smi --query-gpu=index,name,memory.total,memory.used,utilization.gpu,pstate --format=csv,noheader

echo '# docker'
docker version --format 'client={{.Client.Version}} server={{.Server.Version}}'
docker info --format 'default_runtime={{.DefaultRuntime}} runtimes={{range $name, $_ := .Runtimes}}{{$name}} {{end}}'

echo '# compute processes'
nvidia-smi --query-compute-apps=gpu_uuid,pid,used_memory,name --format=csv,noheader || true

echo '# tmux'
tmux list-sessions 2>/dev/null || true

echo '# repositories'
for repo in /data/RoboSyn/control /data/RoboSyn/platform /home/user/code/openpi; do
  if [[ -d "$repo/.git" ]]; then
    echo "## $repo"
    git -C "$repo" status --short --branch | sed -n '1,20p'
    git -C "$repo" rev-parse HEAD
  else
    echo "missing: $repo"
  fi
done

echo '# OpenPI assets'
for path in \
  /home/user/code/openpi/.venv/bin/python \
  /home/user/miniconda3/envs/openpi-jax/bin/python \
  /home/user/.cache/openpi/openpi-assets/checkpoints/pi05_base; do
  if [[ -e "$path" ]]; then
    if [[ -x "$path" && "$path" == */bin/python ]]; then
      "$path" -V
    else
      du -sh "$path"
    fi
  else
    echo "missing: $path"
  fi
done
