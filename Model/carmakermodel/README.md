# 基于 CA 模型引用的 CarMaker 工程

## FCW 与 AEB 联合测试

外部 `Ideal_SOC_Adapter` 已补齐 FCW 上游信号，原始 `CA.slx` 不修改：

- `HmiConfig_fcw_sw = 1`，使用正常 HMI 使能路径，不强制修改 CA 标定。
- `fcw_flag.FCW_State = 1`，表示上游 FCW 可用。
- 对当前静止、同车道目标，净距为正、车速大于 0.1 m/s 且 TTC 小于 4 s 时，
  `fcw_flag.FCW_WarningState = 2`，否则为 0。编码 2 表示静止车辆危险。
- `fcw_flag.FCW_TargetId = 1`；`fcw_dev.FCW_TTC` 更新实际计算 TTC，
  `fcw_dev.FCW_TTCThres = 4`。不合成潜在或急迫等级，不锁存 FCW 请求。
- 原有 TTC 小于 3 s 的 AEB 请求与 AEB 锁存保留不变。

4 s 是理想上游 SOC 请求的门槛，不是对 CA 内部预警标定的覆盖。
CA 仍独立检查内部 TTC、车辆条件、冷却和去抖，因此实际进入 PreWarn
可以晚于 SOC 请求。这个适配器仍只适用于本文的直线静止目标场景。

工程只保留一个 `CA_FCW_AEB_30kph_Stationary` 场景，
由 `run_CA_CarMaker.m` 启动，`show_CA_results.m` 统一报告。
静止目标初始位置为 70 m，自车位置为 20 m、初速为 30 km/h，
初始净距约 45.72 m、初始 TTC 约 5.49 s，时限为 8 s。
一次运行覆盖无预警、TTC 跌破 4 s 的 SOC 请求、CA 实际 FCW、AEB 制动，
不再按功能分别启动。旧分离启动和结果脚本已移除，历史日志仍保留。

联合场景的实测结果为：总时长 8.002 s，SOC FCW 请求首次出现在 1.750 s，
CA 在 3.650 至 4.700 s 输出 PreWarn，首次预警 TTC 为 2.0305 s，
首次 AEB 请求为 4.725 s，最小净距为 0.6138 m；
4 s 门槛前无 SOC 请求、门槛后有请求、FCW 早于 AEB 的检查均通过。
统一日志为 `results/CA_FCW_AEB_30kph_Stationary.mat`，
统一曲线为 `results/CA_FCW_AEB_30kph_Stationary.png`。

包装模型新增 `FCW_Mode_And_Warning` Scope，以及 `CM_CA_soc` 输入日志。
`out.CM_CA_can.FSC_FCW_Mode` 直接取自状态机 `FCWState`：
0=Off、1=Pas、2=Stdby、3=PreWarn、4=Err。状态机进入 PreWarn 时，
第二个输出 `PreWarn` 同时置为 true。

注意：原始 CA 将 `FSC_FCW_Warming` 接到 `Constant6 = 0`，
并非接到状态机的 `PreWarn`。因此它在 FCW 已激活时仍为 0，
不能用它验收状态机是否进入预警。本次没有在外部伪造这个 CAN 告警字段，
也没有修改 CA 内的常量接线；请观察模式值 3。

## 当前状态

场景已由用户调整为 8 s，当前 CA 版本存在停车保持交接条件冲突，
`HPCADAS_AEBLVehiclehold` 没有输出。原始 CA 未作修改。
根因、运行证据和未实施的 CA 修改建议见 [停车保持诊断](AEB_hold_diagnosis.md)。

## 此前 6 s 基线结果

此前分离版本已正常完成仿真。包装模型的更新编译、
连接完整性和 Stateflow 静态检查均通过；MATLAB 入口、初始化和结果脚本
均无 Code Analyzer 问题。原始 CA 模型保持不变。
以下为此前 6 s 版本的测量值，不代表用户更新后的 8 s 版本已通过：

| 指标 | 实测结果 |
| --- | ---: |
| 实际仿真时长 | 6.002 s |
| 自车初始速度 | 30.000 km/h |
| 初始净距 | 25.720 m |
| CA 首次制动请求时间 | 2.300 s |
| 最小净距 | 0.6138 m |
| 仿真结束清理前的最终车速 | 0.0014 km/h |
| 最小请求加速度 | -6.9488 m/s^2 |
| 最大施加制动踏板值 | 0.6949 |
| 目标车辆纵向移动距离 | 0 m |
| 最大相对横向偏移 | 小于 0.001 m |
| 纵向闭环冒烟测试结果 | 通过 |

该通过结果建立在下文所述的理想上游输入和执行器假设之上，
不代表量产 AEB 验收通过。

## 打开与运行

已验证的工具链为 MATLAB/Simulink R2024b、CarMaker for Simulink 14.1.2，
以及已配置的 MinGW-w64 编译器。脚本预期的 CarMaker 安装路径为
`C:\IPG\carmaker\win64-14.1.2`。

在 MATLAB 中进入本工程根目录，运行：

```matlab
run('run_CA_CarMaker.m')
```

该唯一启动入口调用 `start_CA_CarMaker.m` 初始化原始 CA 总线和标定参数、
初始化 CM4SL、打开
`src_cm4sl/CA_CarMaker.slx`，并在 CarMaker 中加载
`CA_FCW_AEB_30kph_Stationary`，通过 CarMaker 原生握手自动启动。

仿真运行期间不要重新执行初始化脚本。不要直接使用裸 `sim()` 调用启动，
因为本工程需要原生 TestRun 准备和启动握手流程。

仿真停止后运行：

```matlab
run(fullfile(projectFolder, 'show_CA_results.m'))
```

结果脚本打印一个 `CA_summary`，同时检查 FCW 门槛与 FCW 早于 AEB，
并汇总制动、净距和持续停车结果。实际仿真输出和车速、净距、制动曲线
统一保存到 `results/`；车速曲线标出首次 FCW 和 AEB 时刻。
脚本拒绝零时长的启动失败数据，只有完整运行场景才可能判定停车通过，
并在评估车速时排除仿真结束清理或复位产生的末尾数据帧。
界面日志可能保留此前的启动失败记录，应查看最新一组 SIM_START/SIM_END。

## 场景设置

- 平直道路长 1000 m，单条行驶车道宽 5 m。
- 自车使用原生 Examples/DemoCar，初速 30 km/h，初始路线位置为 20 m。
- 目标为名为 T00 的静止乘用车，初始路线位置为 70 m，车道中心偏移为 0，
  车长 4.28 m、车宽 1.82 m。
- 初始保险杠间净距为 45.72 m，初始 TTC 约 5.49 s。
- 禁用驾驶员模型对交通目标的预判，避免普通驾驶员跟车制动代替 CA 干预。
- TestRun 时限为 8 s。Simulink 的 StopTime 与原生模板一样保持无限，
  正常结束由 CarMaker 控制。

## 模型与信号约定

`CA_Reference` 以普通仿真模式引用原始 `../Model/CA.slx`。
原始模型及其标定参数均未修改。包装模型步长为 1 ms，
CA 函数调用接口和理想适配器周期均为 25 ms。

适配器为现有九路 CA 输入总线提供初始化默认值，并更新车速、加速度、
目标距离和上游 FCW、AEB 请求。VehBusIn 中的车速单位为 km/h，
自车状态和目标状态中的速度单位为 m/s。
静止目标的速度是绝对速度 0，而不是自车速度的负值。
目标 ID/visionId 为 1，跟踪状态为 Upd，置信度为 BrkgRelbl，
目标参考点为物体中心。

纵向几何计算使用 `Car.Fr1.tx`（自车后端参考系位置）和 `Traffic.T00.tx`
（模板偏移设为 0 的目标参考位置）。DemoCar 的车头 x 坐标为 4.28 m，
后轴 x 坐标为 0.863 m，目标半车长为 2.14 m。

净距 = 目标后端 x 坐标 - 自车后端参考系 x 坐标 - 4.28 m。
目标 longPosition 表示从自车后轴到目标中心的纵向距离。
该简化适配器仅适用于上述直线、车辆对齐的场景。

## 验证范围与限制

本工程是最小化的 CA 控制及状态机闭环冒烟测试，
不是完整的感知或 SoC AEB 验证。CA 使用上游主动安全决策；
理想适配器合成 DRT TTC，并在净距为正且 TTC 小于 3 s 时请求 AEB。
随后将合成的 AEB 状态和等级锁存到本次仿真结束，避免车速接近零、
TTC 趋于无穷大时，在停车过程中撤销上游请求。
每次仿真进入图表状态时复位该锁存。CA 自身的使能和触发逻辑保持不变。

当前 8 s 场景已正常运行至 8.002 s，用户的场景时长设置保留不变。
结果脚本中的 `FullScenarioCompleted` 按完整 8 s 场景判定，
允许最多 0.01 s 的结束采样误差。`FCWAndAEBSequencePassed` 检查联合时序，
`StoppedWithPositiveGap` 独立检查结束清理前最后 0.5 s 的持续低速，
不能把联合时序通过等同于原始 CA 保持制动输出或长时间停车保持通过。

执行器采用简化映射：

`brakingPedal = saturate((-HPCADAS_AEBTargetDec / 10) * HPCADAS_AEBDecCtrl, 0, 1)`

`holdLatch(k) = max(double(HPCADAS_AEBLVehiclehold(k)), holdLatch(k-1))`

`pedal = max(brakingPedal, 0.3 * holdLatch)`

制动踏板值通过显式的 CarMaker 和 VehicleControl 输入端口传递，
在车辆及制动模型计算之前，将 `max(native brake, CA pedal)` 接入模板的
VhclCtrl.Brake 总线。不使用根层无同步的 DM.Brake 字典写入，
因为 DrivMan/VehicleControl 可能覆盖该值。

CA 踏板值大于 0.001 时，将 VhclCtrl.Gas 命令置为 0；
否则透传原驾驶员模型的油门命令。记录的踏板值包含 CA 保持制动映射，
不只是动态减速度请求。

保持锁存在每次 Simulink 仿真开始时复位，并在触发后持续到本次仿真结束。
这是无驾驶员接管场景下明确采用的测试夹具假设：CA 可能仅短时输出保持请求，
而定速驾驶员模型不应在 AEB 停车后重新加速。
这不是量产制动释放或驾驶员接管逻辑，也不是经过标定的加速度控制器或量产制动 ECU 接口。

StoppedWithPositiveGap 要求目标静止且与自车对齐、最小净距为正、
CA 产生制动请求，并在仿真结束清理前持续保持低车速。
它是纵向冒烟测试指标，不是正式的碰撞、NCAP、鲁棒性或长时间停车保持评估。
CA 内部已有警告保持原样，未作修改。