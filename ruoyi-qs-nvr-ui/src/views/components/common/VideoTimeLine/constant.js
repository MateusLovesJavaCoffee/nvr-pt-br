// 1 h ms número
export const ONE_HOUR_STAMP = 60 * 60 * 1000
// Horário Resolução ， ou seja inteiro Horário o eixo representa Intervalo de horas
export const ZOOM = [0.5, 1, 2, 6, 12, 24, 72, 360, 720, 8760, 87600]// meio horas,1 horas,2 horas,6 horas,12 horas,1 dias,3 dias,15 dias,30 dias,365 dias,365*10 dia
// Horário Resolução correspondente a cada célula h número ， ou seja mais pequeno célula representa tabela vários menos h
export const ZOOM_HOUR_GRID = [1 / 60, 1 / 60, 2 / 60, 1 / 6, 0.25, 0.5, 1, 4, 4, 720, 7200]
export const MOBILE_ZOOM_HOUR_GRID = [
  1 / 20,
  1 / 30,
  1 / 20,
  1 / 3,
  0.5,
  2,
  4,
  4,
  4,
  720, 7200
]
// Horário Resolução correspondente Horário Exibir verifica item item
export const ZOOM_DATE_SHOW_RULE = [
  () => { // Todos Exibir
    return true
  },
  date => { // exibe a cada cinco minutos
    return date.getMinutes() % 5 === 0
  },
  date => { // exibe a cada dez minutos
    return date.getMinutes() % 10 === 0
  },
  date => { // exibe nas horas cheias e meias horas
    return date.getMinutes() === 0 || date.getMinutes() === 30
  },
  date => { // inteiro Ponto Exibir
    return date.getMinutes() === 0
  },
  date => { // horas pares cheias
    return date.getHours() % 2 === 0 && date.getMinutes() === 0
  },
  date => { // a cada 3 h h
    return date.getHours() % 3 === 0 && date.getMinutes() === 0
  },
  date => { // a cada 12 h
    return date.getHours() % 12 === 0 && date.getMinutes() === 0
  },
  date => { // não exibe nenhum
    return false
  },
  date => {
    return true
  },
  date => {
    return true
  }
]
export const MOBILE_ZOOM_DATE_SHOW_RULE = [
  () => { // Todos Exibir
    return true
  },
  date => { // exibe a cada cinco minutos
    return date.getMinutes() % 5 === 0
  },
  date => { // exibe a cada dez minutos
    return date.getMinutes() % 10 === 0
  },
  date => { // exibe nas horas cheias e meias horas
    return date.getMinutes() === 0 || date.getMinutes() === 30
  },
  date => { // horas pares cheias
    return date.getHours() % 2 === 0 && date.getMinutes() === 0
  },
  date => { // horas pares cheias
    return date.getHours() % 4 === 0 && date.getMinutes() === 0
  },
  date => { // a cada 3 h h
    return date.getHours() % 3 === 0 && date.getMinutes() === 0
  },
  date => { // a cada 12 h
    return date.getHours() % 12 === 0 && date.getMinutes() === 0
  },
  date => { // não exibe nenhum
    return false
  },
  date => {
    return true
  },
  date => {
    return true
  }
]
