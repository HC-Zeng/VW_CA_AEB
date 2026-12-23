# AEB 停车保持信号诊断

## 结论与边界

当前 8 s 场景可以正常完成，问题不是仿真时间不足。原始 CA 文件没有修改，
文件校验值与诊断前一致，模型 Dirty 为 off。所有适配器门槛试改已经撤回。
没有用外部三秒脉冲替代 `HPCADAS_AEBLVehiclehold`。

在保持真实静止反馈、不屏蔽安全禁止条件的前提下，未找到能解决该冲突的
CarMaker 配置。需要调整 CA 内的状态交接逻辑；以下建议未实施。

## 运行证据

内部信号在临时诊断副本上记录，原始 CA 未开启日志或修改逻辑。
诊断副本的逻辑与原始模型相同，包装模型随后恢复引用原始 CA。
证据保存在 `results/CA_hold_diagnosis.mat` 的 `CA_HoldDiagnosis` 中。

| 信号 | 3.925 s | 3.950 s |
| --- | ---: | ---: |
| 车速 | 0.58574 km/h | 0.29172 km/h |
| `StandstillReq`，保持管理器输出 | 0 | 1 |
| `ActvToInh`，Active 转禁止条件 | 0 | 1 |
| `NoActv`，普通威胁撤销条件 | 0 | 0 |
| `SpeedDrop`，车速下降退出条件 | 0 | 0 |
| `ChartHold`，状态机保持输出 | 0 | 0 |
| `HPCADAS_AEBMode` | 3，FullBrk | 5，Pas |

该运行中原始 CAN 保持信号最大值为 0。车速降到很低后驾驶员定速控制再次
加速，不能把仿真结束清理时的零速帧当成持续停车。

## 根因

1. 外部适配器在 `speed < 0.1 m/s` 时发送
   `ESC_220_VehicleStandstill = 1`。InputHandler/Subsystem5 将原始值与 1
   比较，得到 `IBC_Vehiclestandstill = true`，解码正常。
2. `CA_S_sys/PreProcessorMdl/DrvrDirCalc` 对应的方向计算函数，SID 为 `CA:2536`。
   它要求 `DirSumFwd >= WhlCntThd && IBC_Vehiclestandstill == false`
   才允许 `DrvrDirFwd = true`。因此静止反馈到来时，即使四轮方向仍为前进，
   `DrvrDirFwd` 也必定变为 false。
3. `CA_S_sys/CmbbCdnMgn` 将 `VehDrvrDirFwd` 取反后，接入
   `Vector Concatenate3` 的第 4 项，参与 Active 转禁止条件的或归约。
   对应路径的 SID 为 `CA:235` -> `CA:308` -> `CA:374` -> `CA:305`
   -> `CA:371` -> 输出 `CA:427`。静止因此触发 `CdnActvToPas`。
4. `CA_S_sys/CmbbThreatCdnMgn/AEBTrigAssessmentMgn/AEBStdStlMgn`
   在同一时刻已经输出停车保持请求。其停车判断为：
   “车速不高于 1 km/h 持续 0.1 s”或“IBC 静止反馈为真”，再结合此前的
   PreBrk、FullBrk 或 Stdstl 状态。这里是或关系，不是两个停车条件都要满足。
5. `CA_S_sys/AEB_StateMachine` 的 Active 父状态存在通向 Inhibit 的
   转移，Stateflow 转移 SSID 为 36。它包含 `CdnActvToPas == true`。
   父状态外出转移优先于子状态转移求值，因此先退出 Active，来不及通过
   SSID 43/44 进入 Standstill，更不会执行其中的 `AEBStdstl = true`。

将外部 ESC 静止门槛临时改为 1 km/h 后重新运行，保持输出仍为 0。
提前发送真实静止反馈只会提前遇到上述方向禁止冲突，故已撤回该试改。

## 建议的 CA 修改，未实施

### 1. 区分进入 AEB 的方向条件和停车保持的方向条件

保留进入 AEB 制动时的前进要求。只调整 `CmbbCdnMgn` 中 Active 转禁止
向量的第 4 项，不要修改所有状态共同使用的 `DrvrDirFwd` 定义。

可增加静止反馈及制动/保持状态输入，形成专用的方向禁止条件：

```text
StopHandoverAllowed = IBC_Vehiclestandstill
    && (AEBState == PreBrk || AEBState == FullBrk || AEBState == Stdstl)
DirectionInhibitForActive = !DrvrDirFwd && !StopHandoverAllowed
```

用 `DirectionInhibitForActive` 替换上述第 4 项。其他禁止项，例如驾驶员接管、
档位、车门、安全带、ESC 可用性等应继续独立生效，不要整体屏蔽
`CdnActvToPas`。状态回馈应采用现有延迟模式，避免新增代数环。

### 2. 保持状态不要被普通威胁撤销提前结束

这是静态审查发现的后续风险，不是本次 3.950 s 退出的实际触发项。
父状态 SSID 36 还无条件包含 `CdnActvToStdby`，它来自 `AEB_NoActv`。
在真正持续零速后，普通制动触发可能因相对速度完成判断而复位；若保持阶段
继续响应该撤销条件，即使第一处修好，也可能不能保持完整三秒。

建议把该项限定到“仍处于普通制动，且没有停车交接请求”的阶段，例如：

```text
NormalThreatRelease = CdnActvToStdby && !AEBStdstl && !CdnStdstl
```

仅用它替换 SSID 36 中单独的 `CdnActvToStdby` 项，不要改成屏蔽所有退出。
保留 `AbortStdStlReq`、适用的安全禁止、故障中止，以及 `TiHold >= single(3)`。
现有 `(TiActv >= single(4) && AEBStdstl == false)` 已区分保持阶段。

### 3. 修改后的验收

以原始 CAN 的上升沿至下降沿衡量三秒，允许一个 25 ms 周期的离散误差。
确认 Standstill 状态实际进入、车辆物理停止且净距为正，并验证驾驶员接管、
倒车及安全禁止仍能中止保持。本次没有修改 CA，因此未声称三秒保持已通过。

包装模型原有的制动保持锁存一旦触发会持续到仿真结束。它不产生 CA 原始
保持信号，也不能用来证明三秒时长；验证时必须看原始 CAN，不能只看踏板。