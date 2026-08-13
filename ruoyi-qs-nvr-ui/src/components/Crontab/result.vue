<template>
	<div class="popup-result">
		<p class="title">Últimos 5 próximas execuções</p>
		<ul class="popup-result-scroll">
			<template v-if='isShow'>
				<li v-for='item in resultList' :key="item">{{item}}</li>
			</template>
			<li v-else>no resultado do cálculo...</li>
		</ul>
	</div>
</template>

<script setup lang="ts">
// @ts-nocheck
const props = defineProps({
    ex: {
        type: String,
        default: ''
    }
})
const dayRule = ref<string>('')
const dayRuleSup = ref<string | number | number[] | string>('')
const dateArr = ref<number[][]>([])
const resultList = ref<string[]>([])
const isShow = ref<boolean>(false)
watch(() => props.ex, () => expressionChange())
// Expressão mudança de valor h ， abre início remove calcula resultado
function expressionChange(): void {
    // calcula abre início-Oculto resultado
    isShow.value = false
    // Obter regra então array[0 segundos,1 min 、2 h 、3 dia 、4 mês 、5 Dia da semana 、6 ano]
    let ruleArr = props.ex.split(' ')
    // usa em registra entra entrada laço vez número
    let nums = 0
    // usa em temporário h armazena símbolo número Horário regra então resultado array
    let resultArr: string[] = []
    // Obter Atual Horário preciso garante até[ano 、 mês 、 dia 、 h 、 min 、 s]
    let nTime = new Date()
    let nYear = nTime.getFullYear()
    let nMonth = nTime.getMonth() + 1
    let nDay = nTime.getDate()
    let nHour = nTime.getHours()
    let nMin = nTime.getMinutes()
    let nSecond = nTime.getSeconds()
    // conforme a regra Obter e próximo 100 o ano pode ser array de anos, array de meses etc.
    getSecondArr(ruleArr[0])
    getMinArr(ruleArr[1])
    getHourArr(ruleArr[2])
    getDayArr(ruleArr[3])
    getMonthArr(ruleArr[4])
    getWeekArr(ruleArr[5])
    getYearArr(ruleArr[6], nYear)
    // vai Obter e array atribui valor-modo conveniente usa
    let sDate = dateArr.value[0]
    let mDate = dateArr.value[1]
    let hDate = dateArr.value[2]
    let DDate = dateArr.value[3]
    let MDate = dateArr.value[4]
    let YDate = dateArr.value[5]
    // Obter Atual Horário no array Índice
    let sIdx = getIndex(sDate, nSecond)
    let mIdx = getIndex(mDate, nMin)
    let hIdx = getIndex(hDate, nHour)
    let DIdx = getIndex(DDate, nDay)
    let MIdx = getIndex(MDate, nMonth)
    let YIdx = getIndex(YDate, nYear)
    // Redefinir mês dia h min s função(depois face usa compara mais vários)
    const resetSecond = function (): void {
        sIdx = 0
        nSecond = sDate[sIdx]
    }
    const resetMin = function (): void {
        mIdx = 0
        nMin = mDate[mIdx]
        resetSecond()
    }
    const resetHour = function (): void {
        hIdx = 0
        nHour = hDate[hIdx]
        resetMin()
    }
    const resetDay = function (): void {
        DIdx = 0
        nDay = DDate[DIdx]
        resetHour()
    }
    const resetMonth = function (): void {
        MIdx = 0
        nMonth = MDate[MIdx]
        resetDay()
    }
    // se Atual ano a parte não é um array Atual valor
    if (nYear !== YDate[YIdx]) {
        resetMonth()
    }
    // se Atual mês a parte não é um array Atual valor
    if (nMonth !== MDate[MIdx]) {
        resetDay()
    }
    // se Atual“dia”não é o valor atual do array
    if (nDay !== DDate[DIdx]) {
        resetHour()
    }
    // se Atual“h”não é o valor atual do array
    if (nHour !== hDate[hIdx]) {
        resetMin()
    }
    // se Atual“min”não é o valor atual do array
    if (nMin !== mDate[mIdx]) {
        resetSecond()
    }
    // laço ano array da parte
    goYear: for (let Yi = YIdx; Yi < YDate.length; Yi++) {
        let YY = YDate[Yi]
        // ao atingir o valor máximo
        if (nMonth > MDate[MDate.length - 1]) {
            resetMonth()
            continue
        }
        // laço mês array da parte
        goMonth: for (let Mi = MIdx; Mi < MDate.length; Mi++) {
            // atribui o valor para facilitar os cálculos seguintes
            let MM: string | number = MDate[Mi];
            MM = MM < 10 ? '0' + MM : MM
            // ao atingir o valor máximo
            if (nDay > DDate[DDate.length - 1]) {
                resetDay()
                if (Mi === MDate.length - 1) {
                    resetMonth()
                    continue goYear
                }
                continue
            }
            // laço dia data array
            goDay: for (let Di = DIdx; Di < DDate.length; Di++) {
                // atribui o valor para facilitar os cálculos seguintes
                let DD: number | string = DDate[Di]
                let thisDD: string = DD < 10 ? '0' + DD : String(DD)
                // ao atingir o valor máximo
                if (nHour > hDate[hDate.length - 1]) {
                    resetHour()
                    if (Di === DDate.length - 1) {
                        resetDay()
                        if (Mi === MDate.length - 1) {
                            resetMonth()
                            continue goYear
                        }
                        continue goMonth
                    }
                    continue
                }
                // verifica dia data válido propriedade ， é inválido diálogo também Sim salta sai Atual laço
                if (checkDate(YY + '-' + MM + '-' + thisDD + ' 00:00:00') !== true && dayRule.value !== 'workDay' && dayRule.value !== 'lastWeek' && dayRule.value !== 'lastDay') {
                    resetDay()
                    continue goMonth
                }
                // se dia regra de data tem valor h
                if (dayRule.value === 'lastDay') {
                    // se não for válido dia data então precisa de vai antes vai dia data chama e válido dia data ou seja mês no fim, o último 1 dia
                    if (checkDate(YY + '-' + MM + '-' + thisDD + ' 00:00:00') !== true) {
                        while (DD > 0 && checkDate(YY + '-' + MM + '-' + thisDD + ' 00:00:00') !== true) {
                            DD--
                            thisDD = DD < 10 ? '0' + DD : DD
                        }
                    }
                } else if (dayRule.value === 'workDay') {
                    // valida e ajusta datas inválidas como 30 de fevereiro para o último dia do mês
                    if (checkDate(YY + '-' + MM + '-' + thisDD + ' 00:00:00') !== true) {
                        while (DD > 0 && checkDate(YY + '-' + MM + '-' + thisDD + ' 00:00:00') !== true) {
                            DD--
                            thisDD = DD < 10 ? '0' + DD : DD
                        }
                    }
                    // Obter alcança e item item dia data Sim Dia da semana X
                    let thisWeek = formatDate(new Date(YY + '-' + MM + '-' + thisDD + ' 00:00:00'), 'week')
                    // quando Domingo h
                    if (thisWeek === 1) {
                        // antes busca abaixo um dia ， e verifica define se é mês base
                        DD++
                        thisDD = DD < 10 ? '0' + DD : DD
                        // verifica abaixo 1 dia já já não é válido dia data
                        if (checkDate(YY + '-' + MM + '-' + thisDD + ' 00:00:00') !== true) {
                            DD -= 3
                        }
                    } else if (thisWeek === 7) {
                        // quando Dia da semana 6 h apenas precisa verifica não é 1 número então pode entra linha Ações
                        if (dayRuleSup.value !== 1) {
                            DD--
                        } else {
                            DD += 2
                        }
                    }
                } else if (dayRule.value === 'weekDay') {
                    // se Específico Sim Dia da semana alguns
                    // Obter Atual dia data Sim pertence a Dia da semana alguns
                    let thisWeek = formatDate(new Date(YY + '-' + MM + '-' + DD + ' 00:00:00'), 'week')
                    // validação Atual Dia da semana define se em Dia da semana pool （dayRuleSup）
                    if (dayRuleSup.value.indexOf(thisWeek) < 0) {
                        // ao atingir o valor máximo
                        if (Di === DDate.length - 1) {
                            resetDay()
                            if (Mi === MDate.length - 1) {
                                resetMonth()
                                continue goYear
                            }
                            continue goMonth
                        }
                        continue
                    }
                } else if (dayRule.value === 'assWeek') {
                    // se Específico Sim na alguns ª semana, Dia da semana alguns
                    // Obter Todo mês 1 número Sim pertence a Dia da semana alguns
                    let thisWeek = formatDate(new Date(YY + '-' + MM + '-' + DD + ' 00:00:00'), 'week')
                    if (dayRuleSup.value[1] >= thisWeek) {
                        DD = (dayRuleSup.value[0] - 1) * 7 + dayRuleSup.value[1] - thisWeek + 1
                    } else {
                        DD = dayRuleSup.value[0] * 7 + dayRuleSup.value[1] - thisWeek + 1
                    }
                } else if (dayRule.value === 'lastWeek') {
                    // se Específico Todo mês mais depois um Dia da semana alguns
                    // valida e ajusta datas inválidas como 30 de fevereiro para o último dia do mês
                    if (checkDate(YY + '-' + MM + '-' + thisDD + ' 00:00:00') !== true) {
                        while (DD > 0 && checkDate(YY + '-' + MM + '-' + thisDD + ' 00:00:00') !== true) {
                            DD--
                            thisDD = DD < 10 ? '0' + DD : DD
                        }
                    }
                    // Obter mês no fim, o último 1 dia Sim Dia da semana alguns
                    let thisWeek = formatDate(new Date(YY + '-' + MM + '-' + thisDD + ' 00:00:00'), 'week')
                    // precisa solicita Últimos aquele Dia da semana alguns
                    if (dayRuleSup.value < thisWeek) {
                        DD -= thisWeek - dayRuleSup.value
                    } else if (dayRuleSup.value > thisWeek) {
                        DD -= 7 - (dayRuleSup.value - thisWeek)
                    }
                }
                // verifica Horário valor define se pequeno em 10 define troca torna“05”este tipo formato
                DD = DD < 10 ? '0' + DD : DD
                // laço“h”array
                goHour: for (let hi = hIdx; hi < hDate.length; hi++) {
                    let hh = hDate[hi] < 10 ? '0' + hDate[hi] : hDate[hi]
                    // ao atingir o valor máximo
                    if (nMin > mDate[mDate.length - 1]) {
                        resetMin()
                        if (hi === hDate.length - 1) {
                            resetHour()
                            if (Di === DDate.length - 1) {
                                resetDay()
                                if (Mi === MDate.length - 1) {
                                    resetMonth()
                                    continue goYear
                                }
                                continue goMonth
                            }
                            continue goDay
                        }
                        continue
                    }
                    // laço"min"array
                    goMin: for (let mi = mIdx; mi < mDate.length; mi++) {
                        let mm = mDate[mi] < 10 ? '0' + mDate[mi] : mDate[mi]
                        // ao atingir o valor máximo
                        if (nSecond > sDate[sDate.length - 1]) {
                            resetSecond()
                            if (mi === mDate.length - 1) {
                                resetMin()
                                if (hi === hDate.length - 1) {
                                    resetHour()
                                    if (Di === DDate.length - 1) {
                                        resetDay()
                                        if (Mi === MDate.length - 1) {
                                            resetMonth()
                                            continue goYear
                                        }
                                        continue goMonth
                                    }
                                    continue goDay
                                }
                                continue goHour
                            }
                            continue
                        }
                        // laço"s"array
                        goSecond: for (let si = sIdx; si <= sDate.length - 1; si++) {
                            let ss = sDate[si] < 10 ? '0' + sDate[si] : sDate[si]
                            // Adicionar Atual Horário （ Horário válido propriedade em dia data laço h já já verifica ）
                            if (MM !== '00' && DD !== '00') {
                                resultArr.push(YY + '-' + MM + '-' + DD + ' ' + hh + ':' + mm + ':' + ss)
                                nums++
                            }
                            // se quantidade cheio então sai sai laço
                            if (nums === 5) break goYear
                            // ao atingir o valor máximo
                            if (si === sDate.length - 1) {
                                resetSecond()
                                if (mi === mDate.length - 1) {
                                    resetMin()
                                    if (hi === hDate.length - 1) {
                                        resetHour()
                                        if (Di === DDate.length - 1) {
                                            resetDay()
                                            if (Mi === MDate.length - 1) {
                                                resetMonth()
                                                continue goYear
                                            }
                                            continue goMonth
                                        }
                                        continue goDay
                                    }
                                    continue goHour
                                }
                                continue goMin
                            }
                        } //goSecond
                    } //goMin
                }//goHour
            }//goDay
        }//goMonth
    }
    // verifica 100 ano interno resultado quantidade
    if (resultArr.length === 0) {
        resultList.value = ['Nenhum resultado atende à condição.']
    } else {
        resultList.value = resultArr
        if (resultArr.length !== 5) {
            resultList.value.push('Nos próximos 100 anos há apenas as ' + resultArr.length + ' execuções acima.')
        }
    }
    // calcula concluído torna-Exibir resultado
    isShow.value = true
}
// usa em calcula algum posição Número no array Índice
function getIndex(arr: number[], value: number): number {
    if (value <= arr[0] || value > arr[arr.length - 1]) {
        return 0
    } else {
        for (let i = 0; i < arr.length - 1; i++) {
            if (value > arr[i] && value <= arr[i + 1]) {
                return i + 1
            }
        }
    }
    return 0
}
// Obter"ano"array
function getYearArr(rule: string | undefined, year: number): void {
    dateArr.value[5] = getOrderArr(year, year + 100)
    if (rule !== undefined) {
        if (rule.indexOf('-') >= 0) {
            dateArr.value[5] = getCycleArr(rule, year + 100, false)
        } else if (rule.indexOf('/') >= 0) {
            dateArr.value[5] = getAverageArr(rule, year + 100)
        } else if (rule !== '*') {
            dateArr.value[5] = getAssignArr(rule)
        }
    }
}
// Obter"mês"array
function getMonthArr(rule: string): void {
    dateArr.value[4] = getOrderArr(1, 12)
    if (rule.indexOf('-') >= 0) {
        dateArr.value[4] = getCycleArr(rule, 12, false)
    } else if (rule.indexOf('/') >= 0) {
        dateArr.value[4] = getAverageArr(rule, 12)
    } else if (rule !== '*') {
        dateArr.value[4] = getAssignArr(rule)
    }
}
// Obter"dia"array-Primário para dia regra de data
function getWeekArr(rule: string): void {
    // Somente o modo quando dia regra de data dois valor médio para“”h então tabela alcança dia data Sim tem Opção
    if (dayRule.value === '' && dayRuleSup.value === '') {
        if (rule.indexOf('-') >= 0) {
            dayRule.value = 'weekDay'
            dayRuleSup.value = getCycleArr(rule, 7, false)
        } else if (rule.indexOf('#') >= 0) {
            dayRule.value = 'assWeek'
            let matchRule = rule.match(/[0-9]{1}/g)
            dayRuleSup.value = [Number(matchRule[1]), Number(matchRule[0])]
            dateArr.value[3] = [1]
            if (dayRuleSup.value[1] === 7) {
                dayRuleSup.value[1] = 0
            }
        } else if (rule.indexOf('L') >= 0) {
            dayRule.value = 'lastWeek'
            dayRuleSup.value = Number(rule.match(/[0-9]{1,2}/g)[0])
            dateArr.value[3] = [31]
            if (dayRuleSup.value === 7) {
                dayRuleSup.value = 0
            }
        } else if (rule !== '*' && rule !== '?') {
            dayRule.value = 'weekDay'
            dayRuleSup.value = getAssignArr(rule)
        }
    }
}
// Obter"dia"array-menos quantidade para dia regra de data
function getDayArr(rule: string): void {
    dateArr.value[3] = getOrderArr(1, 31)
    dayRule.value = ''
    dayRuleSup.value = ''
    if (rule.indexOf('-') >= 0) {
        dateArr.value[3] = getCycleArr(rule, 31, false)
        dayRuleSup.value = 'null'
    } else if (rule.indexOf('/') >= 0) {
        dateArr.value[3] = getAverageArr(rule, 31)
        dayRuleSup.value = 'null'
    } else if (rule.indexOf('W') >= 0) {
        dayRule.value = 'workDay'
        dayRuleSup.value = Number(rule.match(/[0-9]{1,2}/g)[0])
        dateArr.value[3] = [dayRuleSup.value]
    } else if (rule.indexOf('L') >= 0) {
        dayRule.value = 'lastDay'
        dayRuleSup.value = 'null'
        dateArr.value[3] = [31]
    } else if (rule !== '*' && rule !== '?') {
        dateArr.value[3] = getAssignArr(rule)
        dayRuleSup.value = 'null'
    } else if (rule === '*') {
        dayRuleSup.value = 'null'
    }
}
// Obter"h"array
function getHourArr(rule: string): void {
    dateArr.value[2] = getOrderArr(0, 23)
    if (rule.indexOf('-') >= 0) {
        dateArr.value[2] = getCycleArr(rule, 24, true)
    } else if (rule.indexOf('/') >= 0) {
        dateArr.value[2] = getAverageArr(rule, 23)
    } else if (rule !== '*') {
        dateArr.value[2] = getAssignArr(rule)
    }
}
// Obter"min"array
function getMinArr(rule: string): void {
    dateArr.value[1] = getOrderArr(0, 59)
    if (rule.indexOf('-') >= 0) {
        dateArr.value[1] = getCycleArr(rule, 60, true)
    } else if (rule.indexOf('/') >= 0) {
        dateArr.value[1] = getAverageArr(rule, 59)
    } else if (rule !== '*') {
        dateArr.value[1] = getAssignArr(rule)
    }
}
// Obter"s"array
function getSecondArr(rule: string): void {
    dateArr.value[0] = getOrderArr(0, 59)
    if (rule.indexOf('-') >= 0) {
        dateArr.value[0] = getCycleArr(rule, 60, true)
    } else if (rule.indexOf('/') >= 0) {
        dateArr.value[0] = getAverageArr(rule, 59)
    } else if (rule !== '*') {
        dateArr.value[0] = getAssignArr(rule)
    }
}
// conforme envia entra vem min-max Voltar um ordem ordem array
function getOrderArr(min: number, max: number): number[] {
    let arr: number[] = []
    for (let i = min; i <= max; i++) {
        arr.push(i)
    }
    return arr
}
// conforme a regra Específico zero dispersa valor Voltar um array
function getAssignArr(rule: string): number[] {
    let arr: number[] = []
    let assiginArr = rule.split(',')
    for (let i = 0; i < assiginArr.length; i++) {
        arr[i] = Number(assiginArr[i])
    }
    arr.sort(compare)
    return arr
}
// conforme 1 define calcula técnica regra então calcula Voltar um array
function getAverageArr(rule: string, limit: number): number[] {
    let arr: number[] = []
    let agArr = rule.split('/')
    let min = Number(agArr[0])
    let step = Number(agArr[1])
    while (min <= limit) {
        arr.push(min)
        min += step
    }
    return arr
}
// conforme a regra Voltar um ferramenta tem semana data propriedade array
function getCycleArr(rule: string, limit: number, status: boolean): number[] {
    // status--indica define se de 0 abre início （ então de 1 abre início ）
    let arr: number[] = []
    let cycleArr = rule.split('-')
    let min = Number(cycleArr[0])
    let max = Number(cycleArr[1])
    if (min > max) {
        max += limit
    }
    for (let i = min; i <= max; i++) {
        let add = 0
        if (status === false && i % limit === 0) {
            add = limit
        }
        arr.push(Math.round(i % limit + add))
    }
    arr.sort(compare)
    return arr
}
// compara mais Número Tamanho （ usa em Array.sort）
function compare(value1: number, value2: number): number {
    if (value2 - value1 > 0) {
        return -1
    } else {
        return 1
    }
}
// Formatar dia data formato ex.:2017-9-19 18:04:33
function formatDate(value: number | Date, type?: string): string | number {
    // calcula relativo a datas valor
    let time = typeof value == 'number' ? new Date(value) : value
    let Y = time.getFullYear()
    let M = time.getMonth() + 1
    let D = time.getDate()
    let h = time.getHours()
    let m = time.getMinutes()
    let s = time.getSeconds()
    let week = time.getDay()
    // se envia recursivo type diálogo
    if (type === undefined) {
        return Y + '-' + (M < 10 ? '0' + M : M) + '-' + (D < 10 ? '0' + D : D) + ' ' + (h < 10 ? '0' + h : h) + ':' + (m < 10 ? '0' + m : m) + ':' + (s < 10 ? '0' + s : s)
    } else if (type === 'week') {
        // em quartz 1 para Domingo
        return week + 1
    }
    return ''
}
// verifica dia data define se existe
function checkDate(value: string): boolean {
    let time = new Date(value)
    let format = formatDate(time)
    return value === format
}
onMounted(() => {
    expressionChange()
})
</script>