<template>
  <div
      ref="timeLineContainer"
      class="timeLineContainer"
      :class="{ 'is-dark': resolvedColors.isDark }"
      :style="{
      backgroundColor: backgroundColor
    }"
      @touchstart="onTouchstart"
      @touchmove="onTouchmove"
      @mousedown="onMousedown"
      @mouseout="onMouseout"
      @mousemove="onMousemove"
      @mouseleave="onMouseleave"
  >
    <canvas
        ref="canvas"
        class="canvas"
        @mousewheel.stop.prevent="onMouseweel"
    />
    <div
        v-if="showWindowList && windowList && windowList.length > 1"
        ref="windowList"
        class="windowList"
        @scroll="onWindowListScroll"
    >
      <WindowListItem
          v-for="(item, index) in windowListInner"
          ref="WindowListItem"
          :key="index"
          :index="index"
          :data="item"
          :total-m-s="totalMS"
          :start-timestamp="startTimestamp"
          :width="width"
          :active="item.active"
          @click_window_timeSegments="triggerClickWindowTimeSegments"
          @click="toggleActive(index)"
      />
    </div>
  </div>
</template>

<script>
import dayjs from 'dayjs'
import WindowListItem from './WindowListItem'
import {
  ONE_HOUR_STAMP,
  ZOOM,
  ZOOM_HOUR_GRID,
  ZOOM_DATE_SHOW_RULE,
  MOBILE_ZOOM_HOUR_GRID,
  MOBILE_ZOOM_DATE_SHOW_RULE
} from './constant'

/**
 * @Author: Wang Lin 25
 * @Date: 2021-01-19 20:15:07
 * @Desc: Horário eixo componente
 */
export default {
  name: 'TimeLine',
  components: {
    WindowListItem
  },
  props: {
    // inicial Horário ， Ponto que em Horário ， Por padrão, o dia 0 Ponto
    initTime: {
      type: [Number, String],
      default: ''
    },
    // Exibir Ao vivo Intervalo de horas ， ou seja intervalo escala que Permitir Intervalo de horas
    /*
      {
        start: '2020-12-19 18:30:00',// Permitir Exibir mais h intervalo
        end: '2021-01-20 10:0:00'// Permitir Exibir mais grande Horário
      }
    */
    timeRange: {
      type: Object,
      default() {
        return {}
      }
    },
    // inicial Horário Resolução
    initZoomIndex: {
      type: Number,
      default: 5 // 24 h
    },
    // define se exibe intervalo linha vertical
    showCenterLine: {
      type: Boolean,
      default: true
    },
    // intervalo linha vertical estilo
    centerLineStyle: {
      type: Object,
      default() {
        return {
          width: 2,
          color: '#409eff'
        }
      }
    },
    // Data e hora cor do texto
    textColor: {
      type: String,
      default: 'rgba(255,255,255,0.55)'
    },
    // passagem do mouse Exibir Horário cor do texto
    hoverTextColor: {
      type: String,
      default: '#ffffff'
    },
    // Horário segmento cor
    lineColor: {
      type: String,
      default: 'rgba(255,255,255,0.12)'
    },
    // Horário segmento Altura ocupa altura da timeline compara exemplo
    lineHeightRatio: {
      type: Object,
      default() {
        return {
          date: 0.35, // 0 Ponto h dia data segmento Altura
          time: 0.22, // Exibir Horário segmento Altura
          none: 0.1, // não Exibir Horário segmento Altura
          hover: 0.32 // passagem do mouse h Exibir período Altura
        }
      }
    },
    // passagem do mouse h define se exibe real h que em Horário
    showHoverTime: {
      type: Boolean,
      default: true
    },
    // Formatar passagem do mouse Horário
    hoverTimeFormat: {
      type: Function
    },
    // precisa Exibir Horário cor trecho
    /*
      {
        beginTime: new Date('2021-01-19 14:30:00').getTime(),// Início timestamp
        endTime: new Date('2021-01-20 18:00:00').getTime(),// Fim timestamp
        color: '#FA3239',// cor
        startRatio: 0.65,// proporção inicial da altura, ou seja top=altura da timeline*startRatio
        endRatio: 0.9// proporção final da altura, ou seja bottom=altura da timeline*endRatio
      }
    */
    timeSegments: {
      type: Array,
      default: () => {
      }
    },
    // Horário eixo fundo cenário cor
    backgroundColor: {
      type: String,
      default: '#141414'
    },
    // define se Permitir Alternar Resolução
    enableZoom: {
      type: Boolean,
      default: true
    },
    // define se Permitir arrasta
    enableDrag: {
      type: Boolean,
      default: true
    },
    // janela Lista ， se janela Quantidade grande em 1 diálogo pode com configuração este item(ns) ， vai Exibir e janela correspondente Quantidade Horário eixo ， Somente o modo um janela diálogo solicita direto usa base este Horário eixo
    /*
      {
        timeSegments: [// período
          {
            beginTime: new Date('2021-01-19 14:30:00').getTime(),// Início timestamp
            endTime: new Date('2021-01-20 18:00:00').getTime(),// Fim timestamp
            color: '#FA3239',// cor
            startRatio: 0.65,// proporção inicial da altura, ou seja top=altura da timeline*startRatio
            endRatio: 0.9// proporção final da altura, ou seja bottom=altura da timeline*endRatio
          }
        ],
        // você Outros anexa adiciona Informações...
      }
    */
    windowList: {
      type: Array,
      default() {
        return []
      }
    },
    // quando Exibir windowList h base altura da timeline
    baseTimeLineHeight: {
      type: Number,
      default: 50
    },
    // inicial selecionados janela Horário eixo
    initSelectWindowTimeLineIndex: {
      type: Number,
      default: -1
    },
    // define se é Telefone ponta
    isMobile: {
      type: Boolean,
      default: false
    },
    // botão do mouse pressionado e solta distância distancia pequeno em O valor reconhece para Sim evento de clique
    maxClickDistance: {
      type: Number,
      default: 3
    },
    // desenha o período h para calcula sai vem coordenada rótulo entra linha 4 arredonda 5 entrada ， pode com armamento fim mútuo conecta período desenha sai vem tem intervalo separa questão tema
    roundWidthTimeSegments: {
      type: Boolean,
      default: true
    },
    // personalizado Exibir qual alguns Horário
    customShowTime: {
      type: Function
    },
    // 0 Ponto trata define se exibe dia data
    showDateAtZero: {
      type: Boolean,
      default: true
    },
    // Estendido ZOOM Lista ， este array dados vai Acrescentar e interno parte ZOOM array ， correspondente zoomIndex para depois acumula adiciona ou seja pode ， interno parte 1 total tem 11zoom， aquele que você Acrescentar 1 item(ns) ， correspondente zoomIndex para 11， porque para Sim de zero abre início calcula número
    // array Tipo ， array a cada 1 item(ns) para ：
    /*
      {
        zoom: 26,// Horário Resolução ， inteiro Horário o eixo representa Intervalo de horas ， único posição ： h
        zoomHourGrid: 0.5,// Horário Resolução correspondente a cada célula h número ， ou seja Horário eixo acima mais pequeno célula representa tabela vários menos h
        mobileZoomHourGrid: 2, // Telefone modo abaixo Horário Resolução correspondente a cada célula h número ， se não usa ajusta configura Telefone ponta ， pode com não usa Configurações
      }
    */
    // igual h você precisa de envia recursivo customShowTime Propriedade vem personalizado controle Horário Exibir ， Não então vai reporta erro ， porque para interno define regra então Somente o modo 11
    extendZOOM: {
      type: Array,
      default() {
        return []
      }
    },
    // Formatar Horário eixo Exibir Horário
    formatTime: {
      type: Function
    }
  },
  data() {
    return {
      width: 0,
      height: 0,
      ctx: null,
      currentZoomIndex: 0,
      currentTime: 0,
      startTimestamp: 0,
      mousedown: false,
      mousedownX: 0,
      mousedownY: 0,
      mousedownCacheStartTimestamp: 0,
      showWindowList: false,
      windowListInner: [],
      mousemoveX: -1,
      watchTimeList: [],
      resolvedColors: {
        centerLineColor: '#409eff',
        bgPanel: 'rgba(0, 0, 0, 0.7)',
        textStrong: 'rgba(255,255,255,0.85)',
        textColor: 'rgba(255,255,255,0.55)',
        hoverTextColor: '#ffffff',
        lineColor: 'rgba(255,255,255,0.12)',
        isDark: false
      }
    }
  },
  computed: {
    // inteiro Horário eixo que representa tabela ms número
    totalMS() {
      return ZOOM[this.currentZoomIndex] * ONE_HOUR_STAMP
    },
    // Intervalo de horas Horário timestamp indica
    timeRangeTimestamp() {
      const t = {}
      if (this.timeRange.start) {
        t.start = typeof this.timeRange.start === 'number' ? this.timeRange.start : new Date(this.timeRange.start).getTime()
      }
      if (this.timeRange.end) {
        t.end = typeof this.timeRange.end === 'number' ? this.timeRange.end : new Date(this.timeRange.end).getTime()
      }
      return t
    },
    ACT_ZOOM_HOUR_GRID() {
      return this.isMobile ? MOBILE_ZOOM_HOUR_GRID : ZOOM_HOUR_GRID
    },
    ACT_ZOOM_DATE_SHOW_RULE() {
      return this.isMobile ? MOBILE_ZOOM_DATE_SHOW_RULE : ZOOM_DATE_SHOW_RULE
    },
    // ano mês modo
    yearMonthMode() {
      return this.currentZoomIndex === 9
    },
    // ano modo
    yearMode() {
      return this.currentZoomIndex === 10
    }
  },
  watch: {
    timeSegments: {
      deep: true,
      handler: 'reRender'
    }
  },
  created() {
    this.extendZOOM.forEach((item) => {
      ZOOM.push(item.zoom)
      ZOOM_HOUR_GRID.push(item.zoomHourGrid)
      MOBILE_ZOOM_HOUR_GRID.push(item.mobileZoomHourGrid)
    })
  },
  mounted() {
    this.setInitData()
    this.init()
    this.syncThemeColors()
    this.draw(false)
    this.onMouseup = this.onMouseup.bind(this)
    this.onResize = this.onResize.bind(this)
    this.onTouchend = this.onTouchend.bind(this)
    if (this.isMobile) {
      window.addEventListener('touchend', this.onTouchend)
    } else {
      window.addEventListener('mouseup', this.onMouseup)
    }
    window.addEventListener('resize', this.onResize)
    this.observeThemeChange()
  },
  beforeDestroy() {
    if (this.isMobile) {
      window.removeEventListener('touchend', this.onTouchend)
    } else {
      window.removeEventListener('mouseup', this.onMouseup)
    }
    window.removeEventListener('resize', this.onResize)
    if (this._themeObserver) {
      this._themeObserver.disconnect()
      this._themeObserver = null
    }
  },
  methods: {
    /**
     * @Author: Wang Lin 25
     * @Date: 2021-01-19 20:20:45
     * @Desc: Configurações inicial dados
     */
    setInitData() {
      // interno parte janela Lista dados
      this.windowListInner = this.windowList.map((item, index) => {
        return {
          ...item,
          active: this.initSelectWindowTimeLineIndex === index
        }
      })
      // obrigatório precisa antes Configurações currentZoomIndex
      // inicial Horário Resolução
      this.currentZoomIndex =
          this.initZoomIndex >= 0 && this.initZoomIndex < ZOOM.length
              ? this.initZoomIndex
              : 5
      // inicial Atual Horário
      this.startTimestamp =
          (this.initTime
              ? typeof this.initTime === 'number' ? this.initTime : new Date(this.initTime).getTime()
              : new Date(dayjs().format('YYYY-MM-DD 00:00:00')).getTime()) -
          this.totalMS / 2
      // conforme Intervalo de horas verifica e corrige Início
      this.fixStartTimestamp()
    },

    /**
     * @Author: Wang Lin 25
     * @Date: 2021-01-20 16:01:21
     * @Desc: conforme Intervalo de horas verifica e corrige Início
     */
    fixStartTimestamp() {
      const hfms = this.totalMS / 2
      const ct = this.startTimestamp + hfms
      if (this.timeRangeTimestamp.start && ct < this.timeRangeTimestamp.start) {
        this.startTimestamp = this.timeRangeTimestamp.start - hfms
      }
      if (this.timeRangeTimestamp.end && ct > this.timeRangeTimestamp.end) {
        this.startTimestamp = this.timeRangeTimestamp.end - hfms
      }
    },

    /**
     * @Author: Wang Lin 25
     * @Date: 2020-04-14 09:20:22
     * @Desc: inicializa
     */
    init() {
      const {
        width,
        height
      } = this.$refs.timeLineContainer.getBoundingClientRect()
      this.width = width
      this.height =
          this.windowList.length > 1 ? this.baseTimeLineHeight : height
      this.$refs.canvas.width = this.width
      this.$refs.canvas.height = this.height
      this.ctx = this.$refs.canvas.getContext('2d')
      this.showWindowList = true
    },

    /**
     * @Author: Wang Lin 25
     * @Date: 2020-04-14 09:27:18
     * @Desc: desenha método
     */
    draw(flag) {
      if (flag) {
        this.drawTimeSegments()
        this.addGraduations()
        this.drawMiddleLine()
        return
      }

      // ordem ordem muito novamente precisa ， não então camada nível não para
      this.drawTimeSegments()
      this.addGraduations()
      this.drawMiddleLine()

      this.currentTime = this.startTimestamp + this.totalMS / 2
      this.$emit('timeChange', this.currentTime)

      // Notificação janela Horário eixo renderiza renderiza
      try {
        this.$refs.WindowListItem.forEach((item) => {
          item.draw(false)
        })
        // eslint-disable-next-line no-empty
      } catch (error) {
      }

      // Atualizar observa Horário Localização
      this.updateWatchTime()
    },

    /**
     * @Author: Wang Lin 25
     * @Date: 2021-01-21 10:50:11
     * @Desc:  Atualizar observa Horário Localização
     */
    updateWatchTime() {
      this.watchTimeList.forEach((item) => {
        // Atual não em Exibir faixa interno
        if (item.time < this.startTimestamp || item.time > this.startTimestamp + this.totalMS) {
          item.callback(-1, -1)
        } else { // em faixa interno
          const x = (item.time - this.startTimestamp) * (this.width / this.totalMS)
          let y = 0
          const {left, top} = this.$refs.canvas.getBoundingClientRect()
          if (item.windowTimeLineIndex !== -1 && this.windowList.length > 1 && item.windowTimeLineIndex >= 0 && item.windowTimeLineIndex < this.windowList.length) {
            const rect = this.$refs.WindowListItem[item.windowTimeLineIndex].getRect()
            y = rect ? rect.top : top
          } else {
            y = top
          }
          item.callback(x + left, y)
        }
      })
    },

    /**
     * @Author: Wang Lin 25
     * @Date: 2020-04-14 09:27:46
     * @Desc: desenha intervalo linha vertical
     */
    drawMiddleLine() {
      if (!this.showCenterLine) {
        return
      }
      const {width} = this.centerLineStyle
      const color = this.resolvedColors.centerLineColor
      const x = this.width / 2

      // efeito de brilho
      this.ctx.save()
      this.ctx.shadowColor = color
      this.ctx.shadowBlur = 8
      this.drawLine(x, 0, x, this.height, width, color)
      this.ctx.restore()

      // topo indica ponteiro
      const pointerSize = 5
      this.ctx.save()
      this.ctx.beginPath()
      this.ctx.moveTo(x - pointerSize, 0)
      this.ctx.lineTo(x + pointerSize, 0)
      this.ctx.lineTo(x, pointerSize + 1)
      this.ctx.closePath()
      this.ctx.fillStyle = color
      this.ctx.shadowColor = color
      this.ctx.shadowBlur = 6
      this.ctx.fill()
      this.ctx.restore()
    },

    /**
     * @Author: Wang Lin 25
     * @Date: 2020-04-14 11:03:44
     * @Desc: desenha Horário escala
     */
    addGraduations() {
      this.ctx.beginPath()
      // 1 total pode com desenha célula número
      const gridNum =
          ZOOM[this.currentZoomIndex] / this.ACT_ZOOM_HOUR_GRID[this.currentZoomIndex]
      // 1 célula vários menos ms
      const msPerGrid = this.ACT_ZOOM_HOUR_GRID[this.currentZoomIndex] * ONE_HOUR_STAMP
      // a cada célula intervalo distância ， 1 célula vários menos pixel largura
      const pxPerGrid = this.width / gridNum
      // altera copia ： novamente novo calcula Início desvio move ， garante mantém para alinha e correto garante escala Ponto
      const firstVisibleTime = this.startTimestamp
      let firstGridTime
      
      // na um não cedo em startTimestamp grade Horário
      const remainder = firstVisibleTime % msPerGrid
      if (remainder === 0) {
        firstGridTime = firstVisibleTime
      } else {
        firstGridTime = firstVisibleTime - remainder + msPerGrid
      }
      
      const msOffset = firstGridTime - this.startTimestamp
      const pxOffset = (msOffset / msPerGrid) * pxPerGrid
      
      for (let i = 0; i < gridNum; i++) {
        const currentStartTimestamp = firstGridTime + i * msPerGrid
        let adjustMsOffset = 0
        // Resolução com ano como unidade
        if (this.yearMode) {
          adjustMsOffset = currentStartTimestamp - new Date(`${dayjs(currentStartTimestamp).format('YYYY')}-01-01 00:00:00`).getTime()
        } else if (this.yearMonthMode) {
          // Resolução com mês como unidade
          adjustMsOffset = currentStartTimestamp - new Date(`${dayjs(currentStartTimestamp).format('YYYY')}-${dayjs(currentStartTimestamp).format('MM')}-01 00:00:00`).getTime()
        }
        const x = pxOffset + i * pxPerGrid - (adjustMsOffset / msPerGrid) * pxPerGrid
        const graduationTime = currentStartTimestamp - adjustMsOffset
        let h = 0
        let lineWidth = 1
        // altera copia ： cria date h usa mais adiciona preciso garante Forma ， evita isenta arredonda entrada erro diferença
        const date = new Date(Math.round(graduationTime / 1000) * 1000)
        // 0 Ponto Exibir dia data
        if (this.showDateAtZero && date.getHours() === 0 && date.getMinutes() === 0) {
          h = this.height * (this.lineHeightRatio.date === undefined ? 0.35 : this.lineHeightRatio.date)
          lineWidth = 2
          this.ctx.fillStyle = this.resolvedColors.textStrong
          this.ctx.font = 'bold 12px sans-serif'
          this.ctx.fillText(
              this.graduationTitle(graduationTime),
              x - 13,
              h + 16
          )
        } else if (this.checkShowTime(date)) {
          // seu restante Horário conforme cada próprio regra então Exibir
          h = this.height * (this.lineHeightRatio.time === undefined ? 0.22 : this.lineHeightRatio.time)
          this.ctx.fillStyle = this.resolvedColors.textColor
          this.ctx.font = '11px sans-serif'
          this.ctx.fillText(
              this.graduationTitle(graduationTime),
              x - 13,
              h + 14
          )
        } else {
          // não Exibir Horário segmento
          h = this.height * (this.lineHeightRatio.none === undefined ? 0.1 : this.lineHeightRatio.none)
        }
        this.drawLine(x, 0, x, h, lineWidth, this.resolvedColors.lineColor)
      }
    },

    // verifica define se precisa de Exibir O Horário
    checkShowTime(date) {
      if (this.customShowTime) {
        const res = this.customShowTime(date, this.currentZoomIndex)
        if (res === true) {
          return true
        } else if (res === false) {
          return false
        }
      }
      
      // altera copia ： para evita isenta por em Horário Precisão problema que causa a perda de 12 Ponto ， nós nós faz um conteúdo erro verifica
      // verifica original date anexa próximo Horário Ponto
      const rule = this.ACT_ZOOM_DATE_SHOW_RULE[this.currentZoomIndex]
      
      // primeiro antes verifica original Horário
      if (rule(date)) {
        return true
      }
      
      // então depois verifica antes depois 1 s Horário ， armamento fim Precisão problema que causa a perda de
      const time = date.getTime()
      for (let offset = -1000; offset <= 1000; offset += 1000) {
        if (offset !== 0) {
          const nearDate = new Date(time + offset)
          if (rule(nearDate)) {
            return true
          }
        }
      }
      
      return false
    },

    /**
     * @Author: Wang Lin 25
     * @Date: 2020-04-14 15:42:49
     * @Desc: desenha o período
     */
    drawTimeSegments(callback, path) {
      const PX_PER_MS = this.width / this.totalMS // px/ms, pixels por milissegundo
      this.timeSegments.forEach((item) => {
        if (
            item.beginTime <= this.startTimestamp + this.totalMS
        ) {
          const hasEndTime = item.endTime >= this.startTimestamp
          this.ctx.beginPath()
          let x = (item.beginTime - this.startTimestamp) * PX_PER_MS
          let w
          if (x < 0) {
            x = 0
            w = hasEndTime ? (item.endTime - this.startTimestamp) * PX_PER_MS : 1
          } else {
            w = hasEndTime ? (item.endTime - item.beginTime) * PX_PER_MS : 1
          }
          const heightStartRatio = item.startRatio === undefined ? 0.6 : item.startRatio
          const heightEndRatio = item.endRatio === undefined ? 0.9 : item.endRatio
          if (this.roundWidthTimeSegments) {
            x = Math.round(x)
            w = Math.round(w)
          }
          // evita isenta período pequeno em 1px desenha não sai vem
          w = Math.max(1, w)

          const segX = x
          const segY = this.height * heightStartRatio
          const segW = w
          const segH = this.height * (heightEndRatio - heightStartRatio)
          const radius = Math.min(4, segH / 2, segW / 2)

          if (path) {
            this.drawRoundRect(this.ctx, segX, segY, segW, segH, radius)
          } else {
            this.ctx.save()
            // efeito de brilho
            this.ctx.shadowColor = item.color
            this.ctx.shadowBlur = 10
            this.ctx.shadowOffsetX = 0
            this.ctx.shadowOffsetY = 0
            // gradual altera preenche preenche
            const gradient = this.ctx.createLinearGradient(segX, segY, segX, segY + segH)
            gradient.addColorStop(0, this.lightenColor(item.color, 30))
            gradient.addColorStop(1, item.color)
            this.ctx.fillStyle = gradient
            this.drawRoundRect(this.ctx, segX, segY, segW, segH, radius)
            this.ctx.fill()
            this.ctx.restore()
          }
          callback && callback(item)
        }
      })
    },

    // dispara toque abre início Evento
    onTouchstart(e) {
      if (!this.isMobile) {
        return
      }
      e = e.touches[0]
      this.onPointerdown(e)
    },

    /**
     * @Author: Wang Lin 25
     * @Date: 2020-04-14 14:29:40
     * @Desc: botão do mouse pressionado Evento
     */
    onMousedown(e) {
      if (this.isMobile) {
        return
      }
      this.onPointerdown(e)
    },

    // conforme abaixo Evento
    onPointerdown(e) {
      const pos = this.getClientOffset(e)
      this.mousedownX = pos[0]
      this.mousedownY = pos[1]
      this.mousedown = true
      this.mousedownCacheStartTimestamp = this.startTimestamp
      this.$emit('mousedown', e)
    },

    // dispara toque fim Evento
    onTouchend(e) {
      if (!this.isMobile) {
        return
      }
      e = e.touches[0]
      this.onPointerup(e)
    },

    /**
     * @Author: Wang Lin 25
     * @Date: 2020-04-14 14:38:30
     * @Desc: mouse solta
     */
    onMouseup(e) {
      if (this.isMobile) {
        return
      }
      this.onPointerup(e)
    },

    // solta Evento
    onPointerup(e) {
      // dispara click Evento
      const pos = this.getClientOffset(e)
      const reset = () => {
        this.mousedown = false
        this.mousedownX = 0
        this.mousedownY = 0
        this.mousedownCacheStartTimestamp = 0
      }
      if (
          Math.abs(pos[0] - this.mousedownX) <= this.maxClickDistance &&
          Math.abs(pos[1] - this.mousedownY) <= this.maxClickDistance
      ) {
        reset()
        this.onClick(...pos)
        return
      }
      if (this.mousedown && this.enableDrag) {
        reset()
        this.$emit('dragTimeChange', this.currentTime)
      } else {
        reset()
      }
      this.$emit('mouseup', e)
    },

    // dispara toque movimento Evento
    onTouchmove(e) {
      if (!this.isMobile) {
        return
      }
      e = e.touches[0]
      this.onPointermove(e)
    },

    /**
     * @Author: Wang Lin 25
     * @Date: 2020-04-14 14:17:02
     * @Desc: mouse movimento Evento
     */
    onMousemove(e) {
      if (this.isMobile) {
        return
      }
      this.onPointermove(e)
    },

    // movimento Evento
    onPointermove(e) {
      const x = this.getClientOffset(e)[0]
      this.mousemoveX = x
      // pressiona e arrasta
      if (this.mousedown && this.enableDrag) {
        this.drag(x)
      } else if (this.showHoverTime) {
        // sem clique, exibe a hora sob o cursor
        this.hoverShow(x)
      }
    },

    /**
     * @Author: Wang Lin 25
     * @Date: 2021-01-21 10:40:37
     * @Desc: mouse saindo Evento
     */
    onMouseleave() {
      this.mousemoveX = -1
    },

    /**
     * @Author: Wang Lin 25
     * @Date: 2021-01-20 15:29:46
     * @Desc: pressiona e arrasta
     */
    drag(x) {
      if (!this.enableDrag) {
        return
      }
      const PX_PER_MS = this.width / this.totalMS // px/ms
      const diffX = x - this.mousedownX
      // verifica define se excede sai limite faixa
      const hfms = this.totalMS / 2
      let _newStartTimestamp =
          this.mousedownCacheStartTimestamp - Math.round(diffX / PX_PER_MS)
      const ct = _newStartTimestamp + hfms
      if (this.timeRangeTimestamp.start && ct < this.timeRangeTimestamp.start) {
        _newStartTimestamp = this.timeRangeTimestamp.start - hfms
      }
      if (this.timeRangeTimestamp.end && ct > this.timeRangeTimestamp.end) {
        _newStartTimestamp = this.timeRangeTimestamp.end - hfms
      }
      this.startTimestamp = _newStartTimestamp
      this.clearCanvas(this.width, this.height)
      this.draw(false)
    },

    /**
     * @Author: Wang Lin 25
     * @Date: 2021-01-20 15:29:52
     * @Desc: sem clique, exibe a hora sob o cursor
     */
    hoverShow(x, noDraw) {
      const PX_PER_MS = this.width / this.totalMS // px/ms
      const time = this.startTimestamp + x / PX_PER_MS
      if (!noDraw) {
        this.clearCanvas(this.width, this.height)
        this.draw(false)
      }
      const h = this.height * (this.lineHeightRatio.hover === undefined ? 0.32 : this.lineHeightRatio.hover)
      this.drawLine(x, 0, x, h, 1, this.resolvedColors.lineColor)

      const t = this.hoverTimeFormat ? this.hoverTimeFormat(time) : dayjs(time).format('YYYY-MM-DD HH:mm:ss')

      // Salvar Atual Status
      this.ctx.save()

      // desenha fundo cenário base painel
      const padding = 8
      this.ctx.font = 'bold 12px sans-serif'
      const w = this.ctx.measureText(t).width
      const bgW = w + padding * 2
      const bgH = 24
      const bgX = x - bgW / 2
      const bgY = h + 10

      this.ctx.fillStyle = this.resolvedColors.bgPanel
      this.drawRoundRect(this.ctx, bgX, bgY, bgW, bgH, 4)
      this.ctx.fill()

      // desenha texto
      this.ctx.fillStyle = this.resolvedColors.hoverTextColor
      this.ctx.textAlign = 'center'
      this.ctx.fillText(t, x, bgY + 17)

      // restaura Status
      this.ctx.restore()
    },

    /**
     * @Author: Wang Lin 25
     * @Date: 2020-04-14 14:28:48
     * @Desc: mouse saindo Evento
     */
    onMouseout() {
      this.clearCanvas(this.width, this.height)
      this.draw(false)
    },

    /**
     * @Author: Wang Lin 25
     * @Date: 2020-04-14 15:14:12
     * @Desc: mouse rolagem movimento
     */
    onMouseweel(event) {
      if (!this.enableZoom) {
        return
      }
      const e = window.event || event
      const delta = Math.max(-1, Math.min(1, e.wheelDelta || -e.detail))
      if (delta < 0) {
        if (this.currentZoomIndex + 1 >= ZOOM.length - 1) {
          this.currentZoomIndex = ZOOM.length - 1
        } else {
          this.currentZoomIndex++
        }
      } else if (delta > 0) {
        // Ampliar
        if (this.currentZoomIndex - 1 <= 0) {
          this.currentZoomIndex = 0
        } else {
          this.currentZoomIndex--
        }
      }
      this.clearCanvas(this.width, this.height)
      this.startTimestamp = this.currentTime - this.totalMS / 2 // Atual Horário-novo Intervalo de horas 1 meio
      this.draw(false)
    },

    /**
     * @Author: Wang Lin 25
     * @Date: 2021-01-20 16:22:04
     * @Desc: evento de clique
     */
    onClick(x, y) {
      const PX_PER_MS = this.width / this.totalMS // px/ms
      const time = this.startTimestamp + x / PX_PER_MS
      const date = dayjs(time).format('YYYY-MM-DD HH:mm:ss')
      const timeSegments = this.getClickTimeSegments(x, y)
      if (timeSegments && timeSegments.length > 0) {
        this.$emit('click_timeSegments', timeSegments, time, date, x)
      } else {
        this.onCanvasClick(time, date, x)
      }
    },

    /**
     * @Author: Wang Lin 25
     * @Date: 2021-01-20 16:24:54
     * @Desc: detecção Atual define se Ponto clicou em algum período
     */
    getClickTimeSegments(x, y) {
      const inItems = []
      this.drawTimeSegments((item) => {
        if (this.ctx.isPointInPath(x, y)) {
          inItems.push(item)
        }
      }, true)
      return inItems
    },

    /**
     * @Author: Wang Lin 25
     * @Date: 2021-01-20 11:14:30
     * @Desc: Obter mouse mútuo quando em Horário eixo distância distancia
     */
    getClientOffset(e) {
      if (!this.$refs.timeLineContainer || !e) {
        return [0, 0]
      }
      const {left, top} = this.$refs.timeLineContainer.getBoundingClientRect()
      return [e.clientX - left, e.clientY - top]
    },

    /**
     * @Author: Wang Lin 25
     * @Date: 2020-04-14 14:25:43
     * @Desc: limpa o canvas
     */
    clearCanvas(w, h) {
      this.ctx.clearRect(0, 0, w, h)
    },

    /**
     * @Author: Wang Lin 25
     * @Date: 2020-04-14 14:15:25
     * @Desc: Horário Formatar
     */
    graduationTitle(datetime) {
      // altera copia ： antes converte datetime obtém inteiro ， garante mantém e checkShowTime usa Sim igual um Horário
      const normalizedTime = new Date(Math.round(datetime / 1000) * 1000)
      const time = dayjs(normalizedTime)
      let res = ''
      if (this.formatTime) {
        res = this.formatTime(time)
      }
      if (res) {
        return res
      }
      if (this.yearMode) {
        return time.format('YYYY')
      } else if (this.yearMonthMode) {
        return time.format('YYYY-MM')
      } else if (
          time.hour() === 0 &&
          time.minute() === 0 &&
          time.millisecond() === 0
      ) {
        return time.format('MM-DD')
      } else {
        return time.format('HH:mm')
      }
    },

    /**
     * @Author: Wang Lin 25
     * @Date: 2020-04-14 11:28:37
     * @Desc: desenha segmento
     */
    drawLine(x1, y1, x2, y2, lineWidth = 1, color = '#fff') {
      this.ctx.beginPath()
      this.ctx.strokeStyle = color
      this.ctx.lineWidth = lineWidth
      this.ctx.moveTo(x1, y1)
      this.ctx.lineTo(x2, y2)
      this.ctx.stroke()
    },

    /**
     * @Desc: desenha o caminho do retângulo arredondado
     */
    drawRoundRect(ctx, x, y, w, h, r) {
      if (w < 2 * r) r = w / 2
      if (h < 2 * r) r = h / 2
      ctx.beginPath()
      ctx.moveTo(x + r, y)
      ctx.lineTo(x + w - r, y)
      ctx.quadraticCurveTo(x + w, y, x + w, y + r)
      ctx.lineTo(x + w, y + h - r)
      ctx.quadraticCurveTo(x + w, y + h, x + w - r, y + h)
      ctx.lineTo(x + r, y + h)
      ctx.quadraticCurveTo(x, y + h, x, y + h - r)
      ctx.lineTo(x, y + r)
      ctx.quadraticCurveTo(x, y, x + r, y)
      ctx.closePath()
    },

    /**
     * @Desc: fornece brilho cor
     */
    lightenColor(color, percent) {
      const num = parseInt(color.replace('#', ''), 16)
      const amt = Math.round(2.55 * percent)
      const R = (num >> 16) + amt
      const G = (num >> 8 & 0x00FF) + amt
      const B = (num & 0x0000FF) + amt
      return '#' + (
        0x1000000 +
        (R < 255 ? R < 1 ? 0 : R : 255) * 0x10000 +
        (G < 255 ? G < 1 ? 0 : G : 255) * 0x100 +
        (B < 255 ? B < 1 ? 0 : B : 255)
      ).toString(16).slice(1)
    },

    /**
     * @Author: Wang Lin 25
     * @Date: 2021-01-20 15:57:11
     * @Desc: renderiza novamente
     */
    reRender() {
      this.$nextTick(() => {
        this.clearCanvas(this.width, this.height)
        this.reset()
        this.setInitData()
        this.init()
        this.draw(false)
      })
    },

    /**
     * @Desc: Obter CSS altera quantidade valor
     */
    getCssVar(name, fallback = '') {
      try {
        const val = getComputedStyle(document.documentElement).getPropertyValue(name).trim()
        return val || fallback
      } catch (e) {
        return fallback
      }
    },

    /**
     * @Desc: Sincronizar Cor do tema
     */
    syncThemeColors() {
      const isDark = document.documentElement.classList.contains('dark')
      const primary = this.getCssVar('--el-color-primary', '#409eff')
      const textPrimary = this.getCssVar('--el-text-color-primary', isDark ? '#ffffff' : '#303133')
      const textRegular = this.getCssVar('--el-text-color-regular', isDark ? '#e5e7eb' : '#606266')
      const borderColor = this.getCssVar('--el-border-color', isDark ? '#4c4d4f' : '#dcdfe6')

      this.resolvedColors.centerLineColor = primary
      this.resolvedColors.isDark = isDark

      if (isDark) {
        // modo escuro - usa mais brilho mais claro exibe cor
        this.resolvedColors.bgPanel = 'rgba(0, 0, 0, 0.85)'
        this.resolvedColors.textStrong = '#ffffff'
        this.resolvedColors.textColor = '#e5e7eb'
        this.resolvedColors.hoverTextColor = '#ffffff'
        this.resolvedColors.lineColor = 'rgba(255,255,255,0.2)'
      } else {
        // claro brilho modo - também usa branco texto ， garante mantém suficiente suficiente claro exibe
        // bgPanel mantém mantém escuro cor ， este estilo branco texto só então pode vê limpa
        this.resolvedColors.bgPanel = 'rgba(0, 0, 0, 0.8)'
        this.resolvedColors.textStrong = '#ffffff'
        this.resolvedColors.textColor = '#ffffff'
        this.resolvedColors.hoverTextColor = '#ffffff'
        this.resolvedColors.lineColor = 'rgba(255,255,255,0.3)'
      }
    },

    /**
     * @Desc: Escuta principal tema mudança
     */
    observeThemeChange() {
      const observer = new MutationObserver((mutations) => {
        mutations.forEach((mutation) => {
          if (mutation.attributeName === 'class') {
            const isDark = document.documentElement.classList.contains('dark')
            if (this.resolvedColors.isDark !== isDark) {
              this.syncThemeColors()
              this.reRender()
            }
          }
        })
      })
      observer.observe(document.documentElement, { attributes: true })
      this._themeObserver = observer
    },

    /**
     * @Author: Wang Lin 25
     * @Date: 2021-01-20 16:07:53
     * @Desc: copia posição
     */
    reset() {
      this.width = 0
      this.height = 0
      this.ctx = null
      this.currentZoomIndex = 0
      this.currentTime = 0
      this.startTimestamp = 0
      this.mousedown = false
      this.mousedownX = 0
      this.mousedownCacheStartTimestamp = 0
    },

    /**
     * @Author: Wang Lin 25
     * @Date: 2021-01-20 15:57:26
     * @Desc: Configurações Atual Horário
     */
    setTime(t) {
      if (this.mousedown) {
        return
      }
      const ts = typeof t === 'number' ? t : new Date(t).getTime()
      this.startTimestamp = ts - this.totalMS / 2
      this.fixStartTimestamp()
      this.clearCanvas(this.width, this.height)
      this.draw(false)  // este dentro mantém mantém false， garante mantém todos lógica lógica todos executa linha
      if (this.mousemoveX !== -1 && !this.isMobile) {
        this.hoverShow(this.mousemoveX, true)
      }
    },

    /**
     * @Author: Wang Lin 25
     * @Date: 2021-01-20 19:32:39
     * @Desc: converte envia janela Horário eixo Evento
     */
    triggerClickWindowTimeSegments(data, index, item) {
      this.$emit('click_window_timeSegments', data, index, item)
    },

    /**
     * @Author: Wang Lin 25
     * @Date: 2021-01-21 09:58:17
     * @Desc: Configurações Resolução
     */
    setZoom(index) {
      this.currentZoomIndex =
          index >= 0 && index < ZOOM.length
              ? index
              : 5
      this.clearCanvas(this.width, this.height)
      this.startTimestamp = this.currentTime - this.totalMS / 2 // Atual Horário-novo Intervalo de horas 1 meio
      this.draw(false)
    },

    /**
     * @Author: Wang Lin 25
     * @Date: 2021-01-21 10:15:30
     * @Desc: Alternar janela Horário eixo seleciona
     */
    toggleActive(index) {
      this.windowListInner.forEach((item) => {
        item.active = false
      })
      this.windowListInner[index].active = true
      this.$emit('change_window_time_line', index, this.windowListInner[index])
    },

    /**
     * @Author: Wang Lin 25
     * @Date: 2021-01-21 10:47:28
     * @Desc: precisa observa Horário Ponto ， vai Voltar O Horário Ponto real h Localização ， você pode com conforme O Localização vem Configurações 1 alguns você personalizado elemento ， Localização para mútuo para em navegador visível janela Localização
     */
    watchTime(time, callback, windowTimeLineIndex) {
      if (!time || !callback) {
        return
      }
      this.watchTimeList.push({
        time: typeof time === 'number' ? time : new Date(time).getTime(),
        callback,
        windowTimeLineIndex: typeof windowTimeLineIndex === 'number' ? windowTimeLineIndex - 1 : -1
      })
    },

    /**
     * @Author: Wang Lin 25
     * @Date: 2021-01-21 13:36:37
     * @Desc: janela Horário eixo rolagem movimento
     */
    onWindowListScroll() {
      this.updateWatchTime()
    },

    /**
     * @Author: Wang Lin 25
     * @Date: 2021-01-21 13:40:53
     * @Desc: escala medida novamente ajusta deve
     */
    onResize() {
      this.init()
      this.draw(false)
      try {
        this.$refs.WindowListItem.forEach((item) => {
          item.init()
        })
        // eslint-disable-next-line no-empty
      } catch (error) {
      }
    },

    // Horário eixo evento de clique
    onCanvasClick(...args) {
      this.$emit('click_timeline', ...args)
    }
  }
}
</script>

<style>
.timeLineContainer {
  width: 100%;
  height: 100%;
  cursor: pointer;
  display: flex;
  flex-direction: column;
  overflow: hidden;
  border: 1px solid rgba(0, 0, 0, 0.08);
  box-shadow: inset 0 1px 0 rgba(0, 0, 0, 0.04);
}

.timeLineContainer.is-dark {
  border-color: rgba(255, 255, 255, 0.06);
  box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.04);
}

.timeLineContainer .canvas {
  flex-grow: 0;
  flex-shrink: 0;
}

.timeLineContainer .windowList {
  width: 100%;
  height: 100%;
  overflow: auto;
  overflow-x: hidden;
  border-top: 1px solid rgba(0, 0, 0, 0.08);
  display: flex;
  flex-direction: column;
}

.timeLineContainer.is-dark .windowList {
  border-top-color: rgba(255, 255, 255, 0.06);
}

.timeLineContainer .windowList::-webkit-scrollbar {
  display: none;
}

</style>
