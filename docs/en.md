# PrismBloom user guide

[Project home](../README.md) · [中文](zh-CN.md) · [Download ZIP](https://github.com/rlee42280-wq/PrismBloom/archive/refs/heads/main.zip) · [Watch the 18-second demo](https://raw.githubusercontent.com/rlee42280-wq/PrismBloom/main/Preview/PrismBloom.mp4)

![Left to right, Reveal on Crown, Amber on Pearl and Ice on Anemone](../Preview/PrismBloom.jpg)

## 1. Open the demo or import the component

Extract the ZIP and open the files in **TouchDesigner 2025.32460**. Both files contain the three sample meshes, camera, shaders and bloom pass. You can start without installing extra plugins or locating any model files.

| Goal | Steps | Final image |
| --- | --- | --- |
| Explore the demo | Open [PrismBloom.toe](../PrismBloom.toe), go to `/project1`, select **PrismBloom** and press **P**. | `/project1/OUT` |
| Use an existing project | Drag [PrismBloom.tox](../PrismBloom.tox) into the network editor, select the component and press **P**. | Connect the right output to a Null TOP or a compositing TOP. |

On **Start**, set **Model → Auto** and leave the left input disconnected. Turn **Play** on and start the project timeline. Switch **Look** to try the following presets.

| Look | Automatic mesh | What to look for |
| --- | --- | --- |
| [06 Reveal](../Preview/06-Reveal.png) | Crown | A rising edge leaves the glass lit behind it. At the start of the timeline the sweep is already 25% complete. It first reaches the top about 18 seconds later, then loops. |
| [07 Amber](../Preview/07-Amber.png) | Pearl | Warm filaments catch cool blue reflections. Auto adds 15° of pitch to the model. |
| [08 Ice](../Preview/08-Ice.png) | Anemone | The default look. Three pulses move under a blue-gray surface. A pulse passes the same spot about every three seconds. |

## 2. Compare materials on one mesh

1. Set **Start → Model → File** and choose [Models/Pearl.obj](../Models/Pearl.obj) or your own file in **OBJ**. Click **Reload** after overwriting a file at the same path.
2. Change **Look**. All three materials now use the same geometry. You can also lock **Model** to **Crown**, **Pearl** or **Anemone**.
3. Adjust **Zoom** and **Pan X/Y** to frame the model. Use **Pitch**, **Yaw** and **Roll** to orient it. Set the rotation speed **自转 deg/s** and **Sway** to `0` to stop the model while keeping the light in motion.

**For a live SOP**, connect a polygon mesh to the left input and choose **Model → Input**. **Auto** also gives a connected SOP priority. For FBX or animated geometry, convert the model to a SOP in TouchDesigner first. Give points and lines a surface before connecting them. See the [torus test without UVs](../Preview/SOP.png).

PrismBloom centers the bounding box and scales the mesh uniformly. If the bounding box changes during an animation, the framing can change with it. Triangles or quads with smooth normals work well. Try **Smooth** if you see hard shading seams. Your own OBJ stays external, so copy it along with the project when moving to another computer.

## 3. Control the sweep and timing

**Sweep → Auto** switches between automatic movement and manual **Position** control. **Start → Play** switches between the project timeline and manual time. The pulse controls at the bottom of **Sweep** run independently of the main sweep.

| Goal | Settings |
| --- | --- |
| Reveal the mesh over four seconds and hold | Turn on **Sweep → Auto**. Choose **Mode → Reveal** and **Cycle → Hold**. Set **Seconds = 4** and the upper **Phase = 0**. Play from the start of the timeline. The effect resets when the timeline loops. |
| Move a single band back and forth | Choose **Band**, enable **Auto** and set **Cycle → Ping-pong**. Set the upper **Phase = 0**, **Seconds = 4**, **Width = 0.08**, **Gain = 1.5** and **Pulse = 0**. Play from the start of the timeline. Each direction takes four seconds. |
| Place the edge by hand or with a CHOP | Select **Reveal** or **Band** and turn off **Sweep → Auto**. Drag **Position** or export a CHOP channel ranging from 0 to 1 to that parameter. Compare `0.15`, `0.52` and `0.85`. |
| Hold a specific frame | With a built-in mesh, turn off **Start → Play** and set **Sec** on that page. Pause any external animation or CHOP drivers separately. |
| Keep just the internal pulses | Set **Mode → Off** and keep **Pulse > 0**. Use the lower **Sec**, **Count**, **Spread** and **Phase** controls to adjust pulse period, count, width and timing. |

Sweep direction follows the mesh’s local axes. **0°** points up, **90°** right, **180°** down and **−90°** left. **Depth** tilts the sweep into the Z axis. **Feather** softens the reveal boundary and **Ripple** makes it less even.

**Mode → Preset** selects Reveal for 06 and Band for 07 and 08. On those last two looks, **Sweep → Auto** reduces band intensity to 24% of **Gain**. Turning it off restores full intensity.

## 4. Tune the glass and output

| Page | Controls |
| --- | --- |
| **Glass** · Surface | **Transmission** sets how much light shows through. **Refraction** shifts the inner image. **Roughness** softens highlights. Adjust **Specular** for reflections and **Rim** for edge light. |
| **Glass** · Filaments | **Frequency**, **Thickness**, **Threads** and **Flow** control density, width, brightness and speed respectively. Enable **Colors** to pick **Body**, **Rim** and **Light** colors. |
| **Output** · Compositing | Defaults are 952 × 1056, 4× MSAA, 16-bit float RGBA and a black background. Set **Width / Height** for your composition. Enable **Alpha** for premultiplied transparency that retains the halo. |
| **Output** · Brightness | Lower **Threads** for bright filaments or **Gain** for an overpowering edge. Use **Exposure** for the whole image. Set halo strength, size and cutoff with **Bloom**, **Radius** and **Threshold**. |

### Troubleshooting

- **A demo mesh is still visible.** Check for an empty **OBJ** path in **File** mode or a missing SOP in **Input** mode. Both fall back to the current demo mesh. Disconnect the left input to let **Auto** follow the look again.
- **The angle changes when switching looks.** Look 07 adds pitch in **Auto**. Select a fixed mesh or use **Input** to compare materials at the same angle.
- **Resolution is capped or playback slows down.** Check the resolution allowed by your TouchDesigner license. Try a smaller **Width / Height** or reduce **MSAA** to **2x**.

## 5. Edit the GLSL

Two real-time render passes simulate internal filaments and glass refraction. Refraction samples the component’s own image. The running component reads embedded DATs. After editing a source file on disk, copy the code into the matching DAT inside **PrismBloom**, then save the project or export the component again.

| Source | DAT inside the component |
| --- | --- |
| [prism.glsl](../code/glsl/prism.glsl) | Use the file directly in `glsl_glass_shader`. In `glsl_filaments_shader`, put `#define CORE_PASS` on the first line and the same source below it. |
| [bright.glsl](../code/glsl/bright.glsl) | `glsl_bright_pixel` extracts highlights. |
| [finish.glsl](../code/glsl/finish.glsl) | `glsl_finish_pixel` combines the image, bloom and alpha. |

**Testing scope.** The original component was tested in TouchDesigner 2025.32460 with all three looks, live OBJ replacement, a SOP without UVs, sweep position and direction, custom colors and 800 × 450 transparent output. The public project’s network and embedded data were checked offline. Other builds and live show systems remain untested.
