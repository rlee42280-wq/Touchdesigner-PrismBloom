# PrismBloom 使用指南

[项目首页](../README.md) · [English](en.md) · [下载完整 ZIP](https://github.com/rlee42280-wq/PrismBloom/archive/refs/heads/main.zip) · [观看 18 秒演示](https://raw.githubusercontent.com/rlee42280-wq/PrismBloom/main/Preview/PrismBloom.mp4)

![从左至右为深海蓝紫、琥珀流金、月白冰晶](../Preview/PrismBloom.jpg)

## 1. 打开工程或导入组件

用 **TouchDesigner 2025.32460** 打开解压后的文件。工程和组件都内嵌了示例网格、相机、着色器与柔光处理，第一次使用无需另装插件或指定模型目录。

| 目标 | 操作 | 最终画面 |
| --- | --- | --- |
| 先看效果 | 打开 [PrismBloom.toe](../PrismBloom.toe)，进入 `/project1`，选中 **PrismBloom**，按 **P** | `/project1/OUT` |
| 接到自己的工程 | 把 [PrismBloom.tox](../PrismBloom.tox) 拖到网络编辑器，选中组件，按 **P** | 从组件右侧连到 Null TOP 或合成节点 |

先在 **Start** 页选 **Model → Auto**，保持左侧输入未连接。打开 **Play** 并播放时间轴。切换 **Look** 查看下列效果。

| Look | 自动匹配的模型 | 观察重点 |
| --- | --- | --- |
| [06 深海蓝紫 · Reveal](../Preview/06-Reveal.png) | 冠冕 Crown | 从时间轴开头播放，亮边自下而上扫过，经过的区域保持明亮。默认进度为 25%，约 18 秒后首次到顶并循环。 |
| [07 琥珀流金 · Amber](../Preview/07-Amber.png) | 珠蕊 Pearl | 暖色细丝叠加冷蓝反光。使用 Auto 时，模型额外俯仰 15°。 |
| [08 月白冰晶 · Ice](../Preview/08-Ice.png) | 海葵 Anemone | 默认预设。灰蓝色表面下有三道脉冲，在同一位置约每 3 秒经过一次。 |

## 2. 让同一个模型切换三种材质

1. 将 **Start → Model** 设为 **File**，在 **OBJ** 中选择 [Models/Pearl.obj](../Models/Pearl.obj) 或自己的 OBJ。原地覆盖同名文件后，点 **Reload**。
2. 切换 **Look**。现在三种材质都用同一张网格。也可以直接把 **Model** 固定为 **Crown**、**Pearl** 或 **Anemone**。
3. 用 **Zoom**、**Pan X/Y** 调整画面大小和位置，用 **Pitch**、**Yaw**、**Roll** 调整朝向。把 **自转 deg/s** 与 **Sway** 设为 `0`，可以停住模型并保留光效。

**接入 SOP** 时，将有面的网格接到组件左侧，选 **Model → Input**。**Auto** 也会优先使用已连接的 SOP。要处理 FBX 或动画模型，先在 TD 内转换成 SOP，再连接。点和线需要先生成表面。示例见[无 UV 圆环](../Preview/SOP.png)。

组件按包围盒居中并等比缩放。动画网格的包围盒逐帧变化时，画面可能随之缩放。建议使用带平滑法线的三角面或四边面。明暗出现断层时试试 **Smooth**。自己导入的 OBJ 仍是外部文件，迁移工程时要一并复制。

## 3. 控制扫光与时间

**Sweep → Auto** 在自动推进和手动 **Position** 之间切换。**Start → Play** 决定组件跟随项目时间轴还是使用手动时间。主扫光下方还有一组独立的脉冲参数。

| 想实现的效果 | 设置 |
| --- | --- |
| 4 秒扫过并保持亮面 | 在 **Sweep** 开启 **Auto**，选 **Mode → Reveal**、**Cycle → Hold**，设 **Seconds = 4**、上方的起点 **Phase = 0**。从时间轴起点播放。时间轴回绕时效果会重置。 |
| 一条亮带往返 | 选 **Band**，开启 **Auto**，把 **Cycle** 设为 **Ping-pong**。设上方的起点 **Phase = 0**、**Seconds = 4**、**Width = 0.08**、**Gain = 1.5**、**Pulse = 0**。从时间轴起点播放，单程 4 秒。 |
| 手动对齐某个位置 | 选 **Reveal** 或 **Band**，关闭 **Sweep → Auto**。拖动 **Position**，或把范围为 0–1 的 CHOP 通道导出到该参数。试试 `0.15`、`0.52`、`0.85`。 |
| 停在确定的一帧 | 对内置模型关闭 **Start → Play**，在同页调 **Sec**。若由外部 SOP 或 CHOP 驱动，还要暂停相应输入。 |
| 只保留内部脉冲 | 选 **Mode → Off**，保留 **Pulse > 0**。用下方的 **Sec**、**Count**、**Spread** 和脉冲 **Phase** 调周期、道数、宽度和相位。 |

方向以模型局部坐标为准，**0°** 向上、**90°** 向右、**180°** 向下、**−90°** 向左。**Depth** 让扫光向纵深倾斜。**Feather** 控制揭亮边缘的柔度，**Ripple** 控制边缘起伏。

**Mode → Preset** 在 06 使用 Reveal，在 07 和 08 使用 Band。后两款开启 **Sweep → Auto** 时光带强度为 **Gain** 的 24%，关闭后恢复到完整强度。

## 4. 调整玻璃与输出

| 页面 | 调整方法 |
| --- | --- |
| **Glass** · 表面 | **Transmission** 控制内层透光，**Refraction** 改变内层偏移，**Roughness** 调节高光软硬。用 **Specular** 和 **Rim** 控制镜面与轮廓。 |
| **Glass** · 光丝 | **Frequency**、**Thickness**、**Threads**、**Flow** 分别控制密度、粗细、亮度和流速。开启 **Colors** 后可分别设置 **Body**、**Rim** 和 **Light** 的颜色。 |
| **Output** · 画幅与合成 | 默认 952 × 1056、4× MSAA、16 位浮点 RGBA、黑底。用 **Width / Height** 改尺寸。开启 **Alpha** 可得到保留柔光的预乘透明输出。 |
| **Output** · 亮度 | 光丝太亮先降 **Threads**，亮边太强则降 **Gain**。用 **Exposure** 调整体曝光，**Bloom**、**Radius**、**Threshold** 控制光晕强度、范围和起亮阈值。 |

### 常见问题

- **仍显示示例模型**　检查 **File** 的路径是否为空，或 **Input** 是否接好了 SOP。两者缺少输入时会回到当前预设的示例。若 **Auto** 总是显示外部模型，拔掉左侧连线。
- **切换材质时角度改变**　07 在 **Auto** 下会增加俯仰角。固定一个模型或改用 **Input** 比较材质。
- **分辨率受限或播放较慢**　检查本机 TD 许可允许的分辨率，先降低 **Width / Height** 或将 **MSAA** 改为 **2x**。

## 5. 编辑 GLSL

组件通过两次实时渲染模拟玻璃内部光丝和表面折射，折射范围限于组件内部画面。实际运行使用内嵌 DAT。修改磁盘文件后，将代码复制到组件内对应的 DAT，再保存工程或重新导出组件。

| 源文件 | 组件内的 DAT |
| --- | --- |
| [prism.glsl](../code/glsl/prism.glsl) | `glsl_glass_shader` 使用原文。给 `glsl_filaments_shader` 的第一行加上 `#define CORE_PASS`，下一行开始放同一份代码。 |
| [bright.glsl](../code/glsl/bright.glsl) | `glsl_bright_pixel` 提取高亮区域 |
| [finish.glsl](../code/glsl/finish.glsl) | `glsl_finish_pixel` 合成画面、柔光和 Alpha |

**验证范围**　原组件在 TouchDesigner 2025.32460 下已测试三种预设、OBJ 热替换、无 UV 的 SOP、扫光位置与方向、自定义色和 800 × 450 透明输出。公开版工程已离线核对节点与内嵌数据，未在其他 TD 版本或演出机上测试。
