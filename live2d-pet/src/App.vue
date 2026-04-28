<template>
  <div class="app-container">
    <header class="header">
      <h1>🎀 Live2D 在线宠物系统</h1>
      <div class="status-bar">
        <div class="status-item">
          <span>💖 好感度</span>
          <div class="affection-bar">
            <div class="affection-fill" :style="{ width: petStore.affection + '%' }"></div>
            <span class="affection-text">{{ petStore.affection }}/100</span>
          </div>
        </div>
      </div>
    </header>

    <main class="main-content">
      <div class="mood-indicator" v-if="!petStore.wantsAttention">
        <span class="mood-icon">{{ petStore.getMoodEmoji() }}</span>
        <span class="mood-text">{{ petStore.getMoodText() }}</span>
      </div>

      <div v-if="petStore.wantsAttention" class="notification urgent">
        <h3>🎮 宠物想要玩耍！</h3>
        <p>快点击"玩耍"按钮回应它，不然会不高兴哦~</p>
        <div class="timer">{{ petStore.attentionCountdown }}s</div>
      </div>

      <div class="live2d-container">
        <Live2DModel 
          ref="live2dRef"
          :model-path="modelPath"
          :width="modelWidth"
          :height="modelHeight"
          :scale="modelScale"
          @model-loaded="onModelLoaded"
          @tap="onTap"
          @flick="onFlick"
          @pet="onPet"
        />
      </div>

      <transition-group name="float">
        <div 
          v-for="text in petStore.floatingTexts" 
          :key="text.id"
          class="floating-text"
          :class="text.type"
          :style="{ left: '50%', top: '40%', transform: 'translateX(-50%)' }"
        >
          {{ text.text }}
        </div>
      </transition-group>
    </main>

    <div class="bottom-panel">
      <button 
        class="action-btn feed" 
        @click="feed"
        :disabled="isCooldown('feed')"
      >
        🍽️ 喂食
      </button>
      <button 
        class="action-btn play" 
        @click="play"
        :disabled="isCooldown('play')"
      >
        🎮 玩耍
      </button>
      <button 
        class="action-btn pet" 
        @click="pet"
        :disabled="isCooldown('pet')"
      >
        👋 抚摸
      </button>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted, onUnmounted } from 'vue'
import Live2DModel from './components/Live2DModel.vue'
import { petStore, startAutoAttentionSystem, stopAutoAttentionSystem } from './store/petStore'

const live2dRef = ref(null)
const modelPath = ref('/live2d/hiyori_free_t08.model3.json')

const modelWidth = ref(500)
const modelHeight = ref(500)
const modelScale = ref(0.55)

const cooldowns = {
  feed: { lastTime: 0, duration: 3000 },
  play: { lastTime: 0, duration: 2000 },
  pet: { lastTime: 0, duration: 1500 }
}

let resizeTimer = null

function adjustModelSize() {
  const width = window.innerWidth
  const height = window.innerHeight
  
  const availableHeight = height - 80 - 100
  const availableWidth = width
  
  const minDimension = Math.min(availableWidth, availableHeight, 600)
  const scale = Math.min(0.6, minDimension / 900)
  
  modelWidth.value = Math.min(550, minDimension)
  modelHeight.value = Math.min(550, minDimension)
  modelScale.value = scale
}

function handleResize() {
  if (resizeTimer) {
    clearTimeout(resizeTimer)
  }
  resizeTimer = setTimeout(() => {
    adjustModelSize()
  }, 100)
}

function isCooldown(action) {
  const now = Date.now()
  const cooldown = cooldowns[action]
  return now - cooldown.lastTime < cooldown.duration
}

function setCooldown(action) {
  cooldowns[action].lastTime = Date.now()
}

function onModelLoaded(model) {
  console.log('Live2D model loaded successfully!')
}

function onTap(event) {
  console.log('Model tapped:', event)
  petStore.addAffection(1, '点击')
}

function onFlick(event) {
  console.log('Model flicked:', event)
  petStore.addAffection(2, '轻拂')
}

function onPet() {
  console.log('Model petted')
  petStore.addAffection(3, '抚摸')
}

function feed() {
  if (isCooldown('feed')) return
  
  setCooldown('feed')
  petStore.addAffection(5, '喂食')
  
  if (live2dRef.value) {
    live2dRef.value.playHappyMotion()
  }
}

function play() {
  if (isCooldown('play')) return
  
  if (petStore.wantsAttention) {
    petStore.respondToAttention()
  } else {
    setCooldown('play')
    petStore.addAffection(4, '玩耍')
  }
  
  if (live2dRef.value) {
    live2dRef.value.playFlickMotion(0, 0)
  }
}

function pet() {
  if (isCooldown('pet')) return
  
  setCooldown('pet')
  petStore.addAffection(3, '主动抚摸')
  
  if (live2dRef.value) {
    live2dRef.value.playPetMotion()
  }
}

onMounted(() => {
  adjustModelSize()
  window.addEventListener('resize', handleResize)
  startAutoAttentionSystem()
})

onUnmounted(() => {
  window.removeEventListener('resize', handleResize)
  stopAutoAttentionSystem()
  if (petStore.attentionTimer) {
    petStore.stopAttentionRequest()
  }
})
</script>

<style>
.float-enter-active,
.float-leave-active {
  transition: all 0.3s ease;
}

.float-enter-from,
.float-leave-to {
  opacity: 0;
  transform: translateX(-50%) translateY(20px) !important;
}
</style>
