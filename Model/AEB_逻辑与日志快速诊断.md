# CA AEB 逻辑与日志快速诊断

## 1. 用途与基线

本文是后续 AEB 不触发分析的模型侧操作手册，用于两类工作：

1. 解释当前测试中 `CA.slx` 的 AEB 为什么没有触发。
2. 后续拿到新的 `.pack/.vin` 日志时，按固定顺序快速定位第一个阻断条件。

### 1.1 判定原则

诊断结论以当前 `CA.slx` 的实际实现和当前生效标定为准：

1. 先计算模型真实条件，不使用需求中的速度域、TTC 或功能描述代替模型判断。
2. 需求只在模型根因已经确定后用于输出“模型与需求是否一致”的独立差异项。
3. 每次分析先计算 `CA.slx` SHA256；与本文基线不同时，重新读取相关子系统和
   Stateflow，不能直接套用本文门限或条件组合。
4. `Release/src/CA.c` 只用于辅助定位变量，不是当前模型的权威来源。若生成代码与
   `CA.slx` 不一致，以 `CA.slx` 为准。例如当前模型 Stateflow 的保持退出是 3 s，
   已生成代码中仍可看到旧值，说明生成代码可能落后于模型。
5. 标定值必须通过当前模型工作区解析；不能只读取脚本文本后假设该值一定生效。

后续结论必须区分三种证据：

- **已证明**：日志原始量和模型门限足以直接计算。
- **估算**：缺少模型内部量，使用运动学或近似车辆参数计算。
- **不可判断**：`.pack/.vin` 没有对应输入或内部量，必须补采集或回放模型。

分析基线：

- 模型：[Model/CA.slx](Model/CA.slx)
- 模型 SHA256：`B74B72CB4F2AC90301B6588972339C27F902F86B95465B46C73D22C2D70FF942`
- 标定：[Cal/CA_Cal.m](Cal/CA_Cal.m)
- 本次日志：`AEBlog/AEB_20261112_20261112_135033_000.*`
- MATLAB：R2024b；模型周期 `SampleTi = 0.025 s`

本文只解释现有模型和现有日志，不修改模型。模型文件在分析前已经处于工作区修改状态。

## 2. 本次不触发结论

### 2.1 结论

本次 AEB 不触发是符合当前输入和当前标定的结果，不是状态机已经收到触发请求但输出失败。

最早的阻断发生在 `AEBTrigCdnMgn`：

- 目标是行人：`DRT_ID = 7`，融合目标 `visionId = 7`，`ObjectClass7.Ped = 4`。
- 目标有效期间自车最高速度约 `5.749 m/s = 20.70 km/h`；最小 TTC 时自车速度约 `3.743 m/s = 13.48 km/h`。
- 当前模型低速有效门控在 3/4 km/h 间回差，高速禁止门控在 150/151 km/h 间
  回差；本次危险阶段速度通过模型速度门控，速度不是首个阻断条件。
- 日志最小 `DRT_TTC = 0.998 s`。
- 同一时刻模型按运动 VRU 标定计算的预制动 TTC 门限约为 `0.813 s`，全制动 TTC 门限约为 `0.725 s`。
- 模型使用严格小于：`DRT_TTC < TTC门限`。因此预制动和全制动 TTC 条件均为假。
- 目标有效且能与融合目标对齐的 577 个样本中，预制动 TTC 条件满足次数为 0，全制动 TTC 条件满足次数为 0。
- `AEBTrigCdnMgn` 对每一级制动都要求 `TTC条件 AND BTN条件`，不是二选一。TTC 条件已经为假，AEB 必然不能进入 PreBrk 或 FullBrk。
- 当前 `Ke_CA_UseSocAebLvl = 1`，模型还要求 SOC `AEB_Level > 0`。最低 TTC
  阶段日志为 `AEB_State=1、AEB_Level=1`，该双确认条件已经通过，不是首个阻断。

### 2.2 最危险样本

| 项目 | 日志值 | 模型门限/判断 |
| --- | ---: | --- |
| 相对时间 | 15.626 s | 从 `ACTIVESAFETY/activesafety` 首帧起算 |
| DRT ID / 类别 | 7 / Ped(4) | `PrimObjSelected` 用 `visionId == DRT_ID` 选目标 |
| 自车速度 | 3.743 m/s，13.48 km/h | 通过当前模型 4~150 km/h 进入窗口 |
| 目标纵向速度 | 0.616 m/s | 高于模型静止判定 0.27 m/s，按运动 VRU 取表 |
| 目标纵向位置 | 6.939 m | 融合目标参考点位置 |
| 相对速度 | 约 11.26 km/h | TTC 查表输入 |
| DRT TTC | 0.998 s | 日志输入 |
| PreBrk TTC 门限 | 约 0.813 s | `0.8 @ 10 km/h` 与 `0.85 @ 15 km/h` 插值 |
| FullBrk TTC 门限 | 约 0.725 s | `0.7 @ 10 km/h` 与 `0.8 @ 15 km/h` 插值 |
| PreBrk TTC 条件 | false | `0.998 < 0.813` 不成立 |
| FullBrk TTC 条件 | false | `0.998 < 0.725` 不成立 |

按简单相对运动估算，该时刻所需减速度约 `-2.18 m/s²`，而预制动 BTN 门限约为
`-3.39 m/s²`，也没有达到预制动强度。该项是辅助估算，因为模型中的精确
`Me_CA_CurrBTNReq` 还包含车辆前后悬、目标参考点和安全距离修正；本次根因不依赖
该估算，TTC 条件本身已经足以阻止触发。

## 3. 日志文件说明

本次 `.blf` 不是有效 CAN 数据源：

- `blfinfo` 显示 457 个容器对象，但 `ChannelList` 为 0 行。
- `blfread` 返回空 cell，没有 CAN/CAN FD 通道。
- 真正的结构化信号位于 `.pack` 和 `.vin`。

本次 `.pack` 中与 CA 诊断直接相关的 topic：

| Topic | 样本数 | 载荷大小 | 用途 |
| --- | ---: | ---: | --- |
| `ACTIVESAFETY/activesafety` | 1122 | 512 B | SOC AEB/FCW 标志、DRT TTC、DRT ID/类别 |
| `SF/EgoVehicleState` | 865 | 44 B | 自车纵向速度、加速度、横摆率、有效位 |
| `SF/FrontObject` | 864 | 4496 B | 32 个融合目标的属性和状态 |
| `TOS/LongCtrlObjInfo` | 887 | 236 B | TOS 选中的纵向目标，可用于交叉核对 |
| `Veh/vehinfo` | 902 | 168 B | 车辆原始状态 |

`.pack` 的帧格式由工程自带的 `mos-pack` 接口定义。后续分析时应优先检查 topic
和载荷大小是否与本文一致；结构版本变化时不能继续硬套旧偏移。

### 3.1 `.pack/.vin` 容器读取规则

当前容器可以按以下方式顺序读取：

```text
file magic: uint32 little-endian，当前为 0x1309

while not EOF:
    frameStart = current position
    frameSize = uint32
    infoSize  = uint32
    extSize   = uint32
    genTs     = uint64
    domain    = uint32
    topic     = zero-terminated UTF-8 string

    dataSection = frameStart + 4 + infoSize
    blockIndex  = uint32 at dataSection
    dataSize    = uint32 at dataSection + 4
    payload     = dataSize bytes at dataSection + 8

    nextFrame = frameStart + 4 + frameSize
```

不要用全文件字符串扫描代替帧解析。先输出 topic、样本数、首末时间戳、payload
大小分布；同一 topic 出现多个 payload 大小时，要先判断版本或变长载荷。

关键 topic 按 `genTs` 最近邻对齐。本次使用不超过 100 ms 的容差；新日志应先根据
各 topic 实际周期调整容差，并在结果中报告最大/中位对齐误差。

payload 结构应从当前工程接口头文件计算 `sizeof/offsetof`。只有 payload 大小与
已知结构大小及尾部元数据一致时，才可使用下表偏移。

本次版本中使用的关键字段：

| Topic | 字段 | 载荷内偏移 |
| --- | --- | ---: |
| `ACTIVESAFETY/activesafety` | `SOC_AEB_Flag.AEB_State` | 28 |
| `ACTIVESAFETY/activesafety` | `SOC_DRT.DRT_TTC` | 40，float32 |
| `ACTIVESAFETY/activesafety` | `SOC_DRT.DRT_ID` | 44 |
| `ACTIVESAFETY/activesafety` | `SOC_DRT.DRT_ObjectClass` | 45 |
| `SF/EgoVehicleState` | `VLgt` | 0，float32 |
| `SF/EgoVehicleState` | `ALgt` | 4，float32 |
| `SF/FrontObject` | `Properties[i].visionId` | `i*100 + 84` |
| `SF/FrontObject` | `Properties[i].cmsConfidence` | `i*100 + 12` |
| `SF/FrontObject` | `Properties[i].existenceConfidence` | `i*100 + 28`，float32 |
| `SF/FrontObject` | `Properties[i].type` | `i*100 + 83` |
| `SF/FrontObject` | `States[i].longPosition` | `3204 + i*40 + 28`，float32 |
| `SF/FrontObject` | `States[i].longVelocity` | `3204 + i*40 + 32`，float32 |
| `SF/FrontObject` | `States[i].speed` | `3204 + i*40 + 36`，float32 |

## 4. CA AEB 主逻辑

### 4.1 总体数据流

```text
Ia_ME_ActiveSafetyFromSOC_DE
Ia_SF_FusedFrontObject_DE
Ia_SF_HostVehicleState_DE
Ia_VehHdlr_VehBusIn_DE
Ia_IPC_HmiConfigFromDDS_DE
          |
          v
InputHandler
  - 解码车速、油门、挡位、制动、转向、车门、安全带、TCS/VDC 等
  - 用 SOC_DRT.DRT_ID 匹配 FusedFrontObject.Properties[].visionId
          |
          v
PreProcessorMdl
  - 驾驶方向、车辆状态、目标静止状态等
          |
          +------------------------------+
          |                              |
          v                              v
CmbbThreatCdnMgn                  CmbbCdnMgn
  AEBTrigAssessmentMgn              功能使能、速度、挡位、
    AEBTrigCdnMgn                   驾驶员接管和安全抑制
      TTC 条件
      BTN 条件
      PreBrk / FullBrk
          |                              |
          +---------------+--------------+
                          v
                   AEB_StateMachine
          Off -> Pas -> Stdby -> Active
                           |-> PreBrk
                           |-> FullBrk
                           |-> Standstill
                          v
              CmbbDecelReqMgn / 仲裁 / HMI
                          v
      Ia_CA_CA2CANBus_DE / MPC_32F / DDS 输出
```

### 4.2 目标选择

`InputHandler/PrimObjSelected` 的关键逻辑：

```text
for each fused object:
    if SOC_DRT.DRT_ID > 0
       and object.Properties.visionId == SOC_DRT.DRT_ID:
        copy object state and properties into PrimObjInfo
```

如果 `DRT_ID == 0`，或没有任何目标的 `visionId` 匹配，`PrimObjInfo` 保持全零和
无效枚举。后续 TTC/BTN、置信度和状态判断会直接失败。

### 4.3 目标有效性

`FUSA_SFObjConfidenceChk` 在 `Ke_CA_ChkObjCnfdEnbl = 1` 时检查：

- `cmsConfidence` 不能为 `NotRelbl`。
- `existenceConfidence > Ke_CA_ObjExistCnfdCmbbThd`。
- 当前 `Ke_CA_ObjExistCnfdCmbbThd = 0`。

后续日志应同时记录 `visionId`、`cmsConfidence`、`existenceConfidence` 和
`trackStatus`，不要只看 DRT ID。

### 4.4 AEB 内部总使能

`AEBTrigAssessmentMgn` 中的 `AEBInnrEnblCdn` 是以下 9 项的 AND：

```text
AEBInnrEnblCdn =
    ObjIdChkOK
    AND AEBObjTypOK
    AND AEBLvlOK
    AND AEBStsOK
    AND (AEB_PreBrk OR AEB_FullBrk)
    AND SOC_AEBMonStsOK
    AND AEBCnfdChkOK
    AND SF_EgoStsOK
    AND ObjTrackStsChkOK
```

当前实现中的关键含义：

- `ObjIdChkOK`：SOC `DRT_ID != 0`。
- `AEBObjTypOK`：DRT 目标类别通过模型类别检查。
- `AEBLvlOK`：当 `Ke_CA_UseSocAebLvl = 1` 时要求 `AEB_Level > 0`；关闭该标定时
  此项强制为真。
- `AEBStsOK`：SOC AEB 状态满足可用状态检查。
- `AEB_PreBrk OR AEB_FullBrk`：CA 自身的 TTC+BTN 触发候选至少一个成立。
- `SOC_AEBMonStsOK`：SOC AEB/FUSA 监控状态正常。
- `AEBCnfdChkOK`：目标 CMS 置信度和存在置信度通过。
- `SF_EgoStsOK`：`SF/EgoVehicleState.valid == True`。
- `ObjTrackStsChkOK`：目标 TrackStatus 为 New、Updated 或 Coast。

排障时必须单独输出这 9 项；只看 `AEB_Level` 或只看 CA 的 TTC 均不足以证明总使能
成立。

### 4.5 静止目标判断

`StationaryMgn` 的判定：

```text
abs(PrimObjInfo.Spd) <= 0.27 m/s，持续至少 0.125 s
```

`PrimObjInfo.ID == 0` 时不允许建立静止状态。运动/静止结果会选择不同的 TTC 和
BTN 标定表。

### 4.6 TTC 条件

相对速度：

```text
RelSpdKph = VehSpdKph - ObjLgtKph
RelSpdKphAbs = clamp(abs(RelSpdKph), 0, 120)
```

TTC 条件：

```text
PreBrkTTCCdn = DRT_TTC < interp1(RelSpdKphAbs, PreBrkTTCTable)
FullBrkTTCCdn = DRT_TTC < interp1(RelSpdKphAbs, FullBrkTTCTable)
```

运动 VRU 的当前标定：

| 相对速度 km/h | 4 | 10 | 15 | 20 | 30 | 40 | 50 | 60 | 80 | 100 | 150 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| PreBrk TTC s | 0.7 | 0.8 | 0.85 | 1.0 | 1.1 | 1.3 | 1.5 | 1.7 | 2.0 | 2.0 | 2.0 |
| FullBrk TTC s | 0.5 | 0.7 | 0.8 | 0.9 | 1.05 | 1.2 | 1.3 | 1.5 | 1.8 | 1.8 | 1.8 |

### 4.7 BTN 条件

模型先计算目标到自车前保险杠的修正距离：

```text
ObjLgtPosnEdge2Bumper =
    ObjLgtPosn - DstRearToFrntBmpr - ObjLgtCorrCenterToEdge
```

然后按距离插值得到减速度门限：

```text
PreBTNOK = Me_CA_CurrBTNReq < PreBrkDecelLimit(distance)
FullBTNOK = Me_CA_CurrBTNReq < FullBrkDecelLimit(distance)
```

运动 VRU 的当前标定：

| 修正距离 m | 1 | 3 | 6 | 8 | 10 | 12 | 14 | 20 | 25 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| PreBrk m/s² | -3.2 | -3.5 | -4.5 | -5.0 | -5.0 | -5.0 | -5.0 | -5.5 | -5.8 |
| FullBrk m/s² | -3.7 | -5.9 | -6.3 | -6.6 | -6.6 | -6.8 | -7.0 | -7.2 | -7.5 |

最终触发不是 TTC 与 BTN 二选一：

```text
PreBrkCandidate = PreBTNOK AND PreBrkTTCCdn
FullBrkCandidate = FullBTNOK AND FullBrkTTCCdn
```

候选条件还经过相对速度完成判定、延时和 S-R 锁存，才形成
`AEB_PreBrk`/`AEB_FullBrk`。

### 4.8 使能与抑制

候选触发成立后，还要通过 `FM&FctCfgMgn` 和 `CmbbCdnMgn`。重点检查：

- AEB HMI 开关和 `AEB_Cfg`。
- AEB/FCW 功能错误状态。
- 自车速度：进入有效窗口要求速度达到 4 km/h 且不进入 151 km/h 高速侧，带
  3/4 km/h 和 150/151 km/h 回差，并持续约 0.05 s。
- 挡位：注释定义 P=0、R=1、N=2、D=3；进入/保持条件对挡位的要求不同。
- 油门及油门变化率；`>85%` 是明确抑制路径之一。
- 制动接管、转向角/角速度、驾驶方向。
- 安全带、车门、TCS、VDC、ESC/IBC 可用性、动力系统故障。
- 目标置信度、车辆状态有效性和 FUSA 状态。

模型提供的原因位应优先使用，而不是只从最终 AEB Mode 反推：

- `Me_CA_AEBInhReason`
- `Me_CA_AEBInhIntReason`
- `Me_CA_AEBAbortReason`
- `Me_CA_CmbbTrigInhReason`

### 4.9 状态机

`AEB_StateMachine` 状态值：

| 值 | 状态 |
| ---: | --- |
| 0 | Off |
| 1 | Warning |
| 2 | PreBrk |
| 3 | FullBrk |
| 4 | Stop |
| 5 | Pas |
| 6 | Stdby |
| 7 | Err |
| 8 | Stdstl |

进入 Active 需要：

```text
CdnStdbyToActv == true
AND AEBInnrEnblCdn == true
```

Active 内部：

- `CdnFullBrk` 为真进入 FullBrk。
- 否则 `CdnPreBrk` 为真进入 PreBrk。
- `CdnStdstl` 为真进入 Standstill。

Active 的父状态可因功能禁止、威胁撤销、降速完成、驾驶员/安全条件中止、
激活 4 s 超时或保持 3 s 超时而退出。停车保持的特殊冲突另见
[carmakermodel/AEB_hold_diagnosis.md](carmakermodel/AEB_hold_diagnosis.md)。

## 5. 后续日志快速诊断顺序

必须按以下顺序找“第一个失败条件”，不要直接从最终 CAN 输出倒推。

### 第 0 步：确认日志可读

1. 检查 `.blf` 的 `ChannelList`；为空时不要继续做 CAN 解码。
2. 盘点 `.pack/.vin` 的 topic、样本数、载荷大小和时间范围。
3. 确认关键 topic 时间戳重叠，最近邻对齐误差建议小于 100 ms。

### 第 1 步：冻结模型实现

1. 计算当前 `CA.slx` SHA256。
2. 运行初始化并解析当前生效标定。
3. 读取以下模型范围，不从旧文档或旧生成代码复制条件：
   - `InputHandler/PrimObjSelected`
   - `CmbbThreatCdnMgn/AEBTrigAssessmentMgn`
   - `AEBTrigCdnMgn/CmbbTrigParamsMgn`
   - `FUSA_SFObjConfidenceChk`
   - `CmbbCdnMgn`
   - `FM&FctCfgMgn`
   - `AEB_StateMachine`
   - 输出仲裁和 HMI/CAN 适配
4. 将每个 AND/OR、比较符号、回差、延时和 Stateflow 转移条件写入本次分析结果。

只有该步骤完成后才能解释日志。需求速度域或需求 TTC 不参与这一阶段。

### 第 2 步：确认目标链

依次检查：

1. `DRT_ID > 0`。
2. `FusedFrontObject.Properties[].visionId` 存在相同 ID。
3. 类别、位置、速度、参考点合理。
4. `cmsConfidence`、`existenceConfidence`、`trackStatus` 有效。
5. ID 在危险阶段没有跳变或短时归零。

### 第 3 步：计算触发门限

每个周期保存：

- `VehSpdKph`
- `ObjLgtKph`
- `RelSpdKphAbs`
- `DRT_TTC`
- `ObjIsStationary`
- `PreBrkTTCLimThd` / `FullBrkTTCLimThd`
- `PreBrkTTCCdn` / `FullBrkTTCCdn`
- `ObjLgtPosnEdge2Bumper`
- `Me_CA_CurrBTNReq`
- `PreBrkBTNThd` / `FullBrkBTNThd`
- `PreBTNOK` / `FullBTNOK`

按模型类别与静止状态选择正确标定表，逐样本计算门限和 margin：

```text
PreTTCMargin  = PreBrkTTCLimThd - DRT_TTC
FullTTCMargin = FullBrkTTCLimThd - DRT_TTC
PreBTNMargin  = PreBrkBTNThd - Me_CA_CurrBTNReq
FullBTNMargin = FullBrkBTNThd - Me_CA_CurrBTNReq
```

比较符号仍按模型原式判断，不要只看 margin 正负猜测。先判断 TTC，再判断 BTN；
任一必需项已证明为假，就把它作为当前最早阻断，不继续把状态机当作根因。

### 第 4 步：检查使能和抑制

记录：

- `ObjIdChkOK`
- `AEBObjTypOK`
- `AEBLvlOK`
- `AEBStsOK`
- `SOC_AEBMonStsOK`
- `AEBCnfdChkOK`
- `SF_EgoStsOK`
- `ObjTrackStsChkOK`
- `Me_CA_AEBCfgEnbl`
- `AEBInnrEnblCdn`
- `CdnStdbyToInh`
- `CdnInhToStdby`
- `AEB_CdnActvToInh`
- 四个原因位：`AEBInhReason`、`AEBInhIntReason`、`AEBAbortReason`、
  `CmbbTrigInhReason`

将原因位按位展开，并同时保存对应原始输入，避免只有原因位而无法确认输入是否
解码正确。

对 `.pack/.vin` 当前可直接判断的项目先直接计算；无法从日志还原的车身输入、
原因位或内部延时状态标为“不可判断”，不能默认通过。若前三级条件全部成立而仍
未触发，使用同一批日志构造模型回放，记录内部条件后再下结论。

### 第 5 步：检查状态机

记录：

- `AEBState`
- `CdnStdbyToActv`
- `CdnPreBrk`
- `CdnFullBrk`
- `CdnStdstl`
- `AEBActvReq`
- `AEBDecelReq`
- `TiActv`
- `TiHold`

诊断规则：

- 触发候选为假：回到第 3 步。
- 候选为真但未离开 Stdby：检查使能和抑制。
- 已进入 PreBrk/FullBrk 但 CAN 无请求：检查仲裁、限幅和输出适配。
- 已进入 Stdstl 但保持无输出：按停车保持专项文档检查父状态优先退出。

### 第 6 步：检查输出

最终至少核对：

- `HPCADAS_AEBDecCtrl`
- `HPCADAS_AEBTargetDec`
- `HPCADAS_AEBMode`
- `HPCADAS_AEBAvailable`
- `HPCADAS_AEBLVehiclehold`
- `FSC_AEB_WorkingSts`
- `MPC_32F_AEBDecCtrlRequest`
- `MPC_32F_AEBaxTarAEB`

区分算法原始输出、平台适配输出和总线报文；AliveCounter、Checksum 或报文调度失败
不能反向证明 CA 状态机没有触发。

## 6. 推荐的最小内部测量信号集

后续采集若能增加 CA 内部测量，建议至少包含：

```text
Me_CA_AEBCfgEnbl
Me_CA_PrimTTC
Me_CA_CurrBTNReq
Me_CA_PreBrkCdn
Me_CA_FullBrkCdn
Me_CA_AEBSts
Me_CA_AEBInhReason
Me_CA_AEBInhIntReason
Me_CA_AEBAbortReason
Me_CA_CmbbTrigInhReason
Me_CA_PrimObjId
Me_CA_PrimObjTyp
```

理想情况下再加入第 5 步列出的状态机条件和门限中间量。这样新日志可以直接输出
“第一个失败条件、失败持续时间、与门限的最小差值”，无需再次完整反向阅读模型。

## 7. 本次结论的边界

- 当前日志没有直接记录 `Me_CA_CurrBTNReq`、内部 AEB 状态和全部抑制原因位。
- BTN 数值采用日志运动学的辅助估算，不能替代模型内部信号。
- TTC 条件基于日志中的实际 `DRT_TTC`、融合目标类别/速度和当前标定，可直接证明
  本次 PreBrk/FullBrk 触发条件未成立。
- 本次危险阶段通过当前模型速度门控，不能把需求中的 VRU 速度范围当成本次模型
  不触发原因。

## 8. 需求差异的使用方式

需求文件不参与“不触发根因”的计算。模型根因确定后，才单独输出：

1. 当前模型实际条件。
2. 需求描述的条件。
3. 两者差异及其对测试预期的影响。

例如需求中的行人/骑行者速度域可以形成“需求与实现差异”或“测试预期差异”，
但只要当前模型没有对应类别速度门控，就不能把该需求条件写成模型未触发原因。
