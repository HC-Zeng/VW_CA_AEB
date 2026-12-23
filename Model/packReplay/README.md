# CA 日志回放使用说明

## 用途与环境

通过 `CA_pack_replay.slx` 回放被测模型 `..\Model\CA.slx`：

- **CAN 输入**：从 BLF 读取，用 DBC 解码；若 BLF 缺少标准帧 `0x385`
  （`MMI_385`），该帧的回放信号使用默认值：`MMI_385_AEBEnable` 和
  `MMI_385_PCWSwitch` 均为 2，其余为 0，并显示警告。其他 CAN 输入不从 PACK 推测或补造。
- **非 CAN 输入**：从 PACK 的 `CaHdlr/activesafety`、`SF/EgoVehicleState`、
  `SF/FrontObject`、`Veh/swp1` 提取。
- `..\replay\CA_replay_inputs.mat` 提供结构、类型模板和未映射的非 CAN 字段默认值。

已验证环境：MATLAB R2024b Update 9，需 Simulink、Vehicle Network Toolbox，
以及 CA 模型自身依赖的 AUTOSAR 等产品和许可证。
请保留仓库目录结构，初始化依赖上一级目录的 `CA_init.m` 及其子目录。

## 最简单的启动方法

1. 打开 MATLAB，将当前文件夹切换到本 `packReplay` 目录。
2. 将同一次录制的 **一个 `.pack`、一个同名 `.blf`** 和 **一个 `.dbc`**
   放入此目录。例如 `recording.pack`、`recording.blf`、`vehicle.dbc`。
3. 在命令窗口执行：

   ```matlab
   simOut = run_CA_pack_replay;
   ```

   也可在编辑器打开 `run_CA_pack_replay.m`，直接点击“运行”。

**不需要手动先运行 `CA_init.m`。** 程序会自动在 MATLAB 基础工作区执行
初始化、准备 `CAReplay_*` 输入、打开回放模型并完成仿真。
仿真结束时间由日志时长自动设置。需要保留返回结果时，推荐使用上面的
`simOut = ...` 命令。

无参数调用始终搜索**本函数所在目录**，不依赖固定录制文件名。
此目录没有 PACK 或存在多个 PACK 时会明确报错，不会自动选择第一个或最新文件。

## 多份日志或文件位于其他目录

显式指定 PACK 路径：

```matlab
simOut = run_CA_pack_replay("D:\logs\recording.pack");
```

此时默认使用 `D:\logs\recording.blf` 和 `D:\logs` 中唯一的 DBC。
若 BLF 不同名或 DBC 不唯一，可传入全部路径：

```matlab
simOut = run_CA_pack_replay( ...
    "D:\logs\recording.pack", ...
    "D:\logs\vehicle_can.blf", ...
    "D:\database\vehicle.dbc");
```

若只需指定 DBC，第二个参数用空字符串表示默认同名 BLF：

```matlab
simOut = run_CA_pack_replay( ...
    "D:\logs\recording.pack", "", "D:\database\vehicle.dbc");
```

若 MATLAB 当前文件夹不在本目录，先 `addpath` 本目录，再调用函数。
建议显式路径使用绝对路径，避免相对路径歧义。

## 只准备输入，不立即仿真

```matlab
replay = prepare_CA_pack_replay("D:\logs\recording.pack");
```

该函数同样支持可选的 BLF、DBC 路径。成功后，输入已写入基础工作区；
可打开 `CA_pack_replay.slx`，将 Stop Time 设置为 `CAReplay_StopTime`，再点击运行。
`CAReplaySourcePACK`、`CAReplaySourceBLF`、`CAReplaySourceDBC` 记录所用文件。

## 常见报错

| 报错/现象 | 处理方法 |
|---|---|
| `CAReplay:PACKSelection` | 本目录必须恰好有一个 PACK，或显式传入 PACK 路径。 |
| 找不到 BLF | 确认 BLF 与 PACK 同目录、同名，或显式传入 BLF 路径。 |
| `CAReplay:DBCSelection` | PACK 所在目录必须恰好有一个 DBC，或显式传入 DBC 路径。 |
| `CAReplay:MissingCANSignal` | 检查 BLF 是否含所需原始帧、DBC 是否匹配。除缺少 `0x385` 帧时使用上述默认值外，不会补零、沿用旧值或改映射来继续仿真。 |
| `CAReplay:MissingTopic` / PACK 长度或参数校验错误 | 检查 PACK 是否含四个必需主题且载荷版本匹配。 |
| CAN 通道数或 DBC 复用方式不支持 | 当前要求 BLF 恰好有一个 CAN 通道，不支持扩展/分层复用 DBC。 |
| 初始化函数找不到或许可证错误 | 检查完整仓库目录和所需产品，不要仅复制本目录单独使用。 |

**准备失败后不要直接点击模型运行。** 初始化可能已向工作区加载模板，
也可能仍有上次回放的变量；应修正数据后重新执行入口，并确认出现
`Prepared CA PACK replay`、帧数和结束时间输出。

## 使用边界

- 入口不保存或修改被测 `CA.slx` 文件。已有初始化会加载该模型，并在内存中
  设置回放所需的单实例模型引用配置；不要把它误当成需要保存的算法修改。
- `Veh/swp1` 当前映射八个车辆参数，偏移根据现有载荷推断并做物理范围校验，
  尚未用正式接口定义确认；其余未映射非 CAN 字段保持模板默认值。
- PACK 和 BLF 分别按各自起始时间归零，尚未验证跨文件时钟的严格同步。
  应使用同一次录制的配套文件；不要据此宣称已完成严格时间对齐。
