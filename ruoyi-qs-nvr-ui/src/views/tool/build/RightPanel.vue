<template>
  <div class="right-board">
    <el-tabs v-model="currentTab" stretch class="center-tabs">
      <el-tab-pane label="Propriedades do componente" name="field" />
      <el-tab-pane label="Propriedades do formulário" name="form" />
    </el-tabs>
    <div class="field-box">
      <a class="document-link" target="_blank" :href="documentLink" title="Ver documentação do componente">
        <el-icon>
          <Link />
        </el-icon>
      </a>
      <el-scrollbar class="right-scrollbar">
        <!-- Propriedades do componente -->
        <transition name="el-fade-in" mode="out-in">
          <el-form v-show="currentTab === 'field' && showField" size="default" label-width="136px" label-position="top"
            style="">
            <el-form-item v-if="activeData.changeTag" label="Tipo de componente">
              <el-select v-model="activeData.tagIcon" placeholder="Selecione o tipo de componente" :style="{ width: '100%' }" @change="tagChange">
                <el-option-group v-for="group in tagList" :key="group.label" :label="group.label">
                  <el-option v-for="item in group.options" :key="item.label" :label="item.label" :value="item.tagIcon">
                    <svg-icon class="node-icon" :icon-class="item.tagIcon" style="margin-right: 10px;" />
                    <span> {{ item.label }}</span>
                  </el-option>
                </el-option-group>
              </el-select>
            </el-form-item>
            <el-form-item v-if="activeData.vModel !== undefined" label="Nome do campo">
              <el-input v-model="activeData.vModel" placeholder="Digite o nome do campo (v-model）" />
            </el-form-item>
            <el-form-item v-if="activeData.componentName !== undefined" label="Nome do componente">
              {{ activeData.componentName }}
            </el-form-item>
            <el-form-item v-if="activeData.label !== undefined" label="Título">
              <el-input v-model="activeData.label" placeholder="Digite o título" />
            </el-form-item>
            <el-form-item v-if="activeData.placeholder !== undefined" label="Placeholder">
              <el-input v-model="activeData.placeholder" placeholder="Digite o texto de placeholder" />
            </el-form-item>
            <el-form-item v-if="activeData['start-placeholder'] !== undefined" label="Placeholder inicial">
              <el-input v-model="activeData['start-placeholder']" placeholder="Digite o texto de placeholder" />
            </el-form-item>
            <el-form-item v-if="activeData['end-placeholder'] !== undefined" label="Placeholder final">
              <el-input v-model="activeData['end-placeholder']" placeholder="Digite o texto de placeholder" />
            </el-form-item>
            <el-form-item v-if="activeData.span !== undefined" label="Colunas do formulário">
              <el-slider v-model="activeData.span" :max="24" :min="1" :marks="{ 12: '' }" @change="spanChange" />
            </el-form-item>
            <el-form-item v-if="activeData.layout === 'rowFormItem'" label="Espaçamento da grade">
              <el-input-number v-model="activeData.gutter" :min="0" placeholder="Espaçamento da grade" />
            </el-form-item>

            <el-form-item v-if="activeData.justify !== undefined" label="Alinhamento horizontal">
              <el-select v-model="activeData.justify" placeholder="Selecione o alinhamento horizontal" :style="{ width: '100%' }">
                <el-option v-for="(item, index) in justifyOptions" :key="index" :label="item.label" :value="item.value" />
              </el-select>
            </el-form-item>
            <el-form-item v-if="activeData.align !== undefined" label="Alinhamento vertical">
              <el-radio-group v-model="activeData.align">
                <el-radio-button label="top" />
                <el-radio-button label="middle" />
                <el-radio-button label="bottom" />
              </el-radio-group>
            </el-form-item>
            <el-form-item v-if="activeData.labelWidth !== undefined" label="Largura do rótulo">
              <el-input v-model.number="activeData.labelWidth" type="number" placeholder="Digite a largura do rótulo" />
            </el-form-item>
            <el-form-item v-if="activeData.style && activeData.style.width !== undefined" label="Largura do componente">
              <el-input v-model="activeData.style.width" placeholder="Digite a largura do componente" clearable />
            </el-form-item>
            <el-form-item v-if="activeData.vModel !== undefined" label="Valor padrão">
              <el-input :value="setDefaultValue(activeData.defaultValue)" placeholder="Digite o valor padrão"
                @input="onDefaultValueInput" />
            </el-form-item>
            <el-form-item v-if="activeData.tag === 'el-checkbox-group'" label="Selecione no mínimo">
              <el-input-number :value="activeData.min" :min="0" placeholder="Selecione no mínimo"
                @input="$set(activeData, 'min', $event ? $event : undefined)" />
            </el-form-item>
            <el-form-item v-if="activeData.tag === 'el-checkbox-group'" label="Selecione no máximo">
              <el-input-number :value="activeData.max" :min="0" placeholder="Selecione no máximo"
                @input="$set(activeData, 'max', $event ? $event : undefined)" />
            </el-form-item>
            <el-form-item v-if="activeData.prepend !== undefined" label="Prefixo">
              <el-input v-model="activeData.prepend" placeholder="Digite o prefixo" />
            </el-form-item>
            <el-form-item v-if="activeData.append !== undefined" label="Sufixo">
              <el-input v-model="activeData.append" placeholder="Digite o sufixo" />
            </el-form-item>
            <el-form-item v-if="activeData['prefix-icon'] !== undefined" label="Ícone à esquerda">
              <el-input v-model="activeData['prefix-icon']" placeholder="Digite o nome do ícone à esquerda">
                <template #append>
                  <el-button icon="Pointer" @click="openIconsDialog('prefix-icon')">
                    Selecionar
                  </el-button>
                </template>
              </el-input>
            </el-form-item>
            <el-form-item v-if="activeData['suffix-icon'] !== undefined" label="Ícone à direita">
              <el-input v-model="activeData['suffix-icon']" placeholder="Digite o nome do ícone à direita">
                <template #append>
                  <el-button icon="Pointer" @click="openIconsDialog('suffix-icon')">
                    Selecionar
                  </el-button>
                </template>
              </el-input>
            </el-form-item>
            <el-form-item v-if="activeData.tag === 'el-cascader'" label="Separador de opções">
              <el-input v-model="activeData.separator" placeholder="Digite o separador de opções" />
            </el-form-item>
            <el-form-item v-if="activeData.autosize !== undefined" label="Mín. de linhas">
              <el-input-number v-model="activeData.autosize.minRows" :min="1" placeholder="Mín. de linhas" />
            </el-form-item>
            <el-form-item v-if="activeData.autosize !== undefined" label="Máx. de linhas">
              <el-input-number v-model="activeData.autosize.maxRows" :min="1" placeholder="Máx. de linhas" />
            </el-form-item>
            <el-form-item v-if="activeData.min !== undefined" label="Valor mínimo">
              <el-input-number v-model="activeData.min" placeholder="Valor mínimo" />
            </el-form-item>
            <el-form-item v-if="activeData.max !== undefined" label="Valor máximo">
              <el-input-number v-model="activeData.max" placeholder="Valor máximo" />
            </el-form-item>
            <el-form-item v-if="activeData.step !== undefined" label="Passo">
              <el-input-number v-model="activeData.step" placeholder="Nº de passos" />
            </el-form-item>
            <el-form-item v-if="activeData.tag === 'el-input-number'" label="Precisão">
              <el-input-number v-model="activeData.precision" :min="0" placeholder="Precisão" />
            </el-form-item>
            <el-form-item v-if="activeData.tag === 'el-input-number'" label="Posição dos botões">
              <el-radio-group v-model="activeData['controls-position']">
                <el-radio-button label="">
                  Padrão
                </el-radio-button>
                <el-radio-button label="right">
                  Direita
                </el-radio-button>
              </el-radio-group>
            </el-form-item>
            <el-form-item v-if="activeData.maxlength !== undefined" label="Máx. de caracteres">
              <el-input v-model="activeData.maxlength" placeholder="Digite o limite de caracteres">
                <template #append>
                  <span> caracteres</span>
                </template>
              </el-input>
            </el-form-item>
            <el-form-item v-if="activeData['active-text'] !== undefined" label="Texto quando ativo">
              <el-input v-model="activeData['active-text']" placeholder="Digite o texto quando ativo" />
            </el-form-item>
            <el-form-item v-if="activeData['inactive-text'] !== undefined" label="Texto quando inativo">
              <el-input v-model="activeData['inactive-text']" placeholder="Digite o texto quando inativo" />
            </el-form-item>
            <el-form-item v-if="activeData['active-value'] !== undefined" label="Valor quando ativo">
              <el-input :value="setDefaultValue(activeData['active-value'])" placeholder="Digite o valor quando ativo"
                @input="onSwitchValueInput($event, 'active-value')" />
            </el-form-item>
            <el-form-item v-if="activeData['inactive-value'] !== undefined" label="Valor quando inativo">
              <el-input :value="setDefaultValue(activeData['inactive-value'])" placeholder="Digite o valor quando inativo"
                @input="onSwitchValueInput($event, 'inactive-value')" />
            </el-form-item>
            <el-form-item v-if="activeData.type !== undefined && 'el-date-picker' === activeData.tag" label="Tipo de hora">
              <el-select v-model="activeData.type" placeholder="Selecione o tipo de hora" :style="{ width: '100%' }"
                @change="dateTypeChange">
                <el-option v-for="(item, index) in dateOptions" :key="index" :label="item.label" :value="item.value" />
              </el-select>
            </el-form-item>
            <el-form-item v-if="activeData.name !== undefined" label="Nome do campo de arquivo">
              <el-input v-model="activeData.name" placeholder="Digite o nome do campo de arquivo" />
            </el-form-item>
            <el-form-item v-if="activeData.accept !== undefined" label="Tipo de arquivo">
              <el-select v-model="activeData.accept" placeholder="Selecione o tipo de arquivo" :style="{ width: '100%' }" clearable>
                <el-option label="imagem" value="image/*" />
                <el-option label="Vídeo" value="video/*" />
                <el-option label="Áudio" value="audio/*" />
                <el-option label="excel" value=".xls,.xlsx" />
                <el-option label="word" value=".doc,.docx" />
                <el-option label="pdf" value=".pdf" />
                <el-option label="txt" value=".txt" />
              </el-select>
            </el-form-item>
            <el-form-item v-if="activeData.fileSize !== undefined" label="Tamanho do arquivo">
              <el-input v-model.number="activeData.fileSize" placeholder="Digite Tamanho do arquivo">
                <template #append>
                  <el-select v-model="activeData.sizeUnit" :style="{ width: '66px' }">
                  <el-option label="KB" value="KB" />
                  <el-option label="MB" value="MB" />
                  <el-option label="GB" value="GB" />
                  </el-select>
                </template>
              </el-input>
            </el-form-item>
            <el-form-item v-if="activeData.action !== undefined" label="Enviar Endereço">
              <el-input v-model="activeData.action" placeholder="Digite Enviar Endereço" clearable />
            </el-form-item>
            <el-form-item v-if="activeData['list-type'] !== undefined" label="Lista Tipo">
              <el-radio-group v-model="activeData['list-type']" size="small">
                <el-radio-button label="text">
                  text
                </el-radio-button>
                <el-radio-button label="picture">
                  picture
                </el-radio-button>
                <el-radio-button label="picture-card">
                  picture-card
                </el-radio-button>
              </el-radio-group>
            </el-form-item>
            <el-form-item v-if="activeData.buttonText !== undefined" v-show="'picture-card' !== activeData['list-type']"
              label="Botão texto">
              <el-input v-model="activeData.buttonText" placeholder="Digite Botão texto" />
            </el-form-item>
            <el-form-item v-if="activeData['range-separator'] !== undefined" label="min separador">
              <el-input v-model="activeData['range-separator']" placeholder="Digite min separador" />
            </el-form-item>
            <el-form-item v-if="activeData['picker-options'] !== undefined" label="período">
              <el-input v-model="activeData['picker-options'].selectableRange" placeholder="Digite período" />
            </el-form-item>
            <el-form-item v-if="activeData.format !== undefined" label="Horário formato">
              <el-input :value="activeData.format" placeholder="Digite Horário formato" @input="setTimeValue($event)" />
            </el-form-item>
            <template v-if="['el-checkbox-group', 'el-radio-group', 'el-select'].indexOf(activeData.tag) > -1">
              <el-divider>Opção</el-divider>
              <draggable :list="activeData.options" :animation="340" group="selectItem" handle=".option-drag"
                item-key="label">
                <template #item="{ element, index }">
                  <div :key="index" class="select-item">
                    <div class="select-line-icon option-drag">
                      <i class="el-icon-s-operation" />
                    </div>
                    <el-input v-model="element.label" placeholder="Rótulo da opção" size="small" />
                    <el-input placeholder="Valor da opção" size="small" :value="element.value"
                      @input="setOptionValue(element, $event)" />
                    <div class="close-btn select-line-icon" @click="activeData.options.splice(index, 1)">
                      <el-icon>
                        <Remove />
                      </el-icon>
                    </div>
                  </div>
                </template>
              </draggable>
              <div>
                <el-button icon="CirclePlus" style="margin-left: 8px; margin-top: 10px;" text bg type="primary"
                  @click="addSelectItem">
                  Adicionar opção
                </el-button>
              </div>
              <el-divider />
            </template>

            <template v-if="['el-cascader'].indexOf(activeData.tag) > -1">
              <el-divider>Opção</el-divider>
              <el-form-item label="dados Tipo">
                <el-radio-group v-model="activeData.dataType" size="small">
                  <el-radio-button label="dynamic">
                    dinâmico dados
                  </el-radio-button>
                  <el-radio-button label="static">
                    estático estado dados
                  </el-radio-button>
                </el-radio-group>
              </el-form-item>

              <template v-if="activeData.dataType === 'dynamic'">
                <el-form-item label="Rótulo chave">
                  <el-input v-model="activeData.labelKey" placeholder="Digite Rótulo chave" />
                </el-form-item>
                <el-form-item label="chave do valor">
                  <el-input v-model="activeData.valueKey" placeholder="Digite chave do valor" />
                </el-form-item>
                <el-form-item label="chave dos filhos">
                  <el-input v-model="activeData.childrenKey" placeholder="Digite chave dos filhos" />
                </el-form-item>
              </template>

              <el-tree v-if="activeData.dataType === 'static'" draggable :data="activeData.options" node-key="id"
                :expand-on-click-node="false" :render-content="renderContent" />
              <div v-if="activeData.dataType === 'static'">
                <el-button icon="CirclePlus" style="margin-left: 0; margin-top: 10px;" type="primary" text bg
                  @click="addTreeItem">
                  Adicionar pai nível
                </el-button>
              </div>
              <el-divider />
            </template>

            <el-form-item v-if="activeData.optionType !== undefined" label="Opção estilo">
              <el-radio-group v-model="activeData.optionType">
                <el-radio-button label="default">
                  Padrão
                </el-radio-button>
                <el-radio-button label="button">
                  Botão
                </el-radio-button>
              </el-radio-group>
            </el-form-item>
            <el-form-item v-if="activeData['active-color'] !== undefined" label="Ativar cor">
              <el-color-picker v-model="activeData['active-color']" />
            </el-form-item>
            <el-form-item v-if="activeData['inactive-color'] !== undefined" label="Fechar cor">
              <el-color-picker v-model="activeData['inactive-color']" />
            </el-form-item>

            <el-form-item v-if="activeData['allow-half'] !== undefined" label="Permitir seleção parcial">
              <el-switch v-model="activeData['allow-half']" />
            </el-form-item>
            <el-form-item v-if="activeData['show-text'] !== undefined" label="auxiliar auxiliar texto">
              <el-switch v-model="activeData['show-text']" @change="rateTextChange" />
            </el-form-item>
            <el-form-item v-if="activeData['show-score'] !== undefined" label="Exibir min número">
              <el-switch v-model="activeData['show-score']" @change="rateScoreChange" />
            </el-form-item>
            <el-form-item v-if="activeData['show-stops'] !== undefined" label="Exibir intervalo verifica Ponto">
              <el-switch v-model="activeData['show-stops']" />
            </el-form-item>
            <el-form-item v-if="activeData.range !== undefined" label="faixa Selecionar">
              <el-switch v-model="activeData.range" @change="rangeChange" />
            </el-form-item>
            <el-form-item v-if="activeData.border !== undefined && activeData.optionType === 'default'" label="define se carrega borda campo">
              <el-switch v-model="activeData.border" />
            </el-form-item>
            <el-form-item v-if="activeData.tag === 'el-color-picker'" label="formato de cor">
              <el-select v-model="activeData['color-format']" placeholder="Selecione formato de cor" :style="{ width: '100%' }"
                @change="colorFormatChange">
                <el-option v-for="(item, index) in colorFormatOptions" :key="index" :label="item.label"
                  :value="item.value" />
              </el-select>
            </el-form-item>
            <el-form-item v-if="activeData.size !== undefined &&
              (activeData.optionType === 'button' ||
                activeData.border ||
                activeData.tag === 'el-color-picker')" label="Opção escala medida">
              <el-radio-group v-model="activeData.size">
                <el-radio-button label="large">
                  Grande
                </el-radio-button>
                <el-radio-button label="default">
                  Padrão
                </el-radio-button>
                <el-radio-button label="small">
                  menor
                </el-radio-button>
              </el-radio-group>
            </el-form-item>
            <el-form-item v-if="activeData['show-word-limit'] !== undefined" label="O valor estatística">
              <el-switch v-model="activeData['show-word-limit']" />
            </el-form-item>
            <el-form-item v-if="activeData.tag === 'el-input-number'" label="estrito célula Nº de passos">
              <el-switch v-model="activeData['step-strictly']" />
            </el-form-item>
            <el-form-item v-if="activeData.tag === 'el-cascader'" label="seleção múltipla">
              <el-switch v-model="activeData.props.props.multiple" />
            </el-form-item>
            <el-form-item v-if="activeData.tag === 'el-cascader'" label="exibição todo caminho">
              <el-switch v-model="activeData['show-all-levels']" />
            </el-form-item>
            <el-form-item v-if="activeData.tag === 'el-cascader'" label="pode Não filtra">
              <el-switch v-model="activeData.filterable" />
            </el-form-item>
            <el-form-item v-if="activeData.clearable !== undefined" label="pode Não Limpar">
              <el-switch v-model="activeData.clearable" />
            </el-form-item>
            <el-form-item v-if="activeData.showTip !== undefined" label="Exibir Aviso">
              <el-switch v-model="activeData.showTip" />
            </el-form-item>
            <el-form-item v-if="activeData.multiple !== undefined" label="seleção múltipla Arquivo">
              <el-switch v-model="activeData.multiple" />
            </el-form-item>
            <el-form-item v-if="activeData['auto-upload'] !== undefined" label="automático Enviar">
              <el-switch v-model="activeData['auto-upload']" />
            </el-form-item>
            <el-form-item v-if="activeData.readonly !== undefined" label="define se somente leitura">
              <el-switch v-model="activeData.readonly" />
            </el-form-item>
            <el-form-item v-if="activeData.disabled !== undefined" label="define se Inativo">
              <el-switch v-model="activeData.disabled" />
            </el-form-item>
            <el-form-item v-if="activeData.tag === 'el-select'" label="define se pode Buscar">
              <el-switch v-model="activeData.filterable" />
            </el-form-item>
            <el-form-item v-if="activeData.tag === 'el-select'" label="seleção múltipla">
              <el-switch v-model="activeData.multiple" @change="multipleChange" />
            </el-form-item>
            <el-form-item v-if="activeData.required !== undefined" label="define se Obrigatório">
              <el-switch v-model="activeData.required" />
            </el-form-item>

            <template v-if="activeData.layoutTree">
              <el-divider>distribui escopo resultado monta árvore</el-divider>
              <el-tree :data="[activeData]" :props="layoutTreeProps" node-key="renderKey" default-expand-all draggable>
                <template #default="{ node, data }">
                  <span class="node-label">
                    <svg-icon class="node-icon" :icon-class="data.tagIcon" style="margin-right: 5px;" />
                    {{ node.label }}
                  </span>
                </template>
              </el-tree>
            </template>

            <template v-if="activeData.layout === 'colFormItem'">
              <el-divider>correto então validação</el-divider>
              <div v-for="(item, index) in activeData.regList" :key="index" class="reg-item">
                <span class="close-btn" @click="activeData.regList.splice(index, 1)">
                  <el-icon>
                    <Close />
                  </el-icon>
                </span>
                <el-form-item label="Expressão">
                  <el-input v-model="item.pattern" placeholder="Digite correto então" />
                </el-form-item>
                <el-form-item label="mensagem de erro" style="margin-bottom:0">
                  <el-input v-model="item.message" placeholder="Digite mensagem de erro" />
                </el-form-item>
              </div>
              <div>
                <el-button icon="CirclePlus" style="margin-left: 0; margin-top: 10px;" type="primary" text bg
                  @click="addReg">
                  Adicionar regra então
                </el-button>
              </div>
            </template>
          </el-form>
        </transition>
        <!-- Propriedades do formulário -->
        <transition name="el-fade-in" mode="out-in">
          <el-form v-show="currentTab === 'form'" label-width="136px" label-position="top">
            <el-form-item label="formulário nome">
              <el-input v-model="formConf.formRef" placeholder="Digite formulário nome （ref）" />
            </el-form-item>
            <el-form-item label="formulário modo tipo">
              <el-input v-model="formConf.formModel" placeholder="Digite dados modo tipo" />
            </el-form-item>
            <el-form-item label="modelo de validação">
              <el-input v-model="formConf.formRules" placeholder="Digite modelo de validação" />
            </el-form-item>
            <el-form-item label="formulário escala medida">
              <el-radio-group v-model="formConf.size">
                <el-radio-button label="large" value="Grande" />
                <el-radio-button label="default" value="Padrão" />
                <el-radio-button label="small" value="menor" />
              </el-radio-group>
            </el-form-item>
            <el-form-item label="Rótulo para alinha">
              <el-radio-group v-model="formConf.labelPosition">
                <el-radio-button label="left" value="esquerda para alinha" />
                <el-radio-button label="right" value="direita para alinha" />
                <el-radio-button label="top" value="topo para alinha" />
              </el-radio-group>
            </el-form-item>
            <el-form-item label="Largura do rótulo">
              <el-input-number v-model="formConf.labelWidth" placeholder="Largura do rótulo" />
            </el-form-item>
            <el-form-item label="Espaçamento da grade">
              <el-input-number v-model="formConf.gutter" :min="0" placeholder="Espaçamento da grade" />
            </el-form-item>
            <el-form-item label="Inativo formulário">
              <el-switch v-model="formConf.disabled" />
            </el-form-item>
            <el-form-item label="formulário Botão">
              <el-switch v-model="formConf.formBtns" />
            </el-form-item>
            <el-form-item label="Exibir Não selecionado componente borda campo">
              <el-switch v-model="formConf.unFocusedComponentBorder" />
            </el-form-item>
          </el-form>
        </transition>
      </el-scrollbar>
    </div>
    <icons-dialog v-model="iconsVisible" :current="activeData[currentIconModel]" @select="setIcon" />
    <treeNode-dialog v-model="dialogVisible" @commit="addNode" />

  </div>
</template>

<script setup lang="ts">
import draggable from "vuedraggable/dist/vuedraggable.common"
import { isNumberStr } from '@/utils/index'
import IconsDialog from './IconsDialog.vue'
import TreeNodeDialog from './TreeNodeDialog.vue'
import { inputComponents, selectComponents } from '@/utils/generator/config'

const { proxy } = getCurrentInstance()
const dateTimeFormat: Record<string, string> = {
  date: 'YYYY-MM-DD',
  week: 'YYYY [Semana] ww',
  month: 'YYYY-MM',
  year: 'YYYY',
  datetime: 'YYYY-MM-DD HH:mm:ss',
  daterange: 'YYYY-MM-DD',
  monthrange: 'YYYY-MM',
  datetimerange: 'YYYY-MM-DD HH:mm:ss'
}
const props = defineProps<{
  showField: boolean
  activeData: any
  formConf: any
}>()

const data = reactive({
  currentTab: 'field',
  currentNode: null,
  dialogVisible: false,
  iconsVisible: false,
  currentIconModel: null,
  dateTypeOptions: [
    {
      label: 'dia(date)',
      value: 'date'
    },
    {
      label: 'semana(week)',
      value: 'week'
    },
    {
      label: 'mês(month)',
      value: 'month'
    },
    {
      label: 'ano(year)',
      value: 'year'
    },
    {
      label: 'Data e hora(datetime)',
      value: 'datetime'
    }
  ],
  dateRangeTypeOptions: [
    {
      label: 'Intervalo de datas(daterange)',
      value: 'daterange'
    },
    {
      label: 'mês faixa(monthrange)',
      value: 'monthrange'
    },
    {
      label: 'Data e hora faixa(datetimerange)',
      value: 'datetimerange'
    }
  ],
  colorFormatOptions: [
    {
      label: 'hex',
      value: 'hex'
    },
    {
      label: 'rgb',
      value: 'rgb'
    },
    {
      label: 'rgba',
      value: 'rgba'
    },
    {
      label: 'hsv',
      value: 'hsv'
    },
    {
      label: 'hsl',
      value: 'hsl'
    }
  ],
  justifyOptions: [
    {
      label: 'start',
      value: 'start'
    },
    {
      label: 'end',
      value: 'end'
    },
    {
      label: 'center',
      value: 'center'
    },
    {
      label: 'space-around',
      value: 'space-around'
    },
    {
      label: 'space-between',
      value: 'space-between'
    }
  ],
  layoutTreeProps: {
    label(data: any, node: any) {
      return data.componentName || `${data.label}: ${data.vModel}`
    }
  }
})

const { currentTab, currentNode, dialogVisible, iconsVisible, currentIconModel, dateTypeOptions, dateRangeTypeOptions, colorFormatOptions, justifyOptions, layoutTreeProps } = toRefs(data)

const documentLink = computed<string>(() => props.activeData.document || 'https://element-plus.org/zh-CN/guide/installation')

const dateOptions = computed(() => {
  if (props.activeData.type !== undefined && props.activeData.tag === 'el-date-picker') {
    if (props.activeData['start-placeholder'] === undefined) {
      return dateTypeOptions.value
    }
    return dateRangeTypeOptions.value
  }
  return []
})

const tagList = ref([
  {
    label: 'Componentes de entrada',
    options: inputComponents
  },
  {
    label: 'Componentes de seleção',
    options: selectComponents
  }
])

const emit = defineEmits(['tag-change'])

function addReg(): void {
  if (!props.activeData.regList) {
    props.activeData.regList = []
  }
  props.activeData.regList.push({
    pattern: '',
    message: ''
  })
}
function addSelectItem(): void {
  if (!props.activeData.options) {
    props.activeData.options = []
  }
  props.activeData.options.push({
    label: '',
    value: ''
  })
}

function addTreeItem(): void {
  ++proxy.idGlobal
  dialogVisible.value = true
  currentNode.value = props.activeData.options
}

function renderContent(h: any, { node, data, store }: any): any {
  return h('div', {
    class: "custom-tree-node"
  }, [
    h('span', node.label),
    h('span', {
      class: "node-operation"
    }, [
      h(resolveComponent('el-link'), {
        type: "primary",
        icon: "Plus",
        underline: false,
        onClick: () => {
          append(data)
        }
      }),
      h(resolveComponent('el-link'), {
        type: "danger",
        icon: "Delete",
        underline: false,
        style: "margin-left: 5px;",
        onClick: () => {
          remove(node, data)
        }
      })
    ])
  ])
}
function append(data: any): void {
  if (!data.children) {
    data.children = []
  }
  dialogVisible.value = true
  currentNode.value = data.children
}
function remove(node: any, data: any): void {
  const { parent } = node
  const children = parent.data.children || parent.data
  const index = children.findIndex((d: any) => d.id === data.id)
  children.splice(index, 1)
}
function addNode(data: any): void {
  if (currentNode.value) {
    currentNode.value.push(data)
  }
}

function setOptionValue(item: { value: any }, val: string): void {
  item.value = isNumberStr(val) ? +val : val
}
function setDefaultValue(val: any): string {
  if (Array.isArray(val)) {
    return val.join(',')
  }
  if (['string', 'number'].indexOf(typeof val) > -1) {
    return String(val)
  }
  if (typeof val === 'boolean') {
    return `${val}`
  }
  return String(val)
}

function onDefaultValueInput(str: string): void {
  if (Array.isArray(props.activeData.defaultValue)) {
    // array
    props.activeData.defaultValue = str.split(',').map(val => (isNumberStr(val) ? +val : val))
  } else if (['true', 'false'].indexOf(str) > -1) {
    // distribui
    props.activeData.defaultValue = JSON.parse(str)
  } else {
    // Texto e Número
    props.activeData.defaultValue = isNumberStr(str) ? +str : str
  }
}

function onSwitchValueInput(val: string, name: string): void {
  if (['true', 'false'].indexOf(val) > -1) {
    props.activeData[name] = JSON.parse(val)
  } else {
    props.activeData[name] = isNumberStr(val) ? +val : val
  }
}

function setTimeValue(val: string, type?: string): void {
  const valueFormat = type === 'week' ? dateTimeFormat.date : val
  props.activeData.defaultValue = null
  props.activeData['value-format'] = valueFormat
  props.activeData.format = val
}

function spanChange(val: number): void {
  props.formConf.span = val
}

function multipleChange(val: boolean): void {
  props.activeData.defaultValue = val ? [] : ''
}

function dateTypeChange(val: string): void {
  setTimeValue(dateTimeFormat[val], val)
}

function rangeChange(val: boolean): void {
  props.activeData.defaultValue = val ? [props.activeData.min, props.activeData.max] : props.activeData.min
}

function rateTextChange(val: boolean): void {
  if (val) props.activeData['show-score'] = false
}

function rateScoreChange(val: boolean): void {
  if (val) props.activeData['show-text'] = false
}

function colorFormatChange(val: string): void {
  props.activeData.defaultValue = null
  props.activeData['show-alpha'] = val.indexOf('a') > -1
  props.activeData.renderKey = +new Date() // Atualizar renderKey,renderiza novamente O componente
}

function openIconsDialog(model: string): void {
  iconsVisible.value = true
  currentIconModel.value = model
}

function setIcon(val: string): void {
  if (currentIconModel.value) {
    props.activeData[currentIconModel.value] = val
  }
}

function tagChange(tagIcon: string): void {
  let target: Record<string, any> | undefined
  target = inputComponents.find(item => item.tagIcon === tagIcon)
  if (!target) {
    target = selectComponents.find(item => item.tagIcon === tagIcon)
  }
  if (target) {
    emit('tag-change', target)
  }
}
</script>

<style lang="scss" scoped>
.right-board {
  width: 350px;
  position: absolute;
  right: 0;
  top: 0;
  padding-top: 3px;
  background-color: var(--el-bg-color);
  border-left: 1px solid var(--el-border-color-extra-light);
  transition: background-color 0.3s ease, border-color 0.3s ease;

  &:deep() {
    .el-tabs__header {
      margin: 0;
    }

    .el-input-group__append .el-button {
      display: inline-flex;
    }
  }

  .field-box {
    position: relative;
    height: calc(100vh - 50px - 40px - 42px);
    box-sizing: border-box;
    overflow: hidden;
  }

  .el-scrollbar {
    height: 100%;

    &:deep() {
      .el-scrollbar__view {
        padding: 30px 20px;
      }
    }
  }
}

.reg-item {
  padding: 12px 6px;
  background: var(--el-fill-color-light);
  position: relative;
  border-radius: 8px;
  margin-bottom: 10px;
  border: 1px solid var(--el-border-color-extra-light);
  transition: all 0.3s ease;

  &:hover {
    border-color: var(--el-color-primary-light-5);
    box-shadow: 0 2px 8px rgba(var(--el-color-primary-rgb), 0.08);
  }

  .close-btn {
    position: absolute;
    right: -6px;
    top: -6px;
    display: flex;
    align-items: center;
    justify-content: center;
    width: 18px;
    height: 18px;
    line-height: 18px;
    background: var(--el-color-danger);
    border-radius: 50%;
    color: #fff;
    z-index: 1;
    cursor: pointer;
    font-size: 12px;
    transition: all 0.25s cubic-bezier(0.34, 1.56, 0.64, 1);

    &:hover {
      transform: scale(1.2) rotate(90deg);
      background: var(--el-color-danger-light-3);
    }
  }
}

.select-item {
  display: flex;
  border: 1px dashed var(--el-border-color);
  box-sizing: border-box;
  border-radius: 6px;
  padding: 4px;
  align-items: center;
  background: var(--el-fill-color-light);
  transition: all 0.25s ease;
  animation: fadeInUp 0.3s ease both;

  &:hover {
    border-color: var(--el-color-primary-light-5);
    box-shadow: 0 2px 8px rgba(var(--el-color-primary-rgb), 0.08);
  }

  & .close-btn {
    cursor: pointer;
    color: var(--el-color-danger);
    transition: all 0.2s ease;

    &:hover {
      transform: scale(1.2);
    }
  }

  & .el-input + .el-input {
    margin-left: 4px;
  }
}

.select-item + .select-item {
  margin-top: 6px;
}

.select-item.sortable-chosen {
  border: 1px dashed var(--el-color-primary);
  background: var(--el-color-primary-light-9);
}

.select-line-icon {
  line-height: 32px;
  font-size: 22px;
  padding: 0 4px;
  color: var(--el-text-color-secondary);
  transition: color 0.2s ease;

  &:hover {
    color: var(--el-color-primary);
  }
}

.option-drag {
  cursor: move;
}

.time-range {
  .el-date-editor {
    width: 227px;
  }

  :deep() {
    .el-icon-time {
      display: none;
    }
  }
}

.document-link {
  position: absolute;
  display: flex;
  width: 26px;
  height: 26px;
  top: 0;
  left: 0;
  cursor: pointer;
  background: var(--el-color-primary);
  z-index: 1;
  border-radius: 0 0 6px 0;
  justify-content: center;
  align-items: center;
  color: #fff;
  font-size: 18px;
  transition: all 0.3s ease;

  &:hover {
    background: var(--el-color-primary-light-3);
    transform: scale(1.1);
    transform-origin: top left;
  }
}

.node-label {
  font-size: 14px;
  color: var(--el-text-color-primary);
  transition: color 0.3s ease;
}

.node-icon {
  color: var(--el-text-color-secondary);
  transition: color 0.3s ease;
}

.custom-tree-node {
  flex: 1;
  display: flex;
  align-items: center;
  justify-content: space-between;
  font-size: 14px;
  padding-right: 8px;
  color: var(--el-text-color-primary);
}

@keyframes fadeInUp {
  from {
    opacity: 0;
    transform: translate3d(0, 8px, 0);
  }
  to {
    opacity: 1;
    transform: translate3d(0, 0, 0);
  }
}
</style>
