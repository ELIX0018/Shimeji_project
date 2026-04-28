# Live2D 在线宠物系统 - 安装指南

## 项目结构

```
live2d-pet/
├── public/
│   ├── live2d/              # Live2D资源目录（需要手动补充文件）
│   │   ├── hiyori_free_t08.model3.json
│   │   ├── hiyori_free_t08.physics3.json
│   │   ├── hiyori_free_t08.moc3          # 需要复制
│   │   ├── hiyori_free_t08.cdi3.json    # 需要复制
│   │   ├── hiyori_free_t08.2048/         # 需要复制
│   │   │   └── texture_00.png
│   │   └── motion/                        # 需要复制
│   │       ├── hiyori_m01.motion3.json
│   │       ├── hiyori_m02.motion3.json
│   │       ├── hiyori_m03.motion3.json
│   │       ├── hiyori_m04.motion3.json
│   │       ├── hiyori_m05.motion3.json
│   │       ├── hiyori_m06.motion3.json
│   │       ├── hiyori_m07.motion3.json
│   │       └── hiyori_m08.motion3.json
│   └── vite.svg
├── src/
│   ├── components/
│   │   └── Live2DModel.vue    # Live2D模型组件
│   ├── store/
│   │   └── petStore.js        # 状态管理（好感度系统）
│   ├── App.vue                 # 主应用组件
│   ├── main.js                 # 入口文件
│   └── style.css               # 全局样式
├── index.html
├── package.json
└── vite.config.js
```

## 安装步骤

### 步骤 1: 复制 Live2D 资源文件

由于 Live2D 资源包含二进制文件和图片，请手动从 `../hiyori_free_en/runtime/` 目录复制以下文件到 `public/live2d/` 目录：

```bash
# 在 Windows PowerShell 中执行：
# 假设当前目录是 live2d-pet

# 创建目录
mkdir -p public\live2d\motion
mkdir -p public\live2d\hiyori_free_t08.2048

# 复制模型文件
Copy-Item "..\hiyori_free_en\runtime\hiyori_free_t08.moc3" "public\live2d\"
Copy-Item "..\hiyori_free_en\runtime\hiyori_free_t08.cdi3.json" "public\live2d\"

# 复制纹理图片
Copy-Item "..\hiyori_free_en\runtime\hiyori_free_t08.2048\texture_00.png" "public\live2d\hiyori_free_t08.2048\"

# 复制所有motion文件
Copy-Item "..\hiyori_free_en\runtime\motion\*.json" "public\live2d\motion\"
```

### 步骤 2: 安装依赖

```bash
cd live2d-pet
npm install
```

### 步骤 3: 启动开发服务器

```bash
npm run dev
```

然后在浏览器中打开 http://localhost:3000

## 功能说明

### 1. Live2D 模型显示
- 使用 `pixi-live2d-display` 库加载和渲染 Live2D Cubism 3 模型
- 支持完整的动画效果和物理引擎
- 模型会自动播放 idle 动画

### 2. 互动功能

#### 点击/抚摸
- 点击模型：播放 Tap 动画，好感度 +1
- 长按模型（>500ms）：播放抚摸动画，好感度 +3
- 轻拂模型：播放 Flick 动画，好感度 +2

#### 按钮互动
- **🍽️ 喂食**：播放开心动画，好感度 +5（冷却3秒）
- **🎮 玩耍**：播放玩耍动画，好感度 +4（冷却2秒）
- **👋 抚摸**：播放抚摸动画，好感度 +3（冷却1.5秒）

### 3. 好感度系统
- 初始好感度：50
- 好感度范围：0-100
- 根据好感度显示不同心情表情：
  - 80-100: 😊 超级开心
  - 60-79: 🙂 开心
  - 40-59: 😐 普通
  - 20-39: 😔 有点难过
  - 0-19: 😭 非常难过

### 4. 宠物主动请求玩耍机制
- 每隔 30 秒，如果没有互动，宠物会主动请求玩耍
- 请求会显示紧急通知，并有 5 秒倒计时
- 如果在 5 秒内点击"玩耍"按钮回应：好感度 +3
- 如果未及时回应：好感度 -5

### 5. UI 设计
- 粉色渐变主题，可爱温馨
- 顶部状态栏显示好感度进度条
- 右上角显示当前心情
- 底部三个互动按钮
- 浮动文字显示好感度变化

## 技术栈

- **Vue 3** - 前端框架
- **Vite** - 构建工具
- **PixiJS 6** - 2D渲染引擎
- **pixi-live2d-display 0.4.0** - Live2D渲染库
- **Live2D Cubism 3 SDK** - 用于渲染Live2D模型

## 注意事项

1. **Live2D Cubism Core**: `pixi-live2d-display` 库已经内置了 Cubism Core，无需额外下载

2. **模型许可**: 请确保遵守 Live2D 模型的使用许可协议。本项目使用的是 Live2D 官方提供的免费示例模型 "Hiyori Momose - FREE"

3. **浏览器兼容性**: 确保使用现代浏览器（Chrome、Firefox、Safari 等）

4. **跨域问题**: 由于加载本地资源，请确保通过开发服务器访问（http://localhost:3000），而不是直接打开 HTML 文件

## 故障排除

### 问题 1: 模型不显示
- 检查 `public/live2d/` 目录下的文件是否完整
- 检查浏览器控制台是否有错误信息
- 确保所有 JSON 文件路径正确

### 问题 2: 动画不播放
- 检查 motion 文件是否都在 `public/live2d/motion/` 目录
- 检查 `model3.json` 中的文件路径是否正确

### 问题 3: 依赖安装失败
- 尝试使用 `npm install --legacy-peer-deps`
- 检查 Node.js 版本（建议 v16+）

## 构建生产版本

```bash
npm run build
```

构建产物将在 `dist/` 目录中。

## 预览生产版本

```bash
npm run preview
```
