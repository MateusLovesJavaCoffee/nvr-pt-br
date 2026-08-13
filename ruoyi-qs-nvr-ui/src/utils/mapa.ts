/**
 * Camada de mapa da aplicacao: Leaflet + tiles do OpenStreetMap.
 *
 * Substitui a API global `T.*` do Tianditu, que vinha de um script externo com chave
 * fixa no index.html. Aqui tudo entra por npm e nada e carregado de CDN.
 *
 * Duas diferencas de convencao que causam bug silencioso na conversao:
 *
 *   1. Ordem das coordenadas. `T.LngLat(lng, lat)` e longitude primeiro; o Leaflet usa
 *      `L.latLng(lat, lng)`, latitude primeiro. Trocar a ordem nao gera erro -- so joga
 *      o marcador para o outro lado do mundo.
 *   2. Nomes de metodo. `addOverLay`/`removeOverLay` do Tianditu correspondem a
 *      `addTo(map)` / `map.removeLayer(...)`; `openInfoWindow` corresponde a
 *      `bindPopup(...).openPopup()`.
 *
 * Os icones sao SVG inline (data URI), sem requisicao externa. Os originais vinham de um
 * bucket na China com nome de arquivo em chines, entao nao havia como reaproveitar.
 */
import L from 'leaflet'
import 'leaflet/dist/leaflet.css'

/** Centro default do mapa quando nenhum dispositivo tem coordenada. */
export const CENTRO_PADRAO: L.LatLngTuple = [
  Number(import.meta.env.VITE_MAPA_LAT ?? -14.235),
  Number(import.meta.env.VITE_MAPA_LNG ?? -51.9253),
]

/** Zoom default: visao do Brasil inteiro. */
export const ZOOM_PADRAO = Number(import.meta.env.VITE_MAPA_ZOOM ?? 4)

/** Zoom usado ao focar um dispositivo: nivel de rua. */
export const ZOOM_DISPOSITIVO = 17

const OSM_URL = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png'
const OSM_ATRIBUICAO =
  '&copy; colaboradores do <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>'

/**
 * Cria a camada base do OSM. A atribuicao e obrigatoria pela licenca (ODbL) e o
 * maxZoom 19 e o limite dos tiles do openstreetmap.org.
 */
function camadaOsm(): L.TileLayer {
  return L.tileLayer(OSM_URL, {
    maxZoom: 19,
    attribution: OSM_ATRIBUICAO,
  })
}

export interface OpcoesMapa {
  centro?: L.LatLngExpression
  zoom?: number
  /** Controle de zoom (+/-). Equivale a T.Control.Zoom. */
  zoomControl?: boolean
  /** Barra de escala. Equivale a T.Control.Scale. */
  escala?: boolean
  /** Minimapa no canto. Equivale a T.Control.OverviewMap. */
  miniMapa?: boolean
}

/**
 * Monta o mapa num elemento (id ou HTMLElement) com os controles equivalentes aos que o
 * Tianditu adicionava.
 */
export function criarMapa(alvo: string | HTMLElement, opcoes: OpcoesMapa = {}): L.Map {
  const {
    centro = CENTRO_PADRAO,
    zoom = ZOOM_PADRAO,
    zoomControl = true,
    escala = true,
    miniMapa = true,
  } = opcoes

  const map = L.map(alvo, {
    center: centro,
    zoom,
    zoomControl: false, // adicionado abaixo, para poder escolher a posicao
    attributionControl: true,
  })

  camadaOsm().addTo(map)

  if (zoomControl) {
    L.control.zoom({ position: 'topleft' }).addTo(map)
  }
  if (escala) {
    // imperial: false -- no Brasil ninguem le milha.
    L.control.scale({ position: 'bottomleft', imperial: false, metric: true }).addTo(map)
  }
  if (miniMapa) {
    adicionarMiniMapa(map)
  }
  return map
}

/**
 * Minimapa 150x150 no canto inferior direito, do mesmo tamanho do
 * `T.Control.OverviewMap` original.
 *
 * O Leaflet nao tem minimapa nativo e os plugins existentes estao sem manutencao desde
 * 2016, entao aqui e um segundo mapa sincronizado -- sao ~30 linhas e nao adiciona
 * dependencia. Ele acompanha o mapa principal com 4 niveis de zoom a menos, o que da o
 * mesmo efeito de "contexto" do controle original.
 */
export function adicionarMiniMapa(map: L.Map, tamanho = 150): L.Control {
  const DIFERENCA_ZOOM = 4

  const controle = new (L.Control.extend({
    options: { position: 'bottomright' },

    onAdd() {
      const container = L.DomUtil.create('div', 'mapa-minimapa')
      container.style.width = `${tamanho}px`
      container.style.height = `${tamanho}px`
      container.style.border = '2px solid rgba(0,0,0,.2)'
      container.style.borderRadius = '4px'
      container.style.overflow = 'hidden'
      // Sem isto, arrastar ou rolar sobre o minimapa mexeria no mapa principal.
      L.DomEvent.disableClickPropagation(container)
      L.DomEvent.disableScrollPropagation(container)

      const mini = L.map(container, {
        attributionControl: false,
        zoomControl: false,
        dragging: false,
        scrollWheelZoom: false,
        doubleClickZoom: false,
        boxZoom: false,
        keyboard: false,
        touchZoom: false,
      })
      camadaOsm().addTo(mini)

      const sincronizar = () => {
        mini.setView(map.getCenter(), Math.max(0, map.getZoom() - DIFERENCA_ZOOM), {
          animate: false,
        })
      }
      sincronizar()
      map.on('move zoom', sincronizar)
      // O container so ganha tamanho depois de entrar no DOM.
      setTimeout(() => mini.invalidateSize(), 0)

      // Guardado para o onRemove desligar o listener e destruir o mapa filho.
      ;(this as any)._mini = mini
      ;(this as any)._sincronizar = sincronizar
      return container
    },

    onRemove() {
      map.off('move zoom', (this as any)._sincronizar)
      ;(this as any)._mini?.remove()
    },
  }))()

  return controle.addTo(map)
}

/* ------------------------------------------------------------------ icones */

/**
 * SVG de camera por formato. Sao desenhos simples, legiveis em 30px, com contorno
 * branco para nao desaparecer sobre o mapa.
 */
function svgSpeedDome(cor: string): string {
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32" width="32" height="32">
    <circle cx="16" cy="13" r="9" fill="${cor}" stroke="#fff" stroke-width="2"/>
    <path d="M16 22v7" stroke="#fff" stroke-width="3" stroke-linecap="round"/>
    <circle cx="16" cy="13" r="3.5" fill="#fff" opacity=".9"/>
  </svg>`
}

function svgMiniDome(cor: string): string {
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32" width="32" height="32">
    <path d="M5 17a11 11 0 0 1 22 0z" fill="${cor}" stroke="#fff" stroke-width="2"/>
    <path d="M4 17h24" stroke="#fff" stroke-width="2.5" stroke-linecap="round"/>
    <path d="M16 19v10" stroke="#fff" stroke-width="3" stroke-linecap="round"/>
    <circle cx="16" cy="13" r="3" fill="#fff" opacity=".9"/>
  </svg>`
}

function svgBullet(cor: string): string {
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32" width="32" height="32">
    <rect x="6" y="8" width="17" height="9" rx="4.5" fill="${cor}" stroke="#fff" stroke-width="2"/>
    <path d="M23 12.5h4" stroke="#fff" stroke-width="2.5" stroke-linecap="round"/>
    <path d="M13 17v4M13 21h6" stroke="#fff" stroke-width="2.5" stroke-linecap="round"/>
    <path d="M16 21v8" stroke="#fff" stroke-width="3" stroke-linecap="round"/>
  </svg>`
}

function svgPino(cor: string): string {
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 32" width="24" height="32">
    <path d="M12 1c5 0 9 4 9 9 0 6.6-9 20-9 20S3 16.6 3 10c0-5 4-9 9-9z"
          fill="${cor}" stroke="#fff" stroke-width="2"/>
    <circle cx="12" cy="10" r="3.5" fill="#fff"/>
  </svg>`
}

function dataUri(svg: string): string {
  // encodeURIComponent em vez de base64: mantem o SVG legivel no devtools e evita
  // problema com os acentos que podem entrar em rotulo no futuro.
  return `data:image/svg+xml;charset=utf-8,${encodeURIComponent(svg.replace(/\s+/g, ' '))}`
}

const COR_CAMERA = '#1f6feb'
const COR_PINO = '#d1242f'

/**
 * Icone do dispositivo pelo formato da camera, preservando o mapeamento que existia:
 *   ptzType 1     -> speed dome
 *   ptzType 2 e 5 -> mini dome (fixo ou motorizado)
 *   ptzType 3 e 4 -> bullet (fixa ou motorizada)
 *   sem ptzType   -> pino genérico
 */
export function iconeDispositivo(ptzType?: number | null): L.Icon {
  let svg: string
  let tamanho: L.PointTuple = [32, 32]
  let ancora: L.PointTuple = [16, 30]

  switch (ptzType) {
    case 1:
      svg = svgSpeedDome(COR_CAMERA)
      break
    case 2:
    case 5:
      svg = svgMiniDome(COR_CAMERA)
      break
    case 3:
    case 4:
      svg = svgBullet(COR_CAMERA)
      break
    default:
      svg = svgPino(COR_PINO)
      tamanho = [24, 32]
      ancora = [12, 31]
  }

  return L.icon({
    iconUrl: dataUri(svg),
    iconSize: tamanho,
    iconAnchor: ancora,
    popupAnchor: [0, -ancora[1] + 4],
  })
}

/** Icone do marcador de "posicao escolhida" na selecao de coordenada. */
export function iconePosicao(): L.Icon {
  return L.icon({
    iconUrl: dataUri(svgPino(COR_PINO)),
    iconSize: [24, 32],
    iconAnchor: [12, 31],
    popupAnchor: [0, -27],
  })
}

/* ----------------------------------------------------- menu de contexto */

export interface ItemMenu {
  /** Rotulo do item. `null` insere uma linha divisoria. */
  texto: string | null
  acao?: (latlng: L.LatLng) => void
}

/**
 * Menu de contexto no botao direito, equivalente a `T.ContextMenu` + `T.MenuItem`.
 *
 * Feito na mao em vez de usar leaflet-contextmenu: o plugin exige um fork do L.Map
 * (`contextmenu: true` nas opcoes de construcao) e traz CSS proprio, para tres itens de
 * menu. Devolve uma funcao que remove o menu, para o componente chamar no unmount.
 */
export function adicionarMenuContexto(map: L.Map, itens: ItemMenu[], largura = 120): () => void {
  const menu = L.DomUtil.create('div', 'mapa-menu-contexto')
  Object.assign(menu.style, {
    position: 'absolute',
    zIndex: '1000',
    display: 'none',
    minWidth: `${largura}px`,
    background: '#fff',
    border: '1px solid rgba(0,0,0,.2)',
    borderRadius: '4px',
    boxShadow: '0 2px 8px rgba(0,0,0,.15)',
    padding: '4px 0',
    font: '14px/1.6 inherit',
    cursor: 'default',
  } as CSSStyleDeclaration)
  L.DomEvent.disableClickPropagation(menu)

  let ultimoLatLng: L.LatLng | null = null

  for (const item of itens) {
    if (item.texto === null) {
      const hr = L.DomUtil.create('div', '', menu)
      Object.assign(hr.style, { height: '1px', background: 'rgba(0,0,0,.1)', margin: '4px 0' })
      continue
    }
    const linha = L.DomUtil.create('div', '', menu)
    linha.textContent = item.texto
    Object.assign(linha.style, { padding: '4px 12px', cursor: 'pointer', whiteSpace: 'nowrap' })
    linha.onmouseenter = () => (linha.style.background = 'rgba(0,0,0,.06)')
    linha.onmouseleave = () => (linha.style.background = '')
    linha.onclick = () => {
      esconder()
      if (item.acao && ultimoLatLng) item.acao(ultimoLatLng)
    }
  }

  map.getContainer().appendChild(menu)

  const esconder = () => {
    menu.style.display = 'none'
  }
  const mostrar = (e: L.LeafletMouseEvent) => {
    ultimoLatLng = e.latlng
    const p = e.containerPoint
    menu.style.left = `${p.x}px`
    menu.style.top = `${p.y}px`
    menu.style.display = 'block'
  }

  map.on('contextmenu', mostrar)
  map.on('click movestart zoomstart', esconder)

  return () => {
    map.off('contextmenu', mostrar)
    map.off('click movestart zoomstart', esconder)
    menu.remove()
  }
}

export { L }
