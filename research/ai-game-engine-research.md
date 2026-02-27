# AI Agent 友好的游戏开发框架/引擎 — 全面调研报告

> 调研时间：2026-02-27

## 核心问题

传统引擎（Unity/Unreal/Cocos Creator）严重依赖 GUI 编辑器，AI Agent 无法操作编辑器 = 无法掌控开发流程。我们需要 **100% 代码驱动** 的方案。

---

## 一、主流引擎能脱离编辑器使用吗？

| 引擎 | 能否纯代码开发？ | 脱离编辑器损失功能 | 文件格式 | 结论 |
|------|----------------|------------------|---------|------|
| **Godot** | **可以，已有实际案例** | ~10-15% | 全部文本格式(.tscn/.tres/.gd) | **唯一可行的主流引擎** |
| Unity | 仅限CI/CD构建 | ~60-70% | YAML(脆弱) + 二进制 | 不可行 |
| Unreal | 不可以 | ~85-90% | 二进制(.uasset/.umap) | 完全不可行 |
| Cocos Creator | 不可以 | ~90%+ | 编辑器依赖 | 完全不可行 |
| Defold | 部分可以 | ~50-60% | Protobuf文本 | 勉强可行 |

### Godot 详细分析

**实战验证**：2026年1月有开发者用 Claude Code + Godot 完成了一个完整的视觉小说，全程没打开过编辑器。

**Headless/CLI 支持**：
- `godot --headless --import` — 无GUI导入所有资源
- `godot --headless --export-release "preset" output.exe` — 无头导出构建
- `godot --headless --script res://script.gd` — 无GUI运行脚本
- `--display-driver headless --audio-driver Dummy` — 完全无头运行

**文本格式优势**：
- `project.godot` — INI格式项目设置
- `.tscn` — 文本格式场景文件
- `.tres` — 文本格式资源文件
- `.gd` — GDScript源码

**编程式场景创建**：
```gdscript
var sprite = Sprite2D.new()
sprite.texture = load("res://icon.png")
sprite.position = Vector2(100, 100)
add_child(sprite)
```

**局限性**：
- 可视化关卡设计在没有编辑器时较困难
- 动画编辑器和着色器可视化编辑器难以用代码替代
- Godot 4.3+ 的 headless 模式存在一些bug（进程偶尔挂起）

### Unity 详细分析

**批处理模式构建**：
```bash
Unity.exe -batchmode -quit -projectPath /path/to/project -executeMethod BuildScript.Build
```

**DOTS/ECS 是最接近纯代码的路径**：实体在代码中创建，组件是纯数据结构，但即便如此，通常仍需要编辑器创建初始 subscene。

**关键限制**：
- `UnityEditor` 命名空间仅编辑器可用
- 场景文件(.unity)使用复杂YAML格式，手动编辑不实际
- Prefab最好在编辑器中创建
- 资源导入管线需要编辑器

### Unreal Engine 详细分析

**Headless 模式实际能力**（来源：slowburn.dev）：
- 仅能使用 `Core` 和 `CoreUObject` 模块
- 不能引用 `Engine` 模块或 `UnrealEd` 模块
- `.uasset` 和 `.umap` 是二进制文件，无法手动编辑

**构建工具**：
```bash
RunUAT.bat BuildCookRun -project="Game.uproject" -platform=Win64 -clientconfig=Shipping -cook -build -stage -pak -package
```
但这些只能构建已有项目，不能替代编辑器进行内容创建。

### Cocos Creator 详细分析

CLI构建存在但仍需GUI环境，不是真正的headless模式。

### Defold 详细分析

**优点**：所有资源存储为文本protobuf文件，`bob.jar` 提供完整的无头构建。
**缺点**：Collection文件、Tilemap、Atlas、GUI布局在没有编辑器时很难编辑。

---

## 二、纯代码框架（无编辑器，天生 AI 友好）

### Tier 1：最适合 AI Agent

#### Raylib (C + 70种语言绑定)
- **100% 代码驱动**：纯C库，无编辑器
- **2D/3D**：都支持
- **API复杂度**：极低，整个API仅7页PDF
- **跨平台**：Desktop, Web, Mobile
- **生产力验证**：中等，更适合学习/爱好项目
- **AI友好度**：极高 — API表面积极小，还有为AI设计的事件自动化系统
- **缺点**：是库不是引擎，没有内置场景管理、UI系统等，需要自己造轮子

#### Pygame / Pygame-CE (Python)
- **100% 代码驱动**：纯Python库
- **2D/3D**：仅2D
- **API复杂度**：极低
- **社区**：非常大，教程生态丰富
- **生产力验证**：低，适合原型和教育项目
- **AI友好度**：高 — 最简单的API，LLM能一次性生成可运行的Pygame程序
- **缺点**：不适合商业级游戏

#### Python Arcade
- **100% 代码驱动**：纯Python库
- **2D/3D**：仅2D
- **API复杂度**：低-中等，比Pygame更结构化（基于类）
- **内置功能**：物理引擎、精灵管理、相机系统
- **AI友好度**：高 — 结构化API实际上帮助AI生成更有组织的代码

#### Phaser (JavaScript/TypeScript)
- **100% 代码驱动**：纯JS/TS库
- **2D/3D**：仅2D
- **社区**：非常大，最流行的HTML5游戏框架之一
- **生产力验证**：高，广泛用于商业Web游戏
- **API复杂度**：中等，batteries-included
- **AI友好度**：高 — 文档丰富意味着LLM训练数据充足
- **注意**：Phaser 4 (beta) 带来WebGPU支持和TypeScript重写

#### Love2D (Lua)
- **100% 代码驱动**：写Lua代码，打包为.love文件
- **2D/3D**：仅2D
- **API复杂度**：极低，回调模式(love.load, love.update, love.draw)
- **生产力验证**：中等，代表作 Move or Die
- **AI友好度**：高 — Lua极简 + API表面积极小
- **社区推荐**：开发者特别推荐Love2D用于LLM驱动的游戏开发

#### Ursina (Python)
- **100% 代码驱动**：基于Panda3D的Python封装
- **2D/3D**：都支持
- **API复杂度**：极低，极其Pythonic
- **AI友好度**：高（3D最佳Python选项）— 10行代码就能创建3D场景
- **缺点**：社区小，不适合大型项目

### Tier 2：能力更强但更复杂

#### Three.js (JavaScript/TypeScript)
- **100% 代码驱动**：纯JS/TS 3D库
- **社区**：极大，~102K GitHub stars，Web 3D事实标准
- **生产力验证**：高，用于无数商业3D Web体验
- **AI友好度**：中等 — 文档丰富但3D本身代码量大

#### Babylon.js (JavaScript/TypeScript)
- **100% 代码驱动**：纯JS/TS，微软支持
- **内置功能**：物理、动画、PBR材质
- **AI友好度**：中等 — 比Three.js更多抽象但API更大

#### MonoGame (C#)
- **100% 代码驱动**：纯C#框架
- **2D/3D**：都支持
- **生产力验证**：极高 — Celeste、星露谷物语、Fez、Bastion、Streets of Rage 4
- **API复杂度**：中等，XNA传承的游戏循环模式
- **AI友好度**：中等 — C#被LLM理解良好

#### Panda3D (Python/C++)
- **100% 代码驱动**：迪士尼和CMU开发
- **2D/3D**：主要3D
- **生产力验证**：高，迪士尼的Toontown Online使用
- **API复杂度**：中-高，场景图架构

#### libGDX (Java)
- **100% 代码驱动**：Java框架
- **2D/3D**：都支持
- **生产力验证**：极高 — 杀戮尖塔(Slay the Spire)、Mindustry
- **AI友好度**：中等 — Java冗余是缺点

### Tier 3：强大但对 AI 挑战大

#### Bevy (Rust)
- **100% 代码驱动**：无编辑器，100% 代码 + ECS
- **2D/3D**：都支持
- **社区**：大（Rust生态中），~18K+ GitHub stars
- **AI友好度**：低-中 — ECS范式 + Rust所有权模型对AI生成代码困难
- **代表作**：Tiny Glade

#### Macroquad (Rust)
- **100% 代码驱动**：极简库
- **2D/3D**：主要2D
- **API复杂度**：对Rust来说很低，灵感来自Raylib
- **AI友好度**：中等 — 比Bevy简单得多，但Rust语法仍是障碍

---

## 三、2025-2026年新兴 AI 游戏开发工具

### AI原生引擎

#### Jabali Studio（索尼投资）
- AI驱动平台，支持2D和3D游戏设计、构建和发布
- "Project Makina" 封测中
- 两种创作路径："Vibe Code"（机制聚焦）和"Design Mode"（视觉叙事）
- 集成 Gemini、Claude、OpenAI、Grok
- 支持 Godot 和 Phaser 集成，Unity/Unreal 支持在路上
- 四种AI协助模式：自主、协作、谨慎、创意
- 来源：https://www.jabali.ai/

#### VibeGame（HuggingFace）
- 专为"vibe coding"设计的3D游戏引擎
- 声明式XML类语法 + ECS架构
- 内置物理和渲染
- 来源：https://github.com/dylanebert/VibeGame

#### Vibeforge
- AI优先的体素游戏创建平台
- 描述游戏→生成→分享链接
- 等待列表阶段
- 来源：https://vibeforge.vibecord.dev/

### 文本转游戏工具

#### Rosebud AI
- 统一平台：从文本提示生成代码、资源和动画
- "Rosie" AI助手，聊天式开发
- 评分 4.2/5
- 来源：https://rosebud.ai/

#### Chaotix.ai
- 文本到游戏平台，无需编码
- 来源：https://chaotix.ai/

#### Replit AI Game Builder
- 告诉Agent想要什么游戏，自动生成完整结构、代码和资源
- 来源：https://replit.com/usecases/ai-game-builder

### 传统引擎 + AI 集成

#### Unity MCP（社区驱动）
- 多个社区项目(CoplayDev, IvanMurzak, CoderGamester)通过MCP桥接Claude/Cursor到Unity编辑器
- 双向实时通信：资源管理、场景控制、材质编辑、脚本生成
- SIGGRAPH Asia 2025 发表
- Unity官方AI Gateway计划2026推出
- 来源：https://github.com/CoplayDev/unity-mcp

#### Unreal + Ludus AI
- UE的AI工具包：生成C++代码、3D模型和蓝图
- 支持 UE 5.1-5.7
- 来源：https://ludusengine.com/

#### GDevelop（开源，内置AI）
- 开源2D/3D/多人游戏引擎
- AI Agent理解项目结构，能直接操作对象、事件和行为
- 来源：https://github.com/4ian/GDevelop

#### Godot + AI
- 优势：几乎所有UI变更都反映在可版本控制的人类可读配置文件中
- 有开发者用Claude写了所有RTS代码
- 来源：https://dev.to/datadeer/part-1-building-an-rts-in-godot-what-if-claude-writes-all-code-49f9

### 世界模型与程序化生成

#### Google Genie 3
- 从文本/图像提示实时生成交互式3D环境
- 24fps，720p，一致性维持数分钟
- 限制：仅60秒世界生成，不是游戏引擎
- 来源：https://deepmind.google/models/genie/

---

## 四、行业数据与基准测试

### GameDevBench（2026年2月）
- **首个**专门评估AI Agent游戏开发能力的基准测试
- 132个任务，来源于真实教程
- 平均方案需要3倍于之前软件基准的代码量和文件变更
- 82.4%的任务包含多模态资源
- **最佳Agent仅能解决54.5%的任务**
- 来源：https://arxiv.org/abs/2602.11103

### 行业统计
- 50%+的游戏开发公司使用生成式AI（GDC 2025报告）
- 90%的游戏开发者已在工作流中使用AI（Google Cloud, 2025年8月）
- Steam上7,818款游戏被识别为使用生成式AI（2025年新游戏的20%）
- AI游戏市场：2025年45.4亿美元，预计2035年达811.9亿美元

---

## 五、最终推荐

### 推荐方案：Godot（纯代码模式）+ GDScript

**评估标准对照**：

| 需求 | Godot 表现 |
|------|-----------|
| 先2D后3D | 2D和3D都是一流支持，2D尤其出色 |
| 全平台 | Web、Windows、Mac、Linux、iOS、Android、主机 |
| 独立游戏级品质 | Steam上已有大量Godot游戏 |
| AI Agent可控 | 唯一经过实战验证的主流引擎 |
| 语言 | GDScript类似Python，AI生成质量高 |

### 被淘汰方案对比

| 方案 | 淘汰原因 |
|------|---------|
| Pygame/Arcade | 只有2D，达不到独立游戏品质 |
| Raylib | 太底层，没有场景管理/UI系统 |
| Phaser | 只有2D，主要面向Web |
| MonoGame | 能力够但社区趋势下降 |
| Love2D | 只有2D，Lua生态有限 |
| Three.js/Babylon.js | 3D为主，不是游戏引擎 |
| Bevy(Rust) | ECS+Rust对AI太困难 |
| Jabali/VibeGame | 太新太不成熟 |

### AI Agent 工作流

```
AI Agent (Claude Code)
    ├── 生成/编辑 .gd 脚本文件 (游戏逻辑)
    ├── 生成/编辑 .tscn 场景文件 (场景结构)
    ├── 生成/编辑 .tres 资源文件 (材质/配置)
    ├── 编辑 project.godot (项目配置)
    ├── CLI 运行测试: godot --headless --script test.gd
    └── CLI 导出构建: godot --headless --export-release "Windows" game.exe
```

---

## 六、参考链接汇总

### 主流引擎
- Godot Headless开发案例: https://thebrandonwu.substack.com/p/building-a-visual-novel-with-claude
- Godot CLI文档: https://docs.godotengine.org/en/latest/tutorials/editor/command_line_tutorial.html
- Godot 节点与场景: https://docs.godotengine.org/en/stable/tutorials/scripting/nodes_and_scene_instances.html
- Unity批处理构建: https://docs.unity3d.com/Manual/build-command-line.html
- Unreal Headless分析: https://slowburn.dev/blog/headless-fun-unreal-engine/
- Defold Bob构建器: https://defold.com/manuals/bob/

### 纯代码框架
- Raylib: https://www.raylib.com/
- Pygame-CE: https://github.com/pygame-community/pygame-ce
- Phaser: https://phaser.io/
- Love2D: https://love2d.org/
- Ursina: https://www.ursinaengine.org/
- MonoGame: https://monogame.net/
- libGDX: https://libgdx.com/
- Bevy: https://bevy.org/
- Three.js: https://threejs.org/
- Babylon.js: https://www.babylonjs.com/

### AI游戏开发工具
- Jabali Studio: https://www.jabali.ai/
- VibeGame: https://github.com/dylanebert/VibeGame
- GDevelop: https://github.com/4ian/GDevelop
- Rosebud AI: https://rosebud.ai/
- Unity MCP: https://github.com/CoplayDev/unity-mcp
- Ludus AI (Unreal): https://ludusengine.com/
- AI Game Dev Tools集合: https://github.com/Yuan-ManX/ai-game-devtools
- GameDevBench: https://arxiv.org/abs/2602.11103

### 社区讨论
- 用Claude开发Godot RTS: https://dev.to/datadeer/part-1-building-an-rts-in-godot-what-if-claude-writes-all-code-49f9
- Godot AI代码模型讨论: https://forum.godotengine.org/t/is-there-a-large-ai-code-model-specifically-for-godot/104032
- Python游戏引擎2025: https://gamefromscratch.com/python-game-engines-in-2025/
- JS游戏引擎2025: https://gamefromscratch.com/javascript-typescript-game-engines-in-2025/
- Rust游戏引擎2025: https://gamefromscratch.com/rust-game-engines-in-2025/
