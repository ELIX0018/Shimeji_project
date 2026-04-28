import { reactive, ref } from 'vue'

export const petStore = reactive({
  affection: 50,
  mood: 'normal',
  isPlaying: false,
  wantsAttention: false,
  attentionTimer: null,
  attentionCountdown: 0,
  lastInteractionTime: Date.now(),
  floatingTexts: [],

  moodTexts: {
    veryHappy: '超级开心',
    happy: '开心',
    normal: '普通',
    sad: '有点难过',
    verySad: '非常难过'
  },

  getMoodEmoji() {
    if (this.affection >= 80) return '😊'
    if (this.affection >= 60) return '🙂'
    if (this.affection >= 40) return '😐'
    if (this.affection >= 20) return '😔'
    return '😭'
  },

  getMoodText() {
    if (this.affection >= 80) return this.moodTexts.veryHappy
    if (this.affection >= 60) return this.moodTexts.happy
    if (this.affection >= 40) return this.moodTexts.normal
    if (this.affection >= 20) return this.moodTexts.sad
    return this.moodTexts.verySad
  },

  addAffection(amount, reason = '') {
    this.affection = Math.min(100, Math.max(0, this.affection + amount))
    this.lastInteractionTime = Date.now()
    
    if (amount > 0) {
      this.showFloatingText(`+${amount} 💖`, 'positive')
    } else if (amount < 0) {
      this.showFloatingText(`${amount} 💔`, 'negative')
    }
  },

  showFloatingText(text, type = 'positive') {
    const id = Date.now()
    this.floatingTexts.push({ id, text, type })
    setTimeout(() => {
      const index = this.floatingTexts.findIndex(t => t.id === id)
      if (index > -1) {
        this.floatingTexts.splice(index, 1)
      }
    }, 1000)
  },

  startAttentionRequest() {
    if (this.wantsAttention || this.isPlaying) return
    
    this.wantsAttention = true
    this.attentionCountdown = 5
    
    this.attentionTimer = setInterval(() => {
      this.attentionCountdown--
      if (this.attentionCountdown <= 0) {
        this.stopAttentionRequest()
        this.addAffection(-5, '没有及时回应')
      }
    }, 1000)
  },

  respondToAttention() {
    if (!this.wantsAttention) return
    
    this.stopAttentionRequest()
    this.addAffection(3, '及时回应')
    this.isPlaying = true
    
    setTimeout(() => {
      this.isPlaying = false
    }, 2000)
  },

  stopAttentionRequest() {
    this.wantsAttention = false
    if (this.attentionTimer) {
      clearInterval(this.attentionTimer)
      this.attentionTimer = null
    }
    this.attentionCountdown = 0
  },

  reset() {
    this.affection = 50
    this.wantsAttention = false
    this.stopAttentionRequest()
    this.floatingTexts = []
  }
})

export const AUTO_ATTENTION_INTERVAL = 30000

let autoAttentionTimer = null

export function startAutoAttentionSystem() {
  if (autoAttentionTimer) return
  
  autoAttentionTimer = setInterval(() => {
    const timeSinceLastInteraction = Date.now() - petStore.lastInteractionTime
    if (timeSinceLastInteraction >= AUTO_ATTENTION_INTERVAL && !petStore.wantsAttention && !petStore.isPlaying) {
      petStore.startAttentionRequest()
    }
  }, 5000)
}

export function stopAutoAttentionSystem() {
  if (autoAttentionTimer) {
    clearInterval(autoAttentionTimer)
    autoAttentionTimer = null
  }
}
