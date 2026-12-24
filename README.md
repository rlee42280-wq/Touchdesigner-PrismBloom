# PrismBloom

**TouchDesigner 透光与扫光材质系统 · Real-time glass and light sweeps for TouchDesigner**

[中文使用指南](docs/zh-CN.md) · [English guide](docs/en.md) · [下载完整项目 / Download ZIP](https://github.com/rlee42280-wq/PrismBloom/archive/refs/heads/main.zip) · [18 秒演示 / 18s demo](https://raw.githubusercontent.com/rlee42280-wq/PrismBloom/main/Preview/PrismBloom.mp4)

![三款内置材质从左至右为深海蓝紫、琥珀流金和月白冰晶 · Reveal, Amber and Ice on the three built-in meshes](Preview/PrismBloom.jpg)

| [06 · 深海蓝紫 / Reveal](Preview/06-Reveal.png) | [07 · 琥珀流金 / Amber](Preview/07-Amber.png) | [08 · 月白冰晶 / Ice](Preview/08-Ice.png) |
| :---: | :---: | :---: |
| 扫过留亮 · Light builds from below | 琥珀与冷蓝反光 · Gold with blue reflections | 内部光脉冲 · Pulses under frosted glass |

## 中文快速上手

用一道光从下往上点亮模型，或让光丝在玻璃内部流动。PrismBloom 接受 OBJ 文件或 SOP 面网格，自动居中、等比缩放，无需 UV。输出是可直接合成的 TOP。

1. **看示例**　用 TouchDesigner **2025.32460** 打开 [PrismBloom.toe](https://raw.githubusercontent.com/rlee42280-wq/PrismBloom/main/PrismBloom.toe)。选中 `/project1/PrismBloom`，按 **P**。在 **Start** 页保持 **Model → Auto**，不接输入。默认显示 **08 Ice**，把 **Look** 切到 **06 Reveal**，从时间轴起点播放。
2. **换模型**　把 **Model** 改成 **File**，在 **OBJ** 选择自己的模型。也可以将 SOP 接到左侧，选 **Input**。再次切换 **Look** 比较同一个模型上的三种材质。
3. **接入现有工程**　直接把 [PrismBloom.tox](https://raw.githubusercontent.com/rlee42280-wq/PrismBloom/main/PrismBloom.tox) 拖入网络，使用右侧 TOP 输出。完整示例的输出在 `/project1/OUT`。需要透明底时，打开 **Output → Alpha**。

## Quick start in English

Reveal a mesh with a rising edge of light or send pulses through glass. PrismBloom centers and scales polygon meshes from an OBJ file or a SOP input. It needs no UVs and outputs a TOP ready for compositing.

1. **Try the demo.** Open [PrismBloom.toe](https://raw.githubusercontent.com/rlee42280-wq/PrismBloom/main/PrismBloom.toe) in TouchDesigner **2025.32460**. Select `/project1/PrismBloom` and press **P**. On **Start**, leave **Model → Auto** with the input disconnected. Switch **Look** from **08 Ice** to **06 Reveal** and play from the start of the timeline.
2. **Use your mesh.** Set **Model → File** and choose an **OBJ**, or wire a polygon SOP into the left input and select **Input**. Switch **Look** to compare all three materials on the same mesh.
3. **Add it to another project.** Drag [PrismBloom.tox](https://raw.githubusercontent.com/rlee42280-wq/PrismBloom/main/PrismBloom.tox) into your network and connect its right-hand TOP output. In the demo project, use `/project1/OUT`. Enable **Output → Alpha** for a transparent background.

## 文件与示例 · Files and examples

Both TD files contain the three meshes and shaders. 两个 TD 文件均已内嵌示例网格和着色器，可单独使用。

- [Models](Models/) · 三款示例的 OBJ 文件 / Original OBJ meshes
- [code/glsl](code/glsl/) · 内嵌着色器的源码副本 / Source copies of the embedded shaders
- [Preview/SOP.png](Preview/SOP.png) · 无 UV 外接圆环测试 / External torus SOP without UVs
