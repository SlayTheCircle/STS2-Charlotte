# 夏洛蒂动画

战斗场景使用角色独立的 RitsuLib 状态机、Godot AnimationPlayer 和双臂骨骼。肩肘按固定骨长求解手腕，两只手在相机上的握点取自攻击原画。快门在 0.15 秒处举至取景位置，重复攻击从当前高度衔接。上身网格控制髋、颈的姿态。倒下与复活各用五张定格画。切画后，上一姿势在主体后方淡出，倒下用 80 毫秒，起身用 110 毫秒。中途复活衔接当时的主画和虚影透明度。商店与火堆分别使用原画网格循环，场景外壳仍负责原生交互与朝向。

从仓库根目录使用 Bash。完整素材准备会运行骨骼构建脚本，私有站姿、攻击姿态、躯干补画与起落原画由 ART_SOURCE_DIR 提供。起落边界的拍照待机基准来自同一角色骨骼。更新待机造型时，设置 ENDPOINT_PNG 后以标准 Godot 图形后端运行 capture_standing.gd，再重新生成图集。

```bash
source scripts/dev-env.sh
python3 tools/camera_rig/build.py "$ART_SOURCE_DIR"
"$GODOT_EXE" --headless --path assets --import
review="$PWD/local_dev/camera-review/full"
export CAMERA_FRAMES="$review/work/frames"
xvfb-run -a "$GODOT_EXE" --rendering-method gl_compatibility --path assets --script "$PWD/tools/camera_rig/render_review.gd"
python3 tools/camera_rig/review_page.py "$CAMERA_FRAMES" "$review"
python3 tools/camera_rig/serve_review.py --directory "$review"
```

浏览器打开 <http://127.0.0.1:8765/>。倒下与复活预览按 60 fps 采样，可以在同一时刻切换虚影版和原定格版；其余动作按 24 fps 采样。实机截图分别取自对应分支的隔离游戏会话。预览导出逐帧检查托机手与袖口的距离。使用 MOD_PCK 指向实际包，按相同图形后端启动 verify_canvas.gd 可检查前景遮挡、透明度及第二个角色实例。

起落预览默认保留每一帧。显示刷新赶不上目标时播放时间会延长；取消「保留每一帧」可按实际经过时间播放。
