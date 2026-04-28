<template>
  <div class="live2d-model-container" ref="containerRef">
    <div v-if="loading" class="loading">
      <div class="spinner"></div>
      <span>正在加载角色...</span>
    </div>
    <canvas ref="canvasRef" @click="handleClick" @mousedown="handleMouseDown" @mouseup="handleMouseUp" @touchstart="handleTouchStart" @touchend="handleTouchEnd"></canvas>
  </div>
</template>

<script setup>
import { ref, onMounted, onUnmounted, watch } from 'vue'
import * as PIXI from 'pixi.js'
import { Live2DModel } from 'pixi-live2d-display/cubism4'

window.PIXI = PIXI

const props = defineProps({
  modelPath: {
    type: String,
    required: true
  },
  width: {
    type: Number,
    default: 500
  },
  height: {
    type: Number,
    default: 500
  },
  scale: {
    type: Number,
    default: 0.5
  }
})

const emit = defineEmits(['modelLoaded', 'tap', 'flick', 'pet'])

const containerRef = ref(null)
const canvasRef = ref(null)
const loading = ref(true)

let app = null
let model = null
let isDragging = false
let dragStartTime = 0
let dragStartPos = { x: 0, y: 0 }

const motionGroups = {
  idle: 'Idle',
  tap: 'Tap',
  tapBody: 'Tap@Body',
  flick: 'Flick',
  flickDown: 'FlickDown',
  flickBody: 'Flick@Body'
}

watch(() => props.scale, (newScale) => {
  if (model) {
    model.scale.set(newScale)
  }
})

onMounted(async () => {
  await initPixi()
  await loadModel()
})

onUnmounted(() => {
  if (model) {
    model.destroy()
  }
  if (app) {
    app.destroy(true)
  }
})

async function initPixi() {
  app = new PIXI.Application({
    view: canvasRef.value,
    width: props.width,
    height: props.height,
    backgroundAlpha: 0,
    antialias: true,
    resolution: window.devicePixelRatio || 1,
    autoDensity: true
  })
}

async function loadModel() {
  try {
    model = await Live2DModel.from(props.modelPath, {
      autoInteract: false
    })
    
    model.on('hit', (hitAreas) => {
      console.log('Hit areas:', hitAreas)
      handleHit(hitAreas)
    })

    model.scale.set(props.scale)
    model.x = app.screen.width / 2
    model.y = app.screen.height / 2 + 80
    
    model.anchor.set(0.5, 0.6)

    app.stage.addChild(model)
    
    loading.value = false
    emit('modelLoaded', model)
    
    startIdleMotion()
  } catch (error) {
    console.error('Failed to load Live2D model:', error)
    loading.value = false
  }
}

function startIdleMotion() {
  if (!model) return
  
  const playIdleMotion = () => {
    if (model && model.internalModel) {
      const idleMotions = model.internalModel.motionManager.definitions['Idle']
      if (idleMotions && idleMotions.length > 0) {
        const randomIndex = Math.floor(Math.random() * idleMotions.length)
        model.motion('Idle', randomIndex, { loop: false })
      }
    }
  }
  
  playIdleMotion()
  
  setInterval(() => {
    if (model && !model.internalModel.motionManager.isFinished()) return
    playIdleMotion()
  }, 8000)
}

function handleClick(event) {
  if (!model) return
  
  const rect = canvasRef.value.getBoundingClientRect()
  const x = event.clientX - rect.left
  const y = event.clientY - rect.top
  
  const localPos = getLocalPosition(x, y)
  
  if (isDragging) return
  
  emit('tap', { x, y, localPos })
  playTapMotion(localPos)
}

function handleMouseDown(event) {
  isDragging = true
  dragStartTime = Date.now()
  
  const rect = canvasRef.value.getBoundingClientRect()
  dragStartPos = {
    x: event.clientX - rect.left,
    y: event.clientY - rect.top
  }
}

function handleMouseUp(event) {
  if (!isDragging) return
  
  const rect = canvasRef.value.getBoundingClientRect()
  const endPos = {
    x: event.clientX - rect.left,
    y: event.clientY - rect.top
  }
  
  const dx = endPos.x - dragStartPos.x
  const dy = endPos.y - dragStartPos.y
  const distance = Math.sqrt(dx * dx + dy * dy)
  const duration = Date.now() - dragStartTime
  
  if (distance > 50 && duration < 500) {
    emit('flick', { start: dragStartPos, end: endPos, distance })
    playFlickMotion(dx, dy)
  } else if (duration > 500 && distance < 30) {
    emit('pet')
    playPetMotion()
  }
  
  isDragging = false
}

function handleTouchStart(event) {
  event.preventDefault()
  const touch = event.touches[0]
  handleMouseDown({ clientX: touch.clientX, clientY: touch.clientY })
}

function handleTouchEnd(event) {
  event.preventDefault()
  if (event.changedTouches.length > 0) {
    const touch = event.changedTouches[0]
    handleMouseUp({ clientX: touch.clientX, clientY: touch.clientY })
  }
}

function getLocalPosition(x, y) {
  if (!model) return { x: 0, y: 0 }
  
  const transform = model.transform.worldTransform
  const inverse = transform.clone().invert()
  
  const point = new PIXI.Point(x, y)
  return inverse.apply(point)
}

function handleHit(hitAreas) {
  if (hitAreas.includes('Body')) {
    playBodyHitMotion()
  }
}

function playTapMotion(localPos) {
  if (!model) return
  
  if (model.internalModel.motionManager.isFinished()) {
    const hasBodyMotion = model.internalModel.motionManager.definitions['Tap@Body']
    if (hasBodyMotion && Math.random() > 0.5) {
      model.motion('Tap@Body', 0)
    } else {
      model.motion('Tap', 0)
    }
  }
}

function playBodyHitMotion() {
  if (!model) return
  
  if (model.internalModel.motionManager.isFinished()) {
    model.motion('Tap@Body', 0)
  }
}

function playFlickMotion(dx, dy) {
  if (!model) return
  
  if (model.internalModel.motionManager.isFinished()) {
    if (dy > 0 && Math.abs(dy) > Math.abs(dx)) {
      model.motion('FlickDown', 0)
    } else if (Math.random() > 0.5) {
      model.motion('Flick@Body', 0)
    } else {
      model.motion('Flick', 0)
    }
  }
}

function playPetMotion() {
  if (!model) return
  
  if (model.internalModel.motionManager.isFinished()) {
    const motions = ['Tap@Body', 'Flick@Body', 'Tap']
    const randomMotion = motions[Math.floor(Math.random() * motions.length)]
    model.motion(randomMotion, 0)
  }
}

function playHappyMotion() {
  if (!model) return
  
  if (model.internalModel.motionManager.isFinished()) {
    model.motion('Flick', 0)
  }
}

function playSadMotion() {
  if (!model) return
  
  if (model.internalModel.motionManager.isFinished()) {
    model.motion('FlickDown', 0)
  }
}

function playMotion(group, index = 0) {
  if (!model) return
  
  if (model.internalModel.motionManager.isFinished()) {
    model.motion(group, index)
  }
}

defineExpose({
  playTapMotion,
  playFlickMotion,
  playPetMotion,
  playHappyMotion,
  playSadMotion,
  playMotion,
  getModel: () => model
})
</script>

<style scoped>
.live2d-model-container {
  width: 100%;
  height: 100%;
  display: flex;
  justify-content: center;
  align-items: center;
  position: relative;
}

canvas {
  max-width: 100%;
  max-height: 100%;
  object-fit: contain;
  cursor: pointer;
}
</style>
