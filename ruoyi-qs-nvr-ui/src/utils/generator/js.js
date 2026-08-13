import { titleCase } from '@/utils/index'
import { trigger } from './config'
// Tamanho do arquivo Configurações
const units = {
  KB: '1024',
  MB: '1024 / 1024',
  GB: '1024 / 1024 / 1024',
}
/**
 * @name: Gerar js precisa de dados
 * @description: Gerar js precisa de dados
 * @param {*} conf
 * @param {*} type Modal ou formulário
 * @return {*}
 */
export function makeUpJs(conf, type) {
  conf = JSON.parse(JSON.stringify(conf))
  const dataList = []
  const ruleList = []
  const optionsList = []
  const propsList = []
  const methodList = []
  const uploadVarList = []

  conf.fields.forEach((el) => {
    buildAttributes(
      el,
      dataList,
      ruleList,
      optionsList,
      methodList,
      propsList,
      uploadVarList
    )
  })

  const script = buildexport(
    conf,
    type,
    dataList.join('\n'),
    ruleList.join('\n'),
    optionsList.join('\n'),
    uploadVarList.join('\n'),
    propsList.join('\n'),
    methodList.join('\n')
  )
  
  return script
}
/**
 * @name: Gerar Parâmetro
 * @description: gera os parâmetros: dados do formulário, dados de validação, opções de seleção múltipla, dados de upload etc.
 * @return {*}
 */
function buildAttributes(
  el,
  dataList,
  ruleList,
  optionsList,
  methodList,
  propsList,
  uploadVarList
){
  buildData(el, dataList)
  buildRules(el, ruleList)

  if (el.options && el.options.length) {
    buildOptions(el, optionsList)
    if (el.dataType === 'dynamic') {
      const model = `${el.vModel}Options`
      const options = titleCase(model)
      buildOptionMethod(`get${options}`, model, methodList)
    }
  }

  if (el.props && el.props.props) {
    buildProps(el, propsList)
  }

  if (el.action && el.tag === 'el-upload') {
    uploadVarList.push(
      `
      // Enviar requisição caminho
      const ${el.vModel}Action = ref('${el.action}')
      // Enviar Arquivo Lista
      const ${el.vModel}fileList =  ref([])`
    )
    methodList.push(buildBeforeUpload(el))
    if (!el['auto-upload']) {
      methodList.push(buildSubmitUpload(el))
    }
  }

  if (el.children) {
    el.children.forEach((el2) => {
      buildAttributes(
        el2,
        dataList,
        ruleList,
        optionsList,
        methodList,
        propsList,
        uploadVarList
      )
    })
  }
}
/**
 * @name: gera os dados do formulário formData
 * @description: gera os dados do formulário formData
 * @param {*} conf
 * @param {*} dataList lista de dados
 * @return {*}
 */
function buildData(conf, dataList) {
  if (conf.vModel === undefined) return
  let defaultValue
  if (typeof conf.defaultValue === 'string' && !conf.multiple) {
    defaultValue = `'${conf.defaultValue}'`
  } else {
    defaultValue = `${JSON.stringify(conf.defaultValue)}`
  }
  dataList.push(`${conf.vModel}: ${defaultValue},`)
}
/**
 * @name: gera os dados de validação do formulário rule
 * @description: gera os dados de validação do formulário rule
 * @param {*} conf
 * @param {*} ruleList validação lista de dados
 * @return {*}
 */
function buildRules(conf, ruleList) {
  if (conf.vModel === undefined) return
  const rules = []
  if (trigger[conf.tag]) {
    if (conf.required) {
      const type = Array.isArray(conf.defaultValue) ? "type: 'array'," : ''
      let message = Array.isArray(conf.defaultValue)
        ? `Selecione pelo menos um${conf.vModel}`
        : conf.placeholder
      if (message === undefined) message = `${conf.label} é obrigatório`
      rules.push(
        `{ required: true, ${type} message: '${message}', trigger: '${
          trigger[conf.tag]
        }' }`
      )
    }
    if (conf.regList && Array.isArray(conf.regList)) {
      conf.regList.forEach((item) => {
        if (item.pattern) {
          rules.push(
            `{ pattern: new RegExp(${item.pattern}), message: '${
              item.message
            }', trigger: '${trigger[conf.tag]}' }`
          )
        }
      })
    }
    ruleList.push(`${conf.vModel}: [${rules.join(',')}],`)
  }
}
/**
 * @name: Gerar Opção dados
 * @description: gera os dados das opções: seleção única, múltipla, lista suspensa etc.
 * @param {*} conf
 * @param {*} optionsList Opção lista de dados
 * @return {*}
 */
function buildOptions(conf, optionsList) {
  if (conf.vModel === undefined) return
  if (conf.dataType === 'dynamic') {
    conf.options = []
  }
  const str = `const ${conf.vModel}Options = ref(${JSON.stringify(conf.options)})`
  optionsList.push(str)
}
/**
 * @name: Gerar método
 * @description: Gerar método
 * @param {*} methodName método nome
 * @param {*} model
 * @param {*} methodList método Lista
 * @return {*}
 */
function buildOptionMethod(methodName, model, methodList) {
  const str = `function ${methodName}() {
    // TODO envia inicia requisição Obter dados
    ${model}.value
  }`
  methodList.push(str)
}
/**
 * @name: Gerar o componente de formulário precisa de props Configurações
 * @description: Gerar o componente de formulário precisa de props Configurações ， como ； nível vincula componente
 * @param {*} conf
 * @param {*} propsList
 * @return {*}
 */
function buildProps(conf, propsList) {
  if (conf.dataType === 'dynamic') {
    conf.valueKey !== 'value' && (conf.props.props.value = conf.valueKey)
    conf.labelKey !== 'label' && (conf.props.props.label = conf.labelKey)
    conf.childrenKey !== 'children' &&
      (conf.props.props.children = conf.childrenKey)
  }
  const str = `
  // props Configurações
  const ${conf.vModel}Props = ref(${JSON.stringify(conf.props.props)})`
  propsList.push(str)
}
/**
 * @name: gera o conteúdo do componente de upload
 * @description: gera o conteúdo do componente de upload
 * @param {*} conf
 * @return {*}
 */
function buildBeforeUpload(conf) {
  const unitNum = units[conf.sizeUnit]
  let rightSizeCode = ''
  let acceptCode = ''
  const returnList = []
  if (conf.fileSize) {
    rightSizeCode = `let isRightSize = file.size / ${unitNum} < ${conf.fileSize}
    if(!isRightSize){
      proxy.$modal.msgError('O arquivo excede  ${conf.fileSize}${conf.sizeUnit}')
    }`
    returnList.push('isRightSize')
  }
  if (conf.accept) {
    acceptCode = `let isAccept = new RegExp('${conf.accept}').test(file.type)
    if(!isAccept){
      proxy.$modal.msgError('Selecione um arquivo do tipo ${conf.accept}')
    }`
    returnList.push('isAccept')
  }
  const str = `
  /**
   * @name: Enviar antes verifica
   * @description: validação antes do upload: tamanho e tipo do arquivo etc.
   * @param {*} file
   * @return {*}
   */  
  function ${conf.vModel}BeforeUpload(file) {
    ${rightSizeCode}
    ${acceptCode}
    return ${returnList.join('&&')}
  }`
  return returnList.length ? str : ''
}
/**
 * @name: gera o método de envio do formulário
 * @description: gera o método de envio do formulário
 * @param {Object} conf vModel formulário ref
 * @return {*}
 */
function buildSubmitUpload(conf) {
  const str = `function submitUpload() {
    this.$refs['${conf.vModel}'].submit()
  }`
  return str
}
/**
 * @name: monta js código
 * @description: monta js código método
 * @return {*}
 */
function buildexport(
  conf,
  type,
  data,
  rules,
  selectOptions,
  uploadVar,
  props,
  methods
) {
  let str = `
    const { proxy } = getCurrentInstance()
    const ${conf.formRef} = ref()
    const data = reactive({
      ${conf.formModel}: {
        ${data}
      },
      ${conf.formRules}: {
        ${rules}
      }
    })

    const {${conf.formModel}, ${conf.formRules}} = toRefs(data)

    ${selectOptions}

    ${uploadVar}

    ${props}

    ${methods}
  `
  
  if(type === 'dialog') {
    str += `
      // Modal Configurações
      const dialogVisible = defineModel()
      // Modal garante reconhece callback
      const emit = defineEmits(['confirm'])
      /**
       * @name: Modal abre depois executa linha
       * @description: Modal abre depois Método
       * @return {*}
       */
      function onOpen(){

      }
      /**
       * @name: Modal Fechar h executa linha
       * @description: Modal Fechar método ， Redefinir formulário
       * @return {*}
       */
      function onClose(){
        ${conf.formRef}.value.resetFields()
      }
      /**
       * @name: Modal Cancelar
       * @description: Modal Cancelar método
       * @return {*}
       */
      function close(){
        dialogVisible.value = false
      }
      /**
       * @name: Modal formulário Enviar
       * @description: Modal formulário Enviar método
       * @return {*}
       */
      function handelConfirm(){
        ${conf.formRef}.value.validate((valid) => {
          if (!valid) return
          // TODO Enviar formulário

          close()
          // callback pai nível componente
          emit('confirm')
        })
      }
    `
  } else {
    str += `
    /**
     * @name: formulário Enviar
     * @description: formulário Enviar método
     * @return {*}
     */
    function submitForm() {
      ${conf.formRef}.value.validate((valid) => {
        if (!valid) return
        // TODO Enviar formulário
      })
    }
    /**
     * @name: reinicia o formulário
     * @description: reinicia o formulário método
     * @return {*}
     */
    function resetForm() {
      ${conf.formRef}.value.resetFields()
    }
    `
  }
  return str
}
