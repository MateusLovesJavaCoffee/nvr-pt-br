<template>
  <div class="app-container">
    <div class="search-box">
      <el-form :model="queryParams" ref="queryRef" :inline="true" v-show="showSearch" label-width="108px" class="query-form">
      <el-form-item label="Nome do dispositivo" prop="deviceName">
        <el-input
            v-model="queryParams.deviceName"
            placeholder="Digite o nome do dispositivo"
            clearable
            @keyup.enter="handleQuery"
            prefix-icon="VideoCamera"
        />
      </el-form-item>
      <el-form-item label="Endereço IP" prop="ipAddress">
        <el-input
            v-model="queryParams.ipAddress"
            placeholder="Digite o endereço IP"
            clearable
            @keyup.enter="handleQuery"
            prefix-icon="MapLocation"
        />
      </el-form-item>
      <el-form-item label="Tipo de conexão" prop="type">
        <el-select v-model="queryParams.type" placeholder="Selecione o tipo de conexão do stream ao vivo" clearable style="width: 240px;">
          <el-option
              v-for="dict in qs_live_stream_type"
              :key="dict.value"
              :label="dict.label"
              :value="dict.value"
          />
        </el-select>
      </el-form-item>
      <el-form-item label="Status" prop="status">
        <el-select v-model="queryParams.status" placeholder="Selecione o status" clearable style="width: 240px;">
          <el-option
              v-for="dict in qs_status"
              :key="dict.value"
              :label="dict.label"
              :value="dict.value"
          />
        </el-select>
      </el-form-item>
      <el-form-item label="Status do dispositivo" prop="deviceStatus">
        <el-select v-model="queryParams.deviceStatus" placeholder="Selecione o status do dispositivo" clearable style="width: 240px;">
          <el-option
              v-for="dict in qs_device_status"
              :key="dict.value"
              :label="dict.label"
              :value="dict.value"
          />
        </el-select>
      </el-form-item>
      <el-form-item class="form-actions">
        <div class="button-group">
          <el-button type="primary" icon="Search" @click="handleQuery" class="search-btn">Buscar</el-button>
          <el-button icon="Refresh" @click="resetQuery" class="reset-btn">Redefinir</el-button>
        </div>
      </el-form-item>
    </el-form>

    <el-row :gutter="10" class="mb8 toolbar-row action-buttons">
      <el-col :span="1.5">
        <el-button
            type="primary"
            plain
            icon="Plus"
            @click="handleAdd"
            class="action-btn add-btn"
        >Novo
        </el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button
            type="success"
            plain
            icon="Edit"
            :disabled="single"
            @click="handleUpdate"
            class="action-btn edit-btn"
        >Editar
        </el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button
            type="danger"
            plain
            icon="Delete"
            :disabled="multiple"
            @click="handleDelete"
            class="action-btn delete-btn"
        >Excluir
        </el-button>
      </el-col>
      <right-toolbar v-model:showSearch="showSearch" v-model:viewMode="viewMode" :showViewSwitch="true" @queryTable="getList"></right-toolbar>
    </el-row>
    </div>

    <div v-if="viewMode === 'list'" class="table-wrapper">
      <el-table
        v-loading="loading"
        :data="deviceList"
        @selection-change="handleSelectionChange"
        class="custom-table"
        highlight-current-row
      >
        <el-table-column type="selection" width="55" align="center" fixed/>
        <el-table-column label="Código" align="center" prop="id" width="70">
          <template #default="scope">
            <span class="id-badge">{{ scope.row.id }}</span>
          </template>
        </el-table-column>
        <el-table-column label="Nome do dispositivo" align="center" prop="deviceName" fixed show-overflow-tooltip />
      <el-table-column label="Endereço IP" align="center" prop="ipAddress" show-overflow-tooltip />
      <el-table-column label="Tipo de conexão" align="center" prop="type" width="132">
        <template #default="scope">
          <dict-tag :options="qs_live_stream_type" :value="scope.row.type"/>
        </template>
      </el-table-column>
      <el-table-column label="Endereço do stream ao vivo" align="center" prop="liveAddress" min-width="180">
        <template #default="scope">
          <div v-if="scope.row.liveAddress">
            <span>{{ scope.row.liveAddress }}</span>
            <el-button link type="primary" @click="handleCopy(scope.row.liveAddress)">Copiar</el-button>
          </div>
        </template>
      </el-table-column>
      <el-table-column label="Nº do canal" align="center" width="150">
        <template #default="scope">
          <div v-if="scope.row.channel !== '' && scope.row.channel !== null">
            {{scope.row.channel}}
          </div>
          <div v-else>
            {{scope.row.gbChannelId}}
          </div>
        </template>
      </el-table-column>
      <el-table-column label="Snapshot" align="center" prop="snap" width="150">
        <template #default="scope">
          <image-preview v-if="scope.row.snap" :src="scope.row.snap" :width="100" :height="50"/>
        </template>
      </el-table-column>
      <el-table-column label="Status" align="center" prop="status" width="100">
        <template #default="scope">
          <el-switch
              v-model="scope.row.status"
              active-value="ENABLE"
              inactive-value="DEACTIVATE"
              @change="handleStatusChange(scope.row)"
          ></el-switch>
        </template>
      </el-table-column>
      <el-table-column label="Status do dispositivo" align="center" prop="deviceStatus" width="175">
        <template #default="scope">
          <dict-tag :options="qs_device_status" :value="scope.row.deviceStatus"/>
        </template>
      </el-table-column>
      <el-table-column label="Observação" align="center" prop="remark" width="180" show-overflow-tooltip />
      <el-table-column label="Ações" align="center" class-name="small-padding fixed-width" width="350" fixed="right">
        <template #default="scope">
          <div class="table-actions">
            <el-tooltip content="Reproduzir" v-if="scope.row.deviceStatus === 'ON'">
              <el-button
                type="primary"
                text
                bg
                size="small"
                icon="VideoPlay"
                @click="handlePlay(scope.row)"
                :loading="scope.row.loading"
              />
            </el-tooltip>
            <el-tooltip content="Parar" v-if="scope.row.streamStatus === '1' && scope.row.type !== '13'">
              <el-button
                type="danger"
                text
                bg
                size="small"
                icon="SwitchButton"
                @click="handleStopPlay(scope.row)"
              />
            </el-tooltip>
            <el-tooltip content="Endereço de conexão" v-if="scope.row.type === '13'">
              <el-button
                type="primary"
                text
                bg
                size="small"
                icon="Position"
                @click="handleAccessAddress(scope.row)"
              />
            </el-tooltip>
            <el-tooltip content="Gravação em nuvem">
              <el-button
                type="primary"
                text
                bg
                size="small"
                icon="VideoCamera"
                @click="handleCloudRecord(scope.row)"
              />
            </el-tooltip>
            <el-tooltip content="Gravação no dispositivo" v-if="!['1', '2', '3', '4', '6', '13'].includes(scope.row.type)">
              <el-button
                type="primary"
                text
                bg
                size="small"
                icon="Monitor"
                @click="handleDeviceRecord(scope.row)"
              />
            </el-tooltip>
            
            <!-- atualiza o status e os canais do dispositivo (GB28181） -->
            <el-tooltip content="Atualizar" v-if="scope.row.type === '12'">
              <el-button
                type="success"
                text
                bg
                size="small"
                icon="Refresh"
                :loading="scope.row.refreshing"
                @click="handleRefreshDevice(scope.row)"
              />
            </el-tooltip>
            
            <!-- menu suspenso de mais ações -->
            <el-dropdown @command="(command) => handleMoreAction(command, scope.row)" trigger="click" style="margin-left: 12px;">
              <el-button
                type="primary"
                text
                bg
                size="small"
                icon="More"
              >
                Mais<el-icon class="el-icon--right"><arrow-down /></el-icon>
              </el-button>
              <template #dropdown>
                <el-dropdown-menu class="device-dropdown-menu">
                  <el-dropdown-item command="edit" icon="Edit">Editar</el-dropdown-item>
                  <el-dropdown-item command="viewSnapshots" icon="Picture">Ver snapshots</el-dropdown-item>
                  <el-dropdown-item command="delete" icon="Delete" class="is-danger">Excluir</el-dropdown-item>
                  <!-- Assinatura de catálogo/cancela a assinatura (GB28181） -->
                  <el-dropdown-item v-if="scope.row.type === '12' && scope.row.subscribeCatalogStatus !== 1" :disabled="scope.row.deviceStatus !== 'ON'" command="subscribeCatalog" icon="Connection">Assinatura de catálogo</el-dropdown-item>
                  <el-dropdown-item v-if="scope.row.type === '12' && scope.row.subscribeCatalogStatus === 1" :disabled="scope.row.deviceStatus !== 'ON'" command="unsubscribeCatalog" icon="SwitchButton">Cancelar assinatura de catálogo</el-dropdown-item>
                  <!-- sincronização de hora (Hikvision/Dahua/Hikvision ISUP/ONVIF） -->
                  <el-dropdown-item v-if="scope.row.type === '5' || scope.row.type === '7' || scope.row.type === '8' || scope.row.type === '9'" :disabled="scope.row.deviceStatus !== 'ON'" command="timeSync" icon="Clock" class="time-sync-item">Sincronizar hora</el-dropdown-item>
                  <!-- informações do dispositivo (Dahua/Hikvision/Hikvision ISUP/GB28181/ONVIF） -->
                  <el-dropdown-item v-if="scope.row.type === '5' || scope.row.type === '7' || scope.row.type === '8' || scope.row.type === '9' || scope.row.type === '12' || scope.row.type === '14'" :disabled="scope.row.deviceStatus !== 'ON'" command="deviceInfo" icon="InfoFilled" class="time-sync-item">Informações do dispositivo</el-dropdown-item>
                  <!-- snapshot do dispositivo (Hikvision/Hikvision ISUP/Dahua/ONVIF） -->
                  <el-dropdown-item v-if="scope.row.type === '5' || scope.row.type === '7' || scope.row.type === '8' || scope.row.type === '9'" :disabled="scope.row.deviceStatus !== 'ON'" command="capture" icon="Camera">Snapshot</el-dropdown-item>
                  <!-- Dispositivo Reiniciar （ Hikvision/Dahua/Hikvision ISUP/GB28181/JT1078/ONVIF） -->
                  <el-dropdown-item v-if="scope.row.type === '5' || scope.row.type === '7' || scope.row.type === '8' || scope.row.type === '9' || scope.row.type === '12' || scope.row.type === '14'" :disabled="scope.row.deviceStatus !== 'ON'" command="reboot" icon="Refresh" class="is-danger">Reiniciar</el-dropdown-item>
                  <!-- GB28181 Controle de gravação -->
                  <el-dropdown-item v-if="scope.row.type === '12'" :disabled="scope.row.deviceStatus !== 'ON'" command="recordControl" icon="VideoCamera">Controle de gravação</el-dropdown-item>
                  <!-- consulta da configuração do dispositivo -->
                  <el-dropdown-item v-if="scope.row.type === '12'" :disabled="scope.row.deviceStatus !== 'ON'" command="deviceConfig" icon="Setting">Configuração do dispositivo</el-dropdown-item>
                  <!-- Baixar gravação -->
                  <el-dropdown-item v-if="scope.row.type === '7' || scope.row.type === '8' || scope.row.type === '9'" :disabled="scope.row.deviceStatus !== 'ON'" command="downloadRecord" icon="Download">Baixar gravação</el-dropdown-item>
                </el-dropdown-menu>
              </template>
            </el-dropdown>
          </div>
        </template>
      </el-table-column>
      </el-table>
    </div>

    <!-- Cartões -->
    <div v-else class="card-view" v-loading="loading">
      <div v-if="deviceList.length > 0" class="card-grid">
        <div class="device-card" :class="{ 'is-selected': item.checked, 'is-online': item.deviceStatus === 'ON' }" v-for="item in deviceList" :key="item.id">
            <!-- área de mídia -->
            <div class="card-media">
              <div class="media-inner">
                <image-preview v-if="item.snap" :src="item.snap" :width="'100%'" :height="'100%'" />
                <div v-else class="snapshot-placeholder">
                  <el-icon><Picture /></el-icon>
                  <span>Nenhum snapshot</span>
                </div>
              </div>
              
              <!-- esquerda acima ângulo Caixa de seleção -->
              <el-checkbox v-model="item.checked" @change="handleCardSelection" class="card-checkbox" />
              
              <!-- barra de informações em vidro no rodapé -->
              <div class="media-glass-bar">
                <h3 class="bar-device-name" :title="item.deviceName">{{ item.deviceName }}</h3>
                <div class="status-indicator" :class="item.deviceStatus === 'ON' ? 'online' : 'offline'">
                  <span class="status-dot" :class="item.deviceStatus === 'ON' ? 'pulse' : 'breathe'"></span>
                  <span class="status-text">{{ item.deviceStatus === 'ON' ? 'Online' : 'Offline' }}</span>
                </div>
              </div>
            </div>

            <!-- área de informações -->
            <div class="card-info">
              <div class="info-tags">
                <span class="info-tag">
                  <span class="tag-label">ID</span>
                  <span class="tag-val">{{ item.id }}</span>
                </span>
                <span class="info-tag">
                  <span class="tag-label">IP</span>
                  <span class="tag-val">{{ item.ipAddress || '-' }}</span>
                </span>
                <dict-tag :options="qs_live_stream_type" :value="item.type" size="small" class="type-tag" />
              </div>

              <div class="info-channel">
                <span class="channel-label">Canal</span>
                <span class="channel-val">{{ item.channel !== '' && item.channel !== null ? item.channel : item.gbChannelId || '-' }}</span>
              </div>

              <div class="info-footer">
                <el-switch
                  v-model="item.status"
                  active-value="ENABLE"
                  inactive-value="DEACTIVATE"
                  @change="handleStatusChange(item)"
                  size="small"
                />
                <span class="remark" v-if="item.remark" :title="item.remark">{{ item.remark }}</span>
              </div>
            </div>

            <!-- coluna de ações -->
            <div class="card-toolbar">
              <el-button
                type="primary"
                size="small"
                icon="VideoPlay"
                @click="handlePlay(item)"
                :loading="item.loading"
                :disabled="item.deviceStatus !== 'ON'"
                class="btn-play"
              >
                Reproduzir
              </el-button>
              <div class="toolbar-actions">
                <el-tooltip content="Parar" v-if="item.streamStatus === '1' && item.type !== '13'">
                  <el-button
                    type="danger"
                    text
                    bg
                    size="small"
                    icon="SwitchButton"
                    @click="handleStopPlay(item)"
                  />
                </el-tooltip>
                <el-tooltip content="Endereço de conexão" v-if="item.type === '13'">
                  <el-button
                    type="success"
                    text
                    bg
                    size="small"
                    icon="Position"
                    @click="handleAccessAddress(item)"
                  />
                </el-tooltip>
                <el-tooltip content="Gravação em nuvem">
                  <el-button
                    type="primary"
                    text
                    bg
                    size="small"
                    icon="VideoCamera"
                    @click="handleCloudRecord(item)"
                  />
                </el-tooltip>
                <el-tooltip content="Gravação no dispositivo" v-if="!['1', '2', '3', '4', '6', '13'].includes(item.type)">
                  <el-button
                    type="primary"
                    text
                    bg
                    size="small"
                    icon="Monitor"
                    @click="handleDeviceRecord(item)"
                  />
                </el-tooltip>
                
                <!-- atualiza o status e os canais do dispositivo (GB28181） -->
                <el-tooltip content="Atualizar" v-if="item.type === '12'">
                  <el-button
                    type="success"
                    text
                    bg
                    size="small"
                    icon="Refresh"
                    :loading="item.refreshing"
                    @click="handleRefreshDevice(item)"
                  />
                </el-tooltip>
                
                <!-- menu suspenso de mais ações -->
                <el-dropdown @command="(command) => handleMoreAction(command, item)" trigger="click" style="margin-left: 12px;">
                  <el-button
                    type="primary"
                    text
                    bg
                    size="small"
                    icon="More"
                  />
                  <template #dropdown>
                    <el-dropdown-menu class="device-dropdown-menu">
                      <el-dropdown-item command="edit" icon="Edit">Editar</el-dropdown-item>
                      <el-dropdown-item command="viewSnapshots" icon="Picture">Ver snapshots</el-dropdown-item>
                      <el-dropdown-item command="delete" icon="Delete" class="is-danger">Excluir</el-dropdown-item>
                      <!-- Assinatura de catálogo/cancela a assinatura (GB28181） -->
                      <el-dropdown-item v-if="item.type === '12' && item.subscribeCatalogStatus !== 1" :disabled="item.deviceStatus !== 'ON'" command="subscribeCatalog" icon="Connection">Assinatura de catálogo</el-dropdown-item>
                      <el-dropdown-item v-if="item.type === '12' && item.subscribeCatalogStatus === 1" :disabled="item.deviceStatus !== 'ON'" command="unsubscribeCatalog" icon="SwitchButton">Cancelar assinatura de catálogo</el-dropdown-item>
                      <!-- sincronização de hora (Hikvision/Dahua/Hikvision ISUP/ONVIF） -->
                      <el-dropdown-item v-if="item.type === '5' || item.type === '7' || item.type === '8' || item.type === '9'" :disabled="item.deviceStatus !== 'ON'" command="timeSync" icon="Clock" class="time-sync-item">Sincronizar hora</el-dropdown-item>
                      <!-- informações do dispositivo (Dahua/Hikvision/Hikvision ISUP/GB28181/ONVIF） -->
                      <el-dropdown-item v-if="item.type === '5' || item.type === '7' || item.type === '8' || item.type === '9' || item.type === '12' || item.type === '14'" :disabled="item.deviceStatus !== 'ON'" command="deviceInfo" icon="InfoFilled" class="time-sync-item">Informações do dispositivo</el-dropdown-item>
                      <!-- snapshot do dispositivo (Hikvision/Hikvision ISUP/Dahua/ONVIF） -->
                      <el-dropdown-item v-if="item.type === '5' || item.type === '7' || item.type === '8' || item.type === '9'" :disabled="item.deviceStatus !== 'ON'" command="capture" icon="Camera">Snapshot</el-dropdown-item>
                      <!-- Dispositivo Reiniciar （ Hikvision/Dahua/Hikvision ISUP/GB28181/JT1078/ONVIF） -->
                  <el-dropdown-item v-if="item.type === '5' || item.type === '7' || item.type === '8' || item.type === '9' || item.type === '12' || item.type === '14'" :disabled="item.deviceStatus !== 'ON'" command="reboot" icon="Refresh" class="is-danger">Reiniciar</el-dropdown-item>
                      <!-- GB28181 Controle de gravação -->
                  <el-dropdown-item v-if="item.type === '12'" :disabled="item.deviceStatus !== 'ON'" command="recordControl" icon="VideoCamera">Controle de gravação</el-dropdown-item>
                  <!-- consulta da configuração do dispositivo -->
                  <el-dropdown-item v-if="item.type === '12'" :disabled="item.deviceStatus !== 'ON'" command="deviceConfig" icon="Setting">Configuração do dispositivo</el-dropdown-item>
                  <!-- Baixar gravação -->
                      <el-dropdown-item v-if="item.type === '7' || item.type === '8' || item.type === '9'" :disabled="item.deviceStatus !== 'ON'" command="downloadRecord" icon="Download">Baixar gravação</el-dropdown-item>
                    </el-dropdown-menu>
                  </template>
                </el-dropdown>
              </div>
            </div>
          </div>
      </div>
      <el-empty v-else description="Nenhum dispositivo" />
    </div>

    <pagination
        v-show="total>0"
        :total="total"
        v-model:page="queryParams.pageNum"
        v-model:limit="queryParams.pageSize"
        @pagination="getList"
    />

    <!-- Adicionar ou Editar dispositivo diálogo -->
    <el-dialog :title="title" v-model="open" width="800px" append-to-body draggable destroy-on-close class="glass-dialog device-dialog">
      <el-form ref="deviceRef" :model="form" :rules="rules" label-width="136px">
        <!-- verifica centro Informações （ início final Exibir ） -->
        <div class="core-info">
          <el-row :gutter="16">
            <el-col :span="12">
              <el-form-item label="Tipo de conexão" prop="type">
                <el-select v-model="form.type" placeholder="Selecione o tipo de conexão" @change="liveStreamChange" filterable style="width: 100%;">
                  <el-option
                    v-for="dict in qs_live_stream_type"
                    :key="dict.value"
                    :label="dict.label"
                    :value="dict.value"
                  ></el-option>
                </el-select>
              </el-form-item>
            </el-col>
            <el-col :span="12">
              <el-form-item label="Nome do dispositivo" prop="deviceName">
                <el-input v-model="form.deviceName" placeholder="Digite o nome do dispositivo" :maxlength="100" show-word-limit/>
              </el-form-item>
            </el-col>
          </el-row>

          <!-- dinâmico conecta conecta configuração -->
          <!-- genérico Endereço do stream -->
          <el-form-item label="Endereço do stream"
                      prop="liveAddress"
                      v-if="form.type === '1' || form.type === '2' || form.type === '3' || form.type === '4'"
          >
            <el-input v-model="form.liveAddress" placeholder="Digite o endereço do stream" :maxlength="1024" show-word-limit/>
          </el-form-item>
          
          <!-- Arquivo de vídeo -->
          <el-form-item label="Arquivo de vídeo" prop="liveAddress"
                        v-if="form.type === '6'"
          >
            <file-upload
                v-model="form.liveAddress"
                :fileType="['mp4']"
                :limit="1"
                :fileSize="1204"
            />
          </el-form-item>

          <!-- IP Configuração do dispositivo （ Hikvision/Dahua/ONVIF） -->
          <template v-if="form.type === '5' || form.type === '7' || form.type === '8' || form.type === '9'">
            <el-row :gutter="16">
              <el-col :span="12">
                <!-- Hikvision ISUP -->
                <el-form-item label="ID do dispositivo" prop="deviceCode" v-if="form.type === '8'">
                  <el-select v-model="form.deviceCode" @change="haikangIsupDeviceCodeChange" placeholder="Selecione o dispositivo" filterable style="width: 100%;">
                    <el-option v-for="item in haiKangIsupDeviceList" :key="item.deviceId" :label="item.deviceId" :value="item.deviceId">
                      <div style="display: flex; justify-content: space-between;">
                        <span>{{ item.deviceId }}</span>
                        <span style="color: var(--el-text-color-secondary); font-size: 12px;">{{ item.ip }}</span>
                      </div>
                    </el-option>
                  </el-select>
                </el-form-item>
                <!-- Dahua -->
                <el-form-item label="ID do dispositivo" prop="deviceCode" v-if="form.type === '9' && form.onlineType === '2'">
                  <el-select v-model="form.deviceCode" @change="dahuaDeviceCodeChange" placeholder="Selecione o dispositivo" filterable style="width: 100%;">
                    <el-option v-for="item in dahuaDeviceList" :key="item.deviceId" :label="item.deviceId" :value="item.deviceId">
                      <div style="display: flex; justify-content: space-between;">
                        <span>{{ item.deviceId }}</span>
                        <span style="color: var(--el-text-color-secondary); font-size: 12px;">{{ item.ip }}</span>
                      </div>
                    </el-option>
                  </el-select>
                </el-form-item>
                <!-- Outros -->
                <el-form-item label="Endereço IP" prop="ipAddress" v-if="form.type === '5' || form.type === '7' || (form.type === '9' && form.onlineType === '1')">
                  <el-select v-if="form.type === '5'" v-model="form.ipAddress" @change="onvifDeviceCodeChange" placeholder="Selecione ou O valor IP do dispositivo" filterable allow-create style="width: 100%;">
                    <el-option v-for="item in onvifDeviceList" :key="item.ip" :label="item.ip" :value="item.ip" />
                  </el-select>
                  <el-input v-else v-model="form.ipAddress" placeholder="Digite o endereço IP" :maxlength="50" show-word-limit/>
                </el-form-item>
              </el-col>
              <el-col :span="12">
                <el-form-item label="Porta" prop="port" v-if="form.type === '7' || (form.type === '9' && form.onlineType === '1')">
                  <el-input v-model="form.port" placeholder="Digite a porta de serviço" :maxlength="10" show-word-limit/>
                </el-form-item>
                <el-form-item label="Porta RTSP" prop="rtspPort" v-if="form.type === '7' || form.type === '8' || form.type === '9'">
                  <el-input v-model="form.rtspPort" placeholder="Porta RTSP (padrão 554)" :maxlength="10" show-word-limit/>
                </el-form-item>
                <el-form-item label="Tipo de conexão" prop="onlineType" v-if="form.type === '9'">
                  <el-radio-group v-model="form.onlineType" @change="onlineTypeChange">
                    <el-radio v-for="dict in qs_online_type" :key="dict.value" :label="dict.value">{{ dict.label }}</el-radio>
                  </el-radio-group>
                </el-form-item>
              </el-col>
            </el-row>
            <el-row :gutter="16" v-if="form.type === '7' || form.type === '5' || form.type === '9'">
              <el-col :span="12">
                <el-form-item label="Usuário" prop="userName">
                  <el-input v-model="form.userName" placeholder="Digite o usuário" :maxlength="64" show-word-limit/>
                </el-form-item>
              </el-col>
              <el-col :span="12">
                <el-form-item label="Senha" prop="password">
                  <el-input v-model="form.password" placeholder="Digite a senha" :maxlength="128" show-word-limit type="password" show-password/>
                </el-form-item>
              </el-col>
            </el-row>
            <el-row :gutter="16" v-if="form.type === '7' || form.type === '8' || form.type === '9'">
              <el-col :span="12">
                <el-form-item label="Nº do canal" prop="channel">
                  <el-input v-model="form.channel" placeholder="Digite o nº do canal" @input="handleNumberInput" :maxlength="5" show-word-limit/>
                </el-form-item>
              </el-col>
              <el-col :span="12">
                <el-form-item label="Tipo de stream" prop="streamType">
                  <el-radio-group v-model="form.streamType">
                    <el-radio v-for="dict in qs_stream_type" :key="dict.value" :label="dict.value">{{ dict.label }}</el-radio>
                  </el-radio-group>
                </el-form-item>
              </el-col>
            </el-row>
            <!-- ONVIF especial tem -->
            <template v-if="form.type === '5'">
              <el-form-item label="Tipo de autenticação" prop="onvifAuth">
                <div style="display: flex; align-items: center; gap: 12px;">
                  <el-radio-group v-model="form.onvifAuth">
                    <el-radio v-for="dict in qs_onvif_auth" :key="dict.value" :label="dict.value">{{ dict.label }}</el-radio>
                  </el-radio-group>
                  <el-button type="primary" @click="onvifAuthLogin" size="small">Autenticação</el-button>
                </div>
              </el-form-item>
              <el-form-item label="Endereço do stream" prop="liveAddress">
                <el-select v-model="form.liveAddress" placeholder="Selecione o endereço do stream" filterable style="width: 100%;">
                  <el-option v-for="item in streamUris" :key="item" :label="item" :value="item" />
                </el-select>
              </el-form-item>
            </template>
          </template>

          <!-- GB28181 configuração -->
          <template v-if="form.type === '12'">
            <el-form-item label="Dispositivo GB28181" prop="gbDeviceId">
              <el-select v-model="form.gbDeviceId" placeholder="Selecione o dispositivo GB28181" @change="gbDeviceChange" filterable style="width: 100%;">
                <el-option v-for="item in gb28181DeviceList" :key="item.deviceId" :label="item.name" :value="item.deviceId">
                  <div style="display: flex; align-items: center; justify-content: space-between;">
                    <div style="display: flex; align-items: center; gap: 8px;">
                      <span :style="{width: '6px', height: '6px', borderRadius: '50%', backgroundColor: item.onLine ? 'var(--el-color-success)' : 'var(--el-text-color-secondary)', display: 'inline-block'}"></span>
                      <span style="font-weight: 500;">{{ item.name }}</span>
                    </div>
                    <span style="color: var(--el-text-color-secondary); font-size: 12px; font-family: 'Courier New', monospace;">{{ item.deviceId }}</span>
                  </div>
                </el-option>
              </el-select>
            </el-form-item>
            <el-form-item label="Canal GB28181" prop="gbChannelId">
              <el-select v-model="form.gbChannelId" placeholder="Selecione o canal GB28181" @change="gbChannelChange" filterable :disabled="!form.gbDeviceId" style="width: 100%;">
                <el-option v-for="item in gb28181ChannelList" :key="item.gbDeviceId || item.deviceId" :label="item.gbName || item.name" :value="item.gbDeviceId || item.deviceId">
                  <div style="display: flex; align-items: center; justify-content: space-between;">
                    <div style="display: flex; align-items: center; gap: 8px;">
                      <span :style="{width: '6px', height: '6px', borderRadius: '50%', backgroundColor: (item.gbStatus || item.status) === 'ON' ? 'var(--el-color-success)' : 'var(--el-text-color-secondary)', display: 'inline-block'}"></span>
                      <span style="font-weight: 500;">{{ item.gbName || item.name }}</span>
                    </div>
                    <span style="color: var(--el-text-color-secondary); font-size: 12px; font-family: 'Courier New', monospace;">{{ item.gbDeviceId || item.deviceId }}</span>
                  </div>
                </el-option>
              </el-select>
            </el-form-item>
            <el-form-item label="Modo de transporte" prop="streamMode">
              <el-radio-group v-model="form.streamMode">
                <el-radio label="UDP">UDP</el-radio>
                <el-radio label="TCP-PASSIVE">TCP Passivo</el-radio>
              </el-radio-group>
            </el-form-item>
          </template>

          <!-- JT1078 configuração -->
          <template v-if="form.type === '14'">
            <el-form-item label="JT1078 Dispositivo" prop="deviceCode">
              <el-select v-model="form.deviceCode" placeholder="Selecione JT1078 Dispositivo" @change="jt1078DeviceChange" filterable style="width: 100%;">
                <el-option v-for="item in jt1078DeviceList" :key="item.deviceId" :value="item.deviceId">
                  <div style="display: flex; align-items: center; justify-content: space-between;">
                    <div style="display: flex; align-items: center; gap: 8px;">
                      <span :style="{width: '6px', height: '6px', borderRadius: '50%', backgroundColor: item.online ? 'var(--el-color-success)' : 'var(--el-text-color-secondary)', display: 'inline-block'}"></span>
                      <span style="font-weight: 500;">{{ item.plateNo || item.deviceId }}</span>
                    </div>
                    <span style="color: var(--el-text-color-secondary); font-size: 12px; font-family: 'Courier New', monospace;">{{ item.mobileNo }}</span>
                  </div>
                </el-option>
              </el-select>
            </el-form-item>
            <el-row :gutter="16">
              <el-col :span="12">
                <el-form-item label="Nº do canal" prop="channel">
                  <el-input v-model="form.channel" placeholder="Digite o nº do canal" @input="handleNumberInput" :maxlength="5" show-word-limit/>
                </el-form-item>
              </el-col>
              <el-col :span="12">
                <el-form-item label="Modo de transporte" prop="streamMode">
                  <el-radio-group v-model="form.streamMode">
                    <el-radio label="UDP">UDP</el-radio>
                    <el-radio label="TCP-PASSIVE">TCP Passivo</el-radio>
                  </el-radio-group>
                </el-form-item>
              </el-col>
            </el-row>
            <el-row :gutter="16">
              <el-col :span="12">
                <el-form-item label="Placa" prop="jtPlateNo">
                  <el-input v-model="form.jtPlateNo" placeholder="Digite a placa" :maxlength="20" show-word-limit disabled/>
                </el-form-item>
              </el-col>
              <el-col :span="12">
                <el-form-item label="Cor da placa" prop="jtPlateColor">
                  <el-select v-model="form.jtPlateColor" placeholder="Selecione a cor da placa" disabled style="width: 100%;">
                    <el-option label="Azul" :value="1" />
                    <el-option label="Amarela" :value="2" />
                    <el-option label="Verde" :value="5" />
                  </el-select>
                </el-form-item>
              </el-col>
            </el-row>
          </template>
        </div>

        <!-- Expandir/recebe inicia Botão -->
        <div class="expand-toggle">
          <el-button text type="primary" @click="showAdvanced = !showAdvanced">
            <el-icon v-if="!showAdvanced"><ArrowDown /></el-icon>
            <el-icon v-else><ArrowUp /></el-icon>
            {{ showAdvanced ? 'Ocultar opções avançadas' : 'Exibir opções avançadas' }}
          </el-button>
        </div>

        <!-- Alta nível configuração （ pode Expandir ） -->
        <el-collapse-transition>
          <div v-show="showAdvanced" class="advanced-config">

            <!-- Configuração de recursos -->
            <div class="config-section">
              <div class="section-title">Configuração de recursos</div>
              <el-row :gutter="16">
                <el-col :span="8">
                  <el-form-item label="Áudio" prop="enableAudio">
                    <el-switch v-model="form.enableAudio" active-value="1" inactive-value="0" />
                  </el-form-item>
                </el-col>
                <el-col :span="8">
                  <el-form-item label="MP4 Gravar" prop="enableMp4">
                    <el-switch v-model="form.enableMp4" active-value="1" inactive-value="0" />
                  </el-form-item>
                </el-col>
                <el-col :span="8">
                  <el-form-item label="Sem espectadores" prop="enableDisableNoneReader">
                    <el-switch v-model="form.enableDisableNoneReader" active-value="1" inactive-value="0" />
                  </el-form-item>
                </el-col>
              </el-row>
              <el-form-item label="Protocolo de transporte" prop="protocol" v-if="form.type !== '12' && form.type !== '14'">
                <el-radio-group v-model="form.protocol">
                  <el-radio v-for="dict in qs_protocol" :key="dict.value" :label="dict.value">{{ dict.label }}</el-radio>
                </el-radio-group>
              </el-form-item>
            </div>

            <!-- Informações do dispositivo -->
            <div class="config-section">
              <div class="section-title">Informações do dispositivo</div>
              <el-row :gutter="16">
                <el-col :span="12">
                  <el-form-item label="Código GB28181" prop="gbCode" v-if="form.type !== '12'">
                    <el-input v-model="form.gbCode" placeholder="Digite o código GB28181" :maxlength="100" show-word-limit>
                      <template #append>
                        <el-button @click="handleChannelCode">Selecionar</el-button>
                      </template>
                    </el-input>
                  </el-form-item>
                </el-col>
                <el-col :span="12">
                  <el-form-item label="Fabricante" prop="manufacturer">
                    <el-input v-model="form.manufacturer" placeholder="Digite o fabricante" :maxlength="100" show-word-limit/>
                  </el-form-item>
                </el-col>
              </el-row>
              <el-row :gutter="16">
                <el-col :span="12">
                  <el-form-item label="Longitude" prop="longitude">
                    <el-input v-model="form.longitude" placeholder="Digite a longitude" :maxlength="20" show-word-limit>
                      <template #append>
                        <el-button @click="selectMapPositionFun">Selecionar</el-button>
                      </template>
                    </el-input>
                  </el-form-item>
                </el-col>
                <el-col :span="12">
                  <el-form-item label="Latitude" prop="latitude">
                    <el-input v-model="form.latitude" placeholder="Digite a latitude" :maxlength="20" show-word-limit>
                      <template #append>
                        <el-button @click="selectMapPositionFun">Selecionar</el-button>
                      </template>
                    </el-input>
                  </el-form-item>
                </el-col>
              </el-row>
              <el-row :gutter="16">
                <el-col :span="12">
                  <el-form-item label="Tipo de câmera" prop="ptzType">
                    <el-select v-model="form.ptzType" placeholder="Selecione o tipo de câmera" clearable style="width: 100%;">
                      <el-option label="Speed dome" :value="1"/>
                      <el-option label="Mini dome" :value="2"/>
                      <el-option label="Bullet fixa" :value="3"/>
                      <el-option label="Bullet motorizada" :value="4"/>
                      <el-option label="Panorâmica/Canal combinado" :value="6"/>
                    </el-select>
                  </el-form-item>
                </el-col>
                <el-col :span="12">
                  <el-form-item label="Status" prop="status">
                    <el-radio-group v-model="form.status">
                      <el-radio v-for="dict in qs_status" :key="dict.value" :label="dict.value">{{ dict.label }}</el-radio>
                    </el-radio-group>
                  </el-form-item>
                </el-col>
              </el-row>
              <el-form-item label="Local de instalação" prop="address">
                <el-input v-model="form.address" placeholder="Digite o local de instalação" type="textarea" :maxlength="200" show-word-limit :rows="2"/>
              </el-form-item>
              <el-form-item label="Observação" prop="remark">
                <el-input v-model="form.remark" type="textarea" placeholder="Digite uma observação" :maxlength="255" show-word-limit :rows="2"/>
              </el-form-item>
            </div>

            <!-- GB28181 Informações adicionais -->
            <div class="config-section">
              <div class="section-title">GB28181 Estendido</div>
              <el-row :gutter="16">
                <el-col :span="12">
                  <el-form-item label="Modelo" prop="gbModel">
                    <el-input v-model="form.gbModel" placeholder="Digite o modelo" :maxlength="50" show-word-limit/>
                  </el-form-item>
                </el-col>
                <el-col :span="12">
                  <el-form-item label="Responsável pelo dispositivo" prop="gbOwner">
                    <el-input v-model="form.gbOwner" placeholder="Digite o responsável pelo dispositivo" :maxlength="50" show-word-limit/>
                  </el-form-item>
                </el-col>
              </el-row>
              <el-row :gutter="16">
                <el-col :span="12">
                  <el-form-item label="Região" prop="gbBlock">
                    <el-input v-model="form.gbBlock" placeholder="Digite a região" :maxlength="50" show-word-limit/>
                  </el-form-item>
                </el-col>
                <el-col :span="12">
                  <el-form-item label="Forma de registro" prop="gbRegisterWay">
                    <el-select v-model="form.gbRegisterWay" placeholder="Selecione a forma de registro" clearable style="width: 100%;">
                      <el-option label="IP Forma" :value="1"/>
                      <el-option label="DNS dinâmico" :value="2"/>
                      <el-option label="Registro ativo" :value="3"/>
                    </el-select>
                  </el-form-item>
                </el-col>
              </el-row>
              <el-row :gutter="16">
                <el-col :span="12">
                  <el-form-item label="Tipo de uso" prop="gbUseType">
                    <el-select v-model="form.gbUseType" placeholder="Selecione o tipo de uso" clearable style="width: 100%;">
                      <el-option label="Ponto fixo" :value="1"/>
                      <el-option label="Ponto móvel" :value="2"/>
                      <el-option label="Ponto temporário" :value="3"/>
                    </el-select>
                  </el-form-item>
                </el-col>
              </el-row>
            </div>
          </div>
        </el-collapse-transition>
      </el-form>
      <template #footer>
        <div class="dialog-footer">
          <el-button type="primary" @click="submitForm">Confirmar</el-button>
          <el-button @click="cancel">Cancelar</el-button>
        </div>
      </template>
    </el-dialog>

    <el-dialog :title="`Reprodução de vídeo-${deviceRow.deviceName}`"
               v-model="easyPlayerOpen"
               width="840px"
               append-to-body
               draggable
               @close="getList"
               class="glass-dialog play-dialog"
    >
      <div style="width: 100%;height: 100%;display: flex;justify-content: center" v-if="easyPlayerOpen">
        <EasyPlayer
            ref="EasyPlayerRef"
            style="width: 800px;height: 400px;"
            width="100"
            height="100"
            :isPercentage="true"
            :quality="quality"
            :defaultQuality="defaultQuality"
            :isPtz="isPtz"
            :isQuality="isQuality"
            :hasAudio="deviceRow.enableAudio === '1'"
            :isMute="deviceRow.enableAudio === '1'"
            :isLive="isLive"
            :videoUrl="wsUrl"
            @ptz="handlePtz"/>
      </div>

      <el-tabs v-model="tabActiveName"
               type="card"
               :stretch="true"
               v-if="easyPlayerOpen"
               style="margin-top: 10px;">
        <el-tab-pane label="Ao vivo" name="media">
          <el-row :gutter="10">
            <el-col :span="3"><span style="width: 80px; line-height: 40px; text-align: right;">Endereço de reprodução: </span></el-col>
            <el-col :span="21">
              <el-input v-model="flvUrl" :disabled="true">
                <template #prepend>Endereço FLV</template>
                <template #append>
                  <el-button type="primary" :icon="DocumentCopy" @click="handleCopy(flvUrl)"/>
                </template>
              </el-input>
            </el-col>
          </el-row>

          <el-row :gutter="10" style="margin-top: 10px">
            <el-col :span="3"><span style="width: 80px; line-height: 40px; text-align: right;">iframe：</span></el-col>
            <el-col :span="21">
              <el-input v-model="sharedIframe" :disabled="true">
                <template #prepend>iframe：</template>
                <template #append>
                  <el-button type="primary" :icon="DocumentCopy" @click="handleCopy(sharedIframe)"/>
                </template>
              </el-input>
            </el-col>
          </el-row>

          <el-row :gutter="10" style="margin-top: 10px">
            <el-col :span="3"><span style="width: 80px; line-height: 40px; text-align: right;">Endereço do recurso: </span></el-col>
            <el-col :span="21">
              <el-input v-model="rtcUrl" :disabled="true">
                <template #prepend>
                  <StreamDropdown :stream-info="streamInfo"/>
                </template>
                <template #append>
                  <el-button type="primary" :icon="DocumentCopy" @click="handleCopy(wsUrl)"/>
                </template>
              </el-input>
            </el-col>
          </el-row>
        </el-tab-pane>
        <el-tab-pane label="Informações de codificação" name="codec">
          <MediaInfo v-if="tabActiveName === 'codec' && streamInfo" ref="mediaInfo" :app="streamInfo.app"
                     :stream="streamInfo.stream" :mediaServerId="streamInfo.mediaServerId"></MediaInfo>
        </el-tab-pane>
        <el-tab-pane label="Controle PTZ" name="control">
          <div v-if="!isPtz" style="text-align: center; padding: 40px; color: var(--el-text-color-secondary);">
            <el-icon style="font-size: 48px; margin-bottom: 16px;"><InfoFilled/></el-icon>
            <p>Este dispositivo não suporta controle PTZ</p>
          </div>
          <div v-else style="display: grid; grid-template-columns: 240px auto; height: 180px; overflow: auto" v-if="tabActiveName === 'control'">
            <!-- área de controle à esquerda -->
            <div style="display: grid; grid-template-columns: 100px auto;">
              <!-- Direção controle -->
              <div class="control-wrapper">
                <div class="control-btn control-top" @mousedown="ptzCamera('up')" @mouseup="ptzCamera('stop')">
                  <el-icon class="icon">
                    <CaretTop/>
                  </el-icon>
                  <div class="control-inner-btn control-inner"></div>
                </div>
                <div class="control-btn control-left" @mousedown="ptzCamera('left')" @mouseup="ptzCamera('stop')">
                  <el-icon class="icon">
                    <CaretLeft/>
                  </el-icon>
                  <div class="control-inner-btn control-inner"></div>
                </div>
                <div class="control-btn control-bottom" @mousedown="ptzCamera('down')" @mouseup="ptzCamera('stop')">
                  <el-icon class="icon">
                    <CaretBottom/>
                  </el-icon>
                  <div class="control-inner-btn control-inner"></div>
                </div>
                <div class="control-btn control-right" @mousedown="ptzCamera('right')" @mouseup="ptzCamera('stop')">
                  <el-icon class="icon">
                    <CaretRight/>
                  </el-icon>
                  <div class="control-inner-btn control-inner"></div>
                </div>
                <div class="control-round">
                  <div class="control-round-inner"><i class="fa fa-pause-circle"></i></div>
                </div>
                <!-- controle de velocidade -->
                <div class="contro-speed" style="position: absolute; left: 4px; top: 112px; width: 100px;">
                  <el-slider v-model="controSpeed" :min="1" :max="controSpeedMax"></el-slider>
                </div>
              </div>
              <!-- controle de zoom, foco e íris -->
              <div>
                <div class="ptz-btn-box">
                  <div @mousedown="ptzCamera('zoomin')" @mouseup="ptzCamera('stop')" title="Zoom+">
                    <el-icon class="control-zoom-btn" style="font-size: 24px;">
                      <ZoomIn/>
                    </el-icon>
                  </div>
                  <div @mousedown="ptzCamera('zoomout')" @mouseup="ptzCamera('stop')" title="Zoom-">
                    <el-icon class="control-zoom-btn" style="font-size: 24px;">
                      <ZoomOut/>
                    </el-icon>
                  </div>
                </div>
                <div class="ptz-btn-box">
                  <div @mousedown="ptzCamera('near')" @mouseup="ptzCamera('stop')" title="Foco+">
                    <i class="iconfont icon-bianjiao-fangda control-zoom-btn" style="font-size: 24px;"></i>
                  </div>
                  <div @mousedown="ptzCamera('far')" @mouseup="ptzCamera('stop')" title="Foco-">
                    <i class="iconfont icon-bianjiao-suoxiao control-zoom-btn" style="font-size: 24px;"></i>
                  </div>
                </div>
                <div class="ptz-btn-box">
                  <div @mousedown="ptzCamera('in')" @mouseup="ptzCamera('stop')" title="Íris+">
                    <i class="iconfont icon-guangquan control-zoom-btn" style="font-size: 24px;"></i>
                  </div>
                  <div @mousedown="ptzCamera('out')" @mouseup="ptzCamera('stop')" title="Íris-">
                    <i class="iconfont icon-guangquan- control-zoom-btn" style="font-size: 24px;"></i>
                  </div>
                </div>
              </div>
            </div>

            <!-- área de seleção de recursos à direita -->
            <div v-if="isPtz" class="ptz-function-panel">
              <el-tabs type="card" class="ptz-tabs">
                <!-- gerenciamento de presets -->
                <el-tab-pane v-if="isPresetSupported" label="Preset">
                  <div class="preset-panel">
                    <el-select v-model="selectedPresetIndex" placeholder="Selecionar preset" class="preset-select" clearable @change="handlePresetSelect">
                      <el-option v-for="preset in presetList" :key="preset.index" :label="preset.name || `Preset${preset.index}`" :value="preset.index" />
                    </el-select>
                    <div class="preset-buttons">
                      <el-button type="primary" size="small" @click="handleGotoPreset" :disabled="!selectedPresetIndex">
                        Chamar
                      </el-button>
                      <el-button type="success" size="small" @click="openSetPresetDialog">
                        Configurações
                      </el-button>
                      <el-button type="danger" size="small" @click="handleDeletePreset" :disabled="!selectedPresetIndex">
                        Excluir
                      </el-button>
                    </div>
                    <el-button type="primary" link @click="loadPresetList" class="refresh-btn">
                      <el-icon><Refresh /></el-icon>
                      Atualizar
                    </el-button>
                  </div>
                </el-tab-pane>
                
                <!-- controle de iluminação -->
                <el-tab-pane label="Iluminação">
                  <div class="control-panel">
                    <el-button type="success" @click="handleLightControl(true)" class="control-btn-on">
                      Ligar luz
                    </el-button>
                    <el-button type="danger" @click="handleLightControl(false)" class="control-btn-off">
                      Desligar luz
                    </el-button>
                  </div>
                </el-tab-pane>
                
                <!-- controle do limpador -->
                <el-tab-pane label="Limpador">
                  <div class="control-panel">
                    <el-button type="success" @click="handleWiperControl(true)" class="control-btn-on">
                      Ligar limpador
                    </el-button>
                    <el-button type="danger" @click="handleWiperControl(false)" class="control-btn-off">
                      Desligar limpador
                    </el-button>
                  </div>
                </el-tab-pane>
                
                <!-- Posição de vigília controle - apenas GB28181 -->
                <el-tab-pane v-if="isGb28181Device" label="Posição de vigília">
                  <div class="control-panel">
                    <el-form :model="homePositionForm" label-width="150px" style="margin-top: 20px;">
                      <el-form-item label="Nº do preset">
                        <el-input-number v-model="homePositionForm.presetId" :min="1" :max="255" style="width: 100%;" />
                      </el-form-item>
                      <el-form-item label="Tempo de permanência(s)">
                        <el-input-number v-model="homePositionForm.dwellTime" :min="0" style="width: 100%;" />
                      </el-form-item>
                    </el-form>
                    <div class="button-group" style="margin-top: 20px;">
                      <el-button type="primary" @click="handleQueryHomePosition" icon="Refresh">
                        Buscar
                      </el-button>
                      <el-button type="success" @click="handleSetHomePosition" icon="Check">
                        Configurações
                      </el-button>
                      <el-button type="warning" @click="handleHomePositionControl" icon="SwitchButton">
                        Chamar
                      </el-button>
                    </div>
                  </div>
                </el-tab-pane>
                
                <!-- Tour gerenciamento - apenas GB28181 -->
                <el-tab-pane v-if="isGb28181Device" label="Tour">
                  <div class="control-panel">
                    <el-form :model="cruiseTrackForm" label-width="150px" style="margin-top: 20px;">
                      <el-form-item label="Nº do tour">
                        <el-input-number v-model="cruiseTrackForm.trackId" :min="0" style="width: 100%;" />
                      </el-form-item>
                    </el-form>
                    <div class="button-group" style="margin-top: 20px;">
                      <el-button type="primary" @click="handleQueryCruiseTrackList" icon="Refresh">
                        Consultar lista
                      </el-button>
                      <el-button type="success" @click="handleQueryCruiseTrack" icon="Search">
                        Consultar detalhes
                      </el-button>
                      <el-button type="warning" @click="handleStartCruise" icon="VideoPlay">
                        Iniciar tour
                      </el-button>
                      <el-button type="danger" @click="handleStopCruise" icon="VideoPause">
                        Parar tour
                      </el-button>
                    </div>
                    <div v-if="cruiseTrackList.length > 0" style="margin-top: 20px;">
                      <div class="panel-section-title">Lista de tours:</div>
                      <el-table :data="cruiseTrackList" border size="small" style="width: 100%;">
                        <el-table-column prop="id" label="Código" width="100" show-overflow-tooltip />
                        <el-table-column prop="name" label="Nome" show-overflow-tooltip />
                      </el-table>
                    </div>
                  </div>
                </el-tab-pane>
                
                <!-- Controle PTZ preciso - apenas GB28181 -->
                <el-tab-pane v-if="isGb28181Device" label="Controle preciso">
                  <div class="control-panel">
                    <el-form :model="ptzPreciseForm" label-width="150px" style="margin-top: 20px;">
                      <el-form-item label="Posição horizontal(0-359)">
                        <el-input-number v-model="ptzPreciseForm.pan" :min="0" :max="359" style="width: 100%;" />
                      </el-form-item>
                      <el-form-item label="Posição vertical(0-359)">
                        <el-input-number v-model="ptzPreciseForm.tilt" :min="0" :max="359" style="width: 100%;" />
                      </el-form-item>
                      <el-form-item label="Zoom(0-15)">
                        <el-input-number v-model="ptzPreciseForm.zoom" :min="0" :max="15" style="width: 100%;" />
                      </el-form-item>
                    </el-form>
                    <div class="button-group" style="margin-top: 20px;">
                      <el-button type="primary" @click="handleQueryPTZPosition" icon="Refresh">
                        Consultar posição
                      </el-button>
                      <el-button type="success" @click="handlePtzPreciseControl" icon="Connection">
                        Controle de execução
                      </el-button>
                    </div>
                    <div v-if="ptzPosition.pan !== undefined" style="margin-top: 20px;">
                      <div class="panel-section-title">Atual PTZ Localização:</div>
                      <el-descriptions :column="3" border size="small">
                        <el-descriptions-item label="Posição horizontal">{{ ptzPosition.pan }}</el-descriptions-item>
                        <el-descriptions-item label="Posição vertical">{{ ptzPosition.tilt }}</el-descriptions-item>
                        <el-descriptions-item label="Zoom">{{ ptzPosition.zoom }}</el-descriptions-item>
                      </el-descriptions>
                    </div>
                  </div>
                </el-tab-pane>
              </el-tabs>
            </div>
            <!-- para em Não PTZ Dispositivo ， Exibir Aviso Informações -->
            <div v-else style="text-align: center; padding: 20px; color: var(--el-text-color-secondary);">
              <p>Este dispositivo não suporta controle PTZ nem recursos relacionados</p>
            </div>
          </div>
        </el-tab-pane>

        <!-- Snapshots -->
        <el-tab-pane label="Snapshots" name="snapshots">
          <div style="padding: 10px;">
            <!-- topo coluna de ações -->
            <div style="margin-bottom: 10px;">
              <el-button type="primary" :icon="Camera" @click="handleCaptureFromStream" :loading="captureLoading" :disabled="!shouldShowCaptureBtn">
                Snapshot
              </el-button>
              <el-button type="success" :icon="Refresh" @click="getDeviceSnapshotList" :loading="deviceSnapshotLoading">
                Atualizar
              </el-button>
            </div>

            <!-- Snapshot grade Lista -->
            <div v-loading="deviceSnapshotLoading">
              <div v-if="deviceSnapshotList.length > 0" style="display: grid; grid-template-columns: repeat(5, 1fr); gap: 12px;">
                <div
                  v-for="item in deviceSnapshotList"
                  :key="item.id"
                  style="position: relative; border-radius: 8px; overflow: hidden; box-shadow: 0 2px 8px rgba(0,0,0,0.1); aspect-ratio: 1/1;"
                >
                  <!-- imagem -->
                  <image-preview v-if="item.fileUrl" :src="item.fileUrl" :width="'100%'" :height="'100%'"/>
                  <!-- direita acima ângulo botões de ação -->
                  <div class="snapshot-actions" style="position: absolute; top: 8px; right: 8px; display: flex; gap: 4px;">
                    <el-tooltip content="Baixar">
                      <el-button
                        type="success"
                        text
                        bg
                        size="small"
                        :icon="Download"
                        @click.stop="handleDownloadDeviceSnapshot(item)"
                      />
                    </el-tooltip>
                    <el-tooltip content="Excluir">
                      <el-button
                        type="danger"
                        text
                        bg
                        size="small"
                        :icon="Delete"
                        @click.stop="handleDeleteDeviceSnapshot(item)"
                      />
                    </el-tooltip>
                  </div>
                </div>
              </div>
              <el-empty v-else description="Nenhum snapshot" />
            </div>

            <!-- paginação -->
            <pagination
              v-show="deviceSnapshotTotal > 0"
              :total="deviceSnapshotTotal"
              v-model:page="deviceSnapshotQuery.pageNum"
              v-model:limit="deviceSnapshotQuery.pageSize"
              @pagination="getDeviceSnapshotList"
            />
          </div>
        </el-tab-pane>
      </el-tabs>
    </el-dialog>
    
    <el-dialog :title="`Endereço de conexão-${deviceRow.deviceName}`" v-model="accessAddressOpen" width="600px" append-to-body
               draggable
               class="glass-dialog access-dialog">
      <el-form :model="streamPushAddressForm" label-width="150px">
        <el-form-item label="rtsp Endereço">
          <el-input v-model="streamPushAddressForm.rtsp" placeholder="Endereço RTSP" disabled>
            <template #append>
              <el-button type="primary" :icon="DocumentCopy" @click="handleCopy(streamPushAddressForm.rtsp)" />
            </template>
          </el-input>
        </el-form-item>
        <el-form-item label="rtmp Endereço" prop="rtmp">
          <el-input v-model="streamPushAddressForm.rtmp" placeholder="Endereço RTMP" disabled>
            <template #append>
              <el-button type="primary" :icon="DocumentCopy" @click="handleCopy(streamPushAddressForm.rtmp)" />
            </template>
          </el-input>
        </el-form-item>
      </el-form>
    </el-dialog>

    <!-- diálogo de definição de preset -->
    <el-dialog title="Salvar preset" v-model="presetDialogVisible" width="400px" append-to-body>
      <el-form ref="presetFormRef" :model="presetForm" :rules="presetRules" label-width="120px">
        <el-form-item label="Código" prop="index">
          <el-input-number v-model="presetForm.index" :min="1" :max="255" style="width: 100%;" />
        </el-form-item>
        <el-form-item label="Nome" prop="name">
          <el-input v-model="presetForm.name" placeholder="Digite o nome do preset" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="presetDialogVisible = false">Cancelar</el-button>
        <el-button type="primary" @click="handleSetPreset">Confirmar</el-button>
      </template>
    </el-dialog>

    <!-- Sincronizar hora do dispositivo diálogo -->
    <el-dialog title="Sincronizar hora do dispositivo" v-model="timeSyncDialogVisible" width="500px" append-to-body>
      <el-form label-width="150px">
        <el-form-item label="IP do dispositivo">
          <el-input v-model="timeSyncForm.deviceIp" disabled />
        </el-form-item>
        <el-form-item label="Hora do dispositivo">
          <el-input v-model="timeSyncForm.deviceTime" disabled placeholder="Clique para obter a hora" />
          <el-button type="primary" @click="handleGetTime" style="margin-left: 10px;">Obter hora</el-button>
        </el-form-item>
        <el-form-item label="Sincronizar hora">
          <el-date-picker
            v-model="timeSyncForm.syncTime"
            type="datetime"
            placeholder="Selecione a hora de sincronização"
            format="YYYY-MM-DD HH:mm:ss"
            value-format="YYYY-MM-DD HH:mm:ss"
            style="width: 100%;"
          />
          <el-button type="primary" @click="handleSetCurrentTime" style="margin-left: 10px;">Usar a hora atual</el-button>
        </el-form-item>
        <el-form-item label="Direção da sincronização" v-if="timeSyncForm.deviceType === '9'">
          <el-radio-group v-model="timeSyncForm.syncType">
            <el-radio :label="true">Do dispositivo para o servidor</el-radio>
            <el-radio :label="false">Do servidor para o dispositivo</el-radio>
          </el-radio-group>
        </el-form-item>
        <el-form-item v-if="timeSyncForm.deviceType === '7' || timeSyncForm.deviceType === '8'">
          <div style="color: #909399; font-size: 12px;">Dispositivos Hikvision só suportam sincronizar do servidor para o dispositivo</div>
        </el-form-item>
        <el-form-item v-if="timeSyncForm.deviceType === '5'">
          <div style="color: #909399; font-size: 12px;">Dispositivo ONVIF： se não Configurações Sincronizar hora ， vai usa Servidor Atual Horário</div>
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="timeSyncDialogVisible = false">Cancelar</el-button>
        <el-button type="primary" @click="handleTimeSync" :loading="timeSyncLoading">Sincronizar</el-button>
      </template>
    </el-dialog>

    <!-- diálogo de informações do dispositivo -->
    <el-dialog :title="(currentDeviceRow?.type === '7' || currentDeviceRow?.type === '8') ? 'Informações do dispositivo Hikvision' : 'Informações do dispositivo Dahua'" v-model="deviceInfoDialogVisible" width="850px" append-to-body class="glass-dialog device-info-dialog">
      <el-tabs v-model="deviceInfoTabActive" type="border-card" @tab-change="handleDeviceInfoTabChange">
        <!-- aba de informações do dispositivo -->
        <el-tab-pane label="Informações do dispositivo" name="deviceInfo">
          <div class="device-info-dashboard" v-loading="deviceInfoLoading">
            <div class="dashboard-header">
              <div class="dashboard-title">
                <el-icon class="dashboard-icon"><Cpu /></el-icon>
                <span>Informações básicas do dispositivo</span>
              </div>
              <div class="dashboard-badge" v-if="deviceInfo.serialNumber">
                <el-icon><CollectionTag /></el-icon>
                <span>{{ deviceInfo.serialNumber }}</span>
              </div>
            </div>
            <div class="info-cards-grid">
              <div class="info-card primary" style="animation-delay: 0.04s">
                <div class="info-card-glow"></div>
                <div class="info-card-icon"><el-icon><Medal /></el-icon></div>
                <div class="info-card-content">
                  <div class="info-card-label">Nº de série</div>
                  <div class="info-card-value">{{ deviceInfo.serialNumber || '-' }}</div>
                </div>
              </div>
              <div class="info-card success" style="animation-delay: 0.08s">
                <div class="info-card-glow"></div>
                <div class="info-card-icon"><el-icon><VideoCamera /></el-icon></div>
                <div class="info-card-content">
                  <div class="info-card-label">Qtd. de canais</div>
                  <div class="info-card-value">{{ deviceInfo.channelNum || '-' }}</div>
                </div>
              </div>
              <div class="info-card warning" style="animation-delay: 0.12s">
                <div class="info-card-glow"></div>
                <div class="info-card-icon"><el-icon><Histogram /></el-icon></div>
                <div class="info-card-content">
                  <div class="info-card-label">Qtd. de discos</div>
                  <div class="info-card-value">{{ deviceInfo.diskNum || '-' }}</div>
                </div>
              </div>
              <div class="info-card danger" style="animation-delay: 0.16s">
                <div class="info-card-glow"></div>
                <div class="info-card-icon"><el-icon><Monitor /></el-icon></div>
                <div class="info-card-content">
                  <div class="info-card-label">Tipo de DVR</div>
                  <div class="info-card-value">{{ deviceInfo.dvrType || '-' }}</div>
                </div>
              </div>
              <div class="info-card info" style="animation-delay: 0.20s">
                <div class="info-card-glow"></div>
                <div class="info-card-icon"><el-icon><Bell /></el-icon></div>
                <div class="info-card-content">
                  <div class="info-card-label">Entradas de alarme</div>
                  <div class="info-card-value">{{ deviceInfo.alarmInPortNum || '-' }}</div>
                </div>
              </div>
              <div class="info-card purple" style="animation-delay: 0.24s">
                <div class="info-card-glow"></div>
                <div class="info-card-icon"><el-icon><Bell /></el-icon></div>
                <div class="info-card-content">
                  <div class="info-card-label">Saídas de alarme</div>
                  <div class="info-card-value">{{ deviceInfo.alarmOutPortNum || '-' }}</div>
                </div>
              </div>
              <div class="info-card teal" style="animation-delay: 0.28s">
                <div class="info-card-glow"></div>
                <div class="info-card-icon"><el-icon><Timer /></el-icon></div>
                <div class="info-card-content">
                  <div class="info-card-label">Tempo de login esgotado(min)</div>
                  <div class="info-card-value">{{ deviceInfo.limitLoginTime || '-' }}</div>
                </div>
              </div>
              <div class="info-card orange" style="animation-delay: 0.32s">
                <div class="info-card-glow"></div>
                <div class="info-card-icon"><el-icon><Key /></el-icon></div>
                <div class="info-card-content">
                  <div class="info-card-label">Tentativas de login restantes</div>
                  <div class="info-card-value">{{ deviceInfo.leftLogTimes || '-' }}</div>
                </div>
              </div>
              <div class="info-card pink" style="animation-delay: 0.36s">
                <div class="info-card-glow"></div>
                <div class="info-card-icon"><el-icon><Lock /></el-icon></div>
                <div class="info-card-content">
                  <div class="info-card-label">Tempo restante de bloqueio(s)</div>
                  <div class="info-card-value">{{ deviceInfo.lockLeftTime || '-' }}</div>
                </div>
              </div>
            </div>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="deviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleRefreshDeviceInfo" :loading="deviceInfoLoading" icon="Refresh">Atualizar</el-button>
            <el-button type="warning" @click="handleDeviceInfoTimeSync" icon="Clock">Sincronizar hora</el-button>
            <el-button type="danger" @click="handleDeviceInfoReboot" icon="Refresh">Reiniciar</el-button>
          </div>
        </el-tab-pane>

        <!-- Parâmetros do sistema aba - exibido apenas para Dahua -->
        <el-tab-pane label="Parâmetros do sistema" name="systemParam" v-if="currentDeviceRow?.type === '9'">
          <div class="tab-content-wrapper" v-loading="deviceInfoLoading">
            <div class="panel-header">
              <el-icon><SetUp /></el-icon>
              <span>Configuração dos parâmetros do sistema</span>
            </div>
            <el-form :model="systemParam" label-width="120px" class="data-form">
            <el-form-item label="Padrão de vídeo">
              <el-select v-model="systemParam.videoStandard" style="width: 100%;">
                <el-option label="PAL" :value="0" />
                <el-option label="NTSC" :value="1" />
              </el-select>
            </el-form-item>
            <el-form-item label="País/Região">
              <el-input v-model="systemParam.country" />
            </el-form-item>
          </el-form>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="deviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleGetSystemParam" :loading="deviceInfoLoading" icon="Refresh">Obter</el-button>
          </div>
        </el-tab-pane>

        <!-- Parâmetros de vídeo aba - exibido apenas para Dahua -->
        <el-tab-pane label="Parâmetros de vídeo" name="videoParam" v-if="currentDeviceRow?.type === '9'">
          <div class="tab-content-wrapper" v-loading="deviceInfoLoading">
            <div class="panel-header">
              <el-icon><VideoCamera /></el-icon>
              <span>Configuração dos parâmetros de vídeo</span>
            </div>
            <el-form :model="videoParam" label-width="120px" class="data-form">
            <el-row :gutter="20">
              <el-col :span="12">
                <el-form-item label="ID do canal">
                  <el-input-number v-model="videoParam.channelId" :min="0" style="width: 100%;" />
                </el-form-item>
              </el-col>
              <el-col :span="12">
                <el-form-item label="Tipo de stream">
                  <el-select v-model="videoParam.streamType" style="width: 100%;">
                    <el-option label="Stream principal" :value="0" />
                    <el-option label="Stream secundário 1" :value="1" />
                    <el-option label="Stream secundário 2" :value="2" />
                  </el-select>
                </el-form-item>
              </el-col>
            </el-row>
            <el-form-item label="Vídeo habilitado">
              <el-select v-model="videoParam.videoEnable" style="width: 100%;">
                <el-option label="Fechar" :value="0" />
                <el-option label="Ativar" :value="1" />
              </el-select>
            </el-form-item>
            <el-form-item label="Formato de compressão">
              <el-select v-model="videoParam.compression" style="width: 100%;">
                <el-option label="MPEG4" :value="0" />
                <el-option label="MS-MPEG4" :value="1" />
                <el-option label="MPEG2" :value="2" />
                <el-option label="MPEG1" :value="3" />
                <el-option label="H.263" :value="4" />
                <el-option label="MJPG" :value="5" />
                <el-option label="FCC-MPEG4" :value="6" />
                <el-option label="H.264" :value="7" />
                <el-option label="H.265" :value="8" />
                <el-option label="SVAC" :value="9" />
              </el-select>
            </el-form-item>
            <el-row :gutter="20">
              <el-col :span="12">
                <el-form-item label="Largura">
                  <el-input-number v-model="videoParam.width" style="width: 100%;" />
                </el-form-item>
              </el-col>
              <el-col :span="12">
                <el-form-item label="Altura">
                  <el-input-number v-model="videoParam.height" style="width: 100%;" />
                </el-form-item>
              </el-col>
            </el-row>
            <el-form-item label="Controle de bitrate">
              <el-select v-model="videoParam.bitRateControl" style="width: 100%;">
                <el-option label="Bitrate constante (CBR)(CBR)" :value="0" />
                <el-option label="Bitrate variável (VBR)(VBR)" :value="1" />
              </el-select>
            </el-form-item>
            <el-form-item label="Bitrate(kbps)">
              <el-input-number v-model="videoParam.bitRate" style="width: 100%;" />
            </el-form-item>
            <el-form-item label="FPS">
              <el-input-number v-model="videoParam.frameRate" :step="0.1" style="width: 100%;" />
            </el-form-item>
            <el-form-item label="Intervalo de quadros I">
              <el-input-number v-model="videoParam.iframeInterval" style="width: 100%;" />
            </el-form-item>
            <el-form-item label="Qualidade de imagem">
              <el-select v-model="videoParam.imageQuality" style="width: 100%;">
                <el-option label="Qualidade de imagem 10%" :value="1" />
                <el-option label="Qualidade de imagem 30%" :value="2" />
                <el-option label="Qualidade de imagem 50%" :value="3" />
                <el-option label="Qualidade de imagem 60%" :value="4" />
                <el-option label="Qualidade de imagem 80%" :value="5" />
                <el-option label="Qualidade de imagem 100%" :value="6" />
              </el-select>
            </el-form-item>
          </el-form>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="deviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleGetVideoParam" :loading="deviceInfoLoading" icon="Refresh">Obter</el-button>
            <el-button type="success" @click="handleSetVideoParam" :loading="deviceInfoLoading" icon="Check">Configurações</el-button>
          </div>
        </el-tab-pane>

        <!-- Parâmetros de vídeo do dispositivo aba - exibido apenas para Dahua -->
        <el-tab-pane label="Parâmetros de vídeo do dispositivo" name="deviceVideoParam" v-if="currentDeviceRow?.type === '9'">
          <div class="tab-content-wrapper" v-loading="deviceInfoLoading">
            <div class="panel-header">
              <el-icon><Camera /></el-icon>
              <span>Parâmetros de vídeo do dispositivo</span>
            </div>
            <el-form :model="deviceVideoParam" label-width="120px" class="data-form">
            <el-form-item label="ID do canal">
              <el-input-number v-model="deviceVideoParam.channelId" :min="0" style="width: 100%;" />
            </el-form-item>
            <el-form-item label="Brilho">
              <el-input-number v-model="deviceVideoParam.brightness" :min="0" :max="100" style="width: 100%;" />
            </el-form-item>
            <el-form-item label="Contraste">
              <el-input-number v-model="deviceVideoParam.contrast" :min="0" :max="100" style="width: 100%;" />
            </el-form-item>
            <el-form-item label="Saturação">
              <el-input-number v-model="deviceVideoParam.saturation" :min="0" :max="100" style="width: 100%;" />
            </el-form-item>
            <el-form-item label="Matiz">
              <el-input-number v-model="deviceVideoParam.chroma" :min="0" :max="100" style="width: 100%;" />
            </el-form-item>
            <el-form-item label="Nitidez">
              <el-input-number v-model="deviceVideoParam.sharpness" :min="0" :max="100" style="width: 100%;" />
            </el-form-item>
            <el-form-item label="Tonalidade">
              <el-input-number v-model="deviceVideoParam.hue" :min="0" :max="100" style="width: 100%;" />
            </el-form-item>
            <el-form-item label="Ganho">
              <el-input-number v-model="deviceVideoParam.gain" style="width: 100%;" />
            </el-form-item>
            <el-form-item label="Preto e branco">
              <el-select v-model="deviceVideoParam.blackWhiteMode" style="width: 100%;">
                <el-option label="Fechar" :value="0" />
                <el-option label="Ativar" :value="1" />
              </el-select>
            </el-form-item>
          </el-form>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="deviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleGetDeviceVideoParam" :loading="deviceInfoLoading" icon="Refresh">Obter</el-button>
            <el-button type="success" @click="handleSetDeviceVideoParam" :loading="deviceInfoLoading" icon="Check">Configurações</el-button>
          </div>
        </el-tab-pane>

        <!-- aba de armazenamento -->
        <el-tab-pane label="Armazenamento" name="storageInfo">
          <div class="tab-content-wrapper" v-loading="deviceInfoLoading">
            <div class="panel-header">
              <el-icon><Histogram /></el-icon>
              <span>Informações do dispositivo de armazenamento</span>
            </div>
            <el-empty v-if="!storageInfo.storageDevices || storageInfo.storageDevices.length === 0" description="Nenhum dispositivo de armazenamento"/>
            <el-collapse v-else accordion>
              <el-collapse-item v-for="(device, index) in storageInfo.storageDevices" :key="index" :title="device.name || `Dispositivo de armazenamento${index + 1}`">
                <el-descriptions :column="2" border size="small">
                  <el-descriptions-item label="Nome do dispositivo">{{ device.name || '-' }}</el-descriptions-item>
                  <el-descriptions-item label="Tipo de mídia">
                    <el-tag v-if="device.mediaTypeDesc" :type="device.mediaType === 2 ? 'warning' : ''">{{ device.mediaTypeDesc }}</el-tag>
                    <span v-else>{{ device.mediaType !== undefined ? device.mediaType : '-' }}</span>
                  </el-descriptions-item>
                  <el-descriptions-item label="Tipo de barramento">{{ device.busTypeDesc || device.busType || '-' }}</el-descriptions-item>
                  <el-descriptions-item label="Tipo de volume">{{ device.volumeTypeDesc || device.volumeType || '-' }}</el-descriptions-item>
                  <el-descriptions-item label="Capacidade total">{{ device.totalSpaceGB !== undefined ? `${device.totalSpaceGB.toFixed(2)} GB` : '-' }}</el-descriptions-item>
                  <el-descriptions-item label="Espaço livre">{{ device.freeSpaceGB !== undefined ? `${device.freeSpaceGB.toFixed(2)} GB` : '-' }}</el-descriptions-item>
                  <el-descriptions-item label="Espaço usado">{{ device.usedSpaceGB !== undefined ? `${device.usedSpaceGB.toFixed(2)} GB` : '-' }}</el-descriptions-item>
                  <el-descriptions-item label="Uso">
                    <el-progress v-if="device.usagePercent !== undefined" :percentage="device.usagePercent" :color="device.usagePercent > 80 ? '#f56c6c' : '#67c23a'"/>
                    <span v-else>-</span>
                  </el-descriptions-item>
                  <el-descriptions-item label="Status do dispositivo">
                    <el-tag :type="device.state === 1 ? 'success' : 'info'">{{ device.stateDesc || device.state || '-' }}</el-tag>
                  </el-descriptions-item>
                  <el-descriptions-item label="Status da operação">{{ device.opStateDesc || device.opState || '-' }}</el-descriptions-item>
                  <el-descriptions-item label="Nº de série" v-if="device.serial">{{ device.serial }}</el-descriptions-item>
                  <el-descriptions-item label="Versão do firmware" v-if="device.firmware">{{ device.firmware }}</el-descriptions-item>
                </el-descriptions>
                <div v-if="device.partitions && device.partitions.length > 0" style="margin-top: 15px;">
                  <div class="panel-section-title">Partições:</div>
                  <el-table :data="device.partitions" border size="small" style="width: 100%">
                    <el-table-column prop="name" label="Nome da partição" show-overflow-tooltip />
                    <el-table-column label="Capacidade total">
                      <template #default="{ row }">
                        {{ row.totalSpaceGB !== undefined ? `${row.totalSpaceGB.toFixed(2)} GB` : '-' }}
                      </template>
                    </el-table-column>
                    <el-table-column label="Espaço livre">
                      <template #default="{ row }">
                        {{ row.freeSpaceGB !== undefined ? `${row.freeSpaceGB.toFixed(2)} GB` : '-' }}
                      </template>
                    </el-table-column>
                  </el-table>
                </div>
              </el-collapse-item>
            </el-collapse>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="deviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleGetStorageInfo" :loading="deviceInfoLoading" icon="Refresh">Atualizar</el-button>
          </div>
        </el-tab-pane>

        <!-- Recursos do sistema aba - exibido apenas para Dahua -->
        <el-tab-pane label="Recursos do sistema" name="systemResourceInfo" v-if="currentDeviceRow?.type === '9'">
          <div class="tab-content-wrapper" v-loading="deviceInfoLoading">
            <div class="panel-header">
              <el-icon><Cpu /></el-icon>
              <span>Monitoramento de recursos</span>
            </div>
            <el-empty v-if="!systemResourceInfo.success" description="Nenhuma informação de recursos"/>
            <el-descriptions :column="2" border v-else>
              <el-descriptions-item label="CPU Uso">
                <el-progress v-if="systemResourceInfo.cpuUsage !== undefined" :percentage="systemResourceInfo.cpuUsage" :color="systemResourceInfo.cpuUsage > 80 ? '#f56c6c' : '#67c23a'"/>
                <span v-else>-</span>
              </el-descriptions-item>
              <el-descriptions-item label="Uso de memória">
                <el-progress v-if="systemResourceInfo.memoryUsage !== undefined" :percentage="systemResourceInfo.memoryUsage" :color="systemResourceInfo.memoryUsage > 80 ? '#f56c6c' : '#67c23a'"/>
                <span v-else>-</span>
              </el-descriptions-item>
              <el-descriptions-item label="Taxa de conexão dos canais IP" v-if="systemResourceInfo.ipChannelIn !== undefined">{{ systemResourceInfo.ipChannelIn }} Mbps</el-descriptions-item>
              <el-descriptions-item label="Capacidade de rede restante" v-if="systemResourceInfo.netRemain !== undefined">{{ systemResourceInfo.netRemain }} Mbps</el-descriptions-item>
              <el-descriptions-item label="Capacidade total de rede" v-if="systemResourceInfo.netCapability !== undefined">{{ systemResourceInfo.netCapability }} Mbps</el-descriptions-item>
              <el-descriptions-item label="Capacidade de visualização remota" v-if="systemResourceInfo.previewRemain !== undefined">{{ systemResourceInfo.previewRemain }}</el-descriptions-item>
              <el-descriptions-item label="Capacidade de reprodução remota" v-if="systemResourceInfo.playBackRemain !== undefined">{{ systemResourceInfo.playBackRemain }}</el-descriptions-item>
              <el-descriptions-item label="Capacidade de envio remoto" v-if="systemResourceInfo.netSendRemain !== undefined">{{ systemResourceInfo.netSendRemain }}</el-descriptions-item>
              <el-descriptions-item label="Capacidade de decodificação" v-if="systemResourceInfo.decodeAbility !== undefined">{{ systemResourceInfo.decodeAbility }}</el-descriptions-item>
            </el-descriptions>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="deviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleGetSystemResourceInfo" :loading="deviceInfoLoading" icon="Refresh">Atualizar</el-button>
          </div>
        </el-tab-pane>

        <!-- aba do cartão SD -->
        <el-tab-pane label="Cartão SD" name="sdCardInfo">
          <div class="tab-content-wrapper" v-loading="deviceInfoLoading">
            <div class="panel-header">
              <el-icon><Monitor /></el-icon>
              <span>Cartão SD</span>
            </div>
            <el-empty v-if="!sdCardInfo.success" description="Nenhuma informação do cartão SD"/>
            <div v-else>
              <el-descriptions :column="2" border style="margin-bottom: 20px;">
                <el-descriptions-item label="Status do cartão SD">
                  <el-tag :type="sdCardInfo.exists ? 'success' : 'info'">{{ sdCardInfo.exists ? 'Detectado' : 'Não detectado' }}</el-tag>
                </el-descriptions-item>
                <el-descriptions-item label="Capacidade total(GB)" v-if="sdCardInfo.totalSpaceGB !== undefined">{{ sdCardInfo.totalSpaceGB }} GB</el-descriptions-item>
                <el-descriptions-item label="Espaço livre(GB)" v-if="sdCardInfo.freeSpaceGB !== undefined">{{ sdCardInfo.freeSpaceGB }} GB</el-descriptions-item>
                <el-descriptions-item label="Espaço usado(GB)" v-if="sdCardInfo.usedSpaceGB !== undefined">{{ sdCardInfo.usedSpaceGB }} GB</el-descriptions-item>
                <el-descriptions-item label="Uso" v-if="sdCardInfo.usagePercent !== undefined">
                  <el-progress :percentage="sdCardInfo.usagePercent" :status="sdCardInfo.usagePercent > 90 ? 'exception' : 'success'"/>
                </el-descriptions-item>
                <el-descriptions-item label="Qtd. de discos" v-if="sdCardInfo.diskCount !== undefined">{{ sdCardInfo.diskCount }}</el-descriptions-item>
              </el-descriptions>
              
              <div v-if="sdCardInfo.diskList && sdCardInfo.diskList.length > 0">
                <div class="panel-section-title">Detalhes do disco:</div>
                <el-table :data="sdCardInfo.diskList" border size="small" style="width: 100%">
                  <el-table-column prop="diskNumber" label="Nº do disco" width="103" show-overflow-tooltip />
                  <el-table-column prop="partitionNumber" label="Nº da partição" width="124" show-overflow-tooltip />
                  <el-table-column prop="volume" label="Nome do volume" show-overflow-tooltip />
                  <el-table-column prop="freeSpace" label="Capacidade restante" show-overflow-tooltip />
                  <el-table-column prop="signal" label="Sinal" show-overflow-tooltip />
                  <el-table-column label="Status">
                    <template #default="{ row }">
                      <el-tag :type="getDiskStatusType(row.diskStatus, row.status)">
                        {{ getDiskStatusText(row.diskStatus, row.status) }}
                      </el-tag>
                    </template>
                  </el-table-column>
                </el-table>
              </div>
            </div>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="deviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleGetSDCardInfo" :loading="deviceInfoLoading" icon="Refresh">Atualizar</el-button>
          </div>
        </el-tab-pane>

        <!-- Informações do stream aba -->
        <el-tab-pane label="Informações do stream" name="bitrateInfo">
          <div class="tab-content-wrapper" v-loading="deviceInfoLoading">
            <div class="panel-header">
              <el-icon><VideoCamera /></el-icon>
              <span>Informações do stream</span>
            </div>
            <el-empty v-if="!bitrateInfo.success || !bitrateInfo.channelBitrates || bitrateInfo.channelBitrates.length === 0" description="Nenhuma informação de stream"/>
            <el-table :data="bitrateInfo.channelBitrates" border v-else style="width: 100%">
              <el-table-column prop="channelId" label="Nº do canal" show-overflow-tooltip />
              <el-table-column prop="streamType" label="Tipo de stream" show-overflow-tooltip />
              <el-table-column prop="bitrate" label="Bitrate atual (kbps)" show-overflow-tooltip />
              <el-table-column prop="bitrateDesc" label="Descrição" v-if="bitrateInfo.channelBitrates[0]?.bitrateDesc" show-overflow-tooltip />
            </el-table>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="deviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleGetBitrateInfo" :loading="deviceInfoLoading" icon="Refresh">Atualizar</el-button>
          </div>
        </el-tab-pane>

        <!-- aba de status da rede -->
        <el-tab-pane label="Status da rede" name="networkStatusInfo">
          <div class="tab-content-wrapper" v-loading="deviceInfoLoading">
            <div class="panel-header">
              <el-icon><Place /></el-icon>
              <span>Status da rede</span>
            </div>
            <el-empty v-if="!networkStatusInfo.success" description="Nenhuma informação de rede"/>
            <el-descriptions :column="2" border v-else>
              <el-descriptions-item label="Endereço IP">{{ networkStatusInfo.ipAddress || '-' }}</el-descriptions-item>
              <el-descriptions-item label="Máscara de sub-rede">{{ networkStatusInfo.subnetMask || '-' }}</el-descriptions-item>
              <el-descriptions-item label="Gateway">{{ networkStatusInfo.gateway || '-' }}</el-descriptions-item>
              <el-descriptions-item label="Endereço MAC">{{ networkStatusInfo.macAddress || '-' }}</el-descriptions-item>
              <el-descriptions-item label="Conexão de rede">
                <el-tag :type="networkStatusInfo.linkStatus ? 'success' : 'info'">{{ networkStatusInfo.linkStatusDesc || (networkStatusInfo.linkStatus ? 'Conectado' : 'Desconectado') }}</el-tag>
              </el-descriptions-item>
              <el-descriptions-item label="DNS 1">{{ networkStatusInfo.dns1 || '-' }}</el-descriptions-item>
              <el-descriptions-item label="DNS 2">{{ networkStatusInfo.dns2 || '-' }}</el-descriptions-item>
              <el-descriptions-item label="Rede disponível" v-if="networkStatusInfo.networkAvailable !== undefined">
                <el-tag :type="networkStatusInfo.networkAvailable ? 'success' : 'warning'">{{ networkStatusInfo.networkAvailable ? 'Sim' : 'Não' }}</el-tag>
              </el-descriptions-item>
              <el-descriptions-item label="Rede sem fio" v-if="networkStatusInfo.hasWireless !== undefined">
                <el-tag :type="networkStatusInfo.hasWireless ? 'success' : 'info'">{{ networkStatusInfo.hasWireless ? 'Sim' : 'Não' }}</el-tag>
              </el-descriptions-item>
            </el-descriptions>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="deviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleGetNetworkStatusInfo" :loading="deviceInfoLoading" icon="Refresh">Atualizar</el-button>
          </div>
        </el-tab-pane>

        <!-- aba de versão do software -->
        <el-tab-pane label="Versão do software" name="softwareVersionInfo">
          <div class="tab-content-wrapper" v-loading="deviceInfoLoading">
            <div class="panel-header">
              <el-icon><InfoFilled /></el-icon>
              <span>Versão do software</span>
            </div>
            <el-empty v-if="!softwareVersionInfo.success" description="Nenhuma informação de versão"/>
            <el-descriptions :column="2" border v-else>
              <el-descriptions-item label="Modelo">{{ softwareVersionInfo.deviceModel || '-' }}</el-descriptions-item>
              <el-descriptions-item label="Nº de série">{{ softwareVersionInfo.serialNumber || '-' }}</el-descriptions-item>
              <el-descriptions-item label="Versão do software" :span="2">{{ softwareVersionInfo.fullVersion || softwareVersionInfo.softwareVersion || '-' }}</el-descriptions-item>
              <el-descriptions-item label="Versão web" v-if="softwareVersionInfo.webVersion">{{ softwareVersionInfo.webVersion }}</el-descriptions-item>
              <el-descriptions-item label="Versão do hardware" v-if="softwareVersionInfo.hardwareVersion">{{ softwareVersionInfo.hardwareVersion }}</el-descriptions-item>
              <el-descriptions-item label="Versão dos periféricos" v-if="softwareVersionInfo.peripheralVersion">{{ softwareVersionInfo.peripheralVersion }}</el-descriptions-item>
              <el-descriptions-item label="Versão dos dados geográficos" v-if="softwareVersionInfo.geographyVersion">{{ softwareVersionInfo.geographyVersion }}</el-descriptions-item>
              <el-descriptions-item label="Versão do protocolo" v-if="softwareVersionInfo.protocolVersion !== undefined">{{ softwareVersionInfo.protocolVersion }}</el-descriptions-item>
              <el-descriptions-item label="Data de compilação do software" v-if="softwareVersionInfo.softwareBuildDate !== undefined">{{ softwareVersionInfo.softwareBuildDate }}</el-descriptions-item>
              <el-descriptions-item label="Data de compilação web" v-if="softwareVersionInfo.webBuildDate !== undefined">{{ softwareVersionInfo.webBuildDate }}</el-descriptions-item>
              <el-descriptions-item label="Compilação dos periféricos" v-if="softwareVersionInfo.peripheralBuildDate !== undefined">{{ softwareVersionInfo.peripheralBuildDate }}</el-descriptions-item>
              <el-descriptions-item label="Compilação dos dados geográficos" v-if="softwareVersionInfo.geographyBuildDate !== undefined">{{ softwareVersionInfo.geographyBuildDate }}</el-descriptions-item>
              <el-descriptions-item label="Hora do hardware" v-if="softwareVersionInfo.hardwareDate !== undefined">{{ softwareVersionInfo.hardwareDate }}</el-descriptions-item>
            </el-descriptions>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="deviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleGetSoftwareVersionInfo" :loading="deviceInfoLoading" icon="Refresh">Atualizar</el-button>
          </div>
        </el-tab-pane>

        <!-- Status da gravação aba -->
        <el-tab-pane label="Status da gravação" name="recordStateInfo">
          <div class="tab-content-wrapper" v-loading="deviceInfoLoading">
            <div class="panel-header">
              <el-icon><VideoCamera /></el-icon>
              <span>Status da gravação</span>
            </div>
            <el-empty v-if="!recordStateInfo.success" description="Nenhuma informação de gravação"/>
            <div v-else>
              <el-descriptions :column="2" border style="margin-bottom: 20px;">
                <el-descriptions-item label="Status geral da gravação">
                  <el-tag :type="recordStateInfo.wholeRecording ? 'success' : 'info'">{{ recordStateInfo.wholeRecording ? 'Gravando' : 'Sem gravação' }}</el-tag>
                </el-descriptions-item>
                <el-descriptions-item label="Status geral da codificação">
                  <el-tag :type="recordStateInfo.wholeEncoding ? 'success' : 'info'">{{ recordStateInfo.wholeEncoding ? 'Codificando' : 'Sem codificação' }}</el-tag>
                </el-descriptions-item>
              </el-descriptions>
              <div v-if="recordStateInfo.channelStates && recordStateInfo.channelStates.length > 0">
                <div class="panel-section-title">Status da gravação por canal:</div>
                <el-table :data="recordStateInfo.channelStates" border size="small" style="width: 100%">
                  <el-table-column prop="channelId" label="Nº do canal" show-overflow-tooltip />
                  <el-table-column prop="mainStreamRecording" label="Gravação do stream principal">
                    <template #default="{ row }">
                      <el-tag :type="row.mainStreamRecording ? 'success' : 'info'">{{ row.mainStreamRecording ? 'Gravando' : 'Sem gravação' }}</el-tag>
                    </template>
                  </el-table-column>
                  <el-table-column prop="extraStream1Recording" label="Stream secundário 1 Gravação">
                    <template #default="{ row }">
                      <el-tag :type="row.extraStream1Recording ? 'success' : 'info'">{{ row.extraStream1Recording ? 'Gravando' : 'Sem gravação' }}</el-tag>
                    </template>
                  </el-table-column>
                  <el-table-column prop="extraStream2Recording" label="Stream secundário 2 Gravação">
                    <template #default="{ row }">
                      <el-tag :type="row.extraStream2Recording ? 'success' : 'info'">{{ row.extraStream2Recording ? 'Gravando' : 'Sem gravação' }}</el-tag>
                    </template>
                  </el-table-column>
                  <el-table-column prop="extraStream3Recording" label="Stream secundário 3 Gravação">
                    <template #default="{ row }">
                      <el-tag :type="row.extraStream3Recording ? 'success' : 'info'">{{ row.extraStream3Recording ? 'Gravando' : 'Sem gravação' }}</el-tag>
                    </template>
                  </el-table-column>
                </el-table>
              </div>
            </div>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="deviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleGetRecordStateInfo" :loading="deviceInfoLoading" icon="Refresh">Atualizar</el-button>
          </div>
        </el-tab-pane>

        <!-- aba de alimentação -->
        <el-tab-pane label="Alimentação" name="powerStateInfo">
          <div class="tab-content-wrapper" v-loading="deviceInfoLoading">
            <div class="panel-header">
              <el-icon><SwitchButton /></el-icon>
              <span>Alimentação</span>
            </div>
            <el-empty v-if="!powerStateInfo.success" description="Nenhuma informação de alimentação"/>
            <div v-else>
              <el-empty v-if="!powerStateInfo.powerStates || powerStateInfo.powerStates.length === 0" description="Nenhuma informação de alimentação"/>
              <el-table :data="powerStateInfo.powerStates" border size="small" style="width: 100%" v-else>
                <el-table-column prop="powerId" label="Alimentação ID" width="124" show-overflow-tooltip />
                <el-table-column prop="powerName" label="Nome da fonte" width="150" show-overflow-tooltip />
                <el-table-column prop="status" label="Alimentação" width="120">
                  <template #default="{ row }">
                    <el-tag :type="row.status ? 'success' : 'info'">{{ row.statusDesc || (row.status ? 'Normal' : 'Falha') }}</el-tag>
                  </template>
                </el-table-column>
                <el-table-column prop="online" label="Conectividade" width="117">
                  <template #default="{ row }">
                    <el-tag :type="row.online ? 'success' : 'warning'">{{ row.online ? 'Online' : 'Offline' }}</el-tag>
                  </template>
                </el-table-column>
              </el-table>
            </div>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="deviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleGetPowerStateInfo" :loading="deviceInfoLoading" icon="Refresh">Atualizar</el-button>
          </div>
        </el-tab-pane>

        <!-- aba de armamento de alarme -->
        <el-tab-pane label="Armamento de alarme" name="alarmArmInfo">
          <div class="tab-content-wrapper" v-loading="deviceInfoLoading">
            <div class="panel-header">
              <el-icon><Bell /></el-icon>
              <span>Armamento de alarme</span>
            </div>
            <el-empty v-if="!alarmArmInfo.success" description="Nenhuma informação de armamento"/>
            <div v-else>
              <el-empty v-if="!alarmArmInfo.channelStates || alarmArmInfo.channelStates.length === 0" description="Nenhuma informação de alarme"/>
              <el-table :data="alarmArmInfo.channelStates" border size="small" style="width: 100%" v-else>
                <el-table-column prop="channelId" label="Nº do canal" show-overflow-tooltip />
                <el-table-column prop="channelName" label="Nome do canal" show-overflow-tooltip />
                <el-table-column prop="armed" label="Armamento">
                  <template #default="{ row }">
                    <el-tag :type="row.armed ? 'success' : 'warning'">{{ row.armed ? 'Armado' : 'Desarmado' }}</el-tag>
                  </template>
                </el-table-column>
                <el-table-column prop="armType" label="Tipo de armamento">
                  <template #default="{ row }">
                    {{ row.armTypeDesc || row.armType }}
                  </template>
                </el-table-column>
              </el-table>
            </div>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="deviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleGetAlarmArmInfo" :loading="deviceInfoLoading" icon="Refresh">Atualizar</el-button>
          </div>
        </el-tab-pane>

        <!-- aba de propriedades da câmera -->
        <el-tab-pane label="Propriedades da câmera" name="cameraInfo">
          <div class="tab-content-wrapper" v-loading="deviceInfoLoading">
            <div class="panel-header">
              <el-icon><Camera /></el-icon>
              <span>Propriedades da câmera</span>
            </div>
            <el-empty v-if="!cameraInfo.success" description="Nenhuma propriedade de câmera"/>
            <div v-else>
              <el-empty v-if="!cameraInfo.cameraList || cameraInfo.cameraList.length === 0" description="Nenhuma informação de câmera"/>
              <el-table :data="cameraInfo.cameraList" border size="small" style="width: 100%" v-else>
                <el-table-column prop="channelId" label="Nº do canal" width="103" show-overflow-tooltip />
                <el-table-column prop="cameraName" label="Nome da câmera" width="150" show-overflow-tooltip />
                <el-table-column prop="cameraType" label="Tipo de câmera" width="124" show-overflow-tooltip />
                <el-table-column prop="online" label="Conectividade" width="117">
                  <template #default="{ row }">
                    <el-tag :type="row.online ? 'success' : 'warning'">{{ row.online ? 'Online' : 'Offline' }}</el-tag>
                  </template>
                </el-table-column>
                <el-table-column prop="status" label="Status" width="120">
                  <template #default="{ row }">
                    {{ row.statusDesc || row.status }}
                  </template>
                </el-table-column>
                <el-table-column prop="manufacturer" label="Fabricante" width="120" show-overflow-tooltip />
                <el-table-column prop="model" label="Modelo" width="150" show-overflow-tooltip />
                <el-table-column prop="ipAddress" label="Endereço IP" width="150" show-overflow-tooltip />
                <el-table-column prop="port" label="Porta" width="80" show-overflow-tooltip />
              </el-table>
            </div>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="deviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleGetCameraInfo" :loading="deviceInfoLoading" icon="Refresh">Atualizar</el-button>
          </div>
        </el-tab-pane>

        <!-- RTSP URL aba -->
        <el-tab-pane label="RTSP URL" name="rtspUrlInfo">
          <div class="tab-content-wrapper" v-loading="deviceInfoLoading">
            <div class="panel-header">
              <el-icon><Link /></el-icon>
              <span>RTSP URL</span>
            </div>
            <el-empty v-if="!rtspUrlInfo.success" description="Nenhum RTSP Informações da URL"/>
            <div v-else>
              <el-empty v-if="!rtspUrlInfo.urlList || rtspUrlInfo.urlList.length === 0" description="Nenhum RTSP Informações da URL"/>
              <el-table :data="rtspUrlInfo.urlList" border size="small" style="width: 100%" v-else>
                <el-table-column prop="channelId" label="Nº do canal" width="103" show-overflow-tooltip />
                <el-table-column prop="streamType" label="Tipo de stream" width="150" show-overflow-tooltip />
                <el-table-column prop="url" label="RTSP URL">
                  <template #default="{ row }">
                    <div class="flex items-center gap-2">
                      <el-input v-model="row.url" disabled size="small" style="flex: 1;"/>
                      <el-button type="primary" size="small" link @click="handleCopy(row.url)">Copiar</el-button>
                    </div>
                  </template>
                </el-table-column>
                <el-table-column prop="description" label="Descrição" width="200" show-overflow-tooltip />
              </el-table>
            </div>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="deviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleGetRtspUrlInfo" :loading="deviceInfoLoading" icon="Refresh">Atualizar</el-button>
          </div>
        </el-tab-pane>
      </el-tabs>
    </el-dialog>

    <!-- Configuração do dispositivo diálogo -->
    <el-dialog title="Configuração do dispositivo" v-model="deviceConfigDialogVisible" width="1000px" append-to-body class="glass-dialog device-config-dialog">
      <div class="device-config-header">
        <el-alert title="Dispositivo atual" type="info" :closable="false" show-icon style="margin-bottom: 16px;">
          <template #default>
            <div class="device-info-row">
              <span class="device-info-item"><strong>Nome do dispositivo: </strong>{{ currentConfigDevice?.deviceName || '-' }}</span>
              <span class="device-info-item"><strong>GB28181 ID：</strong>{{ currentConfigDevice?.gbDeviceId || '-' }}</span>
              <span class="device-info-item"><strong>Endereço IP：</strong>{{ currentConfigDevice?.ipAddress || '-' }}</span>
            </div>
          </template>
        </el-alert>
        <el-form label-width="136px" class="query-form">
          <el-row :gutter="12" align="middle">
            <el-col :span="16">
              <el-form-item label="Tipo de configuração">
                <el-select v-model="selectedConfigTypes" multiple placeholder="Selecione o tipo de configuração" style="width: 100%" collapse-tags collapse-tags-tooltip>
                  <el-option label="Parâmetros básicos" value="BasicParam"/>
                  <el-option label="Faixa dos parâmetros de vídeo" value="VideoParamOpt"/>
                  <el-option label="SVAC Configuração de codificação" value="SVACEncodeConfig"/>
                  <el-option label="SVAC Configuração de decodificação" value="SVACDecodeConfig"/>
                  <el-option label="Configuração dos parâmetros de vídeo" value="VideoParamAttribute"/>
                  <el-option label="Programação de gravação" value="VideoRecordPlan"/>
                  <el-option label="Gravação por alarme" value="VideoAlarmRecord"/>
                  <el-option label="Máscara de privacidade" value="PictureMask"/>
                  <el-option label="Inversão de imagem" value="FrameMirror"/>
                  <el-option label="Envio de alarmes" value="AlarmReport"/>
                  <el-option label="Dispositivo OSD Configurações" value="OSDConfig"/>
                  <el-option label="Configuração de snapshot" value="Snapshot"/>
                </el-select>
              </el-form-item>
            </el-col>
            <el-col :span="8">
              <el-form-item label=" ">
                <div class="query-actions">
                  <el-button
                    type="primary"
                    icon="Search"
                    @click="handleQueryDeviceConfig"
                    :loading="deviceConfigLoading"
                  >
                    Consultar configuração
                  </el-button>
                  <el-button
                    link
                    type="info"
                    icon="RefreshRight"
                    :disabled="!selectedConfigTypes.length"
                    @click="selectedConfigTypes = []"
                  >
                    Limpar
                  </el-button>
                </div>
              </el-form-item>
            </el-col>
          </el-row>
        </el-form>
      </div>

      <div v-loading="deviceConfigLoading" class="config-content">
        <el-empty v-if="!deviceConfigData || Object.keys(deviceConfigData).length === 0" description="Nenhuma configuração. Faça a consulta primeiro."/>
        <el-collapse v-else v-model="activeConfigPanels" class="config-collapse">
          <el-collapse-item v-for="(value, key) in deviceConfigData" :key="key" :name="key">
            <template #title>
              <div class="collapse-title">
                <el-icon class="title-icon"><Setting /></el-icon>
                <span class="title-text">{{ getConfigTypeName(key) }}</span>
                <el-tag type="success" size="small" style="margin-left: 8px;">{{ Object.keys(value).length }}  item(ns)</el-tag>
              </div>
            </template>
            <div class="config-card">
              <el-form :model="deviceConfigData[key]" label-width="140px" class="config-form">
                <el-row :gutter="16">
                  <template v-for="(itemValue, itemKey) in value" :key="itemKey">
                    <el-col :span="12">
                      <el-form-item :label="getConfigFieldName(key, itemKey)">
                        <el-input v-model="deviceConfigData[key][itemKey]" clearable />
                      </el-form-item>
                    </el-col>
                  </template>
                </el-row>
              </el-form>
              <div class="config-actions">
                <el-button type="primary" size="default" @click="handleUpdateSingleConfig(key)" :loading="updateConfigLoading[key]" icon="Check">Salvar configuração</el-button>
              </div>
            </div>
          </el-collapse-item>
        </el-collapse>
      </div>

      <template #footer>
        <div class="dialog-footer">
          <el-button @click="deviceConfigDialogVisible = false" icon="Close">Fechar</el-button>
          <el-button type="success" @click="handleUpdateAllConfig" :loading="updateAllConfigLoading" :disabled="!deviceConfigData || Object.keys(deviceConfigData).length === 0" icon="DocumentChecked">Salvar tudo</el-button>
        </div>
      </template>
    </el-dialog>

    <!-- Download de gravação do dispositivo diálogo -->
    <el-dialog :title="getDownloadDialogTitle()" v-model="downloadRecordDialogVisible" width="650px" append-to-body class="glass-dialog download-record-dialog">
      <el-form :model="downloadRecordForm" label-width="150px" v-loading="downloadRecordLoading">
        <el-form-item label="Nome do dispositivo">
          <el-input v-model="downloadRecordForm.deviceName" disabled />
        </el-form-item>
        <el-form-item label="Nº do canal">
          <el-input-number v-model="downloadRecordForm.channelId" :min="0" style="width: 100%;" />
        </el-form-item>
        <el-form-item label="Início">
          <el-date-picker
            v-model="downloadRecordForm.startTime"
            type="datetime"
            placeholder="Selecione o início"
            format="YYYY-MM-DD HH:mm:ss"
            value-format="YYYY-MM-DD HH:mm:ss"
            style="width: 100%;"
          />
        </el-form-item>
        <el-form-item label="Fim">
          <el-date-picker
            v-model="downloadRecordForm.endTime"
            type="datetime"
            placeholder="Selecione o fim"
            format="YYYY-MM-DD HH:mm:ss"
            value-format="YYYY-MM-DD HH:mm:ss"
            style="width: 100%;"
          />
        </el-form-item>
        <el-form-item label="Tipo de stream">
          <el-select v-model="downloadRecordForm.recordFileType" placeholder="Selecione o tipo de stream" style="width: 100%;">
            <el-option label="Stream principal" :value="0" />
            <el-option label="Stream secundário 1" :value="1" />
            <el-option label="Stream secundário 2" :value="2" />
          </el-select>
        </el-form-item>
      </el-form>

      <!-- Baixar entra grau -->
      <div v-if="downloadResult && downloadResult.success" style="margin-top: 15px;">
        <el-divider>Resultado do download</el-divider>
        <el-descriptions :column="1" border>
          <el-descriptions-item label="Tamanho do arquivo">
            {{ downloadResult.fileSize ? (downloadResult.fileSize / 1024 / 1024).toFixed(2) + ' MB' : '-' }}
          </el-descriptions-item>
          <el-descriptions-item label="Caminho do arquivo">
            {{ downloadResult.filePath || '-' }}
          </el-descriptions-item>
          <el-descriptions-item label="Link de acesso">
            <div v-if="downloadResult.fileUrl" class="flex items-center gap-2">
              <el-input v-model="downloadResult.fileUrl" disabled size="small" style="flex: 1;" />
              <el-button type="primary" size="small" link @click="handleCopy(downloadResult.fileUrl)">Copiar</el-button>
            </div>
            <span v-else>-</span>
          </el-descriptions-item>
        </el-descriptions>
      </div>

      <!-- mensagem de erro -->
      <el-alert
        v-if="downloadResult && !downloadResult.success"
        type="error"
        :title="downloadResult.errorMessage || 'Falha ao baixar'"
        style="margin-top: 15px;"
        show-icon
      />

      <template #footer>
        <div class="dialog-footer">
          <el-button @click="downloadRecordDialogVisible = false">Fechar</el-button>
          <el-button type="primary" @click="handleDownloadRecord" :loading="downloadRecordLoading" icon="Download">Baixar</el-button>
        </div>
      </template>
    </el-dialog>

    <!-- modal de informações do dispositivo Hikvision -->
    <el-dialog title="Informações do dispositivo Hikvision" v-model="haikangDeviceInfoDialogVisible" width="850px" append-to-body class="glass-dialog device-info-dialog">
      <el-tabs v-model="haikangDeviceInfoTabActive" type="border-card" @tab-change="handleHaikangDeviceInfoTabChange">
        <!-- aba de informações do dispositivo -->
        <el-tab-pane label="Informações do dispositivo" name="deviceInfo">
          <div class="device-info-dashboard" v-loading="haikangDeviceInfoLoading">
            <el-empty v-if="!haikangDeviceInfo.success" description="Nenhuma informação do dispositivo" />
            <template v-else>
              <div class="dashboard-header">
                <div class="dashboard-title">
                  <el-icon class="dashboard-icon"><Cpu /></el-icon>
                  <span>Informações básicas do dispositivo</span>
                </div>
                <div class="dashboard-badge" v-if="haikangDeviceInfo.deviceName">
                  <el-icon><CollectionTag /></el-icon>
                  <span>{{ haikangDeviceInfo.deviceName }}</span>
                </div>
              </div>
              <div class="info-cards-grid cols-3">
                <div class="info-card primary" style="animation-delay: 0.04s">
                  <div class="info-card-glow"></div>
                  <div class="info-card-icon"><el-icon><OfficeBuilding /></el-icon></div>
                  <div class="info-card-content">
                    <div class="info-card-label">Nome do dispositivo</div>
                    <div class="info-card-value">{{ haikangDeviceInfo.deviceName || '-' }}</div>
                  </div>
                </div>
                <div class="info-card success" style="animation-delay: 0.07s">
                  <div class="info-card-glow"></div>
                  <div class="info-card-icon"><el-icon><SetUp /></el-icon></div>
                  <div class="info-card-content">
                    <div class="info-card-label">Tipo de dispositivo</div>
                    <div class="info-card-value">{{ haikangDeviceInfo.deviceType || '-' }}</div>
                  </div>
                </div>
                <div class="info-card warning" style="animation-delay: 0.10s">
                  <div class="info-card-glow"></div>
                  <div class="info-card-icon"><el-icon><Medal /></el-icon></div>
                  <div class="info-card-content">
                    <div class="info-card-label">Nº de série</div>
                    <div class="info-card-value">{{ haikangDeviceInfo.serialNumber || '-' }}</div>
                  </div>
                </div>
                <div class="info-card info" style="animation-delay: 0.13s">
                  <div class="info-card-glow"></div>
                  <div class="info-card-icon"><el-icon><Place /></el-icon></div>
                  <div class="info-card-content">
                    <div class="info-card-label">Endereço IP</div>
                    <div class="info-card-value">{{ haikangDeviceInfo.ipAddress || '-' }}</div>
                  </div>
                </div>
                <div class="info-card danger" style="animation-delay: 0.16s">
                  <div class="info-card-glow"></div>
                  <div class="info-card-icon"><el-icon><VideoCamera /></el-icon></div>
                  <div class="info-card-content">
                    <div class="info-card-label">Total de canais</div>
                    <div class="info-card-value">{{ haikangDeviceInfo.channelNum || '-' }}</div>
                  </div>
                </div>
                <div class="info-card teal" style="animation-delay: 0.19s">
                  <div class="info-card-glow"></div>
                  <div class="info-card-icon"><el-icon><VideoCamera /></el-icon></div>
                  <div class="info-card-content">
                    <div class="info-card-label">Canais analógicos</div>
                    <div class="info-card-value">{{ haikangDeviceInfo.analogChanNum || '-' }}</div>
                  </div>
                </div>
                <div class="info-card purple" style="animation-delay: 0.22s">
                  <div class="info-card-glow"></div>
                  <div class="info-card-icon"><el-icon><Link /></el-icon></div>
                  <div class="info-card-content">
                    <div class="info-card-label">IP Qtd. de canais</div>
                    <div class="info-card-value">{{ haikangDeviceInfo.ipChanNum || '-' }}</div>
                  </div>
                </div>
                <div class="info-card orange" style="animation-delay: 0.25s">
                  <div class="info-card-glow"></div>
                  <div class="info-card-icon"><el-icon><Monitor /></el-icon></div>
                  <div class="info-card-content">
                    <div class="info-card-label">Tipo de DVR</div>
                    <div class="info-card-value">{{ haikangDeviceInfo.dvrType || '-' }}</div>
                  </div>
                </div>
                <div class="info-card pink" style="animation-delay: 0.28s">
                  <div class="info-card-glow"></div>
                  <div class="info-card-icon"><el-icon><CollectionTag /></el-icon></div>
                  <div class="info-card-content">
                    <div class="info-card-label">Código do tipo de dispositivo</div>
                    <div class="info-card-value">{{ haikangDeviceInfo.devType || '-' }}</div>
                  </div>
                </div>
                <div class="info-card cyan" style="animation-delay: 0.31s">
                  <div class="info-card-glow"></div>
                  <div class="info-card-icon"><el-icon><InfoFilled /></el-icon></div>
                  <div class="info-card-content">
                    <div class="info-card-label">Categoria do dispositivo</div>
                    <div class="info-card-value">{{ haikangDeviceInfo.devClass || '-' }}</div>
                  </div>
                </div>
                <div class="info-card lime" style="animation-delay: 0.34s">
                  <div class="info-card-glow"></div>
                  <div class="info-card-icon"><el-icon><Bell /></el-icon></div>
                  <div class="info-card-content">
                    <div class="info-card-label">Entradas de alarme</div>
                    <div class="info-card-value">{{ haikangDeviceInfo.alarmInPortNum || '-' }}</div>
                  </div>
                </div>
                <div class="info-card indigo" style="animation-delay: 0.37s">
                  <div class="info-card-glow"></div>
                  <div class="info-card-icon"><el-icon><Bell /></el-icon></div>
                  <div class="info-card-content">
                    <div class="info-card-label">Saídas de alarme</div>
                    <div class="info-card-value">{{ haikangDeviceInfo.alarmOutPortNum || '-' }}</div>
                  </div>
                </div>
                <div class="info-card primary" style="animation-delay: 0.40s">
                  <div class="info-card-glow"></div>
                  <div class="info-card-icon"><el-icon><Histogram /></el-icon></div>
                  <div class="info-card-content">
                    <div class="info-card-label">Qtd. de discos</div>
                    <div class="info-card-value">{{ haikangDeviceInfo.diskNum || '-' }}</div>
                  </div>
                </div>
              </div>
            </template>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="haikangDeviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleRefreshHaikangDeviceInfo" :loading="haikangDeviceInfoLoading" icon="Refresh">Atualizar</el-button>
          </div>
        </el-tab-pane>

        <!-- aba de armazenamento -->
        <el-tab-pane label="Armazenamento" name="storageInfo">
          <div class="tab-content-wrapper" v-loading="haikangDeviceInfoLoading">
            <div class="panel-header">
              <el-icon><Histogram /></el-icon>
              <span>Informações do dispositivo de armazenamento</span>
            </div>
            <el-empty v-if="!haikangStorageInfo.diskList || haikangStorageInfo.diskList.length === 0" description="Nenhum dispositivo de armazenamento"></el-empty>
            <el-collapse v-else accordion>
              <el-collapse-item v-for="(disk, index) in haikangStorageInfo.diskList" :key="index" :title="'Disco ' + (disk.diskNo || index + 1)">
                <el-descriptions :column="2" border size="small">
                  <el-descriptions-item label="Nº do disco">{{ disk.diskNo || '-' }}</el-descriptions-item>
                  <el-descriptions-item label="Capacidade">{{ disk.capacity !== undefined ? disk.capacity + ' MB' : '-' }}</el-descriptions-item>
                  <el-descriptions-item label="Espaço livre">{{ disk.freeSpace !== undefined ? disk.freeSpace + ' MB' : '-' }}</el-descriptions-item>
                  <el-descriptions-item label="Espaço usado">{{ disk.usedSpace !== undefined ? disk.usedSpace + ' MB' : '-' }}</el-descriptions-item>
                  <el-descriptions-item label="Status">{{ disk.statusDesc || disk.status || '-' }}</el-descriptions-item>
                  <el-descriptions-item label="Propriedade">{{ disk.attrDesc || disk.attr || '-' }}</el-descriptions-item>
                  <el-descriptions-item label="Nº do grupo">{{ disk.groupNo || '-' }}</el-descriptions-item>
                </el-descriptions>
              </el-collapse-item>
            </el-collapse>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="haikangDeviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleGetHaikangStorageInfo" :loading="haikangDeviceInfoLoading" icon="Refresh">Atualizar</el-button>
          </div>
        </el-tab-pane>

        <!-- aba do cartão SD -->
        <el-tab-pane label="Cartão SD" name="sdCardInfo">
          <div class="tab-content-wrapper" v-loading="haikangDeviceInfoLoading">
            <div class="panel-header">
              <el-icon><Monitor /></el-icon>
              <span>Cartão SD</span>
            </div>
            <el-empty v-if="!haikangSdCardInfo.success" description="Nenhuma informação do cartão SD"></el-empty>
            <div v-else>
              <el-descriptions :column="2" border style="margin-bottom: 20px;">
                <el-descriptions-item label="SD Qtd. de cartões" v-if="haikangSdCardInfo.sdCardCount !== undefined">{{ haikangSdCardInfo.sdCardCount }}</el-descriptions-item>
              </el-descriptions>

              <div v-if="haikangSdCardInfo.sdCardList && haikangSdCardInfo.sdCardList.length > 0">
                <div class="panel-section-title">SD Detalhes do cartão:</div>
                <el-table :data="haikangSdCardInfo.sdCardList" border size="small" style="width: 100%" height="250">
                  <el-table-column prop="cardNo" label="Nº do cartão SD" width="132"></el-table-column>
                  <el-table-column prop="capacity" label="Capacidade total(MB)" width="168"></el-table-column>
                  <el-table-column prop="freeSpace" label="Espaço restante(MB)" width="160"></el-table-column>
                  <el-table-column prop="usedSpace" label="Espaço usado(MB)" width="140"></el-table-column>
                  <el-table-column prop="statusDesc" label="Status"></el-table-column>
                  <el-table-column prop="attrDesc" label="Propriedade"></el-table-column>
                </el-table>
              </div>
            </div>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="haikangDeviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleGetHaikangSdCardInfo" :loading="haikangDeviceInfoLoading" icon="Refresh">Atualizar</el-button>
          </div>
        </el-tab-pane>

        <!-- Informações do stream aba -->
        <el-tab-pane label="Informações do stream" name="bitrateInfo">
          <div class="tab-content-wrapper" v-loading="haikangDeviceInfoLoading">
            <div class="panel-header">
              <el-icon><VideoCamera /></el-icon>
              <span>Informações do stream</span>
            </div>
            <el-empty v-if="!haikangBitrateInfo.success || !haikangBitrateInfo.streamList || haikangBitrateInfo.streamList.length === 0" description="Nenhuma informação de stream"></el-empty>
            <el-table :data="haikangBitrateInfo.streamList" border v-else style="width: 100%" height="250">
              <el-table-column prop="streamName" label="Nome do stream" width="150"></el-table-column>
              <el-table-column prop="streamTypeDesc" label="Tipo de stream" width="124"></el-table-column>
              <el-table-column prop="resolutionDesc" label="Resolução" width="120"></el-table-column>
              <el-table-column prop="videoBitrate" label="Bitrate de vídeo" width="139"></el-table-column>
              <el-table-column prop="videoFrameRateDesc" label="FPS" width="100"></el-table-column>
              <el-table-column prop="videoEncTypeDesc" label="Tipo de codificação" width="160"></el-table-column>
              <el-table-column prop="picQualityDesc" label="Qualidade da imagem" width="160"></el-table-column>
            </el-table>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="haikangDeviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleGetHaikangBitrateInfo" :loading="haikangDeviceInfoLoading" icon="Refresh">Atualizar</el-button>
          </div>
        </el-tab-pane>

        <!-- aba de status da rede -->
        <el-tab-pane label="Status da rede" name="networkStatusInfo">
          <div class="tab-content-wrapper" v-loading="haikangDeviceInfoLoading">
            <div class="panel-header">
              <el-icon><Place /></el-icon>
              <span>Status da rede</span>
            </div>
            <el-empty v-if="!haikangNetworkStatusInfo.success" description="Nenhuma informação de rede"></el-empty>
            <div v-else>
              <el-descriptions :column="2" border style="margin-bottom: 20px;">
                <el-descriptions-item label="Conexões de clientes" v-if="haikangNetworkStatusInfo.clientCount !== undefined">{{ haikangNetworkStatusInfo.clientCount }}</el-descriptions-item>
                <el-descriptions-item label="Bitrate atual" v-if="haikangNetworkStatusInfo.bitRate !== undefined">{{ haikangNetworkStatusInfo.bitRate }}</el-descriptions-item>
                <el-descriptions-item label="Bitrate total" v-if="haikangNetworkStatusInfo.allBitRate !== undefined">{{ haikangNetworkStatusInfo.allBitRate }}</el-descriptions-item>
                <el-descriptions-item label="IP Conexões" v-if="haikangNetworkStatusInfo.ipLinkNum !== undefined">{{ haikangNetworkStatusInfo.ipLinkNum }}</el-descriptions-item>
              </el-descriptions>

              <div v-if="haikangNetworkStatusInfo.clientList && haikangNetworkStatusInfo.clientList.length > 0">
                <div class="panel-section-title">Detalhes das conexões:</div>
                <el-table :data="haikangNetworkStatusInfo.clientList" border size="small" style="width: 100%" height="250">
                  <el-table-column prop="clientNo" label="Nº do cliente" width="120"></el-table-column>
                  <el-table-column prop="ip" label="Endereço IP"></el-table-column>
                </el-table>
              </div>
            </div>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="haikangDeviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleGetHaikangNetworkStatusInfo" :loading="haikangDeviceInfoLoading" icon="Refresh">Atualizar</el-button>
          </div>
        </el-tab-pane>

        <!-- aba de versão do software -->
        <el-tab-pane label="Status do dispositivo" name="softwareVersionInfo">
          <div class="tab-content-wrapper" v-loading="haikangDeviceInfoLoading">
            <div class="panel-header">
              <el-icon><InfoFilled /></el-icon>
              <span>Status do dispositivo</span>
            </div>
            <el-empty v-if="!haikangSoftwareVersionInfo.success" description="Nenhuma informação de status"></el-empty>
            <el-descriptions :column="2" border v-else>
              <el-descriptions-item label="Status do dispositivo">
                <el-tag :type="haikangSoftwareVersionInfo.deviceStatic === 0 ? 'success' : 'warning'">{{ haikangSoftwareVersionInfo.deviceStaticDesc || '-' }}</el-tag>
              </el-descriptions-item>
              <el-descriptions-item label="Saída local">
                <el-tag :type="haikangSoftwareVersionInfo.localDisplay === 0 ? 'success' : 'warning'">{{ haikangSoftwareVersionInfo.localDisplayDesc || '-' }}</el-tag>
              </el-descriptions-item>
            </el-descriptions>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="haikangDeviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleGetHaikangSoftwareVersionInfo" :loading="haikangDeviceInfoLoading" icon="Refresh">Atualizar</el-button>
          </div>
        </el-tab-pane>

        <!-- Status da gravação aba -->
        <el-tab-pane label="Status da gravação" name="recordStateInfo">
          <div class="tab-content-wrapper" v-loading="haikangDeviceInfoLoading">
            <div class="panel-header">
              <el-icon><VideoCamera /></el-icon>
              <span>Status da gravação</span>
            </div>
            <el-empty v-if="!haikangRecordStateInfo.success || !haikangRecordStateInfo.channelRecordList || haikangRecordStateInfo.channelRecordList.length === 0" description="Nenhuma informação de gravação"></el-empty>
            <div v-else>
              <el-table :data="haikangRecordStateInfo.channelRecordList" border size="small" style="width: 100%" height="250">
                <el-table-column prop="channelId" label="Nº do canal"></el-table-column>
                <el-table-column prop="recordingDesc" label="Status da gravação"></el-table-column>
                <el-table-column prop="signalDesc" label="Status do sinal"></el-table-column>
                <el-table-column prop="hardwareDesc" label="Status do hardware"></el-table-column>
                <el-table-column prop="bitRate" label="Bitrate"></el-table-column>
              </el-table>
            </div>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="haikangDeviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleGetHaikangRecordStateInfo" :loading="haikangDeviceInfoLoading" icon="Refresh">Atualizar</el-button>
          </div>
        </el-tab-pane>

        <!-- aba de alimentação -->
        <el-tab-pane label="Alimentação" name="powerStateInfo">
          <div class="tab-content-wrapper" v-loading="haikangDeviceInfoLoading">
            <div class="panel-header">
              <el-icon><SwitchButton /></el-icon>
              <span>Alimentação</span>
            </div>
            <el-empty v-if="!haikangPowerStateInfo.success" description="Nenhuma informação de alimentação"></el-empty>
            <el-descriptions :column="2" border v-else>
              <el-descriptions-item label="Status do dispositivo">
                <el-tag :type="haikangPowerStateInfo.deviceStatic === 0 ? 'success' : 'warning'">{{ haikangPowerStateInfo.deviceStaticDesc || '-' }}</el-tag>
              </el-descriptions-item>
              <el-descriptions-item label="Alimentação" v-if="haikangPowerStateInfo.devicePowerStatus !== undefined">
                <el-tag :type="haikangPowerStateInfo.devicePowerStatus === 0 ? 'success' : 'warning'">{{ haikangPowerStateInfo.devicePowerStatus === 0 ? 'Normal' : 'Falha' }}</el-tag>
              </el-descriptions-item>
            </el-descriptions>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="haikangDeviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleGetHaikangPowerStateInfo" :loading="haikangDeviceInfoLoading" icon="Refresh">Atualizar</el-button>
          </div>
        </el-tab-pane>

        <!-- aba de armamento de alarme -->
        <el-tab-pane label="Armamento de alarme" name="alarmArmInfo">
          <div class="tab-content-wrapper" v-loading="haikangDeviceInfoLoading">
            <div class="panel-header">
              <el-icon><Bell /></el-icon>
              <span>Armamento de alarme</span>
            </div>
            <el-empty v-if="!haikangAlarmArmInfo.success" description="Nenhuma informação de armamento"></el-empty>
            <div v-else>
              <div v-if="haikangAlarmArmInfo.alarmInList && haikangAlarmArmInfo.alarmInList.length > 0" style="margin-bottom: 20px;">
                <div class="panel-section-title">Entrada de alarme:</div>
                <el-table :data="haikangAlarmArmInfo.alarmInList" border size="small" style="width: 100%" height="200">
                  <el-table-column prop="alarmInNo" label="Nº da entrada"></el-table-column>
                  <el-table-column prop="alarmInStatus" label="Status da entrada"></el-table-column>
                </el-table>
              </div>

              <div v-if="haikangAlarmArmInfo.alarmOutList && haikangAlarmArmInfo.alarmOutList.length > 0">
                <div class="panel-section-title">Saída de alarme:</div>
                <el-table :data="haikangAlarmArmInfo.alarmOutList" border size="small" style="width: 100%" height="200">
                  <el-table-column prop="alarmOutNo" label="Nº da saída"></el-table-column>
                  <el-table-column prop="alarmOutStatus" label="Status da saída"></el-table-column>
                </el-table>
              </div>
            </div>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="haikangDeviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleGetHaikangAlarmArmInfo" :loading="haikangDeviceInfoLoading" icon="Refresh">Atualizar</el-button>
          </div>
        </el-tab-pane>

        <!-- aba de propriedades da câmera -->
        <el-tab-pane label="Propriedades da câmera" name="cameraInfo">
          <div class="tab-content-wrapper" v-loading="haikangDeviceInfoLoading">
            <div class="panel-header">
              <el-icon><Camera /></el-icon>
              <span>Propriedades da câmera</span>
            </div>
            <el-empty v-if="!haikangCameraInfo.success" description="Nenhuma propriedade de câmera"></el-empty>
            <div v-else>
              <el-empty v-if="!haikangCameraInfo.cameraList || haikangCameraInfo.cameraList.length === 0" description="Nenhuma informação de câmera"></el-empty>
              <el-table :data="haikangCameraInfo.cameraList" border size="small" style="width: 100%" v-else height="300">
                <el-table-column prop="channelId" label="Nº do canal" width="103"></el-table-column>
                <el-table-column prop="cameraName" label="Nome da câmera" width="150"></el-table-column>
                <el-table-column prop="cameraType" label="Tipo de câmera" width="124"></el-table-column>
                <el-table-column prop="online" label="Conectividade" width="117">
                  <template #default="{ row }">
                    <el-tag :type="row.online ? 'success' : 'warning'">{{ row.online ? 'Online' : 'Offline' }}</el-tag>
                  </template>
                </el-table-column>
                <el-table-column prop="status" label="Status" width="120">
                  <template #default="{ row }">
                    {{ row.statusDesc || row.status }}
                  </template>
                </el-table-column>
                <el-table-column prop="manufacturer" label="Fabricante" width="120"></el-table-column>
                <el-table-column prop="model" label="Modelo" width="150"></el-table-column>
                <el-table-column prop="ipAddress" label="Endereço IP" width="150"></el-table-column>
                <el-table-column prop="port" label="Porta" width="80"></el-table-column>
              </el-table>
            </div>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="haikangDeviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleGetHaikangCameraInfo" :loading="haikangDeviceInfoLoading" icon="Refresh">Atualizar</el-button>
          </div>
        </el-tab-pane>

        <!-- RTSP URL aba -->
        <el-tab-pane label="RTSP URL" name="rtspUrlInfo">
          <div class="tab-content-wrapper" v-loading="haikangDeviceInfoLoading">
            <div class="panel-header">
              <el-icon><Link /></el-icon>
              <span>RTSP URL</span>
            </div>
            <el-empty v-if="!haikangRtspUrlInfo.success" description="Nenhum RTSP Informações da URL"></el-empty>
            <div v-else>
              <div class="panel-section-title">RTSP URL:</div>
              <div class="flex items-center gap-2">
                <el-input v-model="haikangRtspUrlInfo.rtspUrl" disabled size="small" style="flex: 1;"></el-input>
                <el-button type="primary" size="small" @click="handleCopy(haikangRtspUrlInfo.rtspUrl)">Copiar</el-button>
              </div>
            </div>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="haikangDeviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleGetHaikangRtspUrlInfo" :loading="haikangDeviceInfoLoading" icon="Refresh">Atualizar</el-button>
          </div>
        </el-tab-pane>
      </el-tabs>
    </el-dialog>

    <!-- Informações do dispositivo Hikvision ISUP Modal -->
    <el-dialog title="Informações do dispositivo Hikvision ISUP" v-model="haikangIsupDeviceInfoDialogVisible" width="850px" append-to-body class="glass-dialog device-info-dialog">
      <el-tabs v-model="haikangIsupDeviceInfoTabActive" type="border-card" @tab-change="handleHaikangIsupDeviceInfoTabChange">
        <!-- aba de informações do dispositivo -->
        <el-tab-pane label="Informações do dispositivo" name="deviceInfo">
          <div class="device-info-dashboard" v-loading="haikangIsupDeviceInfoLoading">
            <el-empty v-if="!haikangIsupDeviceInfo.success" description="Nenhuma informação do dispositivo" />
            <template v-else>
              <div class="dashboard-header">
                <div class="dashboard-title">
                  <el-icon class="dashboard-icon"><Cpu /></el-icon>
                  <span>Informações básicas do dispositivo</span>
                </div>
                <div class="dashboard-badge" v-if="haikangIsupDeviceInfo.deviceName">
                  <el-icon><CollectionTag /></el-icon>
                  <span>{{ haikangIsupDeviceInfo.deviceName }}</span>
                </div>
              </div>
              <div class="info-cards-grid cols-3">
                <div class="info-card primary" style="animation-delay: 0.04s">
                  <div class="info-card-glow"></div>
                  <div class="info-card-icon"><el-icon><OfficeBuilding /></el-icon></div>
                  <div class="info-card-content">
                    <div class="info-card-label">Nome do dispositivo</div>
                    <div class="info-card-value">{{ haikangIsupDeviceInfo.deviceName || '-' }}</div>
                  </div>
                </div>
                <div class="info-card success" style="animation-delay: 0.07s">
                  <div class="info-card-glow"></div>
                  <div class="info-card-icon"><el-icon><SetUp /></el-icon></div>
                  <div class="info-card-content">
                    <div class="info-card-label">Tipo de dispositivo</div>
                    <div class="info-card-value">{{ haikangIsupDeviceInfo.deviceType || '-' }}</div>
                  </div>
                </div>
                <div class="info-card warning" style="animation-delay: 0.10s">
                  <div class="info-card-glow"></div>
                  <div class="info-card-icon"><el-icon><Medal /></el-icon></div>
                  <div class="info-card-content">
                    <div class="info-card-label">Nº de série</div>
                    <div class="info-card-value">{{ haikangIsupDeviceInfo.serialNumber || '-' }}</div>
                  </div>
                </div>
                <div class="info-card info" style="animation-delay: 0.13s">
                  <div class="info-card-glow"></div>
                  <div class="info-card-icon"><el-icon><Place /></el-icon></div>
                  <div class="info-card-content">
                    <div class="info-card-label">Endereço IP</div>
                    <div class="info-card-value">{{ haikangIsupDeviceInfo.ipAddress || '-' }}</div>
                  </div>
                </div>
                <div class="info-card danger" style="animation-delay: 0.16s">
                  <div class="info-card-glow"></div>
                  <div class="info-card-icon"><el-icon><VideoCamera /></el-icon></div>
                  <div class="info-card-content">
                    <div class="info-card-label">Total de canais</div>
                    <div class="info-card-value">{{ haikangIsupDeviceInfo.channelNum || '-' }}</div>
                  </div>
                </div>
                <div class="info-card teal" style="animation-delay: 0.19s">
                  <div class="info-card-glow"></div>
                  <div class="info-card-icon"><el-icon><VideoCamera /></el-icon></div>
                  <div class="info-card-content">
                    <div class="info-card-label">Canais analógicos</div>
                    <div class="info-card-value">{{ haikangIsupDeviceInfo.analogChanNum || '-' }}</div>
                  </div>
                </div>
                <div class="info-card purple" style="animation-delay: 0.22s">
                  <div class="info-card-glow"></div>
                  <div class="info-card-icon"><el-icon><Link /></el-icon></div>
                  <div class="info-card-content">
                    <div class="info-card-label">IP Qtd. de canais</div>
                    <div class="info-card-value">{{ haikangIsupDeviceInfo.ipChanNum || '-' }}</div>
                  </div>
                </div>
                <div class="info-card orange" style="animation-delay: 0.25s">
                  <div class="info-card-glow"></div>
                  <div class="info-card-icon"><el-icon><Monitor /></el-icon></div>
                  <div class="info-card-content">
                    <div class="info-card-label">Qtd. de discos</div>
                    <div class="info-card-value">{{ haikangIsupDeviceInfo.diskNum || '-' }}</div>
                  </div>
                </div>
                <div class="info-card pink" style="animation-delay: 0.28s">
                  <div class="info-card-glow"></div>
                  <div class="info-card-icon"><el-icon><Bell /></el-icon></div>
                  <div class="info-card-content">
                    <div class="info-card-label">Entradas de alarme</div>
                    <div class="info-card-value">{{ haikangIsupDeviceInfo.alarmInPortNum || '-' }}</div>
                  </div>
                </div>
                <div class="info-card cyan" style="animation-delay: 0.31s">
                  <div class="info-card-glow"></div>
                  <div class="info-card-icon"><el-icon><Bell /></el-icon></div>
                  <div class="info-card-content">
                    <div class="info-card-label">Saídas de alarme</div>
                    <div class="info-card-value">{{ haikangIsupDeviceInfo.alarmOutPortNum || '-' }}</div>
                  </div>
                </div>
              </div>
            </template>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="haikangIsupDeviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleRefreshHaikangIsupDeviceInfo" :loading="haikangIsupDeviceInfoLoading" icon="Refresh">Atualizar</el-button>
          </div>
        </el-tab-pane>
        
        <!-- aba de armazenamento -->
        <el-tab-pane label="Armazenamento" name="storageInfo" @tab-click="handleGetHaikangIsupStorageInfo">
          <div class="tab-content-wrapper" v-loading="haikangIsupDeviceInfoLoading">
            <div class="panel-header">
              <el-icon><Histogram /></el-icon>
              <span>Informações do dispositivo de armazenamento</span>
            </div>
            <el-empty v-if="!haikangIsupStorageInfo.diskList || haikangIsupStorageInfo.diskList.length === 0" description="Nenhum dispositivo de armazenamento"></el-empty>
            <el-collapse v-else accordion>
              <el-collapse-item v-for="(disk, index) in haikangIsupStorageInfo.diskList" :key="index" :title="'Disco ' + (disk.diskNo || index + 1)">
                <el-descriptions :column="2" border size="small">
                  <el-descriptions-item label="Nº do disco">{{ disk.diskNo || '-' }}</el-descriptions-item>
                  <el-descriptions-item label="Capacidade">{{ disk.capacity !== undefined ? disk.capacity + ' MB' : '-' }}</el-descriptions-item>
                  <el-descriptions-item label="Espaço livre">{{ disk.freeSpace !== undefined ? disk.freeSpace + ' MB' : '-' }}</el-descriptions-item>
                  <el-descriptions-item label="Espaço usado">{{ disk.usedSpace !== undefined ? disk.usedSpace + ' MB' : '-' }}</el-descriptions-item>
                  <el-descriptions-item label="Propriedade">{{ disk.attrDesc || disk.attr || '-' }}</el-descriptions-item>
                  <el-descriptions-item label="Nº do grupo">{{ disk.groupNo || '-' }}</el-descriptions-item>
                </el-descriptions>
              </el-collapse-item>
            </el-collapse>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="haikangIsupDeviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleGetHaikangIsupStorageInfo" :loading="haikangIsupDeviceInfoLoading" icon="Refresh">Atualizar</el-button>
          </div>
        </el-tab-pane>
        
        <!-- aba do cartão SD -->
        <el-tab-pane label="Cartão SD" name="sdCardInfo" @tab-click="handleGetHaikangIsupSdCardInfo">
          <div class="tab-content-wrapper" v-loading="haikangIsupDeviceInfoLoading">
            <div class="panel-header">
              <el-icon><Monitor /></el-icon>
              <span>Cartão SD</span>
            </div>
            <el-empty v-if="!haikangIsupSdCardInfo.success" description="Nenhuma informação do cartão SD" />
            <el-table v-else :data="haikangIsupSdCardInfo.sdCardList || []" border size="small" style="width: 100%" height="250">
              <el-table-column prop="sdCardCapacity" label="Capacidade(MB)" show-overflow-tooltip />
              <el-table-column prop="sdCardSpace" label="Espaço restante(MB)" show-overflow-tooltip />
            </el-table>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="haikangIsupDeviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleGetHaikangIsupSdCardInfo" :loading="haikangIsupDeviceInfoLoading" icon="Refresh">Atualizar</el-button>
          </div>
        </el-tab-pane>
        
        <!-- Informações de bitrate aba -->
        <el-tab-pane label="Informações de bitrate" name="bitrateInfo" @tab-click="handleGetHaikangIsupBitrateInfo">
          <div class="tab-content-wrapper" v-loading="haikangIsupDeviceInfoLoading">
            <div class="panel-header">
              <el-icon><VideoCamera /></el-icon>
              <span>Informações de bitrate</span>
            </div>
            <el-empty v-if="!haikangIsupBitrateInfo.success || !haikangIsupBitrateInfo.streamList || haikangIsupBitrateInfo.streamList.length === 0" description="Nenhuma informação de bitrate" />
            <el-table v-else :data="haikangIsupBitrateInfo.streamList" border style="width: 100%" height="250">
              <el-table-column prop="channel" label="Nº do canal" width="103" show-overflow-tooltip />
              <el-table-column prop="bitrate" label="Bitrate(kbps)" show-overflow-tooltip />
            </el-table>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="haikangIsupDeviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleGetHaikangIsupBitrateInfo" :loading="haikangIsupDeviceInfoLoading" icon="Refresh">Atualizar</el-button>
          </div>
        </el-tab-pane>
        
        <!-- aba de status da rede -->
        <el-tab-pane label="Status da rede" name="networkStatus" @tab-click="handleGetHaikangIsupNetworkStatusInfo">
          <div class="tab-content-wrapper" v-loading="haikangIsupDeviceInfoLoading">
            <div class="panel-header">
              <el-icon><Place /></el-icon>
              <span>Status da rede</span>
            </div>
            <el-empty v-if="!haikangIsupNetworkStatusInfo.success" description="Nenhuma informação de rede" />
            <div v-else>
              <el-descriptions :column="2" border style="margin-bottom: 20px;">
                <el-descriptions-item label="Conexões de clientes" v-if="haikangIsupNetworkStatusInfo.clientCount !== undefined">{{ haikangIsupNetworkStatusInfo.clientCount }}</el-descriptions-item>
                <el-descriptions-item label="Bitrate atual" v-if="haikangIsupNetworkStatusInfo.bitRate !== undefined">{{ haikangIsupNetworkStatusInfo.bitRate }} kbps</el-descriptions-item>
                <el-descriptions-item label="Bitrate total" v-if="haikangIsupNetworkStatusInfo.allBitRate !== undefined">{{ haikangIsupNetworkStatusInfo.allBitRate }} kbps</el-descriptions-item>
                <el-descriptions-item label="IP Conexões" v-if="haikangIsupNetworkStatusInfo.ipLinkNum !== undefined">{{ haikangIsupNetworkStatusInfo.ipLinkNum }}</el-descriptions-item>
              </el-descriptions>

              <div v-if="haikangIsupNetworkStatusInfo.clientList && haikangIsupNetworkStatusInfo.clientList.length > 0">
                <div class="panel-section-title">Clientes conectados:</div>
                <el-table :data="haikangIsupNetworkStatusInfo.clientList" border size="small" style="width: 100%" height="250">
                  <el-table-column prop="ip" label="Cliente IP" width="180" show-overflow-tooltip />
                  <el-table-column prop="username" label="Usuário" show-overflow-tooltip />
                </el-table>
              </div>
            </div>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="haikangIsupDeviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleGetHaikangIsupNetworkStatusInfo" :loading="haikangIsupDeviceInfoLoading" icon="Refresh">Atualizar</el-button>
          </div>
        </el-tab-pane>
        
        <!-- aba de versão do software -->
        <el-tab-pane label="Status do dispositivo" name="softwareVersion" @tab-click="handleGetHaikangIsupSoftwareVersionInfo">
          <div class="tab-content-wrapper" v-loading="haikangIsupDeviceInfoLoading">
            <div class="panel-header">
              <el-icon><InfoFilled /></el-icon>
              <span>Status do dispositivo</span>
            </div>
            <el-empty v-if="!haikangIsupSoftwareVersionInfo.success" description="Nenhuma informação de status" />
            <el-descriptions v-else :column="2" border>
              <el-descriptions-item label="Status do dispositivo">
                <el-tag :type="haikangIsupSoftwareVersionInfo.deviceStatic === 1 ? 'success' : 'warning'">{{ haikangIsupSoftwareVersionInfo.deviceStaticDesc || '--' }}</el-tag>
              </el-descriptions-item>
              <el-descriptions-item label="Saída local">
                <el-tag :type="haikangIsupSoftwareVersionInfo.localDisplay === 1 ? 'success' : 'warning'">{{ haikangIsupSoftwareVersionInfo.localDisplayDesc || '--' }}</el-tag>
              </el-descriptions-item>
            </el-descriptions>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="haikangIsupDeviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleGetHaikangIsupSoftwareVersionInfo" :loading="haikangIsupDeviceInfoLoading" icon="Refresh">Atualizar</el-button>
          </div>
        </el-tab-pane>
        
        <!-- aba de alimentação -->
        <el-tab-pane label="Alimentação" name="powerState" @tab-click="handleGetHaikangIsupPowerStateInfo">
          <div class="tab-content-wrapper" v-loading="haikangIsupDeviceInfoLoading">
            <div class="panel-header">
              <el-icon><SwitchButton /></el-icon>
              <span>Alimentação</span>
            </div>
            <el-empty v-if="!haikangIsupPowerStateInfo.success" description="Nenhuma informação de alimentação" />
            <el-descriptions v-else :column="2" border>
              <el-descriptions-item label="Status do dispositivo">
                <el-tag :type="haikangIsupPowerStateInfo.deviceStatic === 1 ? 'success' : 'warning'">{{ haikangIsupPowerStateInfo.deviceStaticDesc || '--' }}</el-tag>
              </el-descriptions-item>
              <el-descriptions-item label="Alimentação" v-if="haikangIsupPowerStateInfo.devicePowerStatus !== undefined">
                <el-tag :type="haikangIsupPowerStateInfo.devicePowerStatus === 1 ? 'success' : 'warning'">{{ haikangIsupPowerStateInfo.devicePowerStatus === 1 ? 'Normal' : 'Falha' }}</el-tag>
              </el-descriptions-item>
            </el-descriptions>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="haikangIsupDeviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleGetHaikangIsupPowerStateInfo" :loading="haikangIsupDeviceInfoLoading" icon="Refresh">Atualizar</el-button>
          </div>
        </el-tab-pane>
        
        <!-- aba de propriedades da câmera -->
        <el-tab-pane label="Propriedades da câmera" name="cameraInfo" @tab-click="handleGetHaikangIsupCameraInfo">
          <div class="tab-content-wrapper" v-loading="haikangIsupDeviceInfoLoading">
            <div class="panel-header">
              <el-icon><Camera /></el-icon>
              <span>Propriedades da câmera</span>
            </div>
            <el-empty v-if="!haikangIsupCameraInfo.success" description="Nenhuma propriedade de câmera" />
            <div v-else>
              <el-empty v-if="!haikangIsupCameraInfo.cameraList || haikangIsupCameraInfo.cameraList.length === 0" description="Nenhuma informação de câmera" />
              <el-table :data="haikangIsupCameraInfo.cameraList" border size="small" style="width: 100%" v-else height="300">
                <el-table-column prop="channelId" label="Nº do canal" width="103" show-overflow-tooltip />
                <el-table-column prop="cameraName" label="Nome da câmera" width="150" show-overflow-tooltip />
                <el-table-column prop="cameraType" label="Tipo de câmera" width="150" show-overflow-tooltip />
                <el-table-column prop="online" label="Conectividade" width="117">
                  <template #default="{ row }">
                    <el-tag :type="row.online ? 'success' : 'warning'">{{ row.online ? 'Online' : 'Offline' }}</el-tag>
                  </template>
                </el-table-column>
                <el-table-column prop="status" label="Status" width="100">
                  <template #default="{ row }">
                    {{ row.statusDesc || row.status }}
                  </template>
                </el-table-column>
                <el-table-column prop="manufacturer" label="Fabricante" width="120" show-overflow-tooltip />
                <el-table-column prop="model" label="Modelo" width="120" show-overflow-tooltip />
                <el-table-column prop="serialNumber" label="Nº de série" width="150" show-overflow-tooltip />
              </el-table>
            </div>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="haikangIsupDeviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleGetHaikangIsupCameraInfo" :loading="haikangIsupDeviceInfoLoading" icon="Refresh">Atualizar</el-button>
          </div>
        </el-tab-pane>
        
        <!-- Configuração do dispositivo aba -->
        <el-tab-pane label="Configuração do dispositivo" name="deviceConfig" @tab-click="handleGetHaikangIsupDeviceConfig">
          <div class="tab-content-wrapper" v-loading="haikangIsupDeviceInfoLoading">
            <div class="panel-header">
              <el-icon><SetUp /></el-icon>
              <span>Configuração do dispositivo</span>
            </div>
            <el-empty v-if="!haikangIsupDeviceConfig.success" description="Nenhuma configuração do dispositivo" />
            <div v-else style="margin-top: 20px;">
              <!-- Informações básicas （ somente leitura ） -->
              <div style="margin-bottom: 20px;">
                <div class="panel-section-title">Informações básicas</div>
                <el-descriptions :column="2" border size="small">
                  <el-descriptions-item label="Modelo">{{ haikangIsupDeviceConfig.model || '-' }}</el-descriptions-item>
                  <el-descriptions-item label="Nº de série">{{ haikangIsupDeviceConfig.serialNumber || '-' }}</el-descriptions-item>
                  <el-descriptions-item label="Endereço MAC">{{ haikangIsupDeviceConfig.macAddress || '-' }}</el-descriptions-item>
                  <el-descriptions-item label="Tipo de dispositivo">{{ haikangIsupDeviceConfig.deviceType || '-' }}</el-descriptions-item>
                  <el-descriptions-item label="Fabricante">{{ haikangIsupDeviceConfig.manufacturer || '-' }}</el-descriptions-item>
                  <el-descriptions-item label="Versão do firmware">{{ haikangIsupDeviceConfig.firmwareVersion || '-' }}</el-descriptions-item>
                </el-descriptions>
              </div>
              
              <!-- pode Editar configuração -->
              <div style="margin-bottom: 20px;">
                <div class="panel-section-title">Configuração do dispositivo</div>
                <el-form :model="haikangIsupDeviceConfig" label-width="120px">
                  <el-form-item label="Nome do dispositivo">
                    <el-input v-model="haikangIsupDeviceConfig.deviceName" placeholder="Digite o nome do dispositivo" />
                  </el-form-item>
                  <el-form-item label="Descrição do dispositivo">
                    <el-input v-model="haikangIsupDeviceConfig.deviceDescription" type="textarea" :rows="2" placeholder="Digite a descrição do dispositivo" />
                  </el-form-item>
                  <el-form-item label="Localização do dispositivo">
                    <el-input v-model="haikangIsupDeviceConfig.deviceLocation" placeholder="Digite a localização do dispositivo" />
                  </el-form-item>
                  <el-form-item label="Contato do sistema">
                    <el-input v-model="haikangIsupDeviceConfig.systemContact" placeholder="Digite o contato do sistema" />
                  </el-form-item>
                </el-form>
              </div>
            </div>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="haikangIsupDeviceInfoDialogVisible = false">Fechar</el-button>
            <el-button @click="handleGetHaikangIsupDeviceConfig" :loading="haikangIsupDeviceInfoLoading" icon="Refresh">Atualizar</el-button>
            <el-button type="primary" @click="handleSetHaikangIsupDeviceConfig" :loading="haikangIsupDeviceInfoLoading" icon="Edit">Salvar configuração</el-button>
          </div>
        </el-tab-pane>

        <!-- Versões aba -->
        <el-tab-pane label="Versões" name="versionInfo" @tab-click="handleGetHaikangIsupVersionInfo">
          <div class="tab-content-wrapper" v-loading="haikangIsupDeviceInfoLoading">
            <div class="panel-header">
              <el-icon><InfoFilled /></el-icon>
              <span>Versões</span>
            </div>
            <el-empty v-if="!haikangIsupVersionInfo.success" description="Nenhuma informação de versão" />
            <el-descriptions v-else :column="1" border>
              <el-descriptions-item label="Versão do software">{{ haikangIsupVersionInfo.softwareVersion || '-' }}</el-descriptions-item>
              <el-descriptions-item label="Versão do codificador">{{ haikangIsupVersionInfo.encodeVersion || '-' }}</el-descriptions-item>
              <el-descriptions-item label="Versão do painel">{{ haikangIsupVersionInfo.panelVersion || '-' }}</el-descriptions-item>
              <el-descriptions-item label="Versão do hardware">{{ haikangIsupVersionInfo.hardwareVersion || '-' }}</el-descriptions-item>
            </el-descriptions>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="haikangIsupDeviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleGetHaikangIsupVersionInfo" :loading="haikangIsupDeviceInfoLoading" icon="Refresh">Atualizar</el-button>
          </div>
        </el-tab-pane>



        <!-- Status do sistema aba -->
        <el-tab-pane label="Status do sistema" name="systemStatus" @tab-click="handleGetHaikangIsupSystemStatus">
          <div class="tab-content-wrapper" v-loading="haikangIsupDeviceInfoLoading">
            <div class="panel-header">
              <el-icon><Cpu /></el-icon>
              <span>Status do sistema</span>
            </div>
            <el-empty v-if="!haikangIsupSystemStatusInfo.success" description="Nenhuma informação de status" />
            <div v-else>
              <el-descriptions :column="2" border style="margin-bottom: 20px;">
                <el-descriptions-item label="Hora atual do dispositivo">{{ haikangIsupSystemStatusInfo.currentDeviceTime || '-' }}</el-descriptions-item>
                <el-descriptions-item label="Tempo ligado">{{ haikangIsupSystemStatusInfo.deviceUpTime !== undefined ? haikangIsupSystemStatusInfo.deviceUpTime + ' s' : '-' }}</el-descriptions-item>
              </el-descriptions>

              <div v-if="haikangIsupSystemStatusInfo.cpuList && haikangIsupSystemStatusInfo.cpuList.length > 0" style="margin-bottom: 20px;">
                <div class="panel-section-title">CPU Informações:</div>
                <el-table :data="haikangIsupSystemStatusInfo.cpuList" border size="small" style="width: 100%">
                  <el-table-column prop="cpuUtilization" label="CPU Uso(%)">
                    <template #default="{ row }">
                      <el-progress :percentage="row.cpuUtilization || 0" :color="getProgressColor(row.cpuUtilization)"></el-progress>
                    </template>
                  </el-table-column>
                </el-table>
              </div>

              <div v-if="haikangIsupSystemStatusInfo.memoryList && haikangIsupSystemStatusInfo.memoryList.length > 0" style="margin-bottom: 20px;">
                <div class="panel-section-title">Memória:</div>
                <el-table :data="haikangIsupSystemStatusInfo.memoryList" border size="small" style="width: 100%">
                  <el-table-column prop="memoryDescription" label="Descrição" width="150" show-overflow-tooltip />
                  <el-table-column prop="memoryUsage" label="Memória usada(MB)" width="150" show-overflow-tooltip />
                  <el-table-column prop="memoryAvailable" label="Memória livre(MB)" width="150" show-overflow-tooltip />
                  <el-table-column label="Uso">
                    <template #default="{ row }">
                      <el-progress v-if="row.memoryUsage !== undefined && row.memoryAvailable !== undefined" :percentage="Math.round((row.memoryUsage / (row.memoryUsage + row.memoryAvailable)) * 100) || 0" :color="getProgressColor(Math.round((row.memoryUsage / (row.memoryUsage + row.memoryAvailable)) * 100))"></el-progress>
                      <span v-else>-</span>
                    </template>
                  </el-table-column>
                </el-table>
              </div>

              <div v-if="haikangIsupSystemStatusInfo.netPortStatusList && haikangIsupSystemStatusInfo.netPortStatusList.length > 0">
                <div class="panel-section-title">Status das portas de rede:</div>
                <el-table :data="haikangIsupSystemStatusInfo.netPortStatusList" border size="small" style="width: 100%">
                  <el-table-column prop="id" label="Índice" width="100" show-overflow-tooltip />
                  <el-table-column prop="netPortDescription" label="Descrição da porta" width="153" show-overflow-tooltip />
                  <el-table-column prop="linkStatus" label="Status da conexão" width="150">
                    <template #default="{ row }">
                      <el-tag :type="row.linkStatus === 'connected' ? 'success' : 'warning'">{{ row.linkStatus === 'connected' ? 'Conectado' : 'Desconectado' }}</el-tag>
                    </template>
                  </el-table-column>
                </el-table>
              </div>
            </div>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="haikangIsupDeviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleGetHaikangIsupSystemStatus" :loading="haikangIsupDeviceInfoLoading" icon="Refresh">Atualizar</el-button>
          </div>
        </el-tab-pane>
        
        <!-- Atualização remota aba -->
        <el-tab-pane label="Atualização remota" name="remoteUpgrade">
          <div class="tab-content-wrapper">
            <div class="panel-header">
              <el-icon><Tools /></el-icon>
              <span>Atualização remota</span>
            </div>
            <el-form :model="haikangIsupUpgradeForm" label-width="120px" style="margin-top: 20px;">
              <el-form-item label="FTPIP do servidor">
                <el-input v-model="haikangIsupUpgradeForm.ftpServerIp" placeholder="Digite FTPIP do servidor Endereço" />
              </el-form-item>
              <el-form-item label="FTP Porta do servidor">
                <el-input-number v-model="haikangIsupUpgradeForm.ftpServerPort" :min="1" :max="65535" style="width: 100%" />
              </el-form-item>
              <el-form-item label="FTP Conta">
                <el-input v-model="haikangIsupUpgradeForm.ftpAccount" placeholder="Digite FTP Conta" />
              </el-form-item>
              <el-form-item label="FTP Senha">
                <el-input v-model="haikangIsupUpgradeForm.ftpPassword" type="password" placeholder="Digite FTP Senha" show-password />
              </el-form-item>
              <el-form-item label="Nome do arquivo de atualização">
                <el-input v-model="haikangIsupUpgradeForm.fileName" placeholder="Digite o nome do arquivo de atualização, ex.: digicap.dav" />
              </el-form-item>
              <el-form-item label="Nº do canal">
                <el-input-number v-model="haikangIsupUpgradeForm.channel" :min="0" style="width: 100%" />
              </el-form-item>
            </el-form>
            
            <div v-if="haikangIsupUpgradeResult.success" style="margin-top: 20px;">
              <div class="panel-section-title">Resultado da atualização:</div>
              <el-descriptions :column="1" border>
                <el-descriptions-item label="Mensagem">{{ haikangIsupUpgradeResult.message }}</el-descriptions-item>
                <el-descriptions-item v-if="haikangIsupUpgradeResult.upgradeResult" label="Resposta da atualização">{{ haikangIsupUpgradeResult.upgradeResult }}</el-descriptions-item>
              </el-descriptions>
              
              <div v-if="haikangIsupUpgradeResult.beforeInfo && haikangIsupUpgradeResult.beforeInfo.success" style="margin-top: 20px;">
                <div class="panel-section-title">Versão anterior:</div>
                <el-descriptions :column="2" border>
                  <el-descriptions-item label="Modelo">{{ haikangIsupUpgradeResult.beforeInfo.model || '-' }}</el-descriptions-item>
                  <el-descriptions-item label="Nº de série">{{ haikangIsupUpgradeResult.beforeInfo.serialNumber || '-' }}</el-descriptions-item>
                  <el-descriptions-item label="Versão do firmware">{{ haikangIsupUpgradeResult.beforeInfo.firmwareVersion || '-' }}</el-descriptions-item>
                  <el-descriptions-item label="Nome do dispositivo">{{ haikangIsupUpgradeResult.beforeInfo.deviceName || '-' }}</el-descriptions-item>
                </el-descriptions>
              </div>
            </div>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="haikangIsupDeviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleHaikangIsupUpgrade" :loading="haikangIsupUpgradeLoading" icon="Tools">Atualizar</el-button>
          </div>
        </el-tab-pane>
        

      </el-tabs>
    </el-dialog>

    <SelectMapPosition ref="selectMapPositionRef" @onSubmit="selectMapPositionSubmit"></SelectMapPosition>
    <ChannelCode ref="channelCodeRef" @handleOk="channelCodeOk"></ChannelCode>
    <DeviceSnapshotDialog ref="snapshotDialogRef"></DeviceSnapshotDialog>

    <!-- GB28181 Atualizar dispositivos diálogo de progresso -->
    <el-dialog
      v-model="refreshProgressDialogVisible"
      width="400px"
      title="Atualizar dispositivos"
      append-to-body
      :close-on-click-modal="false"
      :close-on-press-escape="false"
      class="refresh-progress-dialog"
      :show-close="false"
    >
      <div class="refresh-progress-center">
        <div class="refresh-header">
          <div class="refresh-icon-wrapper">
            <el-icon class="refresh-icon" :class="{ spinning: refreshProgress < 100 }"><Refresh /></el-icon>
          </div>
          <h3 class="refresh-title">{{ refreshProgress < 100 ? 'Atualizando dispositivos' : 'Atualização concluída' }}</h3>
        </div>
        
        <div class="progress-circle-wrapper">
          <el-progress
            type="circle"
            :percentage="refreshProgress"
            :stroke-width="10"
            :width="180"
            :color="refreshProgressColor"
            :format="() => ''"
          />
          <div class="progress-percent">
            <span class="percent-num">{{ refreshProgress }}</span>
            <span class="percent-unit">%</span>
          </div>
        </div>
        
        <div class="refresh-steps">
          <div class="step-item" :class="{ active: true, completed: refreshProgress >= 30 }">
            <el-icon class="step-icon">
              <component :is="refreshProgress >= 30 ? 'CircleCheck' : 'Connection'" />
            </el-icon>
            <span class="step-text">Conexão do dispositivo</span>
          </div>
          <div class="step-divider"></div>
          <div class="step-item" :class="{ active: refreshProgress >= 30, completed: refreshProgress >= 70 }">
            <el-icon class="step-icon">
              <component :is="refreshProgress >= 70 ? 'CircleCheck' : 'Monitor'" />
            </el-icon>
            <span class="step-text">Sincronização de status</span>
          </div>
          <div class="step-divider"></div>
          <div class="step-item" :class="{ active: refreshProgress >= 70, completed: refreshProgress >= 100 }">
            <el-icon class="step-icon">
              <component :is="refreshProgress >= 100 ? 'CircleCheck' : 'CollectionTag'" />
            </el-icon>
            <span class="step-text">Atualização de canais</span>
          </div>
        </div>
        
        <div class="refresh-tip" v-if="refreshProgress < 100">
          <p class="tip-content">Comunicando com o dispositivo, aguarde...</p>
        </div>
      </div>
    </el-dialog>

    <!-- GB28181 diálogo de controle de gravação -->
    <el-dialog
      v-model="recordDialogVisible"
      width="500px"
      title="Controle de gravação"
      append-to-body
    >
      <el-form :model="recordDialogForm" label-width="150px">
        <el-form-item label="ID do canal">
          <el-input v-model="recordDialogForm.channelId" disabled />
        </el-form-item>
        <el-form-item label="Comando de gravação">
          <el-select v-model="recordDialogForm.recordCmd" placeholder="Selecione o comando de gravação">
            <el-option label="Parar gravação" value="0" />
            <el-option label="Iniciar gravação" value="1" />
            <el-option label="Gravação programada" value="2" />
          </el-select>
        </el-form-item>
        <el-form-item label="Tipo de stream">
          <el-select v-model="recordDialogForm.streamNumber" placeholder="Selecione o tipo de stream">
            <el-option label="Stream principal" :value="0" />
            <el-option label="Stream secundário 1" :value="1" />
            <el-option label="Stream secundário 2" :value="2" />
            <el-option label="Stream secundário 3" :value="3" />
          </el-select>
        </el-form-item>
      </el-form>
      <template #footer>
        <div class="dialog-footer">
          <el-button @click="recordDialogVisible = false">Cancelar</el-button>
          <el-button type="primary" @click="submitRecordControl">Confirmar</el-button>
        </div>
      </template>
    </el-dialog>

    <!-- GB28181 diálogo de informações do dispositivo -->
    <el-dialog title="Informações do dispositivo" v-model="gb28181DeviceInfoDialogVisible" width="850px" append-to-body class="glass-dialog device-info-dialog">
      <el-tabs v-model="gb28181DeviceInfoTabActive" type="border-card" @tab-change="handleTabChange">
        <!-- aba de informações do dispositivo -->
        <el-tab-pane label="Informações do dispositivo" name="deviceInfo">
          <div class="device-info-dashboard" v-loading="gb28181DeviceInfoLoading">
            <div class="dashboard-header">
              <div class="dashboard-title">
                <el-icon class="dashboard-icon"><Cpu /></el-icon>
                <span>Informações básicas do dispositivo</span>
              </div>
              <div class="dashboard-badge" v-if="gb28181DeviceInfo.sn">
                <el-icon><CollectionTag /></el-icon>
                <span>{{ gb28181DeviceInfo.sn }}</span>
              </div>
            </div>
            <div class="info-cards-grid">
              <div class="info-card primary" style="animation-delay: 0.04s">
                <div class="info-card-glow"></div>
                <div class="info-card-icon"><el-icon><Medal /></el-icon></div>
                <div class="info-card-content">
                  <div class="info-card-label">ID do dispositivo</div>
                  <div class="info-card-value">{{ gb28181DeviceInfo.deviceId || '-' }}</div>
                </div>
              </div>
              <div class="info-card success" style="animation-delay: 0.08s">
                <div class="info-card-glow"></div>
                <div class="info-card-icon"><el-icon><VideoCamera /></el-icon></div>
                <div class="info-card-content">
                  <div class="info-card-label">Nome do dispositivo</div>
                  <div class="info-card-value">{{ gb28181DeviceInfo.deviceName || '-' }}</div>
                </div>
              </div>
              <div class="info-card info" style="animation-delay: 0.12s">
                <div class="info-card-glow"></div>
                <div class="info-card-icon"><el-icon><OfficeBuilding /></el-icon></div>
                <div class="info-card-content">
                  <div class="info-card-label">Fabricante</div>
                  <div class="info-card-value">{{ gb28181DeviceInfo.manufacturer || '-' }}</div>
                </div>
              </div>
              <div class="info-card warning" style="animation-delay: 0.16s">
                <div class="info-card-glow"></div>
                <div class="info-card-icon"><el-icon><SetUp /></el-icon></div>
                <div class="info-card-content">
                  <div class="info-card-label">Modelo</div>
                  <div class="info-card-value">{{ gb28181DeviceInfo.model || '-' }}</div>
                </div>
              </div>
              <div class="info-card danger" style="animation-delay: 0.2s">
                <div class="info-card-glow"></div>
                <div class="info-card-icon"><el-icon><Odometer /></el-icon></div>
                <div class="info-card-content">
                  <div class="info-card-label">Versão do firmware</div>
                  <div class="info-card-value">{{ gb28181DeviceInfo.firmware || '-' }}</div>
                </div>
              </div>
              <div class="info-card teal" style="animation-delay: 0.24s">
                <div class="info-card-glow"></div>
                <div class="info-card-icon"><el-icon><Monitor /></el-icon></div>
                <div class="info-card-content">
                  <div class="info-card-label">Tipo de dispositivo</div>
                  <div class="info-card-value">{{ gb28181DeviceInfo.deviceType || '-' }}</div>
                </div>
              </div>
              <div class="info-card purple" style="animation-delay: 0.28s">
                <div class="info-card-glow"></div>
                <div class="info-card-icon"><el-icon><CollectionTag /></el-icon></div>
                <div class="info-card-content">
                  <div class="info-card-label">Qtd. de canais</div>
                  <div class="info-card-value">
                    {{ (gb28181DeviceInfo.channel !== null ? gb28181DeviceInfo.channel : gb28181DeviceInfo.maxCamera) || '-' }}
                  </div>
                </div>
              </div>
              <div class="info-card orange" style="animation-delay: 0.32s">
                <div class="info-card-glow"></div>
                <div class="info-card-icon"><el-icon><Warning /></el-icon></div>
                <div class="info-card-content">
                  <div class="info-card-label">Máx. de alarmes</div>
                  <div class="info-card-value">{{ gb28181DeviceInfo.maxAlarm !== null ? gb28181DeviceInfo.maxAlarm : '-' }}</div>
                </div>
              </div>
            </div>

            <!-- Informações adicionais -->
            <div v-if="gb28181DeviceInfo.extraInfo && gb28181DeviceInfo.extraInfo.length > 0" style="margin-top: 20px;">
              <h4 style="margin-bottom: 10px;">Informações adicionais</h4>
              <div v-for="(info, index) in gb28181DeviceInfo.extraInfo" :key="index" class="extra-info-item">
                {{ info }}
              </div>
            </div>
          </div>
        </el-tab-pane>
        <!-- Status do dispositivo aba -->
        <el-tab-pane label="Status do dispositivo" name="deviceStatus">
          <div class="device-info-dashboard" v-loading="gb28181DeviceInfoLoading">
            <div class="dashboard-header">
              <div class="dashboard-title">
                <el-icon class="dashboard-icon"><Cpu /></el-icon>
                <span>Status do dispositivo</span>
              </div>
              <div class="dashboard-badge" v-if="gb28181DeviceStatus.sn">
                <el-icon><CollectionTag /></el-icon>
                <span>{{ gb28181DeviceStatus.sn }}</span>
              </div>
            </div>
            <div class="info-cards-grid">
              <div class="info-card primary" style="animation-delay: 0.04s">
                <div class="info-card-glow"></div>
                <div class="info-card-icon"><el-icon><Medal /></el-icon></div>
                <div class="info-card-content">
                  <div class="info-card-label">ID do dispositivo</div>
                  <div class="info-card-value">{{ gb28181DeviceStatus.deviceId || '-' }}</div>
                </div>
              </div>
              <div class="info-card success" style="animation-delay: 0.08s">
                <div class="info-card-glow"></div>
                <div class="info-card-icon"><el-icon><VideoCamera /></el-icon></div>
                <div class="info-card-content">
                  <div class="info-card-label">Conectividade</div>
                  <div class="info-card-value">
                    <el-tag v-if="gb28181DeviceStatus.online === 'ONLINE'" type="success">Online</el-tag>
                    <el-tag v-else-if="gb28181DeviceStatus.online === 'OFFLINE'" type="danger">Offline</el-tag>
                    <span v-else>{{ gb28181DeviceStatus.online || '-' }}</span>
                  </div>
                </div>
              </div>
              <div class="info-card info" style="animation-delay: 0.12s">
                <div class="info-card-glow"></div>
                <div class="info-card-icon"><el-icon><Position /></el-icon></div>
                <div class="info-card-content">
                  <div class="info-card-label">Status do dispositivo</div>
                  <div class="info-card-value">
                    <el-tag v-if="gb28181DeviceStatus.status === 'OK'" type="success">Normal</el-tag>
                    <el-tag v-else-if="gb28181DeviceStatus.status" type="danger">Falha</el-tag>
                    <span v-else>{{ gb28181DeviceStatus.status || '-' }}</span>
                  </div>
                </div>
              </div>
              <div class="info-card warning" style="animation-delay: 0.16s">
                <div class="info-card-glow"></div>
                <div class="info-card-icon"><el-icon><Clock /></el-icon></div>
                <div class="info-card-content">
                  <div class="info-card-label">Hora do dispositivo</div>
                  <div class="info-card-value">{{ gb28181DeviceStatus.deviceTime || '-' }}</div>
                </div>
              </div>
              <div class="info-card danger" style="animation-delay: 0.2s">
                <div class="info-card-glow"></div>
                <div class="info-card-icon"><el-icon><Link /></el-icon></div>
                <div class="info-card-content">
                  <div class="info-card-label">Status da codificação</div>
                  <div class="info-card-value">
                    <el-tag v-if="gb28181DeviceStatus.encode === 'ON'" type="success">Ativar</el-tag>
                    <el-tag v-else-if="gb28181DeviceStatus.encode === 'OFF'" type="info">Fechar</el-tag>
                    <span v-else>{{ gb28181DeviceStatus.encode || '-' }}</span>
                  </div>
                </div>
              </div>
              <div class="info-card teal" style="animation-delay: 0.24s">
                <div class="info-card-glow"></div>
                <div class="info-card-icon"><el-icon><CollectionTag /></el-icon></div>
                <div class="info-card-content">
                  <div class="info-card-label">Status da gravação</div>
                  <div class="info-card-value">
                    <el-tag v-if="gb28181DeviceStatus.record === 'ON'" type="success">Gravando</el-tag>
                    <el-tag v-else-if="gb28181DeviceStatus.record === 'OFF'" type="info">Sem gravação</el-tag>
                    <span v-else>{{ gb28181DeviceStatus.record || '-' }}</span>
                  </div>
                </div>
              </div>
            </div>
            
            <!-- Motivo da falha -->
            <div v-if="gb28181DeviceStatus.reason" style="margin-top: 20px;">
              <el-alert
                title="Motivo da falha"
                type="warning"
                :closable="false"
                :description="gb28181DeviceStatus.reason"
              />
            </div>
            
            <!-- Alarme Status Lista -->
            <div v-if="gb28181DeviceStatus.alarmStatus && gb28181DeviceStatus.alarmStatus.length > 0" style="margin-top: 20px;">
              <h4 style="margin-bottom: 10px;">Status dos dispositivos de alarme</h4>
              <el-table :data="gb28181DeviceStatus.alarmStatus" border style="width: 100%;">
                <el-table-column prop="deviceId" label="ID do dispositivo" show-overflow-tooltip />
                <el-table-column prop="dutyStatus" label="Status">
                  <template #default="scope">
                    <el-tag v-if="scope.row.dutyStatus === 'ONDUTY'" type="success">Presente</el-tag>
                    <el-tag v-else-if="scope.row.dutyStatus === 'OFFDUTY'" type="info">Ausente</el-tag>
                    <el-tag v-else-if="scope.row.dutyStatus === 'ALARM'" type="danger">Alarme</el-tag>
                    <span v-else>{{ scope.row.dutyStatus }}</span>
                  </template>
                </el-table-column>
              </el-table>
            </div>

            <!-- Informações adicionais -->
            <div v-if="gb28181DeviceStatus.extraInfo && gb28181DeviceStatus.extraInfo.length > 0" style="margin-top: 20px;">
              <h4 style="margin-bottom: 10px;">Informações adicionais</h4>
              <div v-for="(info, index) in gb28181DeviceStatus.extraInfo" :key="index" class="extra-info-item">
                {{ info }}
              </div>
            </div>
          </div>
        </el-tab-pane>
        <!-- Gerenciamento do cartão SD aba -->
        <el-tab-pane label="Gerenciamento do cartão SD" name="sdCard">
          <div class="device-info-dashboard" v-loading="gb28181DeviceInfoLoading">
            <div class="dashboard-header">
              <div class="dashboard-title">
                <el-icon class="dashboard-icon"><SetUp /></el-icon>
                <span>Gerenciamento do cartão SD</span>
              </div>
            </div>
            
            <el-form :model="gb28181SdCardForm" label-width="120px" class="data-form" style="margin-top: 20px; padding: 20px;">
              <el-form-item label="Nº do cartão SD">
                <el-input-number v-model="gb28181SdCardForm.sdCardId" :min="0" style="width: 100%;" />
                <div style="font-size: 12px; color: #909399; margin-top: 5px;">0 para todos os cartões</div>
              </el-form-item>
            </el-form>
            
            <div v-if="gb28181SdCardInfo && Object.keys(gb28181SdCardInfo).length > 0" style="margin-top: 20px; padding: 0 20px;">
              <div class="panel-section-title" style="font-weight: bold; font-size: 16px; margin-bottom: 15px;">Status do cartão SD:</div>
              <el-descriptions :column="2" border size="small">
                <el-descriptions-item label="Status" v-if="gb28181SdCardInfo.status !== undefined">
                  <el-tag :type="gb28181SdCardInfo.status === 1 ? 'success' : 'info'">
                    {{ gb28181SdCardInfo.statusDesc || (gb28181SdCardInfo.status === 1 ? 'Normal' : 'Falha') }}
                  </el-tag>
                </el-descriptions-item>
                <el-descriptions-item label="Capacidade total" v-if="gb28181SdCardInfo.totalSpace !== undefined">
                  {{ gb28181SdCardInfo.totalSpace }}
                </el-descriptions-item>
                <el-descriptions-item label="Espaço livre" v-if="gb28181SdCardInfo.freeSpace !== undefined">
                  {{ gb28181SdCardInfo.freeSpace }}
                </el-descriptions-item>
                <el-descriptions-item label="Espaço usado" v-if="gb28181SdCardInfo.usedSpace !== undefined">
                  {{ gb28181SdCardInfo.usedSpace }}
                </el-descriptions-item>
              </el-descriptions>
            </div>
          </div>
        </el-tab-pane>
      </el-tabs>
      <div class="dialog-footer" style="margin-top: 20px;">
        <el-button @click="gb28181DeviceInfoDialogVisible = false">Fechar</el-button>
        <el-button type="primary" @click="handleRefreshCurrentTab" :loading="gb28181DeviceInfoLoading" icon="Refresh">Atualizar</el-button>
        <el-button type="primary" v-if="gb28181DeviceInfoTabActive === 'sdCard'" @click="handleQueryGb28181SdCardStatus" :loading="gb28181DeviceInfoLoading" icon="Refresh">Consultar status</el-button>
        <el-button type="danger" v-if="gb28181DeviceInfoTabActive === 'sdCard'" @click="handleFormatGb28181SdCard" :loading="gb28181DeviceInfoLoading" icon="Tools">Formatar</el-button>
      </div>
    </el-dialog>

    <!-- Dispositivo ONVIF Informações diálogo -->
    <el-dialog title="Dispositivo ONVIF Informações" v-model="onvifDeviceInfoDialogVisible" width="850px" append-to-body class="glass-dialog device-info-dialog">
      <el-tabs v-model="onvifDeviceInfoTabActive" type="border-card" @tab-change="handleOnvifTabChange">
        <!-- aba de informações do dispositivo -->
        <el-tab-pane label="Informações do dispositivo" name="deviceInfo">
          <div class="device-info-dashboard" v-loading="onvifDeviceInfoLoading">
            <el-empty v-if="!onvifDeviceInfo.success" description="Nenhuma informação do dispositivo" />
            <template v-else>
              <div class="dashboard-header">
                <div class="dashboard-title">
                  <el-icon class="dashboard-icon"><Cpu /></el-icon>
                  <span>Informações básicas do dispositivo</span>
                </div>
              </div>
              <div class="info-cards-grid cols-3">
                <div class="info-card primary" style="animation-delay: 0.04s">
                  <div class="info-card-glow"></div>
                  <div class="info-card-icon"><el-icon><OfficeBuilding /></el-icon></div>
                  <div class="info-card-content">
                    <div class="info-card-label">Fabricante</div>
                    <div class="info-card-value">{{ onvifDeviceInfo.manufacturer || '-' }}</div>
                  </div>
                </div>
                <div class="info-card success" style="animation-delay: 0.07s">
                  <div class="info-card-glow"></div>
                  <div class="info-card-icon"><el-icon><SetUp /></el-icon></div>
                  <div class="info-card-content">
                    <div class="info-card-label">Modelo</div>
                    <div class="info-card-value">{{ onvifDeviceInfo.model || '-' }}</div>
                  </div>
                </div>
                <div class="info-card warning" style="animation-delay: 0.10s">
                  <div class="info-card-glow"></div>
                  <div class="info-card-icon"><el-icon><Medal /></el-icon></div>
                  <div class="info-card-content">
                    <div class="info-card-label">Versão do firmware</div>
                    <div class="info-card-value">{{ onvifDeviceInfo.firmwareVersion || '-' }}</div>
                  </div>
                </div>
                <div class="info-card info" style="animation-delay: 0.13s">
                  <div class="info-card-glow"></div>
                  <div class="info-card-icon"><el-icon><VideoCamera /></el-icon></div>
                  <div class="info-card-content">
                    <div class="info-card-label">Profile Quantidade</div>
                    <div class="info-card-value">{{ onvifDeviceInfo.profileCount || '-' }}</div>
                  </div>
                </div>
              </div>

              <!-- Endereço do stream Informações -->
              <div v-if="onvifDeviceInfo.streamUris && onvifDeviceInfo.streamUris.length > 0" style="margin-top: 30px;">
                <div class="panel-header">
                  <el-icon><Link /></el-icon>
                  <span>Endereço do stream</span>
                </div>
                <el-table :data="onvifDeviceInfo.streamUris" border size="small" style="width: 100%; margin-top: 15px;">
                  <el-table-column prop="type" label="Tipo" width="150">
                    <template #default="{ row }">
                      <el-tag v-if="row.type === 'main'" type="primary">Stream principal</el-tag>
                      <el-tag v-else-if="row.type === 'sub'" type="success">Stream secundário</el-tag>
                      <el-tag v-else>{{ row.type || '-' }}</el-tag>
                    </template>
                  </el-table-column>
                  <el-table-column prop="uri" label="Endereço">
                    <template #default="{ row }">
                      <el-input :value="row.uri || '-'" readonly size="small">
                        <template #append>
                          <el-button @click="handleCopy(row.uri)" icon="DocumentCopy">Copiar</el-button>
                        </template>
                      </el-input>
                    </template>
                  </el-table-column>
                </el-table>
              </div>

              <!-- Profile Informações -->
              <div v-if="onvifDeviceInfo.profiles && onvifDeviceInfo.profiles.length > 0" style="margin-top: 30px;">
                <div class="panel-header">
                  <el-icon><VideoCamera /></el-icon>
                  <span>Profiles</span>
                </div>
                <el-table :data="onvifDeviceInfo.profiles" border size="small" style="width: 100%; margin-top: 15px;">
                  <el-table-column prop="token" label="Token" width="250" show-overflow-tooltip />
                  <el-table-column prop="name" label="Nome" show-overflow-tooltip />
                </el-table>
              </div>
            </template>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="onvifDeviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleRefreshOnvifDeviceInfo" :loading="onvifDeviceInfoLoading" icon="Refresh">Atualizar</el-button>
          </div>
        </el-tab-pane>
        <!-- Configuração de armazenamento aba -->
        <el-tab-pane label="Configuração de armazenamento" name="storageConfigurations" @tab-click="handleGetOnvifStorageConfigurations">
          <div class="tab-content-wrapper" v-loading="onvifStorageLoading">
            <div class="panel-header">
              <el-icon><SetUp /></el-icon>
              <span>Configuração de armazenamento</span>
            </div>
            <el-alert v-if="onvifStorageConfigurations.hasError" type="error" :title="onvifStorageConfigurations.errorMessage || 'Erro ao obter a configuração'" show-icon style="margin-bottom: 20px;" />
            <el-empty v-else-if="!onvifStorageConfigurations.success" description="Nenhuma configuração de armazenamento" />
            <div v-else>
              <el-table v-if="onvifStorageConfigurations.configurations && onvifStorageConfigurations.configurations.length > 0" :data="onvifStorageConfigurations.configurations" border size="small" style="width: 100%;">
                <el-table-column prop="token" label="Token" width="200" show-overflow-tooltip />
                <el-table-column prop="name" label="Nome" width="150" show-overflow-tooltip />
                <el-table-column prop="type" label="Tipo" width="120" show-overflow-tooltip />
                <el-table-column prop="storageUri" label="Endereço de armazenamento" min-width="200" show-overflow-tooltip />
                <el-table-column prop="enabled" label="Situação" width="100">
                  <template #default="{ row }">
                    <el-tag :type="row.enabled ? 'success' : 'info'">{{ row.enabled ? 'Ativo' : 'Inativo' }}</el-tag>
                  </template>
                </el-table-column>
              </el-table>
              <el-empty v-else description="Nenhuma configuração de armazenamento" />
            </div>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="onvifDeviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleGetOnvifStorageConfigurations" :loading="onvifStorageLoading" icon="Refresh">Atualizar</el-button>
          </div>
        </el-tab-pane>
        <!-- Capacidade de armazenamento aba -->
        <el-tab-pane label="Capacidade de armazenamento" name="storageCapabilities" @tab-click="handleGetOnvifStorageCapabilities">
          <div class="tab-content-wrapper" v-loading="onvifStorageLoading">
            <div class="panel-header">
              <el-icon><Box /></el-icon>
              <span>Capacidade de armazenamento</span>
            </div>
            <el-alert v-if="onvifStorageCapabilities.hasError" type="error" :title="onvifStorageCapabilities.errorMessage || 'Erro ao obter a configuração'" show-icon style="margin-bottom: 20px;" />
            <el-empty v-else-if="!onvifStorageCapabilities.success" description="Nenhuma informação de capacidade" />
            <div v-else>
              <el-table v-if="onvifStorageCapabilities.capabilities && onvifStorageCapabilities.capabilities.length > 0" :data="onvifStorageCapabilities.capabilities" border size="small" style="width: 100%;">
                <el-table-column prop="token" label="Token" width="200" show-overflow-tooltip />
                <el-table-column prop="type" label="Tipo" width="120" show-overflow-tooltip />
                <el-table-column prop="recording" label="Gravar" width="80">
                  <template #default="{ row }">
                    <el-tag :type="row.recording ? 'success' : 'info'">{{ row.recording ? 'Sim' : 'Não' }}</el-tag>
                  </template>
                </el-table-column>
                <el-table-column prop="search" label="Buscar" width="80">
                  <template #default="{ row }">
                    <el-tag :type="row.search ? 'success' : 'info'">{{ row.search ? 'Sim' : 'Não' }}</el-tag>
                  </template>
                </el-table-column>
                <el-table-column prop="replay" label="Reprodução" width="96">
                  <template #default="{ row }">
                    <el-tag :type="row.replay ? 'success' : 'info'">{{ row.replay ? 'Sim' : 'Não' }}</el-tag>
                  </template>
                </el-table-column>
                <el-table-column prop="export" label="Exportar" width="81">
                  <template #default="{ row }">
                    <el-tag :type="row.export ? 'success' : 'info'">{{ row.export ? 'Sim' : 'Não' }}</el-tag>
                  </template>
                </el-table-column>
              </el-table>
              <el-empty v-else description="Nenhum dado de capacidade" />
            </div>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="onvifDeviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleGetOnvifStorageCapabilities" :loading="onvifStorageLoading" icon="Refresh">Atualizar</el-button>
          </div>
        </el-tab-pane>
        <!-- Status do armazenamento aba -->
        <el-tab-pane label="Status do armazenamento" name="storageState" @tab-click="handleGetOnvifStorageState">
          <div class="tab-content-wrapper" v-loading="onvifStorageLoading">
            <div class="panel-header">
              <el-icon><DataLine /></el-icon>
              <span>Status do armazenamento</span>
            </div>
            <el-alert v-if="onvifStorageState.hasError" type="error" :title="onvifStorageState.errorMessage || 'Erro ao obter o status'" show-icon style="margin-bottom: 20px;" />
            <el-empty v-else-if="!onvifStorageState.success" description="Nenhuma informação de status do armazenamento" />
            <div v-else>
              <div v-if="onvifStorageState.states && onvifStorageState.states.length > 0">
                <div v-for="(state, index) in onvifStorageState.states" :key="index" class="storage-state-card">
                  <div class="storage-state-header">
                    <div class="storage-state-name">{{ state.token || 'Armazenamento ' + (index + 1) }}</div>
                    <el-tag :type="state.state === 'ready' ? 'success' : state.state === 'error' ? 'danger' : 'info'" size="small">
                      {{ state.state || '-' }}
                    </el-tag>
                  </div>
                  <div class="storage-stats">
                    <div class="stat-item">
                      <span class="stat-label">Capacidade total</span>
                      <span class="stat-value">{{ formatCapacity(state.totalCapacity) }}</span>
                    </div>
                    <div class="stat-item">
                      <span class="stat-label">Capacidade usada</span>
                      <span class="stat-value">{{ formatCapacity(state.usedCapacity) }}</span>
                    </div>
                    <div class="stat-item">
                      <span class="stat-label">Capacidade livre</span>
                      <span class="stat-value">{{ formatCapacity(state.freeCapacity) }}</span>
                    </div>
                  </div>
                  <div v-if="state.totalCapacity && state.usedCapacity" class="storage-progress">
                    <el-progress :percentage="calculateStoragePercentage(state.usedCapacity, state.totalCapacity)" 
                                 :color="getStorageColor(state.usedCapacity, state.totalCapacity)" 
                                 :stroke-width="12" />
                  </div>
                  <div v-if="state.lastUpdated" class="storage-updated">
                    <el-icon><Clock /></el-icon>
                    <span>Última atualização: {{ state.lastUpdated }}</span>
                  </div>
                </div>
              </div>
              <el-empty v-else description="Nenhum dado de status do armazenamento" />
            </div>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="onvifDeviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleGetOnvifStorageState" :loading="onvifStorageLoading" icon="Refresh">Atualizar</el-button>
          </div>
        </el-tab-pane>
        <!-- Interface de rede aba -->
        <el-tab-pane label="Interface de rede" name="networkInterfaces" @tab-click="handleGetOnvifNetworkInterfaces">
          <div class="tab-content-wrapper" v-loading="onvifStorageLoading">
            <div class="panel-header">
              <el-icon><Connection /></el-icon>
              <span>Configuração da interface de rede</span>
            </div>
            <el-alert v-if="onvifNetworkInterfaces.hasError" type="error" :title="onvifNetworkInterfaces.errorMessage || 'Erro ao obter a configuração'" show-icon style="margin-bottom: 20px;" />
            <el-empty v-else-if="!onvifNetworkInterfaces.success" description="Nenhuma configuração de interface de rede" />
            <div v-else>
              <el-table v-if="onvifNetworkInterfaces.networkInterfaces && onvifNetworkInterfaces.networkInterfaces.length > 0" :data="onvifNetworkInterfaces.networkInterfaces" border size="small" style="width: 100%;">
                <el-table-column prop="token" label="Token" width="180" show-overflow-tooltip />
                <el-table-column prop="name" label="Nome" width="120" show-overflow-tooltip />
                <el-table-column prop="enabled" label="Situação" width="100">
                  <template #default="{ row }">
                    <el-tag :type="row.enabled ? 'success' : 'info'">{{ row.enabled ? 'Ativo' : 'Inativo' }}</el-tag>
                  </template>
                </el-table-column>
                <el-table-column prop="hwAddress" label="Endereço MAC" width="150" show-overflow-tooltip />
                <el-table-column prop="ipv4Address" label="IPv4 Endereço" width="150" show-overflow-tooltip />
                <el-table-column prop="ipv4SubnetMask" label="Máscara de sub-rede" width="160" show-overflow-tooltip />
                <el-table-column prop="ipv4Gateway" label="Gateway" width="150" show-overflow-tooltip />
                <el-table-column prop="dnsServers" label="DNS Servidor" min-width="150">
                  <template #default="{ row }">
                    {{ Array.isArray(row.dnsServers) ? row.dnsServers.join(', ') : (row.dnsServers || '-') }}
                  </template>
                </el-table-column>
                <el-table-column prop="dhcpEnabled" label="DHCP" width="100">
                  <template #default="{ row }">
                    <el-tag :type="row.dhcpEnabled ? 'success' : 'info'">{{ row.dhcpEnabled ? 'Ativo' : 'Inativo' }}</el-tag>
                  </template>
                </el-table-column>
              </el-table>
              <el-empty v-else description="Nenhum dado de interface de rede" />
            </div>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="onvifDeviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleGetOnvifNetworkInterfaces" :loading="onvifStorageLoading" icon="Refresh">Atualizar</el-button>
          </div>
        </el-tab-pane>
        <!-- Protocolo de rede aba -->
        <el-tab-pane label="Protocolo de rede" name="networkProtocols" @tab-click="handleGetOnvifNetworkProtocols">
          <div class="tab-content-wrapper" v-loading="onvifStorageLoading">
            <div class="panel-header">
              <el-icon><Link /></el-icon>
              <span>Configuração dos protocolos de rede</span>
            </div>
            <el-alert v-if="onvifNetworkProtocols.hasError" type="error" :title="onvifNetworkProtocols.errorMessage || 'Erro ao obter a configuração'" show-icon style="margin-bottom: 20px;" />
            <el-empty v-else-if="!onvifNetworkProtocols.success" description="Nenhuma configuração de protocolo" />
            <div v-else>
              <div v-if="onvifNetworkProtocols.networkProtocols && onvifNetworkProtocols.networkProtocols.length > 0" class="protocol-cards">
                <div v-for="(protocol, index) in onvifNetworkProtocols.networkProtocols" :key="index" class="protocol-card">
                  <div class="protocol-icon" :class="protocol.name?.toLowerCase()">
                    <el-icon><Connection /></el-icon>
                  </div>
                  <div class="protocol-info">
                    <div class="protocol-name">{{ protocol.name || 'Protocolo desconhecido' }}</div>
                    <div class="protocol-details">
                      <span class="detail-item">
                        <el-tag :type="protocol.enabled ? 'success' : 'info'" size="small">
                          {{ protocol.enabled ? 'Ativo' : 'Inativo' }}
                        </el-tag>
                      </span>
                      <span class="detail-item">
                        <el-icon><Odometer /></el-icon>
                        Porta: {{ protocol.port || '-' }}
                      </span>
                      <span v-if="protocol.tlsEnabled !== undefined && protocol.tlsEnabled !== null" class="detail-item">
                        <el-tag :type="protocol.tlsEnabled ? 'success' : 'info'" size="small">
                          TLS: {{ protocol.tlsEnabled ? 'Ativado' : 'Desativado' }}
                        </el-tag>
                      </span>
                    </div>
                  </div>
                </div>
              </div>
              <el-empty v-else description="Nenhum dado de protocolo" />
            </div>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="onvifDeviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleGetOnvifNetworkProtocols" :loading="onvifStorageLoading" icon="Refresh">Atualizar</el-button>
          </div>
        </el-tab-pane>
        <!-- Configuração da fonte de vídeo aba -->
        <el-tab-pane label="Configuração da fonte de vídeo" name="videoSourceConfigs" @tab-click="handleGetOnvifVideoSourceConfigs">
          <div class="tab-content-wrapper" v-loading="onvifStorageLoading">
            <div class="panel-header">
              <el-icon><VideoCamera /></el-icon>
              <span>Configuração da fonte de vídeo</span>
            </div>
            <el-alert v-if="onvifVideoSourceConfigs.hasError" type="error" :title="onvifVideoSourceConfigs.errorMessage || 'Erro ao obter a configuração'" show-icon style="margin-bottom: 20px;" />
            <el-empty v-else-if="!onvifVideoSourceConfigs.success" description="Nenhuma configuração de fonte de vídeo" />
            <div v-else>
              <el-table v-if="onvifVideoSourceConfigs.videoSourceConfigs && onvifVideoSourceConfigs.videoSourceConfigs.length > 0" :data="onvifVideoSourceConfigs.videoSourceConfigs" border size="small" style="width: 100%;">
                <el-table-column prop="token" label="Token" width="180" show-overflow-tooltip />
                <el-table-column prop="name" label="Nome" width="150" show-overflow-tooltip />
                <el-table-column prop="enabled" label="Situação" width="100">
                  <template #default="{ row }">
                    <el-tag :type="row.enabled ? 'success' : 'info'">{{ row.enabled ? 'Ativo' : 'Inativo' }}</el-tag>
                  </template>
                </el-table-column>
                <el-table-column prop="width" label="Largura" width="100" show-overflow-tooltip />
                <el-table-column prop="height" label="Altura" width="100" show-overflow-tooltip />
                <el-table-column prop="frameRate" label="FPS" width="100" show-overflow-tooltip />
                <el-table-column prop="bitrate" label="Bitrate" width="120" show-overflow-tooltip />
                <el-table-column prop="snapshotUri" label="Endereço do snapshot" min-width="200" show-overflow-tooltip />
              </el-table>
              <el-empty v-else description="Nenhum dado de fonte de vídeo" />
            </div>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="onvifDeviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleGetOnvifVideoSourceConfigs" :loading="onvifStorageLoading" icon="Refresh">Atualizar</el-button>
          </div>
        </el-tab-pane>
        <!-- Configuração do codificador de vídeo aba -->
        <el-tab-pane label="Configuração do codificador de vídeo" name="videoEncoderConfigs" @tab-click="handleGetOnvifVideoEncoderConfigs">
          <div class="tab-content-wrapper" v-loading="onvifStorageLoading">
            <div class="panel-header">
              <el-icon><Setting /></el-icon>
              <span>Configuração do codificador de vídeo</span>
            </div>
            <el-alert v-if="onvifVideoEncoderConfigs.hasError" type="error" :title="onvifVideoEncoderConfigs.errorMessage || 'Erro ao obter a configuração'" show-icon style="margin-bottom: 20px;" />
            <el-empty v-else-if="!onvifVideoEncoderConfigs.success" description="Nenhuma configuração de codificador de vídeo" />
            <div v-else>
              <el-table v-if="onvifVideoEncoderConfigs.videoEncoderConfigs && onvifVideoEncoderConfigs.videoEncoderConfigs.length > 0" :data="onvifVideoEncoderConfigs.videoEncoderConfigs" border size="small" style="width: 100%;">
                <el-table-column prop="token" label="Token" width="180" show-overflow-tooltip />
                <el-table-column prop="name" label="Nome" width="150" show-overflow-tooltip />
                <el-table-column prop="enabled" label="Situação" width="100">
                  <template #default="{ row }">
                    <el-tag :type="row.enabled ? 'success' : 'info'">{{ row.enabled ? 'Ativo' : 'Inativo' }}</el-tag>
                  </template>
                </el-table-column>
                <el-table-column prop="encoding" label="Formato de codificação" width="175" show-overflow-tooltip />
                <el-table-column prop="width" label="Largura" width="100" show-overflow-tooltip />
                <el-table-column prop="height" label="Altura" width="100" show-overflow-tooltip />
                <el-table-column prop="frameRate" label="FPS" width="100" show-overflow-tooltip />
                <el-table-column prop="bitrate" label="Bitrate" width="120" show-overflow-tooltip />
                <el-table-column prop="quality" label="Qualidade" width="100" show-overflow-tooltip />
                <el-table-column prop="iFrameInterval" label="Intervalo de quadros I" width="175" show-overflow-tooltip />
              </el-table>
              <el-empty v-else description="Nenhum dado de codificador de vídeo" />
            </div>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="onvifDeviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleGetOnvifVideoEncoderConfigs" :loading="onvifStorageLoading" icon="Refresh">Atualizar</el-button>
          </div>
        </el-tab-pane>
        <!-- Configuração da fonte de áudio aba -->
        <el-tab-pane label="Configuração da fonte de áudio" name="audioSourceConfigs" @tab-click="handleGetOnvifAudioSourceConfigs">
          <div class="tab-content-wrapper" v-loading="onvifStorageLoading">
            <div class="panel-header">
              <el-icon><Microphone /></el-icon>
              <span>Configuração da fonte de áudio</span>
            </div>
            <el-alert v-if="onvifAudioSourceConfigs.hasError" type="error" :title="onvifAudioSourceConfigs.errorMessage || 'Erro ao obter a configuração'" show-icon style="margin-bottom: 20px;" />
            <el-empty v-else-if="!onvifAudioSourceConfigs.success" description="Nenhuma configuração de fonte de áudio" />
            <div v-else>
              <el-table v-if="onvifAudioSourceConfigs.audioSourceConfigs && onvifAudioSourceConfigs.audioSourceConfigs.length > 0" :data="onvifAudioSourceConfigs.audioSourceConfigs" border size="small" style="width: 100%;">
                <el-table-column prop="token" label="Token" width="180" show-overflow-tooltip />
                <el-table-column prop="name" label="Nome" width="150" show-overflow-tooltip />
                <el-table-column prop="enabled" label="Situação" width="100">
                  <template #default="{ row }">
                    <el-tag :type="row.enabled ? 'success' : 'info'">{{ row.enabled ? 'Ativo' : 'Inativo' }}</el-tag>
                  </template>
                </el-table-column>
                <el-table-column prop="type" label="Tipo" width="120" show-overflow-tooltip />
                <el-table-column prop="channels" label="Canais de áudio" width="132" show-overflow-tooltip />
                <el-table-column prop="sampleRate" label="Taxa de amostragem" width="153" show-overflow-tooltip />
                <el-table-column prop="bitDepth" label="Profundidade de bits" width="168" show-overflow-tooltip />
              </el-table>
              <el-empty v-else description="Nenhum dado de fonte de áudio" />
            </div>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="onvifDeviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleGetOnvifAudioSourceConfigs" :loading="onvifStorageLoading" icon="Refresh">Atualizar</el-button>
          </div>
        </el-tab-pane>
        <!-- Configuração do codificador de áudio aba -->
        <el-tab-pane label="Configuração do codificador de áudio" name="audioEncoderConfigs" @tab-click="handleGetOnvifAudioEncoderConfigs">
          <div class="tab-content-wrapper" v-loading="onvifStorageLoading">
            <div class="panel-header">
              <el-icon><Operation /></el-icon>
              <span>Configuração do codificador de áudio</span>
            </div>
            <el-alert v-if="onvifAudioEncoderConfigs.hasError" type="error" :title="onvifAudioEncoderConfigs.errorMessage || 'Erro ao obter a configuração'" show-icon style="margin-bottom: 20px;" />
            <el-empty v-else-if="!onvifAudioEncoderConfigs.success" description="Nenhuma configuração de codificador de áudio" />
            <div v-else>
              <el-table v-if="onvifAudioEncoderConfigs.audioEncoderConfigs && onvifAudioEncoderConfigs.audioEncoderConfigs.length > 0" :data="onvifAudioEncoderConfigs.audioEncoderConfigs" border size="small" style="width: 100%;">
                <el-table-column prop="token" label="Token" width="180" show-overflow-tooltip />
                <el-table-column prop="name" label="Nome" width="150" show-overflow-tooltip />
                <el-table-column prop="enabled" label="Situação" width="100">
                  <template #default="{ row }">
                    <el-tag :type="row.enabled ? 'success' : 'info'">{{ row.enabled ? 'Ativo' : 'Inativo' }}</el-tag>
                  </template>
                </el-table-column>
                <el-table-column prop="encoding" label="Formato de codificação" width="175" show-overflow-tooltip />
                <el-table-column prop="channels" label="Canais de áudio" width="132" show-overflow-tooltip />
                <el-table-column prop="sampleRate" label="Taxa de amostragem" width="153" show-overflow-tooltip />
                <el-table-column prop="bitrate" label="Bitrate" width="120" show-overflow-tooltip />
                <el-table-column prop="bitDepth" label="Profundidade de bits" width="168" show-overflow-tooltip />
              </el-table>
              <el-empty v-else description="Nenhum dado de codificador de áudio" />
            </div>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="onvifDeviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleGetOnvifAudioEncoderConfigs" :loading="onvifStorageLoading" icon="Refresh">Atualizar</el-button>
          </div>
        </el-tab-pane>
        <!-- Configuração da saída de vídeo aba -->
        <el-tab-pane label="Configuração da saída de vídeo" name="videoOutputConfigs" @tab-click="handleGetOnvifVideoOutputConfigs">
          <div class="tab-content-wrapper" v-loading="onvifStorageLoading">
            <div class="panel-header">
              <el-icon><Monitor /></el-icon>
              <span>Configuração da saída de vídeo</span>
            </div>
            <el-alert v-if="onvifVideoOutputConfigs.hasError" type="error" :title="onvifVideoOutputConfigs.errorMessage || 'Erro ao obter a configuração'" show-icon style="margin-bottom: 20px;" />
            <el-empty v-else-if="!onvifVideoOutputConfigs.success" description="Nenhuma configuração de saída de vídeo" />
            <div v-else>
              <el-table v-if="onvifVideoOutputConfigs.videoOutputConfigs && onvifVideoOutputConfigs.videoOutputConfigs.length > 0" :data="onvifVideoOutputConfigs.videoOutputConfigs" border size="small" style="width: 100%;">
                <el-table-column prop="token" label="Token" width="180" show-overflow-tooltip />
                <el-table-column prop="name" label="Nome" width="150" show-overflow-tooltip />
                <el-table-column prop="enabled" label="Situação" width="100">
                  <template #default="{ row }">
                    <el-tag :type="row.enabled ? 'success' : 'info'">{{ row.enabled ? 'Ativo' : 'Inativo' }}</el-tag>
                  </template>
                </el-table-column>
                <el-table-column prop="type" label="Tipo" width="120" show-overflow-tooltip />
                <el-table-column prop="width" label="Largura" width="100" show-overflow-tooltip />
                <el-table-column prop="height" label="Altura" width="100" show-overflow-tooltip />
                <el-table-column prop="frameRate" label="FPS" width="100" show-overflow-tooltip />
                <el-table-column prop="outputUri" label="Endereço de saída" min-width="200" show-overflow-tooltip />
              </el-table>
              <el-empty v-else description="Nenhum dado de saída de vídeo" />
            </div>
          </div>
          <div class="dialog-footer" style="margin-top: 20px;">
            <el-button @click="onvifDeviceInfoDialogVisible = false">Fechar</el-button>
            <el-button type="primary" @click="handleGetOnvifVideoOutputConfigs" :loading="onvifStorageLoading" icon="Refresh">Atualizar</el-button>
          </div>
        </el-tab-pane>
      </el-tabs>
    </el-dialog>

    <!-- JT1078 diálogo de informações do dispositivo -->
    <el-dialog title="Informações do dispositivo" v-model="jt1078ParamsDialogVisible" width="1000px" append-to-body>
      <div class="terminal-params-dialog-wrapper" v-loading="jt1078ParamsLoading">
        <el-descriptions :column="2" border style="margin-bottom: 20px;">
          <el-descriptions-item label="ID do dispositivo">{{ jt1078CurrentDevice.deviceId || '-' }}</el-descriptions-item>
          <el-descriptions-item label="Telefone">{{ jt1078CurrentDevice.mobileNo || '-' }}</el-descriptions-item>
        </el-descriptions>
        
        <el-tabs v-model="jt1078ParamsTabActive" @tab-change="handleJt1078TabChange">
          <!-- Parâmetros do terminal Buscar e Configurações aba -->
          <el-tab-pane label="Parâmetros do terminal" name="params">
            <div v-if="jt1078TerminalParams && Object.keys(jt1078TerminalParams).length > 0">
              <div class="panel-section-title" style="font-weight: bold; font-size: 16px; margin-bottom: 15px;">
                Parâmetros do terminal
                <el-button type="primary" size="small" @click="handleQueryJt1078Params" style="margin-left: 10px;" icon="Refresh">Atualizar</el-button>
              </div>
              <div class="terminal-params-table-wrapper">
                <el-table :data="jt1078EditableParams" border style="width: 100%;">
                  <el-table-column prop="key" label="ID do parâmetro" width="132" show-overflow-tooltip />
                  <el-table-column prop="value" label="Valor do parâmetro">
                    <template #default="{ row }">
                      <el-input
                        v-if="typeof row.originalValue === 'number'"
                        v-model.number="row.editableValue"
                        type="number"
                        size="small"
                        placeholder="Digite um número"
                      />
                      <div v-else-if="typeof row.originalValue === 'object'" style="width: 100%;">
                        <el-input
                          v-model="row.editableValue"
                          type="textarea"
                          :rows="4"
                          size="small"
                          placeholder="Digite JSON dados no formato "
                          readonly
                        />
                        <div style="font-size: 12px; color: var(--el-text-color-secondary); margin-top: 4px;">
                          ⚠️ Parâmetros do tipo objeto não podem ser editados
                        </div>
                      </div>
                      <el-input
                        v-else
                        v-model="row.editableValue"
                        size="small"
                        placeholder="Digite o texto"
                      />
                    </template>
                  </el-table-column>
                  <el-table-column label="Ações" width="100">
                    <template #default="{ row }">
                      <el-button 
                        v-if="typeof row.originalValue !== 'object'"
                        type="primary" 
                        size="small" 
                        @click="removeParam(row.key)" 
                        icon="Delete"
                      >Excluir</el-button>
                    </template>
                  </el-table-column>
                </el-table>
              </div>
            </div>
            <el-empty v-else description="Nenhum parâmetro. Clique em Buscar para carregar." style="padding: 40px 0;" />
            
            <div style="margin-top: 20px; padding-top: 20px; border-top: 1px solid var(--el-border-color-lighter);">
              <div class="panel-section-title" style="font-weight: bold; font-size: 14px; margin-bottom: 15px;">Adicionar parâmetro</div>
              <el-form :model="jt1078SetParamsForm" label-width="150px" class="data-form">
                <el-row :gutter="20">
                  <el-col :span="12">
                    <div class="panel-section-title" style="font-size: 13px; margin-bottom: 10px; color: var(--el-text-color-secondary);">Parâmetro numérico</div>
                    <el-form-item label="ID do parâmetro">
                      <el-input-number v-model="jt1078TempParamId" :min="0" placeholder="Digite o ID do parâmetro" size="small" style="width: 100%;" />
                    </el-form-item>
                    <el-form-item label="Valor do parâmetro">
                      <el-input-number v-model="jt1078TempParamValue" :min="0" placeholder="Digite o valor do parâmetro" size="small" style="width: 100%;" />
                    </el-form-item>
                    <el-form-item>
                      <el-button type="primary" @click="addIntParam" icon="Plus" size="small">Adicionar parâmetro numérico</el-button>
                    </el-form-item>
                  </el-col>
                  <el-col :span="12">
                    <div class="panel-section-title" style="font-size: 13px; margin-bottom: 10px; color: var(--el-text-color-secondary);">Parâmetro de texto</div>
                    <el-form-item label="ID do parâmetro">
                      <el-input-number v-model="jt1078TempStrParamId" :min="0" placeholder="Digite o ID do parâmetro" size="small" style="width: 100%;" />
                    </el-form-item>
                    <el-form-item label="Valor do parâmetro">
                      <el-input v-model="jt1078TempStrParamValue" placeholder="Digite o valor do parâmetro" size="small" />
                    </el-form-item>
                    <el-form-item>
                      <el-button type="primary" @click="addStrParam" icon="Plus" size="small">Adicionar parâmetro de texto</el-button>
                    </el-form-item>
                  </el-col>
                </el-row>
              </el-form>
            </div>
          </el-tab-pane>
          
          <!-- Propriedades de áudio e vídeo do terminal aba -->
          <el-tab-pane label="Propriedades de áudio e vídeo do terminal" name="terminalAVProperties">
            <div class="panel-section-title" style="font-weight: bold; font-size: 16px; margin-bottom: 15px;">
              Propriedades de áudio e vídeo do terminal
            </div>
            <div v-if="jt1078TerminalAVPropertiesResult" style="margin-top: 20px;">
              <div class="terminal-params-table-wrapper">
                <el-table :data="Object.entries(jt1078TerminalAVPropertiesResult).map(([key, value]) => ({ key, value }))" border style="width: 100%;">
                  <el-table-column prop="key" label="Propriedade" width="180">
                    <template #default="{ row }">
                      {{ jt1078TerminalAVPropertiesFieldMap[row.key] || row.key }}
                    </template>
                  </el-table-column>
                  <el-table-column prop="value" label="Valor">
                    <template #default="{ row }">
                      <span v-if="typeof row.value === 'boolean'">{{ row.value ? 'Sim' : 'Não' }}</span>
                      <span v-else-if="typeof row.value === 'object'">{{ JSON.stringify(row.value, null, 2) }}</span>
                      <span v-else>{{ row.value }}</span>
                    </template>
                  </el-table-column>
                </el-table>
              </div>
            </div>
            <el-empty v-else description="Nenhuma propriedade. Clique em Buscar para carregar." style="padding: 40px 0;" />
            <div style="margin-top: 20px; text-align: center;">
              <el-button type="primary" @click="handleQueryTerminalAVProperties" :loading="jt1078ParamsLoading">Consultar propriedades de áudio e vídeo</el-button>
            </div>
          </el-tab-pane>
          
          <!-- consulta um parâmetro específico do terminal aba -->
          <el-tab-pane label="Consultar parâmetro específico" name="querySpecific">
            <el-form :model="jt1078QuerySpecificForm" label-width="150px" class="data-form" style="margin-top: 20px;">
              <el-form-item label="ID do parâmetro Lista">
                <el-input 
                  v-model="jt1078QuerySpecificForm.ids" 
                  type="textarea" 
                  :rows="4" 
                  placeholder="Digite o ID do parâmetro. Separe vários por vírgula, ex.: 0,1,2,3" 
                />
              </el-form-item>
              <el-form-item>
                <el-button type="primary" @click="handleQuerySpecificTerminalParams" :loading="jt1078ParamsLoading" icon="Search">Consultar parâmetro específico</el-button>
                <el-button type="success" @click="handleSetQuerySpecificParams" :loading="jt1078ParamsLoading" icon="Check" :disabled="!hasQuerySpecificModifiedParams">Salvar alterações</el-button>
              </el-form-item>
            </el-form>
            
            <div v-if="jt1078QuerySpecificEditableParams && jt1078QuerySpecificEditableParams.length > 0" style="margin-top: 20px;">
              <div class="panel-section-title" style="font-weight: bold; font-size: 16px; margin-bottom: 15px;">Resultado da consulta (editável)</div>
              <div class="terminal-params-table-wrapper">
                <el-table :data="jt1078QuerySpecificEditableParams" border style="width: 100%;">
                  <el-table-column prop="key" label="ID do parâmetro" width="132" show-overflow-tooltip />
                  <el-table-column prop="value" label="Valor do parâmetro">
                    <template #default="{ row }">
                      <el-input
                        v-if="typeof row.originalValue === 'number'"
                        v-model.number="row.editableValue"
                        type="number"
                        size="small"
                        placeholder="Digite um número"
                      />
                      <div v-else-if="typeof row.originalValue === 'object'" style="width: 100%;">
                        <el-input
                          v-model="row.editableValue"
                          type="textarea"
                          :rows="4"
                          size="small"
                          placeholder="Digite JSON dados no formato "
                          readonly
                        />
                        <div style="font-size: 12px; color: var(--el-text-color-secondary); margin-top: 4px;">
                          ⚠️ Parâmetros do tipo objeto não podem ser editados
                        </div>
                      </div>
                      <el-input
                        v-else
                        v-model="row.editableValue"
                        size="small"
                        placeholder="Digite o texto"
                      />
                    </template>
                  </el-table-column>
                </el-table>
              </div>
            </div>
          </el-tab-pane>
          
          <!-- Controle do terminal aba -->
          <el-tab-pane label="Controle do terminal" name="control">
            <el-form :model="jt1078ControlForm" label-width="120px" class="data-form" style="margin-top: 20px;">
              <el-form-item label="Tipo de comando">
                <el-select v-model="jt1078ControlForm.command" placeholder="Selecione o comando">
                  <el-option label="1 - Atualização OTA" :value="1" />
                  <el-option label="2 - Conectar o terminal a um servidor" :value="2" />
                  <el-option label="3 - Desligar terminal" :value="3" />
                  <el-option label="4 - Reiniciar terminal" :value="4" />
                  <el-option label="5 - Restaurar padrão de fábrica" :value="5" />
                  <el-option label="6 - Desativar comunicação de dados" :value="6" />
                  <el-option label="7 - Desativar toda comunicação sem fio" :value="7" />
                </el-select>
              </el-form-item>
              <el-form-item label="Parâmetros do comando">
                <el-input 
                  v-model="jt1078ControlForm.parameter" 
                  type="textarea" 
                  :rows="3" 
                  placeholder="Digite os parâmetros do comando (opcional)" 
                />
              </el-form-item>
              <el-form-item>
                <el-button type="danger" @click="handleTerminalControl" :loading="jt1078ParamsLoading" icon="SwitchButton">Controle de execução</el-button>
              </el-form-item>
            </el-form>
            
            <el-alert
              v-if="jt1078ControlResult"
              title="Resultado"
              :type="jt1078ControlResult.success ? 'success' : 'error'"
              :description="jt1078ControlResult.message"
              style="margin-top: 20px;"
            />
          </el-tab-pane>
          
          <!-- Propriedades do terminal aba -->
          <el-tab-pane label="Propriedades do terminal" name="attribute">
            <div v-if="jt1078TerminalAttribute && Object.keys(jt1078TerminalAttribute).length > 0">
              <div class="panel-section-title" style="font-weight: bold; font-size: 16px; margin-bottom: 15px;">
                Propriedades do terminal
                <el-button type="primary" size="small" @click="handleQueryJt1078Attribute" style="margin-left: 10px;" icon="Refresh">Atualizar</el-button>
              </div>
              <div class="terminal-params-table-wrapper">
                <el-table :data="Object.entries(jt1078TerminalAttribute).map(([key, value]) => ({ key, value }))" border style="width: 100%;">
                  <el-table-column prop="key" label="Propriedade" width="180">
                    <template #default="{ row }">
                      {{ jt1078AttributeFieldMap[row.key] || row.key }}
                    </template>
                  </el-table-column>
                  <el-table-column prop="value" label="Valor">
                    <template #default="{ row }">
                      <span v-if="typeof row.value === 'object'">{{ JSON.stringify(row.value, null, 2) }}</span>
                      <span v-else>{{ row.value }}</span>
                    </template>
                  </el-table-column>
                </el-table>
              </div>
            </div>
            <el-empty v-else description="Nenhuma propriedade. Clique em Buscar para carregar." style="padding: 40px 0;" />
          </el-tab-pane>

          <!-- Localização Buscar aba -->
          <el-tab-pane label="Localização" name="location">
            <div v-if="jt1078Location && Object.keys(jt1078Location).length > 0">
              <div class="panel-section-title" style="font-weight: bold; font-size: 16px; margin-bottom: 15px;">
                Localização
                <el-button type="primary" size="small" @click="handleQueryJt1078Location" style="margin-left: 10px;" icon="Refresh">Atualizar</el-button>
              </div>
              <div class="terminal-params-table-wrapper">
                <el-table :data="Object.entries(jt1078Location).map(([key, value]) => ({ key, value }))" border style="width: 100%;">
                  <el-table-column prop="key" label="Propriedade" width="180">
                    <template #default="{ row }">
                      {{ jt1078LocationFieldMap[row.key] || row.key }}
                    </template>
                  </el-table-column>
                  <el-table-column prop="value" label="Valor">
                    <template #default="{ row }">
                      <span v-if="typeof row.value === 'object'">{{ JSON.stringify(row.value, null, 2) }}</span>
                      <span v-else>{{ row.value }}</span>
                    </template>
                  </el-table-column>
                </el-table>
              </div>
            </div>
            <el-empty v-else description="Nenhuma localização. Clique em Buscar para carregar." style="padding: 40px 0;" />
          </el-tab-pane>

          <!-- Rastreamento temporário aba -->
          <el-tab-pane label="Rastreamento" name="locationTrack">
            <div class="panel-section-title" style="font-weight: bold; font-size: 16px; margin-bottom: 15px;">
              Rastreamento temporário
            </div>
            <el-form :model="jt1078TempLocationForm" label-width="120px" class="data-form" style="margin-top: 20px;">
              <el-form-item label="Intervalo(s)">
                <el-input-number v-model="jt1078TempLocationForm.interval" :min="1" size="small" style="width: 100%;" />
              </el-form-item>
              <el-form-item label="Validade(s)">
                <el-input-number v-model="jt1078TempLocationForm.validityPeriod" :min="1" size="small" style="width: 100%;" />
              </el-form-item>
              <el-form-item>
                <el-button type="primary" @click="handleTempLocationTrack" :loading="jt1078ParamsLoading" icon="SetUp">Controle de execução</el-button>
              </el-form-item>
            </el-form>
          </el-tab-pane>

          <!-- Confirmar alarme manualmente aba -->
          <el-tab-pane label="Confirmação de alarme" name="alarmConfirm">
            <div class="panel-section-title" style="font-weight: bold; font-size: 16px; margin-bottom: 15px;">
              Confirmar alarme manualmente
            </div>
            <el-form :model="jt1078AlarmConfirmForm" label-width="120px" class="data-form" style="margin-top: 20px;">
              <el-form-item label="Nº sequencial da mensagem">
                <el-input-number v-model="jt1078AlarmConfirmForm.responseSerialNo" :min="0" size="small" style="width: 100%;" />
              </el-form-item>
              <el-form-item label="Tipo de alarme">
                <el-select v-model="jt1078AlarmConfirmForm.type" placeholder="Selecione o tipo de alarme" size="small" style="width: 100%;">
                  <el-option label="0-Confirmar alarme de emergência" :value="0" />
                  <el-option label="3-Confirmar alerta de perigo" :value="3" />
                  <el-option label="20-Confirmar alarme de entrada/saída de área" :value="20" />
                  <el-option label="21-Confirmar alarme de entrada/saída de rota" :value="21" />
                  <el-option label="22-Confirmar tempo de percurso insuficiente/ou excessivo" :value="22" />
                  <el-option label="27-Confirmar ignição não autorizada" :value="27" />
                  <el-option label="28-Confirmar deslocamento não autorizado" :value="28" />
                </el-select>
              </el-form-item>
              <el-form-item>
                <el-button type="primary" @click="handleConfirmAlarm" :loading="jt1078ParamsLoading" icon="Check">Confirmar alarme</el-button>
              </el-form-item>
            </el-form>
          </el-tab-pane>

          <!-- Verificação de enlace aba -->
          <el-tab-pane label="Verificação de enlace" name="linkCheck">
            <div class="panel-section-title" style="font-weight: bold; font-size: 16px; margin-bottom: 15px;">
              O servidor envia uma verificação de enlace ao terminal
            </div>
            <div style="margin-top: 20px;">
              <el-button type="primary" @click="handleLinkCheck" :loading="jt1078ParamsLoading" icon="Connection">Verificar</el-button>
            </div>
            <el-alert
              v-if="jt1078LinkCheckResult"
              title="Resultado da verificação"
              type="success"
              :description="JSON.stringify(jt1078LinkCheckResult, null, 2)"
              style="margin-top: 20px;"
            />
          </el-tab-pane>

          <!-- Envio de mensagem de texto aba -->
          <el-tab-pane label="Enviar texto" name="textSend">
            <div class="panel-section-title" style="font-weight: bold; font-size: 16px; margin-bottom: 15px;">
              Envio de mensagem de texto
            </div>
            <el-form :model="jt1078TextForm" label-width="120px" class="data-form" style="margin-top: 20px;">
              <el-form-item label="Sinalizador">
                <el-checkbox-group v-model="jt1078TextForm.signBits" style="width: 100%;">
                  <el-checkbox :label="1 << 0">Urgente</el-checkbox>
                  <el-checkbox :label="1 << 2">Exibir no display do terminal</el-checkbox>
                  <el-checkbox :label="1 << 3">Terminal TTS Leitura em voz alta</el-checkbox>
                  <el-checkbox :label="1 << 4">Exibir no painel de anúncios</el-checkbox>
                </el-checkbox-group>
              </el-form-item>
              <el-form-item label="Tipo">
                <el-select v-model="jt1078TextForm.type" size="small" style="width: 100%;">
                  <el-option label="Notificação" :value="1" />
                  <el-option label="Serviço" :value="2" />
                </el-select>
              </el-form-item>
              <el-form-item label="Conteúdo do texto">
                <el-input v-model="jt1078TextForm.content" type="textarea" :rows="4" size="small" />
              </el-form-item>
              <el-form-item>
                <el-button type="primary" @click="handleSendText" :loading="jt1078ParamsLoading">Enviar texto</el-button>
              </el-form-item>
            </el-form>
          </el-tab-pane>

          <!-- Configuração de eventos aba -->
          <el-tab-pane label="Configuração de eventos" name="eventSetting">
            <div class="panel-section-title" style="font-weight: bold; font-size: 16px; margin-bottom: 15px;">
              Configuração de eventos
            </div>
            <el-form :model="jt1078EventForm" label-width="120px" class="data-form" style="margin-top: 20px;">
              <el-form-item label="Tipo de configuração">
                <el-select v-model="jt1078EventForm.type" size="small" style="width: 100%;">
                  <el-option label="Limpar" :value="0" />
                  <el-option label="Atualizar(Limpar antes,Acrescentar depois)" :value="1" />
                  <el-option label="Acrescentar" :value="2" />
                  <el-option label="Editar" :value="3" />
                  <el-option label="Excluir específico" :value="4" />
                </el-select>
              </el-form-item>
              <el-form-item label="Lista de eventos">
                <div style="width: 100%;">
                  <div v-for="(event, index) in jt1078EventForm.events" :key="index" style="display: flex; gap: 10px; margin-bottom: 10px;">
                    <el-input-number v-model="event.id" :min="0" size="small" placeholder="Evento ID" style="flex: 1;" />
                    <el-input v-model="event.content" size="small" placeholder="Conteúdo" style="flex: 2;" />
                    <el-button type="danger" size="small" @click="jt1078EventForm.events.splice(index, 1)" icon="Delete">Excluir</el-button>
                  </div>
                  <el-button type="primary" size="small" @click="jt1078EventForm.events.push({ id: 0, content: '' })" icon="Plus">Adicionar evento</el-button>
                </div>
              </el-form-item>
              <el-form-item>
                <el-button type="primary" @click="handleEventSetting" :loading="jt1078ParamsLoading">Salvar eventos</el-button>
              </el-form-item>
            </el-form>
          </el-tab-pane>

          <!-- Enviar pergunta aba -->
          <el-tab-pane label="Enviar pergunta" name="questionSend">
            <div class="panel-section-title" style="font-weight: bold; font-size: 16px; margin-bottom: 15px;">
              Enviar pergunta
            </div>
            <el-form :model="jt1078QuestionForm" label-width="120px" class="data-form" style="margin-top: 20px;">
              <el-form-item label="Sinalizador">
                <el-checkbox-group v-model="jt1078QuestionForm.signBits" style="width: 100%;">
                  <el-checkbox :label="1 << 0">Urgente</el-checkbox>
                  <el-checkbox :label="1 << 2">Exibir no display do terminal</el-checkbox>
                  <el-checkbox :label="1 << 3">Terminal TTS Leitura em voz alta</el-checkbox>
                  <el-checkbox :label="1 << 4">Exibir no painel de anúncios</el-checkbox>
                </el-checkbox-group>
              </el-form-item>
              <el-form-item label="Pergunta">
                <el-input v-model="jt1078QuestionForm.content" type="textarea" :rows="3" size="small" />
              </el-form-item>
              <el-form-item label="Alternativas">
                <div style="width: 100%;">
                  <div v-for="(option, index) in jt1078QuestionForm.options" :key="index" style="display: flex; gap: 10px; margin-bottom: 10px;">
                    <el-input-number v-model="option.id" :min="0" size="small" placeholder="Resposta ID" style="flex: 1;" />
                    <el-input v-model="option.content" size="small" placeholder="Texto da resposta" style="flex: 2;" />
                    <el-button type="danger" size="small" @click="jt1078QuestionForm.options.splice(index, 1)" icon="Delete">Excluir</el-button>
                  </div>
                  <el-button type="primary" size="small" @click="jt1078QuestionForm.options.push({ id: 0, content: '' })" icon="Plus">Adicionar resposta</el-button>
                </div>
              </el-form-item>
              <el-form-item>
                <el-button type="primary" @click="handleSendQuestion" :loading="jt1078ParamsLoading">Enviar pergunta</el-button>
              </el-form-item>
            </el-form>
          </el-tab-pane>

          <!-- Configuração do menu de informações aba -->
          <el-tab-pane label="Configuração do menu" name="menuSetting">
            <div class="panel-section-title" style="font-weight: bold; font-size: 16px; margin-bottom: 15px;">
              Configuração do menu de informações
            </div>
            <el-form :model="jt1078MenuForm" label-width="120px" class="data-form" style="margin-top: 20px;">
              <el-form-item label="Tipo de configuração">
                <el-select v-model="jt1078MenuForm.type" size="small" style="width: 100%;">
                  <el-option label="Limpar" :value="0" />
                  <el-option label="Atualizar(Limpar antes,Acrescentar depois)" :value="1" />
                  <el-option label="Acrescentar" :value="2" />
                  <el-option label="Editar" :value="3" />
                  <el-option label="Excluir específico" :value="4" />
                </el-select>
              </el-form-item>
              <el-form-item label="Itens de informação">
                <div style="width: 100%;">
                  <div v-for="(info, index) in jt1078MenuForm.infos" :key="index" style="display: flex; gap: 10px; margin-bottom: 10px;">
                    <el-input-number v-model="info.type" :min="0" size="small" placeholder="Tipo de informação" style="flex: 1;" />
                    <el-input v-model="info.name" size="small" placeholder="Nome da informação" style="flex: 2;" />
                    <el-button type="danger" size="small" @click="jt1078MenuForm.infos.splice(index, 1)" icon="Delete">Excluir</el-button>
                  </div>
                  <el-button type="primary" size="small" @click="jt1078MenuForm.infos.push({ type: 0, name: '' })" icon="Plus">Adicionar informação</el-button>
                </div>
              </el-form-item>
              <el-form-item>
                <el-button type="primary" @click="handleMenuSetting" :loading="jt1078ParamsLoading">Salvar menu</el-button>
              </el-form-item>
            </el-form>
          </el-tab-pane>

          <!-- Serviço de informações aba -->
          <el-tab-pane label="Serviço de informações" name="infoService">
            <div class="panel-section-title" style="font-weight: bold; font-size: 16px; margin-bottom: 15px;">
              Serviço de informações
            </div>
            <el-form :model="jt1078InfoServiceForm" label-width="120px" class="data-form" style="margin-top: 20px;">
              <el-form-item label="Tipo de informação">
                <el-input-number v-model="jt1078InfoServiceForm.type" :min="0" size="small" style="width: 100%;" />
              </el-form-item>
              <el-form-item label="Mensagem de texto">
                <el-input v-model="jt1078InfoServiceForm.content" type="textarea" :rows="4" size="small" />
              </el-form-item>
              <el-form-item>
                <el-button type="primary" @click="handleInfoService" :loading="jt1078ParamsLoading">Enviar informação</el-button>
              </el-form-item>
            </el-form>
          </el-tab-pane>

          <!-- Retorno de chamada aba -->
          <el-tab-pane label="Retorno de chamada" name="phoneCallback">
            <div class="panel-section-title" style="font-weight: bold; font-size: 16px; margin-bottom: 15px;">
              Retorno de chamada
            </div>
            <el-form :model="jt1078PhoneCallbackForm" label-width="120px" class="data-form" style="margin-top: 20px;">
              <el-form-item label="Tipo">
                <el-select v-model="jt1078PhoneCallbackForm.type" size="small" style="width: 100%;">
                  <el-option label="Chamada" :value="0" />
                  <el-option label="Escuta" :value="1" />
                </el-select>
              </el-form-item>
              <el-form-item label="Telefone">
                <el-input v-model="jt1078PhoneCallbackForm.phoneNumber" size="small" />
              </el-form-item>
              <el-form-item>
                <el-button type="primary" @click="handlePhoneCallback" :loading="jt1078ParamsLoading">Retornar chamada</el-button>
              </el-form-item>
            </el-form>
          </el-tab-pane>

          <!-- Configurar agenda telefônica aba -->
          <el-tab-pane label="Agenda telefônica" name="phoneBook">
            <div class="panel-section-title" style="font-weight: bold; font-size: 16px; margin-bottom: 15px;">
              Configurar agenda telefônica
            </div>
            <el-form :model="jt1078PhoneBookForm" label-width="120px" class="data-form" style="margin-top: 20px;">
              <el-form-item label="Tipo de configuração">
                <el-select v-model="jt1078PhoneBookForm.type" size="small" style="width: 100%;">
                  <el-option label="Limpar" :value="0" />
                  <el-option label="Atualizar(Limpar antes,Acrescentar depois)" :value="1" />
                  <el-option label="Acrescentar" :value="2" />
                  <el-option label="Editar" :value="3" />
                  <el-option label="Excluir específico" :value="4" />
                </el-select>
              </el-form-item>
              <el-form-item label="Lista de contatos">
                <div style="width: 100%;">
                  <div v-for="(contact, index) in jt1078PhoneBookForm.contacts" :key="index" style="display: flex; gap: 10px; margin-bottom: 10px;">
                    <el-input-number v-model="contact.sign" :min="0" size="small" placeholder="Sinalizador" style="flex: 1;" />
                    <el-input v-model="contact.phone" size="small" placeholder="Telefone" style="flex: 2;" />
                    <el-input v-model="contact.name" size="small" placeholder="Contato" style="flex: 2;" />
                    <el-button type="danger" size="small" @click="jt1078PhoneBookForm.contacts.splice(index, 1)" icon="Delete">Excluir</el-button>
                  </div>
                  <el-button type="primary" size="small" @click="jt1078PhoneBookForm.contacts.push({ sign: 0, phone: '', name: '' })" icon="Plus">Adicionar contato</el-button>
                </div>
              </el-form-item>
              <el-form-item>
                <el-button type="primary" @click="handleSetPhoneBook" :loading="jt1078ParamsLoading">Configurar agenda telefônica</el-button>
              </el-form-item>
            </el-form>
          </el-tab-pane>

          <!-- Controle do veículo aba -->
          <el-tab-pane label="Controle do veículo" name="vehicleControl">
            <div class="panel-section-title" style="font-weight: bold; font-size: 16px; margin-bottom: 15px;">
              Controle do veículo
            </div>
            <el-form :model="jt1078VehicleControlForm" label-width="120px" class="data-form" style="margin-top: 20px;">
              <el-form-item label="Tipo de controle">
                <el-select v-model="jt1078VehicleControlForm.type" size="small" style="width: 100%;">
                  <el-option label="Travar portas" :value="1" />
                </el-select>
              </el-form-item>
              <el-form-item label="Sinalizador de controle">
                <el-select v-model="jt1078VehicleControlForm.param" size="small" style="width: 100%;">
                  <el-option label="Destravar portas" :value="0" />
                  <el-option label="Travar portas" :value="1" />
                </el-select>
              </el-form-item>
              <el-form-item>
                <el-button type="primary" @click="handleVehicleControl" :loading="jt1078ParamsLoading">Controle de execução</el-button>
              </el-form-item>
            </el-form>
            <el-alert
              v-if="jt1078VehicleControlResult"
              title="Resultado do controle"
              type="success"
              :description="JSON.stringify(jt1078VehicleControlResult, null, 2)"
              style="margin-top: 20px;"
            />
          </el-tab-pane>

          <!-- Área circular aba -->
          <el-tab-pane label="Área circular" name="circleArea">
            <div class="panel-section-title" style="font-weight: bold; font-size: 16px; margin-bottom: 15px;">
              Definir área circular
            </div>
            <el-form :model="jt1078CircleAreaForm" label-width="120px" class="data-form" style="margin-top: 20px;">
              <el-form-item label="Definir propriedades">
                <el-select v-model="jt1078CircleAreaForm.action" size="small" style="width: 100%;">
                  <el-option label="Atualizar(Limpar antes,Acrescentar depois)" :value="1" />
                  <el-option label="Acrescentar" :value="2" />
                  <el-option label="Editar" :value="3" />
                </el-select>
              </el-form-item>
              <el-form-item label="Lista de áreas">
                <div v-for="(item, index) in jt1078CircleAreaForm.items" :key="index" style="border: 1px solid #e6e6e6; padding: 10px; margin-bottom: 10px; border-radius: 4px;">
                  <div style="display: flex; gap: 10px; margin-bottom: 10px;">
                    <el-input-number v-model="item.id" :min="0" size="small" placeholder="ID da área" style="flex: 1;" />
                    <el-input-number v-model="item.attribute" :min="0" size="small" placeholder="Propriedades da área" style="flex: 1;" />
                  </div>
                  <div style="display: flex; gap: 10px; margin-bottom: 10px;">
                    <el-input-number v-model="item.latitude" :min="0" size="small" placeholder="Latitude do centro" style="flex: 1;" />
                    <el-input-number v-model="item.longitude" :min="0" size="small" placeholder="Longitude do centro" style="flex: 1;" />
                    <el-input-number v-model="item.radius" :min="0" size="small" placeholder="Raio(m)" style="flex: 1;" />
                  </div>
                  <div style="display: flex; gap: 10px; margin-bottom: 10px;">
                    <el-date-picker v-model="item.startTime" type="datetime" placeholder="Início" size="small" style="flex: 1;" />
                    <el-date-picker v-model="item.endTime" type="datetime" placeholder="Fim" size="small" style="flex: 1;" />
                  </div>
                  <div style="display: flex; gap: 10px; margin-bottom: 10px;">
                    <el-input-number v-model="item.maxSpeed" :min="0" size="small" placeholder="Velocidade máxima" style="flex: 1;" />
                    <el-input-number v-model="item.duration" :min="0" size="small" placeholder="Duração do excesso de velocidade" style="flex: 1;" />
                    <el-input-number v-model="item.nightMaxSpeed" :min="0" size="small" placeholder="Velocidade máxima noturna" style="flex: 1;" />
                  </div>
                  <el-input v-model="item.name" placeholder="Nome da área" size="small" style="margin-bottom: 10px;" />
                  <el-button type="danger" size="small" @click="jt1078CircleAreaForm.items.splice(index, 1)" icon="Delete">Excluir</el-button>
                </div>
                <el-button type="primary" size="small" @click="jt1078CircleAreaForm.items.push({ id: 0, attribute: 0, latitude: 0, longitude: 0, radius: 0, startTime: '', endTime: '', maxSpeed: null, duration: null, nightMaxSpeed: null, name: '' })" icon="Plus">Adicionar área</el-button>
              </el-form-item>
              <el-form-item>
                <el-button type="primary" @click="handleSetCircleArea" :loading="jt1078ParamsLoading">Definir área circular</el-button>
              </el-form-item>
            </el-form>
            
            <div class="panel-section-title" style="font-weight: bold; font-size: 16px; margin-bottom: 15px; margin-top: 30px;">
              Excluir área circular
            </div>
            <el-form :model="jt1078DeleteCircleForm" label-width="120px" class="data-form" style="margin-top: 20px;">
              <el-form-item label="Lista de IDs de área">
                <div v-for="(id, index) in jt1078DeleteCircleForm.ids" :key="index" style="display: flex; gap: 10px; margin-bottom: 10px;">
                  <el-input-number v-model="jt1078DeleteCircleForm.ids[index]" :min="0" size="small" placeholder="ID da área" style="flex: 1;" />
                  <el-button type="danger" size="small" @click="jt1078DeleteCircleForm.ids.splice(index, 1)" icon="Delete">Excluir</el-button>
                </div>
                <el-button type="primary" size="small" @click="jt1078DeleteCircleForm.ids.push(0)" icon="Plus">Adicionar ID</el-button>
              </el-form-item>
              <el-form-item>
                <el-button type="primary" @click="handleDeleteCircleArea" :loading="jt1078ParamsLoading">Excluir área circular</el-button>
              </el-form-item>
            </el-form>
          </el-tab-pane>

          <!-- Área retangular aba -->
          <el-tab-pane label="Área retangular" name="rectArea">
            <div class="panel-section-title" style="font-weight: bold; font-size: 16px; margin-bottom: 15px;">
              Definir área retangular
            </div>
            <el-form :model="jt1078RectAreaForm" label-width="120px" class="data-form" style="margin-top: 20px;">
              <el-form-item label="Definir propriedades">
                <el-select v-model="jt1078RectAreaForm.action" size="small" style="width: 100%;">
                  <el-option label="Atualizar(Limpar antes,Acrescentar depois)" :value="1" />
                  <el-option label="Acrescentar" :value="2" />
                  <el-option label="Editar" :value="3" />
                </el-select>
              </el-form-item>
              <el-form-item label="Lista de áreas">
                <div v-for="(item, index) in jt1078RectAreaForm.items" :key="index" style="border: 1px solid #e6e6e6; padding: 10px; margin-bottom: 10px; border-radius: 4px;">
                  <div style="display: flex; gap: 10px; margin-bottom: 10px;">
                    <el-input-number v-model="item.id" :min="0" size="small" placeholder="ID da área" style="flex: 1;" />
                    <el-input-number v-model="item.attribute" :min="0" size="small" placeholder="Propriedades da área" style="flex: 1;" />
                  </div>
                  <div style="display: flex; gap: 10px; margin-bottom: 10px;">
                    <el-input-number v-model="item.latitudeUL" :min="0" size="small" placeholder="Latitude superior esquerda" style="flex: 1;" />
                    <el-input-number v-model="item.longitudeUL" :min="0" size="small" placeholder="Longitude superior esquerda" style="flex: 1;" />
                  </div>
                  <div style="display: flex; gap: 10px; margin-bottom: 10px;">
                    <el-input-number v-model="item.latitudeLR" :min="0" size="small" placeholder="Latitude inferior direita" style="flex: 1;" />
                    <el-input-number v-model="item.longitudeLR" :min="0" size="small" placeholder="Longitude inferior direita" style="flex: 1;" />
                  </div>
                  <div style="display: flex; gap: 10px; margin-bottom: 10px;">
                    <el-date-picker v-model="item.startTime" type="datetime" placeholder="Início" size="small" style="flex: 1;" />
                    <el-date-picker v-model="item.endTime" type="datetime" placeholder="Fim" size="small" style="flex: 1;" />
                  </div>
                  <div style="display: flex; gap: 10px; margin-bottom: 10px;">
                    <el-input-number v-model="item.maxSpeed" :min="0" size="small" placeholder="Velocidade máxima" style="flex: 1;" />
                    <el-input-number v-model="item.duration" :min="0" size="small" placeholder="Duração do excesso de velocidade" style="flex: 1;" />
                    <el-input-number v-model="item.nightMaxSpeed" :min="0" size="small" placeholder="Velocidade máxima noturna" style="flex: 1;" />
                  </div>
                  <el-input v-model="item.name" placeholder="Nome da área" size="small" style="margin-bottom: 10px;" />
                  <el-button type="danger" size="small" @click="jt1078RectAreaForm.items.splice(index, 1)" icon="Delete">Excluir</el-button>
                </div>
                <el-button type="primary" size="small" @click="jt1078RectAreaForm.items.push({ id: 0, attribute: 0, latitudeUL: 0, longitudeUL: 0, latitudeLR: 0, longitudeLR: 0, startTime: '', endTime: '', maxSpeed: null, duration: null, nightMaxSpeed: null, name: '' })" icon="Plus">Adicionar área</el-button>
              </el-form-item>
              <el-form-item>
                <el-button type="primary" @click="handleSetRectArea" :loading="jt1078ParamsLoading">Definir área retangular</el-button>
              </el-form-item>
            </el-form>
            
            <div class="panel-section-title" style="font-weight: bold; font-size: 16px; margin-bottom: 15px; margin-top: 30px;">
              Excluir área retangular
            </div>
            <el-form :model="jt1078DeleteRectForm" label-width="120px" class="data-form" style="margin-top: 20px;">
              <el-form-item label="Lista de IDs de área">
                <div v-for="(id, index) in jt1078DeleteRectForm.ids" :key="index" style="display: flex; gap: 10px; margin-bottom: 10px;">
                  <el-input-number v-model="jt1078DeleteRectForm.ids[index]" :min="0" size="small" placeholder="ID da área" style="flex: 1;" />
                  <el-button type="danger" size="small" @click="jt1078DeleteRectForm.ids.splice(index, 1)" icon="Delete">Excluir</el-button>
                </div>
                <el-button type="primary" size="small" @click="jt1078DeleteRectForm.ids.push(0)" icon="Plus">Adicionar ID</el-button>
              </el-form-item>
              <el-form-item>
                <el-button type="primary" @click="handleDeleteRectArea" :loading="jt1078ParamsLoading">Excluir área retangular</el-button>
              </el-form-item>
            </el-form>
          </el-tab-pane>

          <!-- Área poligonal aba -->
          <el-tab-pane label="Área poligonal" name="polygonArea">
            <div class="panel-section-title" style="font-weight: bold; font-size: 16px; margin-bottom: 15px;">
              Definir área poligonal
            </div>
            <el-form :model="jt1078PolygonAreaForm" label-width="120px" class="data-form" style="margin-top: 20px;">
              <el-form-item label="ID da área">
                <el-input-number v-model="jt1078PolygonAreaForm.id" :min="0" size="small" style="width: 100%;" />
              </el-form-item>
              <el-form-item label="Propriedades da área">
                <el-input-number v-model="jt1078PolygonAreaForm.attribute" :min="0" size="small" style="width: 100%;" />
              </el-form-item>
              <el-form-item label="Início">
                <el-date-picker v-model="jt1078PolygonAreaForm.startTime" type="datetime" placeholder="Início" size="small" style="width: 100%;" />
              </el-form-item>
              <el-form-item label="Fim">
                <el-date-picker v-model="jt1078PolygonAreaForm.endTime" type="datetime" placeholder="Fim" size="small" style="width: 100%;" />
              </el-form-item>
              <el-form-item label="Velocidade máxima">
                <el-input-number v-model="jt1078PolygonAreaForm.maxSpeed" :min="0" size="small" style="width: 100%;" />
              </el-form-item>
              <el-form-item label="Duração do excesso de velocidade">
                <el-input-number v-model="jt1078PolygonAreaForm.duration" :min="0" size="small" style="width: 100%;" />
              </el-form-item>
              <el-form-item label="Velocidade máxima noturna">
                <el-input-number v-model="jt1078PolygonAreaForm.nightMaxSpeed" :min="0" size="small" style="width: 100%;" />
              </el-form-item>
              <el-form-item label="Nome da área">
                <el-input v-model="jt1078PolygonAreaForm.name" placeholder="Nome da área" size="small" style="width: 100%;" />
              </el-form-item>
              <el-form-item label="Lista de vértices">
                <div v-for="(point, index) in jt1078PolygonAreaForm.points" :key="index" style="border: 1px solid #e6e6e6; padding: 10px; margin-bottom: 10px; border-radius: 4px;">
                  <div style="display: flex; gap: 10px;">
                    <el-input-number v-model="point.latitude" :min="0" size="small" placeholder="Latitude" style="flex: 1;" />
                    <el-input-number v-model="point.longitude" :min="0" size="small" placeholder="Longitude" style="flex: 1;" />
                  </div>
                  <el-button type="danger" size="small" @click="jt1078PolygonAreaForm.points.splice(index, 1)" icon="Delete" style="margin-top: 10px;">Excluir</el-button>
                </div>
                <el-button type="primary" size="small" @click="jt1078PolygonAreaForm.points.push({ latitude: 0, longitude: 0 })" icon="Plus">Adicionar vértice</el-button>
              </el-form-item>
              <el-form-item>
                <el-button type="primary" @click="handleSetPolygonArea" :loading="jt1078ParamsLoading">Definir área poligonal</el-button>
              </el-form-item>
            </el-form>
            
            <div class="panel-section-title" style="font-weight: bold; font-size: 16px; margin-bottom: 15px; margin-top: 30px;">
              Excluir área poligonal
            </div>
            <el-form :model="jt1078DeletePolygonForm" label-width="120px" class="data-form" style="margin-top: 20px;">
              <el-form-item label="Lista de IDs de área">
                <div v-for="(id, index) in jt1078DeletePolygonForm.ids" :key="index" style="display: flex; gap: 10px; margin-bottom: 10px;">
                  <el-input-number v-model="jt1078DeletePolygonForm.ids[index]" :min="0" size="small" placeholder="ID da área" style="flex: 1;" />
                  <el-button type="danger" size="small" @click="jt1078DeletePolygonForm.ids.splice(index, 1)" icon="Delete">Excluir</el-button>
                </div>
                <el-button type="primary" size="small" @click="jt1078DeletePolygonForm.ids.push(0)" icon="Plus">Adicionar ID</el-button>
              </el-form-item>
              <el-form-item>
                <el-button type="primary" @click="handleDeletePolygonArea" :loading="jt1078ParamsLoading">Excluir área poligonal</el-button>
              </el-form-item>
            </el-form>
          </el-tab-pane>

          <!-- Gerenciamento de rotas aba -->
          <el-tab-pane label="Gerenciamento de rotas" name="routeManagement">
            <div class="panel-section-title" style="font-weight: bold; font-size: 16px; margin-bottom: 15px;">
              Definir rota
            </div>
            <el-form :model="jt1078RouteForm" label-width="120px" class="data-form" style="margin-top: 20px;">
              <el-form-item label="ID da rota">
                <el-input-number v-model="jt1078RouteForm.id" :min="0" size="small" style="width: 100%;" />
              </el-form-item>
              <el-form-item label="Propriedades da rota">
                <el-input-number v-model="jt1078RouteForm.attribute" :min="0" size="small" style="width: 100%;" />
              </el-form-item>
              <el-form-item label="Início">
                <el-date-picker v-model="jt1078RouteForm.startTime" type="datetime" placeholder="Início" size="small" style="width: 100%;" />
              </el-form-item>
              <el-form-item label="Fim">
                <el-date-picker v-model="jt1078RouteForm.endTime" type="datetime" placeholder="Fim" size="small" style="width: 100%;" />
              </el-form-item>
              <el-form-item label="Nome da rota">
                <el-input v-model="jt1078RouteForm.name" placeholder="Nome da rota" size="small" style="width: 100%;" />
              </el-form-item>
              <el-form-item label="Pontos da rota">
                <div v-for="(item, index) in jt1078RouteForm.items" :key="index" style="border: 1px solid #e6e6e6; padding: 10px; margin-bottom: 10px; border-radius: 4px;">
                  <div style="display: flex; gap: 10px; margin-bottom: 10px;">
                    <el-input-number v-model="item.id" :min="0" size="small" placeholder="Ponto ID" style="flex: 1;" />
                    <el-input-number v-model="item.routeId" :min="0" size="small" placeholder="ID da rota" style="flex: 1;" />
                  </div>
                  <div style="display: flex; gap: 10px; margin-bottom: 10px;">
                    <el-input-number v-model="item.latitude" :min="0" size="small" placeholder="Latitude" style="flex: 1;" />
                    <el-input-number v-model="item.longitude" :min="0" size="small" placeholder="Longitude" style="flex: 1;" />
                  </div>
                  <div style="display: flex; gap: 10px; margin-bottom: 10px;">
                    <el-input-number v-model="item.width" :min="0" size="small" placeholder="Largura do trecho" style="flex: 1;" />
                    <el-input-number v-model="item.attribute" :min="0" size="small" placeholder="Propriedades do trecho" style="flex: 1;" />
                  </div>
                  <div style="display: flex; gap: 10px; margin-bottom: 10px;">
                    <el-input-number v-model="item.upperLimit" :min="0" size="small" placeholder="Velocidade máxima" style="flex: 1;" />
                    <el-input-number v-model="item.lowerLimit" :min="0" size="small" placeholder="Velocidade mínima" style="flex: 1;" />
                    <el-input-number v-model="item.maxSpeed" :min="0" size="small" placeholder="Velocidade máxima" style="flex: 1;" />
                  </div>
                  <div style="display: flex; gap: 10px; margin-bottom: 10px;">
                    <el-input-number v-model="item.duration" :min="0" size="small" placeholder="Duração do excesso de velocidade" style="flex: 1;" />
                    <el-input-number v-model="item.nightMaxSpeed" :min="0" size="small" placeholder="Velocidade máxima noturna" style="flex: 1;" />
                  </div>
                  <el-button type="danger" size="small" @click="jt1078RouteForm.items.splice(index, 1)" icon="Delete">Excluir</el-button>
                </div>
                <el-button type="primary" size="small" @click="jt1078RouteForm.items.push({ id: 0, routeId: 0, latitude: 0, longitude: 0, width: 0, attribute: 0, upperLimit: null, lowerLimit: null, maxSpeed: null, duration: null, nightMaxSpeed: null })" icon="Plus">Adicionar ponto de rota</el-button>
              </el-form-item>
              <el-form-item>
                <el-button type="primary" @click="handleSetRoute" :loading="jt1078ParamsLoading">Definir rota</el-button>
              </el-form-item>
            </el-form>
            
            <div class="panel-section-title" style="font-weight: bold; font-size: 16px; margin-bottom: 15px; margin-top: 30px;">
              Excluir rota
            </div>
            <el-form :model="jt1078DeleteRouteForm" label-width="120px" class="data-form" style="margin-top: 20px;">
              <el-form-item label="ID da rota Lista">
                <div v-for="(id, index) in jt1078DeleteRouteForm.ids" :key="index" style="display: flex; gap: 10px; margin-bottom: 10px;">
                  <el-input-number v-model="jt1078DeleteRouteForm.ids[index]" :min="0" size="small" placeholder="ID da rota" style="flex: 1;" />
                  <el-button type="danger" size="small" @click="jt1078DeleteRouteForm.ids.splice(index, 1)" icon="Delete">Excluir</el-button>
                </div>
                <el-button type="primary" size="small" @click="jt1078DeleteRouteForm.ids.push(0)" icon="Plus">Adicionar ID</el-button>
              </el-form-item>
              <el-form-item>
                <el-button type="primary" @click="handleDeleteRoute" :loading="jt1078ParamsLoading">Excluir rota</el-button>
              </el-form-item>
            </el-form>

            <div class="panel-section-title" style="font-weight: bold; font-size: 16px; margin-bottom: 15px; margin-top: 30px;">
              Consultar áreas ou rotas
            </div>
            <el-form :model="jt1078QueryAreaForm" label-width="120px" class="data-form" style="margin-top: 20px;">
              <el-form-item label="Tipo de consulta">
                <el-select v-model="jt1078QueryAreaForm.type" size="small" style="width: 100%;">
                  <el-option label="Área circular" :value="1" />
                  <el-option label="Área retangular" :value="2" />
                  <el-option label="Área poligonal" :value="3" />
                  <el-option label="Rota" :value="4" />
                </el-select>
              </el-form-item>
              <el-form-item label="ID Lista">
                <div v-for="(id, index) in jt1078QueryAreaForm.ids" :key="index" style="display: flex; gap: 10px; margin-bottom: 10px;">
                  <el-input-number v-model="jt1078QueryAreaForm.ids[index]" :min="0" size="small" placeholder="ID" style="flex: 1;" />
                  <el-button type="danger" size="small" @click="jt1078QueryAreaForm.ids.splice(index, 1)" icon="Delete">Excluir</el-button>
                </div>
                <el-button type="primary" size="small" @click="jt1078QueryAreaForm.ids.push(0)" icon="Plus">Adicionar ID</el-button>
              </el-form-item>
              <el-form-item>
                <el-button type="primary" @click="handleQueryAreaOrRoute" :loading="jt1078ParamsLoading">Buscar</el-button>
              </el-form-item>
            </el-form>
            <el-alert
              v-if="jt1078QueryAreaResult"
              title="Resultado da consulta"
              type="success"
              :description="JSON.stringify(jt1078QueryAreaResult, null, 2)"
              style="margin-top: 20px;"
            />
          </el-tab-pane>

          <!-- Registrador de bordo aba -->
          <el-tab-pane label="Registrador de bordo" name="tachograph">
            <div class="panel-section-title" style="font-weight: bold; font-size: 16px; margin-bottom: 15px;">
              Comando de coleta do registrador de bordo
            </div>
            <el-form label-width="120px" class="data-form" style="margin-top: 20px;">
              <el-form-item>
                <el-button type="primary" @click="handleTachographDataCollect" :loading="jt1078ParamsLoading">Enviar comando de coleta</el-button>
              </el-form-item>
            </el-form>
            
            <div class="panel-section-title" style="font-weight: bold; font-size: 16px; margin-bottom: 15px; margin-top: 30px;">
              Comando de envio de parâmetros ao registrador
            </div>
            <el-form :model="jt1078TachographParamSendForm" label-width="120px" class="data-form" style="margin-top: 20px;">
              <el-form-item label="Código do comando">
                <el-select v-model="jt1078TachographParamSendForm.type" size="small" style="width: 100%;">
                  <el-option label="130-Definir dados do veículo" :value="130" />
                  <el-option label="131-Definir data da primeira instalação" :value="131" />
                  <el-option label="132-Definir configuração de status" :value="132" />
                  <el-option label="194-Definir hora do registrador" :value="194" />
                  <el-option label="195-Definir coeficiente de pulsos" :value="195" />
                  <el-option label="196-Definir quilometragem inicial" :value="196" />
                </el-select>
              </el-form-item>
              <el-form-item label="Conteúdo dos dados">
                <el-input v-model="jt1078TachographParamSendForm.content" type="textarea" :rows="4" placeholder="Digite o conteúdo dos dados (opcional)" />
              </el-form-item>
              <el-form-item>
                <el-button type="primary" @click="handleTachographParamSend" :loading="jt1078ParamsLoading">Enviar parâmetros</el-button>
              </el-form-item>
            </el-form>
          </el-tab-pane>

          <!-- Dados do motorista aba -->
          <el-tab-pane label="Identificação do motorista" name="driverInfo">
            <div class="panel-section-title" style="font-weight: bold; font-size: 16px; margin-bottom: 15px;">
              Dados do motorista
            </div>
            <div v-if="jt1078DriverInfoResult" style="margin-top: 20px;">
              <div class="terminal-params-table-wrapper">
                <el-table :data="Object.entries(jt1078DriverInfoResult).map(([key, value]) => ({ key, value }))" border style="width: 100%;">
                  <el-table-column prop="key" label="Propriedade" width="180">
                    <template #default="{ row }">
                      {{ jt1078DriverInfoFieldMap[row.key] || row.key }}
                    </template>
                  </el-table-column>
                  <el-table-column prop="value" label="Valor">
                    <template #default="{ row }">
                      <span v-if="typeof row.value === 'boolean'">{{ row.value ? 'Sim' : 'Não' }}</span>
                      <span v-else-if="typeof row.value === 'object'">{{ JSON.stringify(row.value, null, 2) }}</span>
                      <span v-else>{{ row.value }}</span>
                    </template>
                  </el-table-column>
                </el-table>
              </div>
            </div>
            <el-empty v-else description="Nenhum dado do motorista. Clique em Buscar para carregar." style="padding: 40px 0;" />
            <div style="margin-top: 20px; text-align: center;">
              <el-button type="primary" @click="handleReportDriverInfo" :loading="jt1078ParamsLoading">Solicitar os dados do motorista</el-button>
            </div>
          </el-tab-pane>

          <!-- Foto pela câmera aba -->
          <el-tab-pane label="Foto pela câmera" name="cameraShoot">
            <div class="panel-section-title" style="font-weight: bold; font-size: 16px; margin-bottom: 15px;">
              Comando de foto imediata
            </div>
            <el-form :model="jt1078CameraShootForm" label-width="140px" class="data-form" style="margin-top: 20px;">
              <el-form-item label="ID do canal">
                <el-input-number v-model="jt1078CameraShootForm.channelId" :min="1" size="small" style="width: 100%;" />
              </el-form-item>
              <el-form-item label="Comando de foto">
                <el-select v-model="jt1078CameraShootForm.command" size="small" style="width: 100%;">
                  <el-option label="Parar" :value="0" />
                  <el-option label="Gravação" :value="65535" />
                  <el-option label="Foto 1" :value="1" />
                  <el-option label="Foto 2" :value="2" />
                  <el-option label="Foto 3" :value="3" />
                  <el-option label="Foto 4" :value="4" />
                  <el-option label="Foto 5" :value="5" />
                </el-select>
              </el-form-item>
              <el-form-item label="Intervalo entre fotos/Duração da gravação(s)">
                <el-input-number v-model="jt1078CameraShootForm.time" :min="0" size="small" style="width: 100%;" />
              </el-form-item>
              <el-form-item label="Sinalizador de gravação">
                <el-select v-model="jt1078CameraShootForm.save" size="small" style="width: 100%;">
                  <el-option label="Envio em tempo real" :value="0" />
                  <el-option label="Salvar" :value="1" />
                </el-select>
              </el-form-item>
              <el-form-item label="Resolução">
                <el-select v-model="jt1078CameraShootForm.resolution" size="small" style="width: 100%;">
                  <el-option label="320x240" :value="1" />
                  <el-option label="640x480" :value="2" />
                  <el-option label="800x600" :value="3" />
                  <el-option label="1024x768" :value="4" />
                  <el-option label="176x144 (QCIF)" :value="5" />
                  <el-option label="352x288 (CIF)" :value="6" />
                  <el-option label="704x288 (HALF D1)" :value="7" />
                  <el-option label="704x576 (D1)" :value="8" />
                </el-select>
              </el-form-item>
              <el-form-item label="Imagem/Qualidade do vídeo(1-10)">
                <el-input-number v-model="jt1078CameraShootForm.quality" :min="1" :max="10" size="small" style="width: 100%;" />
              </el-form-item>
              <el-form-item label="Brilho(0-255)">
                <el-input-number v-model="jt1078CameraShootForm.brightness" :min="0" :max="255" size="small" style="width: 100%;" />
              </el-form-item>
              <el-form-item label="Contraste(0-127)">
                <el-input-number v-model="jt1078CameraShootForm.contrast" :min="0" :max="127" size="small" style="width: 100%;" />
              </el-form-item>
              <el-form-item label="Saturação(0-127)">
                <el-input-number v-model="jt1078CameraShootForm.saturation" :min="0" :max="127" size="small" style="width: 100%;" />
              </el-form-item>
              <el-form-item label="Matiz(0-255)">
                <el-input-number v-model="jt1078CameraShootForm.chroma" :min="0" :max="255" size="small" style="width: 100%;" />
              </el-form-item>
              <el-form-item>
                <el-button type="primary" @click="handleCameraShoot" :loading="jt1078ParamsLoading">Enviar comando de foto</el-button>
              </el-form-item>
            </el-form>
          </el-tab-pane>

          <!-- Mídias aba -->
          <el-tab-pane label="Mídias" name="multimedia">
            <div class="panel-section-title" style="font-weight: bold; font-size: 16px; margin-bottom: 15px;">
              Busca de mídias armazenadas
            </div>
            <el-form :model="jt1078SearchMultimediaForm" label-width="140px" class="data-form" style="margin-top: 20px;">
              <el-form-item label="Tipo de mídia">
                <el-select v-model="jt1078SearchMultimediaForm.type" size="small" style="width: 100%;">
                  <el-option label="Imagem" :value="0" />
                  <el-option label="Áudio" :value="1" />
                  <el-option label="Vídeo" :value="2" />
                </el-select>
              </el-form-item>
              <el-form-item label="ID do canal(0=Todos)">
                <el-input-number v-model="jt1078SearchMultimediaForm.channelId" :min="0" size="small" style="width: 100%;" />
              </el-form-item>
              <el-form-item label="Código do evento">
                <el-select v-model="jt1078SearchMultimediaForm.event" size="small" style="width: 100%;">
                  <el-option label="Comando da plataforma" :value="0" />
                  <el-option label="Ação programada" :value="1" />
                  <el-option label="Disparo de alarme de assalto" :value="2" />
                  <el-option label="Disparo de alarme de colisão/capotamento" :value="3" />
                </el-select>
              </el-form-item>
              <el-form-item label="Início">
                <el-date-picker v-model="jt1078SearchMultimediaForm.startTime" type="datetime" placeholder="Selecione data e hora" size="small" style="width: 100%;" />
              </el-form-item>
              <el-form-item label="Fim">
                <el-date-picker v-model="jt1078SearchMultimediaForm.endTime" type="datetime" placeholder="Selecione data e hora" size="small" style="width: 100%;" />
              </el-form-item>
              <el-form-item>
                <el-button type="primary" @click="handleSearchMultimedia" :loading="jt1078ParamsLoading">Buscar mídias</el-button>
              </el-form-item>
            </el-form>
            <el-alert
              v-if="jt1078SearchMultimediaResult"
              title="Resultado da busca"
              type="success"
              :description="JSON.stringify(jt1078SearchMultimediaResult, null, 2)"
              style="margin-top: 20px;"
            />
            
            <div class="panel-section-title" style="font-weight: bold; font-size: 16px; margin-bottom: 15px; margin-top: 30px;">
              Upload de mídias armazenadas
            </div>
            <el-form :model="jt1078UploadMultimediaForm" label-width="140px" class="data-form" style="margin-top: 20px;">
              <el-form-item label="Tipo de mídia">
                <el-select v-model="jt1078UploadMultimediaForm.type" size="small" style="width: 100%;">
                  <el-option label="Imagem" :value="0" />
                  <el-option label="Áudio" :value="1" />
                  <el-option label="Vídeo" :value="2" />
                </el-select>
              </el-form-item>
              <el-form-item label="ID do canal">
                <el-input-number v-model="jt1078UploadMultimediaForm.channelId" :min="0" size="small" style="width: 100%;" />
              </el-form-item>
              <el-form-item label="Código do evento">
                <el-select v-model="jt1078UploadMultimediaForm.event" size="small" style="width: 100%;">
                  <el-option label="Comando da plataforma" :value="0" />
                  <el-option label="Ação programada" :value="1" />
                  <el-option label="Disparo de alarme de assalto" :value="2" />
                  <el-option label="Disparo de alarme de colisão/capotamento" :value="3" />
                </el-select>
              </el-form-item>
              <el-form-item label="Início">
                <el-date-picker v-model="jt1078UploadMultimediaForm.startTime" type="datetime" placeholder="Selecione data e hora" size="small" style="width: 100%;" />
              </el-form-item>
              <el-form-item label="Fim">
                <el-date-picker v-model="jt1078UploadMultimediaForm.endTime" type="datetime" placeholder="Selecione data e hora" size="small" style="width: 100%;" />
              </el-form-item>
              <el-form-item label="Sinalizador de exclusão">
                <el-select v-model="jt1078UploadMultimediaForm.delete" size="small" style="width: 100%;">
                  <el-option label="Manter" :value="0" />
                  <el-option label="Excluir" :value="1" />
                </el-select>
              </el-form-item>
              <el-form-item>
                <el-button type="primary" @click="handleUploadMultimedia" :loading="jt1078ParamsLoading">Enviar mídias</el-button>
              </el-form-item>
            </el-form>
          </el-tab-pane>

          <!-- Gravação de áudio aba -->
          <el-tab-pane label="Gravação de áudio" name="recording">
            <div class="panel-section-title" style="font-weight: bold; font-size: 16px; margin-bottom: 15px;">
              Comando de início de gravação de áudio
            </div>
            <el-form :model="jt1078StartRecordingForm" label-width="140px" class="data-form" style="margin-top: 20px;">
              <el-form-item label="Comando de gravação de áudio">
                <el-select v-model="jt1078StartRecordingForm.command" size="small" style="width: 100%;">
                  <el-option label="Parar gravação de áudio" :value="0" />
                  <el-option label="Iniciar gravação de áudio" :value="1" />
                </el-select>
              </el-form-item>
              <el-form-item label="Duração do áudio(s)">
                <el-input-number v-model="jt1078StartRecordingForm.time" :min="0" size="small" style="width: 100%;" />
              </el-form-item>
              <el-form-item label="Sinalizador de gravação">
                <el-select v-model="jt1078StartRecordingForm.save" size="small" style="width: 100%;">
                  <el-option label="Envio em tempo real" :value="0" />
                  <el-option label="Salvar" :value="1" />
                </el-select>
              </el-form-item>
              <el-form-item label="Taxa de amostragem de áudio">
                <el-select v-model="jt1078StartRecordingForm.audioSamplingRate" size="small" style="width: 100%;">
                  <el-option label="8K" :value="0" />
                  <el-option label="11K" :value="1" />
                  <el-option label="23K" :value="2" />
                  <el-option label="32K" :value="3" />
                </el-select>
              </el-form-item>
              <el-form-item>
                <el-button type="primary" @click="handleStartRecording" :loading="jt1078ParamsLoading">Enviar comando de gravação de áudio</el-button>
              </el-form-item>
            </el-form>
          </el-tab-pane>

          <!-- Mídia individual aba -->
          <el-tab-pane label="Mídia individual" name="singleMultimedia">
            <div class="panel-section-title" style="font-weight: bold; font-size: 16px; margin-bottom: 15px;">
              Comando de busca e upload de uma mídia
            </div>
            <el-form :model="jt1078SearchUploadMultimediaForm" label-width="140px" class="data-form" style="margin-top: 20px;">
              <el-form-item label="Mídia ID">
                <el-input-number v-model="jt1078SearchUploadMultimediaForm.id" :min="1" size="small" style="width: 100%;" />
              </el-form-item>
              <el-form-item label="Sinalizador de exclusão">
                <el-select v-model="jt1078SearchUploadMultimediaForm.delete" size="small" style="width: 100%;">
                  <el-option label="Manter" :value="0" />
                  <el-option label="Excluir" :value="1" />
                </el-select>
              </el-form-item>
              <el-form-item>
                <el-button type="primary" @click="handleSearchUploadMultimedia" :loading="jt1078ParamsLoading">Buscar e enviar mídia individual</el-button>
              </el-form-item>
            </el-form>
          </el-tab-pane>

          <!-- Atualização do terminal aba -->
          <el-tab-pane label="Atualização do terminal" name="terminalUpgrade">
            <div class="panel-section-title" style="font-weight: bold; font-size: 16px; margin-bottom: 15px;">
              Enviar pacote de atualização
            </div>
            <el-form :model="jt1078TerminalUpgradeForm" label-width="140px" class="data-form" style="margin-top: 20px;">
              <el-form-item label="Tipo de atualização">
                <el-select v-model="jt1078TerminalUpgradeForm.type" size="small" style="width: 100%;">
                  <el-option label="Terminal" :value="0" />
                  <el-option label="Leitor de cartão" :value="12" />
                  <el-option label="BeiDou" :value="52" />
                </el-select>
              </el-form-item>
              <el-form-item label="ID do fabricante">
                <el-input v-model="jt1078TerminalUpgradeForm.makerId" placeholder="Código do fabricante do terminal" size="small" />
              </el-form-item>
              <el-form-item label="Versão">
                <el-input v-model="jt1078TerminalUpgradeForm.version" placeholder="Versão" size="small" />
              </el-form-item>
              <el-form-item label="Pacote de dados">
                <el-input v-model="jt1078TerminalUpgradeForm.packet" type="textarea" :rows="4" placeholder="Pacote de dados(Base64 Código)" />
              </el-form-item>
              <el-form-item>
                <el-button type="primary" @click="handleTerminalUpgrade" :loading="jt1078ParamsLoading">Enviar pacote</el-button>
              </el-form-item>
            </el-form>
          </el-tab-pane>
        </el-tabs>
      </div>
      <div class="dialog-footer" style="margin-top: 20px;">
        <el-button @click="jt1078ParamsDialogVisible = false">Fechar</el-button>
        <el-button v-if="jt1078ParamsTabActive === 'params'" type="primary" @click="handleQueryJt1078Params" :loading="jt1078ParamsLoading" icon="Search">Consultar parâmetros</el-button>
        <el-button v-if="jt1078ParamsTabActive === 'params'" type="success" @click="handleSetJt1078Params" :loading="jt1078ParamsLoading" icon="Check" :disabled="!hasModifiedParams">Salvar alterações</el-button>
        <el-button v-if="jt1078ParamsTabActive === 'attribute'" type="primary" @click="handleQueryJt1078Attribute" :loading="jt1078ParamsLoading" icon="Search">Consultar propriedades</el-button>
        <el-button v-if="jt1078ParamsTabActive === 'location'" type="primary" @click="handleQueryJt1078Location" :loading="jt1078ParamsLoading" icon="Search">Consultar posição</el-button>
      </div>
    </el-dialog>
  </div>
</template>

<script setup lang="ts" name="Device">
import {onUnmounted, watch, nextTick, reactive, ref, getCurrentInstance, toRefs, computed} from "vue";
import useClipboard from "vue-clipboard3";
import { ElLoading } from "element-plus";
import {
  getHaiKangIsupDeviceConfig,
  setHaiKangIsupDeviceConfig,
  getHaiKangIsupVersionInfo
} from "@/api/qs/haikang-isup";
import EasyPlayer from "@/components/EasyPlayer";
import type {DeviceQueryParams, QsDevice} from "@/types/api/qs/device"
import {
  addDevice,
  changeDeviceStatus,
  delDevice,
  getDevice,
  getVideoSnapshot,
  listDevice,
  updateDevice,
  startPtz,
  endPtz,
  getPresetList,
  setPreset,
  gotoPreset,
  deletePreset,
  controlLight,
  controlWiper
} from "@/api/qs/device"
import {
    listHaiKangIsupDevice,
    rebootHaiKangIsupDevice,
    getHaiKangIsupDevTime,
    setHaiKangIsupDevTime,
    captureHaiKangIsupAndSave,
    downloadHaikangIsupRecordDirect,
    getHaiKangIsupDeviceInfo,
    getHaiKangIsupStorageInfo,
    getHaiKangIsupSDCardInfo,
    getHaiKangIsupBitrateInfo,
    getHaiKangIsupNetworkStatusInfo,
    getHaiKangIsupSoftwareVersionInfo,
    getHaiKangIsupPowerStateInfo,
    getHaiKangIsupCameraInfo,
    getHaiKangIsupSystemParam,
    getHaiKangIsupVideoParam,
    getHaiKangIsupSystemStatus,
    getHaiKangIsupDeviceInfoXml,
    upgradeHaiKangIsupDevice
} from "@/api/qs/haikang-isup";
import {HaikangIsupDevice, PullConfig, RTPServerParam, WSDiscoveryDevice, WSOnvifDevice} from "@/types/api";
import {
  DaHuaDevice,
  DaHuaDeviceInfo,
  DaHuaStorageInfo,
  DaHuaSystemResourceInfo,
  DaHuaSDCardInfo,
  DaHuaBitrateInfo,
  DaHuaNetworkStatusInfo,
  DaHuaSoftwareVersionInfo,
  DaHuaRecordStateInfo,
  DaHuaPowerStateInfo,
  DaHuaAlarmArmInfo,
  DaHuaCameraInfo,
  DaHuaRtspUrlInfo,
  DaHuaRecordDownloadRequest,
  DaHuaRecordDownloadResponse
} from "@/types/api/qs/dahua";
import {
  listDaHuaDevice, getDaHuaTime, setDaHuaTime, rebootDaHuaDevice, getDaHuaDeviceInfo, getDaHuaSystemParam,
  getDaHuaVideoParam, setDaHuaVideoParam, getDaHuaDeviceVideoParam, setDaHuaDeviceVideoParam, captureDaHuaAndSave,
  getDaHuaStorageInfo, getDaHuaSystemResourceInfo, getDaHuaSDCardInfo, getDaHuaBitrateInfo,
  getDaHuaNetworkStatusInfo, getDaHuaSoftwareVersionInfo, getDaHuaRecordStateInfo, getDaHuaPowerStateInfo,
  getDaHuaAlarmArmInfo, getDaHuaCameraInfo, getDaHuaRtspUrlInfo, downloadDaHuaRecord, downloadDaHuaRecordDirect
} from "@/api/qs/dahua";
import { 
  queryHaiKangRecord, 
  downloadHaikangRecordDirect, 
  captureHaikangAndSave, 
  getHaiKangDeviceInfo,
  getHaiKangStorageInfo,
  getHaiKangSDCardInfo,
  getHaiKangBitrateInfo,
  getHaiKangNetworkStatusInfo,
  getHaiKangSoftwareVersionInfo,
  getHaiKangRecordStateInfo,
  getHaiKangPowerStateInfo,
  getHaiKangAlarmArmInfo,
  getHaiKangCameraInfo,
  getHaiKangRtspUrlInfo,
  getHaiKangSystemParam,
  getHaiKangVideoParam,
  getHaiKangDevTime,
  setHaiKangDevTime,
  rebootHaiKangDevice
} from "@/api/qs/haikang";
import { saveAs } from "file-saver";
import {
  closeStreams,
  getStreamPushAddress,
  loadRecord,
  rtpPlay,
  stopRtpPlay,
  stopStreamPullPlay,
  streamPullPlay, streamPullPush,
  startGb28181Play, stopGb28181Play,
  startJt1078Play, stopJt1078Play
} from "@/api/qs/zlm";
import {DocumentCopy, InfoFilled, Refresh, Sunny, Moon, SwitchButton, CircleClose, Position, Plus, Delete, Download, WindPower, List, Grid, CircleCheck, Picture, VideoCamera, MapLocation, Monitor, More, ArrowDown, Clock, Camera, Cpu, Histogram, Bell, Lock, Key, Timer, Place, OfficeBuilding, CollectionTag, Link, Medal, SetUp, Box, Connection, Odometer, Files, TrendCharts, Tools, Lightning, Warning, Loading, Search, Setting, VideoPlay, VideoPause} from '@element-plus/icons-vue'
import StreamDropdown from "@/components/Channel/streamDropdown.vue";
import { queryTerminalParams, setTerminalParams, querySpecificTerminalParams, terminalControl, queryTerminalAttribute, queryLocation, tempLocationTrack, confirmAlarm, linkCheck, sendText, eventSetting, sendQuestion, menuSetting, infoService, phoneCallback, setPhoneBook, vehicleControl, setCircleArea, deleteCircleArea, setRectArea, deleteRectArea, setPolygonArea, deletePolygonArea, setRoute, deleteRoute, queryAreaOrRoute, tachographDataCollect, tachographParamSend, reportDriverInfo, queryTerminalAVProperties, cameraShoot, searchMultimedia, uploadMultimedia, startRecording, searchUploadMultimedia, terminalUpgrade } from "@/api/qs/jt1078";
import MediaInfo from "@/components/Channel/mediaInfo.vue";
import SelectMapPosition from '@/components/SelectMapPosition';
import ChannelCode from '@/views/components/common/channelCode.vue';
import DeviceSnapshotDialog from '@/components/DeviceSnapshotDialog/index.vue';
import {getOnvifDeviceList, onvifLogin, restartOnvifDevice, syncOnvifDeviceTime, getOnvifDeviceTime, getOnvifDeviceInfo, captureOnvifAndSave, getOnvifStorageConfigurations, getOnvifStorageCapabilities, getOnvifStorageState, getOnvifNetworkInterfaces, getOnvifNetworkProtocols, getOnvifVideoSourceConfigs, getOnvifVideoEncoderConfigs, getOnvifAudioSourceConfigs, getOnvifAudioEncoderConfigs, getOnvifVideoOutputConfigs} from "@/api/qs/onvif";
import {getAllDevices, getChannelsByDeviceId, refreshDevice, rebootGb28181Device, recordCmd, queryDeviceStatus, queryDeviceInfo, subscribeCatalog, unsubscribeCatalog, queryDeviceConfig, updateDeviceConfig, queryHomePosition, updateHomePosition, queryCruiseTrackList, queryCruiseTrack, queryPTZPosition, homePositionControl, ptzPreciseControl, startCruise, stopCruise, querySDCardStatus, formatSDCardControl} from "@/api/qs/gb28181";
import type {Gb28181Device, Gb28181Channel} from "@/types/api/qs/gb28181";
import {getAllDevice} from "@/api/qs/jt1078";
import type {Jt1078Device} from "@/types/api/qs/jt1078";
import {ElMessageBox} from "element-plus";
import {useRouter} from "vue-router";
import {captureFromStream, listSnapshot, delSnapshot} from "@/api/qs/snapshot";
import type { QsDeviceSnapshot, SnapshotQueryParams } from "@/types/api/qs/snapshot";

const {toClipboard} = useClipboard()

const {proxy} = getCurrentInstance()
const router = useRouter()
const {
  qs_status,
  qs_live_stream_type,
  qs_stream_type,
  qs_protocol,
  qs_device_status,
  qs_online_type,
  qs_onvif_auth,
} = proxy.useDict('qs_status', 'qs_live_stream_type', 'qs_stream_type', 'qs_protocol', 'qs_device_status', 'qs_online_type', 'qs_onvif_auth')

const deviceList = ref<QsDevice[]>([])
const viewMode = ref<string>('card') // 'list'  ou  'card'
const open = ref<boolean>(false)
const loading = ref<boolean>(true)
const showSearch = ref<boolean>(true)
const ids = ref<number[]>([])
const single = ref<boolean>(true)
const multiple = ref<boolean>(true)
const total = ref<number>(0)
const title = ref<string>("")

const haiKangIsupDeviceList = ref<HaikangIsupDevice[]>([])
const dahuaDeviceList = ref<DaHuaDevice[]>([])
const onvifDeviceList = ref<WSDiscoveryDevice[]>([])
const streamUris = ref<string>([])
const gb28181DeviceList = ref<Gb28181Device[]>([])
const gb28181ChannelList = ref<Gb28181Channel[]>([])
const jt1078DeviceList = ref<Jt1078Device[]>([])

// GB28181 Atualizar dispositivos entra grau
const refreshProgressDialogVisible = ref(false)
const refreshProgress = ref(0)
const refreshProgressColor = 'var(--el-color-primary)'

// Reproduzir
const easyPlayerOpen = ref(false)
const deviceRow = ref({})
const rtcUrl = ref("");
const flvUrl = ref("");
const wsUrl = ref('');
const tabActiveName = ref('media');
const streamInfo = ref({});
const quality = ref(['SD', 'HD', 'Full HD']);
const defaultQuality = ref('HD');
const isPtz = ref(true);
const isPresetSupported = ref(true); // suporta presets
const isGb28181Device = ref(false); // define se é GB28181 Dispositivo
const isQuality = ref(true);
const isLive = ref(true);
const sharedIframe = ref(null);
const captureLoading = ref(false);

// Lista de snapshots relacionado
const deviceSnapshotList = ref<QsDeviceSnapshot[]>([]);
const deviceSnapshotQuery = reactive({
  deviceId: undefined as number | undefined,
  pageNum: 1,
  pageSize: 10,
  snapshotType: undefined,
  sdkType: undefined
});
const deviceSnapshotTotal = ref(0);
const deviceSnapshotLoading = ref(false);

// PTZ
const controSpeed = ref(5);
const controSpeedMax = ref(10);
const controSpeedMin = ref(1);
const lastPtzCommand = ref('up'); // Salvar acima 1 vez PTZ comando

// Preset
const presetList = ref([]);
const selectedPresetIndex = ref(null);
const newPresetIndex = ref(1);
const newPresetName = ref('');
const presetDialogVisible = ref(false);
const presetFormRef = ref();

// dados do formulário de preset
const presetForm = reactive({
  index: 1,
  name: ''
});

// regras de validação do formulário de preset
const presetRules = {
  index: [
    { required: true, message: 'O código do preset é obrigatório', trigger: 'blur' }
  ],
  name: [
    { required: true, message: 'O nome do preset é obrigatório', trigger: 'blur' }
  ]
};

// Iluminação e Limpador
const lightOn = ref(false);
const wiperOn = ref(false);

// GB28181 recursos avançados
const homePositionForm = reactive({
  presetId: 1,
  dwellTime: 10
});

const cruiseTrackForm = reactive({
  trackId: 0
});

const cruiseTrackList = ref([]);

const ptzPreciseForm = reactive({
  pan: 0,
  tilt: 0,
  zoom: 0
});

const ptzPosition = reactive({
  pan: undefined as number | undefined,
  tilt: undefined as number | undefined,
  zoom: undefined as number | undefined
});

// dispositivo Dahua Sincronizar hora
const timeSyncDialogVisible = ref(false);
const timeSyncLoading = ref(false);
const timeSyncForm = reactive({
  deviceId: null as number | null,
  deviceIp: '',
  deviceType: '' as string,
  deviceTime: '',
  syncTime: '',
  syncType: false
});

// Informações do dispositivo Dahua
const deviceInfoDialogVisible = ref(false);
const deviceInfoLoading = ref(false);
const deviceInfoTabActive = ref('deviceInfo');
const deviceInfo = reactive<DaHuaDeviceInfo>({
  serialNumber: '',
  alarmInPortNum: undefined,
  alarmOutPortNum: undefined,
  diskNum: undefined,
  dvrType: undefined,
  channelNum: undefined,
  limitLoginTime: undefined,
  leftLogTimes: undefined,
  lockLeftTime: undefined
});
// ONVIF Informações do dispositivo
const onvifDeviceInfoDialogVisible = ref(false);
const onvifDeviceInfoLoading = ref(false);
const onvifDeviceInfoTabActive = ref('deviceInfo');
const onvifDeviceInfo = reactive({
  success: false,
  manufacturer: '',
  model: '',
  firmwareVersion: '',
  streamUris: [],
  profileCount: 0,
  profiles: []
});
// ONVIF Armazenamento
const onvifStorageDialogVisible = ref(false);
const onvifStorageLoading = ref(false);
const onvifStorageTabActive = ref('storageConfigurations');
const onvifStorageDevice = ref<any>(null);
const onvifStorageConfigurations = reactive({
  success: false
});
const onvifStorageCapabilities = reactive({
  success: false
});
const onvifStorageState = reactive({
  success: false
});
// ONVIF Configuração de rede Informações
const onvifNetworkInterfaces = reactive({
  success: false
});
const onvifNetworkProtocols = reactive({
  success: false
});
// ONVIF configuração de mídia Informações
const onvifVideoSourceConfigs = reactive({
  success: false
});
const onvifVideoEncoderConfigs = reactive({
  success: false
});
const onvifAudioSourceConfigs = reactive({
  success: false
});
const onvifAudioEncoderConfigs = reactive({
  success: false
});
const onvifVideoOutputConfigs = reactive({
  success: false
});
const systemParam = reactive({
  videoStandard: undefined as number | undefined,
  country: ''
});
const videoParam = reactive({
  channelId: 0,
  streamType: 0,
  formatType: undefined,
  videoEnable: undefined,
  compression: undefined,
  width: undefined,
  height: undefined,
  bitRateControl: undefined,
  bitRate: undefined,
  frameRate: undefined,
  iframeInterval: undefined,
  imageQuality: undefined
});
const deviceVideoParam = reactive({
  channelId: 0,
  brightness: undefined,
  contrast: undefined,
  saturation: undefined,
  chroma: undefined,
  sharpness: undefined,
  hue: undefined,
  gain: undefined,
  blackWhiteMode: undefined
});
const storageInfo = reactive<DaHuaStorageInfo>({
  storageDevices: []
});
const systemResourceInfo = reactive<DaHuaSystemResourceInfo>({
  success: false,
  cpuUsage: 0,
  memoryUsage: 0
});
const sdCardInfo = reactive<DaHuaSDCardInfo>({
  success: false,
  exists: false
});
// GB28181 Gerenciamento do cartão SD relacionado dados
const gb28181SdCardForm = reactive({
  sdCardId: 0
});
const gb28181SdCardInfo = reactive({});
const bitrateInfo = reactive<DaHuaBitrateInfo>({
  success: false,
  channelBitrates: []
});
const networkStatusInfo = reactive<DaHuaNetworkStatusInfo>({
  success: false
});
const softwareVersionInfo = reactive<DaHuaSoftwareVersionInfo>({
  success: false
});
const recordStateInfo = reactive<DaHuaRecordStateInfo>({
  success: false,
  wholeRecording: false,
  wholeEncoding: false,
  channelStates: []
});
const powerStateInfo = reactive<DaHuaPowerStateInfo>({
  success: false,
  powerStates: []
});
const alarmArmInfo = reactive<DaHuaAlarmArmInfo>({
  success: false,
  alarmStates: []
});
const cameraInfo = reactive<DaHuaCameraInfo>({
  success: false,
  cameraProperties: []
});
const rtspUrlInfo = reactive<DaHuaRtspUrlInfo>({
  success: false,
  rtspUrls: []
});
// JT1078 Parâmetros do terminal
const jt1078ParamsDialogVisible = ref(false);
const jt1078ParamsTabActive = ref('params');
const jt1078ParamsLoading = ref(false);
const jt1078CurrentDevice = reactive({
  deviceId: '',
  mobileNo: ''
});
const jt1078TerminalParams = reactive({});
// JT1078 Propriedades do terminal
const jt1078TerminalAttribute = reactive<any>({});
// JT1078 Propriedades do terminal Nome do campo mapeamento
const jt1078AttributeFieldMap: Record<string, string> = {
  messageId: 'ID da mensagem',
  properties: 'Propriedade',
  protocolVersion: 'Versão do protocolo',
  clientId: 'ID do cliente',
  serialNo: 'Nº sequencial',
  verified: 'Autenticado',
  version: 'Versão',
  reserved: 'Manter',
  subpackage: 'Fragmentado',
  bodyLength: 'Tamanho do corpo da mensagem',
  encryption: 'Criptografia',
  deviceType: 'Tipo de terminal',
  makerId: 'ID do fabricante',
  deviceModel: 'Modelo do terminal',
  deviceId: 'Terminal ID',
  iccid: 'Terminal SIM Cartão ICCID',
  hardwareVersion: 'Versão do hardware',
  firmwareVersion: 'Versão do firmware',
  gnssAttribute: 'GNSS Propriedades do módulo',
  networkAttribute: 'Propriedades do módulo de comunicação'
};
// JT1078 Dados do motorista Nome do campo mapeamento
const jt1078DriverInfoFieldMap: Record<string, string> = {
  messageId: 'ID da mensagem',
  properties: 'Propriedade',
  protocolVersion: 'Versão do protocolo',
  clientId: 'ID do cliente',
  serialNo: 'Nº sequencial',
  verified: 'Autenticado',
  status: 'Status',
  dateTime: 'Data e hora',
  cardStatus: 'Status do cartão SD',
  version: 'Versão',
  reserved: 'Manter',
  subpackage: 'Fragmentado',
  bodyLength: 'Tamanho do corpo da mensagem',
  encryption: 'Criptografia'
};
// JT1078 Propriedades de áudio e vídeo do terminal Nome do campo mapeamento
const jt1078TerminalAVPropertiesFieldMap: Record<string, string> = {
  messageId: 'ID da mensagem',
  properties: 'Propriedade',
  protocolVersion: 'Versão do protocolo',
  clientId: 'ID do cliente',
  serialNo: 'Nº sequencial',
  verified: 'Autenticado',
  audioFormat: 'Formato de codificação de áudio',
  audioChannels: 'Canais de áudio',
  audioSamplingRate: 'Taxa de amostragem de áudio',
  audioBitDepth: 'Precisão de amostragem de áudio',
  audioFrameLength: 'Tamanho do quadro de áudio',
  audioSupport: 'Saída de áudio',
  videoFormat: 'Formato de codificação de vídeo',
  maxAudioChannels: 'Máx. de canais de áudio',
  maxVideoChannels: 'Máx. de canais de vídeo',
  version: 'Versão',
  reserved: 'Manter',
  subpackage: 'Fragmentado',
  bodyLength: 'Tamanho do corpo da mensagem',
  encryption: 'Criptografia'
};
// JT1078 Localização Nome do campo mapeamento
const jt1078LocationFieldMap: Record<string, string> = {
  messageId: 'ID da mensagem',
  properties: 'Propriedade',
  protocolVersion: 'Versão do protocolo',
  clientId: 'ID do cliente',
  serialNo: 'Nº sequencial',
  verified: 'Autenticado',
  warnBit: 'Bits de alarme',
  statusBit: 'Bits de status',
  latitude: 'Latitude original',
  longitude: 'Longitude original',
  altitude: 'Altitude',
  speed: 'Velocidade original',
  direction: 'Direção',
  deviceTime: 'Hora do dispositivo',
  responseSerialNo: 'Nº sequencial da resposta',
  lng: 'Longitude',
  lat: 'Latitude',
  speedKph: 'Velocidade(km/h)',
  version: 'Versão',
  reserved: 'Manter',
  subpackage: 'Fragmentado',
  bodyLength: 'Tamanho do corpo da mensagem',
  encryption: 'Criptografia'
};
// JT1078 Localização
const jt1078Location = reactive<any>({});
// JT1078 Rastreamento temporário formulário
const jt1078TempLocationForm = reactive({
  interval: 10,
  validityPeriod: 600
});
// JT1078 Confirmar alarme manualmente formulário
const jt1078AlarmConfirmForm = reactive({
  responseSerialNo: 0,
  type: 0
});
// JT1078 Verificação de enlace resultado
const jt1078LinkCheckResult = ref<any>(null);
// JT1078 Envio de mensagem de texto formulário
const jt1078TextForm = reactive({
  signBits: [] as number[],
  type: 1,
  content: ''
});
// JT1078 Configuração de eventos formulário
const jt1078EventForm = reactive({
  type: 1,
  events: [] as { id: number; content: string }[]
});
// JT1078 Enviar pergunta formulário
const jt1078QuestionForm = reactive({
  signBits: [] as number[],
  content: '',
  options: [] as { id: number; content: string }[]
});
// JT1078 Configuração do menu de informações formulário
const jt1078MenuForm = reactive({
  type: 1,
  infos: [] as { type: number; name: string }[]
});
// JT1078 Serviço de informações formulário
const jt1078InfoServiceForm = reactive({
  type: 0,
  content: ''
});
// JT1078 Retorno de chamada formulário
const jt1078PhoneCallbackForm = reactive({
  type: 0,
  phoneNumber: ''
});
// JT1078 Configurar agenda telefônica formulário
const jt1078PhoneBookForm = reactive({
  type: 1,
  contacts: [] as { sign: number; phone: string; name: string }[]
});
// JT1078 Controle do veículo formulário
const jt1078VehicleControlForm = reactive({
  type: 1,
  param: 0
});
// JT1078 Controle do veículo resultado
const jt1078VehicleControlResult = ref<any>(null);
// JT1078 Definir área circular formulário
const jt1078CircleAreaForm = reactive({
  action: 1,
  items: [] as { id: number, attribute: number, latitude: number, longitude: number, radius: number, startTime: string, endTime: string, maxSpeed: number | null, duration: number | null, nightMaxSpeed: number | null, name: string }[]
});
// JT1078 Excluir área circular formulário
const jt1078DeleteCircleForm = reactive({
  ids: [] as number[]
});
// JT1078 Definir área retangular formulário
const jt1078RectAreaForm = reactive({
  action: 1,
  items: [] as { id: number, attribute: number, latitudeUL: number, longitudeUL: number, latitudeLR: number, longitudeLR: number, startTime: string, endTime: string, maxSpeed: number | null, duration: number | null, nightMaxSpeed: number | null, name: string }[]
});
// JT1078 Excluir área retangular formulário
const jt1078DeleteRectForm = reactive({
  ids: [] as number[]
});
// JT1078 Definir área poligonal formulário
const jt1078PolygonAreaForm = reactive({
  id: 0,
  attribute: 0,
  startTime: '',
  endTime: '',
  maxSpeed: null as number | null,
  duration: null as number | null,
  nightMaxSpeed: null as number | null,
  name: '',
  points: [] as { latitude: number, longitude: number }[]
});
// JT1078 Excluir área poligonal formulário
const jt1078DeletePolygonForm = reactive({
  ids: [] as number[]
});
// JT1078 Definir rota formulário
const jt1078RouteForm = reactive({
  id: 0,
  attribute: 0,
  startTime: '',
  endTime: '',
  name: '',
  items: [] as { id: number, routeId: number, latitude: number, longitude: number, width: number, attribute: number, upperLimit: number | null, lowerLimit: number | null, maxSpeed: number | null, duration: number | null, nightMaxSpeed: number | null }[]
});
// JT1078 Excluir rota formulário
const jt1078DeleteRouteForm = reactive({
  ids: [] as number[]
});
// JT1078 Buscar Área ou linha rota formulário
const jt1078QueryAreaForm = reactive({
  type: 1,
  ids: [] as number[]
});
// JT1078 Resultado da consulta
const jt1078QueryAreaResult = ref<any>(null);
// JT1078 Comando de coleta do registrador de bordo formulário
const jt1078TachographDataCollectForm = reactive({});
// JT1078 Comando de envio de parâmetros ao registrador formulário
const jt1078TachographParamSendForm = reactive({
  type: 130,
  content: ''
});
// JT1078 solicitação dos dados do motorista resultado
const jt1078DriverInfoResult = ref<any>(null);
// JT1078 Consultar propriedades de áudio e vídeo resultado
const jt1078TerminalAVPropertiesResult = ref<any>(null);
// JT1078 Comando de foto imediata formulário
const jt1078CameraShootForm = reactive({
  channelId: 1,
  command: 1,
  time: 0,
  save: 1,
  resolution: 2,
  quality: 5,
  brightness: 128,
  contrast: 64,
  saturation: 64,
  chroma: 128
});
// JT1078 Busca de mídias armazenadas formulário
const jt1078SearchMultimediaForm = reactive({
  type: 0,
  channelId: 0,
  event: 0,
  startTime: '',
  endTime: ''
});
// JT1078 Busca de mídias armazenadas resultado
const jt1078SearchMultimediaResult = ref<any>(null);
// JT1078 Upload de mídias armazenadas formulário
const jt1078UploadMultimediaForm = reactive({
  type: 0,
  channelId: 0,
  event: 0,
  startTime: '',
  endTime: '',
  delete: 0
});
// JT1078 Comando de início de gravação de áudio formulário
const jt1078StartRecordingForm = reactive({
  command: 1,
  time: 0,
  save: 1,
  audioSamplingRate: 0
});
// JT1078 Comando de busca e upload de uma mídia formulário
const jt1078SearchUploadMultimediaForm = reactive({
  id: 0,
  delete: 0
});
// JT1078 Enviar pacote de atualização formulário
const jt1078TerminalUpgradeForm = reactive({
  type: 0,
  makerId: '',
  version: '',
  packet: ''
});
const jt1078SetParamsForm = reactive({
  parametersInt: {} as Record<number, number>,
  parametersStr: {} as Record<number, string>
});
const jt1078TempParamId = ref(0);
const jt1078TempParamValue = ref(0);
const jt1078TempStrParamId = ref(0);
const jt1078TempStrParamValue = ref('');

// Consultar parâmetro específico formulário
const jt1078QuerySpecificForm = reactive({
  ids: ''
});
const jt1078QuerySpecificResult = reactive({});
const jt1078QuerySpecificEditableParams = ref<any[]>([]);

// Controle do terminal formulário
const jt1078ControlForm = reactive({
  command: 1,
  parameter: ''
});
const jt1078ControlResult = ref<{ success: boolean; message: string } | null>(null);

// pode Editar Parâmetro calcula Propriedade
const jt1078EditableParams = computed(() => {
  const params = [];
  // de Resultado da consulta Adicionar
  if (jt1078TerminalParams) {
    for (const [key, value] of Object.entries(jt1078TerminalParams)) {
      // Tratar objeto Tipo ， converte troca para JSON Texto
      let displayValue = value;
      let editableValue = value;
      if (value && typeof value === 'object') {
        displayValue = JSON.stringify(value, null, 2);
        editableValue = JSON.stringify(value, null, 2);
      }
      params.push({
        key,
        value: displayValue,
        editableValue,
        originalValue: value,
        isNew: false
      });
    }
  }
  // de novo Adicionar número Parâmetro Adicionar
  if (jt1078SetParamsForm.parametersInt) {
    for (const [key, value] of Object.entries(jt1078SetParamsForm.parametersInt)) {
      // evita duplicidade
      if (!params.find(p => p.key === String(key))) {
        params.push({
          key: String(key),
          value: value,
          editableValue: value,
          originalValue: value,
          isNew: true
        });
      }
    }
  }
  // de novo Adicionar caractere Parâmetro Adicionar
  if (jt1078SetParamsForm.parametersStr) {
    for (const [key, value] of Object.entries(jt1078SetParamsForm.parametersStr)) {
      // evita duplicidade
      if (!params.find(p => p.key === String(key))) {
        params.push({
          key: String(key),
          value: value,
          editableValue: value,
          originalValue: value,
          isNew: true
        });
      }
    }
  }
  return params;
});

// verifica define se tem pode Editar Parâmetro
const hasEditableParams = computed(() => {
  return jt1078EditableParams.value.length > 0;
});

// verifica define se tem Parâmetro é Editar （ usa em Aviso ）
const hasModifiedParams = computed(() => {
  return jt1078EditableParams.value.some(param => {
    // novo Adicionar Parâmetro total Sim reconhece para é Editar
    if (param.isNew) {
      return true;
    }
    // compara mais original valor e Atual valor define se diferente
    return String(param.originalValue) !== String(param.editableValue);
  });
});

// verifica Consultar parâmetro específico define se tem Editar
const hasQuerySpecificModifiedParams = computed(() => {
  return jt1078QuerySpecificEditableParams.value.some(param => {
    return String(param.originalValue) !== String(param.editableValue);
  });
});
// Configuração do dispositivo
const deviceConfigDialogVisible = ref(false);
const deviceConfigLoading = ref(false);
const deviceConfigData = ref<any>({});
const selectedConfigTypes = ref<string[]>([]);
const currentConfigDevice = ref<QsDevice | null>(null);
const activeConfigPanels = ref<string[]>([]);
const updateConfigLoading = ref<Record<string, boolean>>({});
const updateAllConfigLoading = ref(false);
// Tipo de configuração Nome mapeamento
const configTypeNameMap: Record<string, string> = {
  'BasicParam': 'Parâmetros básicos',
  'VideoParamOpt': 'Faixa dos parâmetros de vídeo',
  'SVACEncodeConfig': 'SVAC Configuração de codificação',
  'SVACDecodeConfig': 'SVAC Configuração de decodificação',
  'VideoParamAttribute': 'Configuração dos parâmetros de vídeo',
  'VideoRecordPlan': 'Programação de gravação',
  'VideoAlarmRecord': 'Gravação por alarme',
  'PictureMask': 'Máscara de privacidade',
  'FrameMirror': 'Inversão de imagem',
  'AlarmReport': 'Envio de alarmes',
  'OSDConfig': 'Dispositivo OSD Configurações',
  'Snapshot': 'Configuração de snapshot'
};
// configuração campo texto Nome mapeamento
const configFieldNameMap: Record<string, Record<string, string>> = {
  'BasicParam': {
    'DeviceID': 'ID do dispositivo',
    'Name': 'Nome do dispositivo',
    'Manufacturer': 'Fabricante',
    'Model': 'Modelo',
    'Firmware': 'Versão do firmware',
    'SerialNumber': 'Nº de série',
    'Hardware': 'Versão do hardware',
    'Software': 'Versão do software',
    'IPAddress': 'Endereço IP',
    'Port': 'Porta',
    'HeartBeatInterval': 'Intervalo de heartbeat',
    'HeartBeatCount': 'Tentativas de heartbeat',
    'PositionCapability': 'Capacidade de posicionamento',
    'Expiration': 'Validade do registro'
  },
  'VideoParamOpt': {
    'DeviceID': 'ID do dispositivo',
    'Resolution': 'Resolução',
    'FrameRate': 'FPS',
    'BitRate': 'Bitrate',
    'BitRateType': 'Tipo de bitrate',
    'Quality': 'Qualidade de imagem',
    'SVQ': 'Codificação espacial',
    'TVQ': 'Codificação temporal',
    'GovLength': 'Intervalo de quadros I',
    'Profile': 'Nível de codificação',
    'SVACProfile': 'SVAC Nível de codificação'
  },
  'VideoParamAttribute': {
    'DeviceID': 'ID do dispositivo',
    'MaxStream': 'Máx. de streams',
    'InputNum': 'Qtd. de entradas',
    'AEC': 'Cancelamento de eco',
    'AGC': 'Ganho automático',
    'ABF': 'Filtro de ruído de fundo'
  },
  'AlarmReport': {
    'DeviceID': 'ID do dispositivo',
    'MobileSubscription': 'Assinatura de detecção de movimento',
    'AlarmSubscription': 'Assinatura de eventos de alarme'
  },
  'VideoRecordPlan': {
    'DeviceID': 'ID do dispositivo',
    'RecordPlan': 'Programação de gravação'
  },
  'OSDConfig': {
    'DeviceID': 'ID do dispositivo',
    'OSD': 'OSD Configuração de sobreposição'
  },
  'SVACEncodeConfig': {
    'DeviceID': 'ID do dispositivo',
    'SVACCode': 'SVAC Modo de codificação',
    'SVACCompression': 'SVAC Nível de compressão',
    'SVACProfile': 'SVAC Nível de codificação'
  },
  'SVACDecodeConfig': {
    'DeviceID': 'ID do dispositivo',
    'SVACDecode': 'SVAC Modo de decodificação'
  },
  'VideoAlarmRecord': {
    'DeviceID': 'ID do dispositivo',
    'AlarmRecord': 'Configuração de gravação por alarme'
  },
  'PictureMask': {
    'DeviceID': 'ID do dispositivo',
    'PictureMask': 'Configuração de máscara de privacidade'
  },
  'FrameMirror': {
    'DeviceID': 'ID do dispositivo',
    'FrameMirror': 'Configuração de espelhamento'
  },
  'Snapshot': {
    'DeviceID': 'ID do dispositivo',
    'Snapshot': 'Configuração de snapshot'
  }
};
// Download de gravação Dahua
const downloadRecordDialogVisible = ref(false);
const downloadRecordLoading = ref(false);
const downloadRecordForm = reactive({
  deviceId: null as number | null,
  deviceName: '',
  channelId: 0,
  startTime: '',
  endTime: '',
  recordFileType: 0
});
const downloadResult = ref<DaHuaRecordDownloadResponse | null>(null);
const currentDeviceId = ref<number | null>(null);
const currentDeviceRow = ref<any>(null);
const snapshotDialogRef = ref();

// Endereço de conexão
const streamPushAddressForm = ref({});

const data = reactive({
  showAdvanced: false,
  form: {} as QsDevice,
  queryParams: {
    pageNum: 1,
    pageSize: 10,
    deviceName: undefined,
    ipAddress: undefined,
    type: undefined,
    status: undefined,
    deviceStatus: undefined,
  } as DeviceQueryParams,
  rules: {
    deviceName: [
      {required: true, message: "O nome do dispositivo é obrigatório", trigger: "blur"}
    ],
    ipAddress: [
      {required: true, message: "Endereço IP é obrigatório", trigger: "blur"}
    ],
    liveAddress: [
      {required: true, message: "O endereço do stream é obrigatório", trigger: "blur"}
    ],
    port: [
      {required: true, message: "A porta é obrigatória", trigger: "blur"}
    ],
    userName: [
      {required: true, message: "O usuário é obrigatório", trigger: "blur"}
    ],
    password: [
      {required: true, message: "A senha é obrigatória", trigger: "blur"}
    ],
    fileAddress: [
      {required: true, message: "O arquivo de vídeo é obrigatório", trigger: "blur"}
    ],
    channel: [
      {required: true, message: "O nº do canal é obrigatório", trigger: "blur"}
    ],
    deviceCode: [
      {required: true, message: "O identificador do dispositivo é obrigatório", trigger: "change"}
    ],
  }
})

const {queryParams, form, rules, showAdvanced} = toRefs(data)

/** consulta a lista de dispositivos */
function getList() {
  loading.value = true
  queryParams.value.params = {}
  listDevice(queryParams.value).then(response => {
    // para a cada Dispositivo Adicionar checked Propriedade usa em Cartões Selecionar
    deviceList.value = response.rows.map((item: any) => ({
      ...item,
      checked: ids.value.includes(item.id)
    }))
    total.value = response.total
    loading.value = false
  })
}

// botão Cancelar
function cancel() {
  open.value = false
  reset()
}

// reinicia o formulário
function reset() {
  form.value = {
    id: null,
    deviceCode: null,
    deviceName: null,
    ipAddress: null,
    port: null,
    userName: null,
    password: null,
    type: "1",
    deviceType: null,
    onlineType: null,
    channel: null,
    alarmChannelId: null,
    status: "ENABLE",
    streamType: "1",
    protocol: "TCP",
    enableAudio: "0",
    enableMp4: "0",
    enableDisableNoneReader: "0",
    onvifAuth: "1",
    onvifHostName: null,
    gbDeviceId: null,
    gbChannelId: null,
    streamMode: "TCP-PASSIVE",
    manufacturer: null,
    address: null,
    ptzType: null,
    createBy: null,
    createTime: null,
    updateBy: null,
    updateTime: null,
    remark: null,
    jtMobileNo: null,
    jtPlateNo: null,
    jtPlateColor: null,
    gbCode: null,
    gbModel: null,
    gbOwner: null,
    gbBlock: null,
    gbAddress: null,
    gbRegisterWay: null,
    gbUseType: null,
    gbLongitude: null,
    gbLatitude: null,
    gbLongitudeDouble: null,
    gbLatitudeDouble: null
  }
  showAdvanced.value = false
  proxy.resetForm("deviceRef")
}

/** ação do botão Buscar */
function handleQuery() {
  queryParams.value.pageNum = 1
  getList()
}

/** ação do botão Redefinir */
function resetQuery() {
  proxy.resetForm("queryRef")
  getList()
}

// dados marcados nas caixas de seleção
function handleSelectionChange(selection: QsDevice[]) {
  ids.value = selection.map(item => item.id)
  single.value = selection.length != 1
  multiple.value = !selection.length
}

// tratamento da seleção na visão em cartões
function handleCardSelection() {
  const selectedItems = deviceList.value.filter(item => item.checked)
  ids.value = selectedItems.map(item => item.id!)
  single.value = selectedItems.length != 1
  multiple.value = !selectedItems.length
}

/** ação do botão Novo */
function handleAdd() {
  reset()
  open.value = true
  title.value = "Adicionar dispositivo"
}

/** ação do botão Editar */
function handleUpdate(row: QsDevice) {
  reset()
  const _id = row.id || ids.value[0]
  getDevice(_id).then(response => {
    form.value = response.data
    open.value = true
    title.value = "Editar dispositivo"

    // Hikvision isup
    if (form.value.type === '8') {
      listHaiKangIsupDevice().then((res) => {
        haiKangIsupDeviceList.value = res.data
      })
    }

    // Dahua ativo Conectar
    if (form.value.type === '9' && form.value.onlineType === '2') {
      listDaHuaDevice().then((res) => {
        res.data.forEach((item) => {
          item.deviceId = "device_" + item.deviceId
        })
        dahuaDeviceList.value = res.data
      })
    }

    if (form.value.type === '5') {
      getOnvifDeviceList().then((res) => {
        onvifDeviceList.value = res.data
      })
    }

    // GB28181
    if (form.value.type === '12') {
      getAllDevices().then((res) => {
        gb28181DeviceList.value = res.data
        // se houver selecionados Dispositivo GB28181 ， automático preenche preenche Fabricante
        if (form.value.gbDeviceId) {
          const device = res.data.find((item: any) => item.deviceId === form.value.gbDeviceId)
          if (device?.manufacturer && !form.value.manufacturer) {
            form.value.manufacturer = device.manufacturer
          }
        }
      })
      if (form.value.gbDeviceId) {
        getChannelsByDeviceId(form.value.gbDeviceId).then((res) => {
          gb28181ChannelList.value = res.data
        })
      }
    }

    // JT1078
    if (form.value.type === '14') {
      getAllDevice().then((res) => {
        jt1078DeviceList.value = res.data
        // se houver selecionados JT1078 Dispositivo ， automático preenche preenche Informações
        let device = null;
        // otimiza antes usa deviceCode consulta busca
        if (form.value.deviceCode) {
          device = res.data.find((item: any) => item.deviceId === form.value.deviceCode)
        }
        // se usa deviceCode sem ， tenta testa usa mobileNo consulta busca （ compatível conteúdo antigo dados ）
        if (!device && form.value.jtMobileNo) {
          device = res.data.find((item: any) => item.mobileNo === form.value.jtMobileNo)
          if (device) {
            form.value.deviceCode = device.deviceId
          }
        }
        
        if (device) {
          if (device?.makerId) {
            form.value.manufacturer = device.makerId
          }
          if (device?.mobileNo) {
            form.value.jtMobileNo = device.mobileNo
          }
          if (device?.plateNo) {
            form.value.jtPlateNo = device.plateNo
          }
          if (device?.plateColor !== undefined && device?.plateColor !== null) {
            form.value.jtPlateColor = String(device.plateColor)
          }
        }
      })
    }
  })
}

/** botão Enviar */
function submitForm() {
  proxy.$refs["deviceRef"].validate((valid: boolean) => {
    if (valid) {
      if (form.value.id != null) {
        updateDevice(form.value).then(() => {
          proxy.$modal.msgSuccess("Alterado com sucesso")
          open.value = false
          getList()
        })
      } else {
        addDevice(form.value).then(() => {
          proxy.$modal.msgSuccess("Cadastrado com sucesso")
          open.value = false
          getList()
        })
      }
    }
  })
}

/** ação do botão Excluir */
function handleDelete(row: QsDevice) {
  const _ids = row.id || ids.value
  proxy.$modal.confirm('Confirma a exclusão do dispositivo de código "' + _ids + '"?').then(function () {
    return delDevice(_ids)
  }).then(() => {
    getList()
    proxy.$modal.msgSuccess("Excluído com sucesso")
  }).catch(() => {
  })
}

/**
 * copia o conteúdo para a área de transferência
 *
 * @param text
 */
const handleCopy = async (text: string) => {
  if (!text) {
    proxy.$modal.msgError('Conteúdo vazio, nada a copiar');
    return;
  }

  try {
    await toClipboard(text)
    proxy.$modal.msgSuccess('Copiado para a área de transferência');
  } catch (e) {
    console.error(e)
  }
};

/**
 * Formatar Capacidade Exibir
 */
const formatCapacity = (capacity: any) => {
  if (!capacity && capacity !== 0) return '-';
  const num = Number(capacity);
  if (isNaN(num)) return capacity;
  
  if (num >= 1024 * 1024 * 1024) {
    return (num / (1024 * 1024 * 1024)).toFixed(2) + ' GB';
  } else if (num >= 1024 * 1024) {
    return (num / (1024 * 1024)).toFixed(2) + ' MB';
  } else if (num >= 1024) {
    return (num / 1024).toFixed(2) + ' KB';
  } else {
    return num + ' B';
  }
};

/**
 * calcula Armazenamento usa cem min compara
 */
const calculateStoragePercentage = (used: any, total: any) => {
  const usedNum = Number(used);
  const totalNum = Number(total);
  if (!totalNum || isNaN(usedNum) || isNaN(totalNum)) return 0;
  return Math.min(100, Math.round((usedNum / totalNum) * 100));
};

/**
 * conforme Armazenamento usa compara exemplo Obter cor
 */
const getStorageColor = (used: any, total: any) => {
  const percentage = calculateStoragePercentage(used, total);
  if (percentage >= 90) return '#f56c6c'; // vermelho cor
  if (percentage >= 70) return '#e6a23c'; // laranja cor
  return '#67c23a'; // verde cor
};

/**
 * tipo de conexão do stream ao vivo
 *
 * @param text
 */
const liveStreamChange = (e: string) => {
  // Limpar todos Dispositivo relacionado campo
  form.value.deviceCode = null
  form.value.deviceName = null
  form.value.ipAddress = null
  form.value.port = null
  form.value.userName = null
  form.value.password = null
  form.value.channel = null
  form.value.alarmChannelId = null
  form.value.hostName = null
  form.value.gbDeviceId = null
  form.value.gbChannelId = null
  form.value.onvifAuth = '1'
  form.value.onvifHostName = null
  form.value.manufacturer = null
  form.value.address = null
  form.value.ptzType = null
  form.value.deviceType = null
  form.value.onlineType = null
  form.value.jtMobileNo = null
  form.value.jtPlateNo = null
  form.value.jtPlateColor = null

  // conforme Tipo de conexão Configurações Valor padrão
  if (e === '12' || e === '14') {
    form.value.streamMode = 'TCP-PASSIVE'
  }

  // Hikvision SDK
  if (e === '7') {
    form.value.port = '8000';
    return
  }

  // Hikvision isup
  if (e === '8') {
    listHaiKangIsupDevice().then((res) => {
      haiKangIsupDeviceList.value = res.data
    })
  }

  // Dahua SDK
  if (e === '9') {
    form.value.port = '37777';
    form.value.onlineType = '1';
    return
  }

  if (e === '5') {
    getOnvifDeviceList().then((res) => {
      onvifDeviceList.value = res.data
    })
  }

  // GB28181
  if (e === '12') {
    getAllDevices().then((res) => {
      gb28181DeviceList.value = res.data
    })
  }

  // JT1078
  if (e === '14') {
    getAllDevice().then((res) => {
      jt1078DeviceList.value = res.data
    })
  }
}

/**
 * Dispositivo GB28181 Selecionar mudança
 * @param gbDeviceId ID do dispositivo GB28181
 */
const gbDeviceChange = (gbDeviceId: string) => {
  form.value.gbChannelId = null
  if (gbDeviceId) {
    getChannelsByDeviceId(gbDeviceId).then((res) => {
      gb28181ChannelList.value = res.data
    })
    const device = gb28181DeviceList.value.find(item => item.deviceId === gbDeviceId)
    if (device) {
      if (device.manufacturer) {
        form.value.manufacturer = device.manufacturer
      }
      if (device.ip) {
        form.value.ipAddress = device.ip
      }
      if (device.port) {
        form.value.port = device.port
      }
    }
  } else {
    form.value.manufacturer = null
    form.value.ipAddress = null
    form.value.port = null
  }
}

/**
 * Canal GB28181 Selecionar mudança
 * @param gbChannelId GB28181 ID do canal
 */
const gbChannelChange = (gbChannelId: string) => {
  // pode com em este dentro Adicionar Tratar lógica lógica
}

/**
 * JT1078 Dispositivo Selecionar mudança
 * @param deviceId JT1078 ID do dispositivo
 */
const jt1078DeviceChange = (deviceId: string) => {
  if (deviceId) {
    const device = jt1078DeviceList.value.find(item => item.deviceId === deviceId)
    if (device) {
      if (device.makerId) {
        form.value.manufacturer = device.makerId
      }
      if (device.mobileNo) {
        form.value.jtMobileNo = device.mobileNo
      }
      if (device.plateNo) {
        form.value.jtPlateNo = device.plateNo
      }
      if (device.plateColor) {
        form.value.jtPlateColor = String(device.plateColor)
      }
    }
  } else {
    form.value.manufacturer = null
    form.value.deviceName = null
    form.value.jtMobileNo = null
    form.value.jtPlateNo = null
    form.value.jtPlateColor = null
  }
}

/**
 * tipo de conexão do stream ao vivo
 *
 * @param text
 */
const handleNumberInput = (val: string) => {
  form.value.channel = val.replace(/\D/g, '');
}

/** alteração de status  */
function handleStatusChange(row: QsDevice) {
  const text = row.status === "ENABLE" ? "Ativar" : "Desativar"
  proxy.$modal.confirm('Confirma ' + text + ' este dispositivo?').then(function () {
    return changeDeviceStatus(row.id!, row.status!)
  }).then(() => {
    proxy.$modal.msgSuccess(text + "Sucesso")
  }).catch(function () {
    row.status = row.status === "DEACTIVATE" ? "ENABLE" : "DEACTIVATE"
  })
}

/**
 * Hikvision isup Dispositivo code altera
 *
 * @param e
 */
const haikangIsupDeviceCodeChange = (e: string) => {
  const device = haiKangIsupDeviceList.value.find(item => item.deviceId === e);
  form.value.ipAddress = device.ip
}

/**
 * Tipo de conexão altera
 *
 * @param e
 */
const onlineTypeChange = (e: string) => {
  if (e === '2') {
    listDaHuaDevice().then((res: any) => {
      res.data.forEach((item) => {
        item.deviceId = "device_" + item.deviceId
        if (item.deviceCode === form.value.deviceCode) {
          form.value.ipAddress = item.ip
          form.value.port = item.port
        }
      })
      dahuaDeviceList.value = res.data
    })
  } else {
    form.value.port = "37777"
  }
}

/**
 * dispositivo Dahua code altera
 *
 * @param e
 */
const dahuaDeviceCodeChange = (e: string) => {
  const device = dahuaDeviceList.value.find(item => item.deviceId === e);
  form.value.ipAddress = device.ip
  form.value.port = device.port
}

/**
 * onvif Dispositivo code altera
 *
 * @param e
 */
const onvifDeviceCodeChange = (e: string) => {
  const device = onvifDeviceList.value.find(item => item.ip === e);
  if (device) {
    form.value.onvifHostName = device.hostName
  } else {
    // Manual O valor IP， não automático preenche preenche hostName
    form.value.onvifHostName = null
  }
}

/**
 * onvif login no dispositivo
 *
 * @param e
 */
const onvifAuthLogin = () => {

  if (!form.value.ipAddress) {
    proxy.$modal.msgError('Selecione onvifIP do dispositivo');
    return
  }

  if (!form.value.userName) {
    proxy.$modal.msgError('Digite o usuário do dispositivo');
    return
  }

  if (!form.value.password) {
    proxy.$modal.msgError('Digite a senha do dispositivo');
    return
  }

  let data = {
    ip: form.value.ipAddress,
    auth: form.value.onvifAuth,
    hostName: form.value.onvifHostName,
    username: form.value.userName,
    password: form.value.password,
  } as WSOnvifDevice;

  onvifLogin(data).then((res: any) => {
    streamUris.value = res.data.streamUris

    proxy.$modal.msgSuccess('Autenticado com sucesso');
  })
}

/**
 * Reproduzir
 *
 * @param row
 */
const handlePlay = (row: QsDevice) => {
  row.loading = true

  if (row.type === '1' || row.type === '2' || row.type === '3' || row.type === '4' || row.type === '5') {
    let data = {
      deviceId: row.id,
      app: '',
      stream: row.deviceCode,
      url: row.liveAddress,
      enable_audio: false,
      enable_mp4: false,
      rtp_type: '1',
      timeOut: 10,
    } as PullConfig;

    if (row.type === '1') {
      data.app = "rtsp"
    } else if (row.type === '2') {
      data.app = "rtmp"
    } else if (row.type === '3') {
      data.app = "flv"
    } else if (row.type === '4') {
      data.app = "hls"
    } else if (row.type === '5') {
      data.app = "onvif"

      controSpeedMin.value = 1
      controSpeed.value = 50
      controSpeedMax.value = 100
    }

    if (row.type === '3' && row.flvType === 'ws') {
      if (row.liveAddress != null) {
        data.url = convertWsToHttp(row.liveAddress)
      }
    }

    if (row.protocol === 'UDP') {
      data.rtp_type = '1'
    } else if (row.protocol === 'TCP') {
      data.rtp_type = '0'
    }

    if (row.enableAudio === '1') {
      data.enable_audio = true
    }

    if (row.enableMp4 === '1') {
      data.enable_mp4 = true
    }

    streamPullPlay(data).then(async (res: any) => {
      await nextTick(async () => {
        if (location.protocol === "https:") {
          flvUrl.value = res.data.https_flv;
          rtcUrl.value = res.data.rtcs;
          wsUrl.value = res.data.wss_flv;
        } else {
          flvUrl.value = res.data.flv;
          rtcUrl.value = res.data.rtc;
          wsUrl.value = res.data.ws_flv;
        }

        sharedIframe.value = '<iframe src="' + window.location.origin + '/easyPlayer?url=' + encodeURIComponent(wsUrl.value) + '"></iframe>'

        streamInfo.value = res.data;
        quality.value = []
        defaultQuality.value = ''
        isPtz.value = row.type === '5' // ONVIF suporta PTZ
        isPresetSupported.value = row.type === '5' // ONVIF suporta presets
        isGb28181Device.value = false // não é GB28181 Dispositivo
        isQuality.value = false
        isLive.value = true
        deviceRow.value = row
        row.loading = false
        easyPlayerOpen.value = true

        await nextTick()
        if (proxy.$refs['EasyPlayerRef']) {
          proxy.$refs['EasyPlayerRef'].play(wsUrl.value)
        }
      })
    }).catch((err) => {
      row.loading = false
    })
  } else if (row.type === '6') {
    loadRecord(row.id).then(async (res: any) => {
      await nextTick(async () => {
        if (location.protocol === "https:") {
          flvUrl.value = res.data.https_flv;
          rtcUrl.value = res.data.rtcs;
          wsUrl.value = res.data.wss_flv;
        } else {
          flvUrl.value = res.data.flv;
          rtcUrl.value = res.data.rtc;
          wsUrl.value = res.data.ws_flv;
        }

        sharedIframe.value = '<iframe src="' + window.location.origin + '/easyPlayer?url=' + encodeURIComponent(wsUrl.value) + '"></iframe>'

        streamInfo.value = res.data;
        quality.value = []
        defaultQuality.value = ''
        isPtz.value = false // Arquivo de vídeo Não PTZ
        isGb28181Device.value = false // não é GB28181 Dispositivo
        isQuality.value = false
        isLive.value = true
        deviceRow.value = row
        row.loading = false
        easyPlayerOpen.value = true

        await nextTick()
        if (proxy.$refs['EasyPlayerRef']) {
          proxy.$refs['EasyPlayerRef'].play(wsUrl.value)
        }

        getVideoSnapshot(row.id);
      })
    }).catch((err) => {
      row.loading = false
    })
  } else if (row.type === '7' || row.type === '8' || row.type === '9') {
    let data = {
      app: "haikang",
      streamId: row.deviceCode,
      tcpMode: "0",
      type: row.type,
      id: row.id
    } as RTPServerParam;

    if (row.type === '7') {
      data.app = "haikang"
      controSpeedMin.value = 1
      controSpeed.value = 5
      controSpeedMax.value = 10
    } else if (row.type === '8') {
      data.app = "haikang_isup"
      controSpeed.value = 5
      controSpeedMin.value = 1
      controSpeedMax.value = 5
    } else if (row.type === '9') {
      data.app = "dahua"
      controSpeed.value = 5
      controSpeedMin.value = 1
      controSpeedMax.value = 15
    }

    rtpPlay(data).then(async (res: any) => {
      await nextTick(async () => {
        if (location.protocol === "https:") {
          flvUrl.value = res.data.https_flv;
          rtcUrl.value = res.data.rtcs;
          wsUrl.value = res.data.wss_flv;
        } else {
          flvUrl.value = res.data.flv;
          rtcUrl.value = res.data.rtc;
          wsUrl.value = res.data.ws_flv;
        }

        sharedIframe.value = '<iframe src="' + window.location.origin + '/easyPlayer?url=' + encodeURIComponent(wsUrl.value) + '"></iframe>'

        streamInfo.value = res.data;
        quality.value = []
        defaultQuality.value = ''
        isPtz.value = true // Hikvision 、Hikvision ISUP、 Dahua suporta PTZ
        isPresetSupported.value = true // Hikvision 、Hikvision ISUP、 Dahua suporta presets
        isGb28181Device.value = false // não é GB28181 Dispositivo
        isQuality.value = false
        isLive.value = true
        deviceRow.value = row
        row.loading = false
        easyPlayerOpen.value = true

        await nextTick()
        if (proxy.$refs['EasyPlayerRef']) {
          proxy.$refs['EasyPlayerRef'].play(wsUrl.value)
        }
      })
    }).catch((err) => {
      row.loading = false
    })
  } else if (row.type === '13') {
    streamPullPush(row.id).then(async (res: any) => {
      await nextTick(async () => {
        if (location.protocol === "https:") {
          flvUrl.value = res.data.https_flv;
          rtcUrl.value = res.data.rtcs;
          wsUrl.value = res.data.wss_flv;
        } else {
          flvUrl.value = res.data.flv;
          rtcUrl.value = res.data.rtc;
          wsUrl.value = res.data.ws_flv;
        }

        sharedIframe.value = '<iframe src="' + window.location.origin + '/easyPlayer?url=' + encodeURIComponent(wsUrl.value) + '"></iframe>'

        streamInfo.value = res.data;
        quality.value = []
        defaultQuality.value = ''
        isPtz.value = false // PUSH Não PTZ
        isGb28181Device.value = false // não é GB28181 Dispositivo
        isQuality.value = false
        isLive.value = true
        deviceRow.value = row
        row.loading = false
        easyPlayerOpen.value = true

        await nextTick()
        if (proxy.$refs['EasyPlayerRef']) {
          proxy.$refs['EasyPlayerRef'].play(wsUrl.value)
        }
      })
    }).catch((err) => {
      row.loading = false
    })
  } else if (row.type === '12') {
    // GB28181 protocolo - define a velocidade do controle PTZ
    controSpeedMin.value = 1
    controSpeed.value = 50
    controSpeedMax.value = 100
    
    startGb28181Play(row.id).then(async (res: any) => {
      await nextTick(async () => {
        if (location.protocol === "https:") {
          flvUrl.value = res.data.https_flv;
          rtcUrl.value = res.data.rtcs;
          wsUrl.value = res.data.wss_flv;
        } else {
          flvUrl.value = res.data.flv;
          rtcUrl.value = res.data.rtc;
          wsUrl.value = res.data.ws_flv;
        }

        sharedIframe.value = '<iframe src="' + window.location.origin + '/easyPlayer?url=' + encodeURIComponent(wsUrl.value) + '"></iframe>'

        streamInfo.value = res.data;
        quality.value = []
        defaultQuality.value = ''
        isPtz.value = true // GB28181 suporta PTZ
        isPresetSupported.value = true // GB28181 suporta presets
        isGb28181Device.value = true // Sim GB28181 Dispositivo
        isQuality.value = false
        isLive.value = true
        deviceRow.value = row
        row.loading = false
        easyPlayerOpen.value = true

        await nextTick()
        if (proxy.$refs['EasyPlayerRef']) {
          proxy.$refs['EasyPlayerRef'].play(wsUrl.value)
        }
      })
    }).catch((err) => {
      row.loading = false
    })
  } else if (row.type === '14') {
    // JT1078 protocolo - define a velocidade do controle PTZ
    controSpeedMin.value = 1
    controSpeed.value = 50
    controSpeedMax.value = 255

    startJt1078Play(row.id).then(async (res: any) => {
      await nextTick(async () => {
        if (location.protocol === "https:") {
          flvUrl.value = res.data.https_flv;
          rtcUrl.value = res.data.rtcs;
          wsUrl.value = res.data.wss_flv;
        } else {
          flvUrl.value = res.data.flv;
          rtcUrl.value = res.data.rtc;
          wsUrl.value = res.data.ws_flv;
        }

        sharedIframe.value = '<iframe src="' + window.location.origin + '/easyPlayer?url=' + encodeURIComponent(wsUrl.value) + '"></iframe>'

        streamInfo.value = res.data;
        quality.value = []
        defaultQuality.value = ''
        isPtz.value = true // JT1078 suporta PTZ
        isPresetSupported.value = false // JT1078 não suporta presets
        isGb28181Device.value = false // não é GB28181 Dispositivo
        isQuality.value = false
        isLive.value = true
        deviceRow.value = row
        row.loading = false
        easyPlayerOpen.value = true

        await nextTick()
        if (proxy.$refs['EasyPlayerRef']) {
          proxy.$refs['EasyPlayerRef'].play(wsUrl.value)
        }
      })
    }).catch((err) => {
      row.loading = false
    })
  }

}

/**
 * navega para e Gravação em nuvem
 */
const handleCloudRecord = (row: QsDevice) => {
  proxy.$tab.openPage("[" + row.deviceName + "]Gravação em nuvem", '/zlm/deviceRecordPlayback/index', {
      deviceId: row.id,
      type: 'cloud'
  })
}

/**
 * navega para e Gravação no dispositivo
 */
const handleDeviceRecord = (row: QsDevice) => {
  proxy.$tab.openPage("[" + row.deviceName + "]Gravação no dispositivo", '/zlm/deviceRecordPlayback/index', {
      deviceId: row.id,
      type: 'device'
  })
}

const convertWsToHttp = (wsUrl: string) => {
  if (!wsUrl) return wsUrl;

  // correto então interpreta libera ：
  // ^ indica começando com
  // wss? corresponde "ws"  ou  "wss"
  // :\/\/ corresponde "://"
  const regex = /^wss?:\/\//;

  if (regex.test(wsUrl)) {
    // se for wss:// no início, substitui por https://
    if (wsUrl.startsWith('wss://')) {
      return wsUrl.replace(regex, 'https://');
    }
    // se for ws:// no início, substitui por http://
    else {
      return wsUrl.replace(regex, 'http://');
    }
  }

  // se já já Sim http/https， direto Voltar
  return wsUrl;
}

/**
 * para a reprodução
 */
const handleStopPlay = (row: QsDevice) => {
  if (row.type === '1' || row.type === '2' || row.type === '3' || row.type === '4' || row.type === '5') {
    let data = {
      deviceId: row.id,
      mediaServerId: row.mediaServerId,
      streamKey: row.streamKey,
    }
    stopStreamPullPlay(data).then((res) => {
      getList()
      proxy.$modal.msgSuccess("Reprodução encerrada");
    })
  } else if (row.type === '6') {
    closeStreams(row.id).then((res) => {
      getList()
      proxy.$modal.msgSuccess("Reprodução encerrada");
    })
  } else if (row.type === '7' || row.type === '8' || row.type === '9') {
    let data = {
      type: row.type,
      streamId: streamInfo.value.stream,
      id: row.id
    }
    stopRtpPlay(data).then((res) => {
      getList()
      proxy.$modal.msgSuccess("Reprodução encerrada");
    })
  } else if (row.type === '12') {
    stopGb28181Play(row.id).then((res) => {
      getList()
      proxy.$modal.msgSuccess("Reprodução encerrada");
    })
  } else if (row.type === '14') {
    stopJt1078Play(row.id).then((res) => {
      getList()
      proxy.$modal.msgSuccess("Reprodução encerrada");
    })
  }
}

const accessAddressOpen = ref(false)

const selectMapPositionFun = () => {
  proxy.$refs["selectMapPositionRef"].openDialog({
    lat: form.value.latitude,
    lng: form.value.longitude,
  })
}

const selectMapPositionSubmit = (data: any) => {
  form.value.longitude = data.lng
  form.value.latitude = data.lat
}

const handleChannelCode = () => {
  proxy.$refs["channelCodeRef"].openDialog(null, form.value.gbCode)
}

const channelCodeOk = (code: string) => {
  form.value.gbCode = code
}

/**
 * Endereço de conexão
 */
const handleAccessAddress = (row: QsDevice) => {
  if (row.id != null) {
    ElMessageBox.prompt('Digite callId', 'Atenção', {
      confirmButtonText: 'Confirmar',
      cancelButtonText: 'Cancelar',
      inputPattern:
          /^[a-zA-Z0-9]+$/,
      inputErrorMessage: 'O valor callId é inválido',
    })
        .then(({value}) => {
          getStreamPushAddress(row.id, value).then((res: any) => {
            deviceRow.value = row
            streamPushAddressForm.value = res.data
            accessAddressOpen.value = true
          })
        })
        .catch(() => {

        })
  }
}

/**
 * EasyPlayer tratamento dos eventos de PTZ
 * @param data dados de PTZ 'up'|'down'|'left'|'right'|'zoomin'|'zoomout'|'near'|'far'|'in'|'out'|'stop'
 */
const handlePtz = async (data: any) => {
  console.log('handlePtz', data);
  if (!deviceRow.value || !deviceRow.value.id) {
    proxy.$modal.msgError('Selecione um dispositivo primeiro');
    return;
  }
  
  if (!isPtz.value) {
    proxy.$modal.msgWarning('Este dispositivo não suporta controle PTZ');
    return;
  }
  
  try {
    if (data === 'stop') {
      // fim Controle PTZ ， usa acima 1 vez Salvar comando
      await endPtz(deviceRow.value.id, lastPtzCommand.value, controSpeed.value);
    } else {
      // salva o comando atual
      lastPtzCommand.value = data;
      // inicia o controle PTZ
      await startPtz(deviceRow.value.id, data, controSpeed.value);
    }
  } catch (error) {
    console.error('Falha no controle PTZ:', error);
    proxy.$modal.msgError('Falha no controle PTZ');
  }
}

/**
 * PTZ Direção
 * @param command
 * @returns {Promise<void>}
 */
const ptzCamera = async (command) => {
  if (!deviceRow.value || !deviceRow.value.id) {
    proxy.$modal.msgError('Selecione um dispositivo primeiro');
    return;
  }
  
  if (!isPtz.value) {
    proxy.$modal.msgWarning('Este dispositivo não suporta controle PTZ');
    return;
  }
  
  try {
    if (command !== 'stop') {
      // inicia o controle PTZ
      await startPtz(deviceRow.value.id, command, controSpeed.value);
    } else {
      // encerra o controle PTZ — enviamos a direção padrão ou a anterior
      // por simplicidade, enviamos 'up' como Direção ， mas real real acima back-end pode pode apenas precisa de id e a velocidade
      await endPtz(deviceRow.value.id, 'up', controSpeed.value);
    }
  } catch (error) {
    console.error('Falha no controle PTZ:', error);
    proxy.$modal.msgError('Falha no controle PTZ');
  }
}

let timer = null
/**
 * Obter Lista
 */
const startTimer = () => {
  // Limpar pode pode existe antigo Programado player ， armamento fim novamente copia cria
  if (timer) clearInterval(timer);

  // imediato ou seja antes Executar uma vez
  getList();

  // 30000 ms = 30 s
  timer = setInterval(() => {
    getList();
  }, 30000);
};

startTimer()

// componente desmontado h limpa trata Programado player ， armamento fim Memória vaza vaza
onUnmounted(() => {
  if (timer) {
    clearInterval(timer);
    timer = null;
  }
})

// ==================== recurso de presets ====================

// carrega a lista de presets
const loadPresetList = async () => {
  if (!isPresetSupported.value || !deviceRow.value || !deviceRow.value.id) {
    return;
  }
  try {
    const res = await getPresetList(deviceRow.value.id, deviceRow.value.channel);
    if (res && res.data) {
      presetList.value = res.data;
    }
  } catch (error) {
    console.error('Falha ao obter a lista de presets:', error);
    proxy.$modal.msgError('Falha ao obter a lista de presets');
  }
}

// seleção de preset
const handlePresetSelect = (index) => {
  selectedPresetIndex.value = index;
  if (index) {
    newPresetIndex.value = index;
    const preset = presetList.value.find(p => p.index === index);
    if (preset) {
      newPresetName.value = preset.name || '';
    }
  }
}

// abre o diálogo de definição de preset
const openSetPresetDialog = () => {
  // se nenhum preset foi selecionado nem informado, o padrão é 1
  presetForm.index = newPresetIndex.value || 1;
  presetForm.name = '';
  // se um preset foi selecionado, preenche o nome automaticamente
  if (selectedPresetIndex.value) {
    const preset = presetList.value.find(p => p.index === selectedPresetIndex.value);
    if (preset) {
      presetForm.index = preset.index;
      presetForm.name = preset.name || '';
    }
  }
  presetDialogVisible.value = true;
  // Redefinir validação do formulário
  nextTick(() => {
    presetFormRef.value?.resetFields();
  });
}

// Salvar preset
const handleSetPreset = async () => {
  if (!deviceRow.value || !deviceRow.value.id) {
    proxy.$modal.msgError('Selecione um dispositivo primeiro');
    return;
  }
  // valida o formulário
  if (!presetFormRef.value) return;
  await presetFormRef.value.validate(async (valid) => {
    if (valid) {
      try {
        await setPreset(deviceRow.value.id, deviceRow.value.channel, presetForm.index, presetForm.name);
        proxy.$modal.msgSuccess('Preset salvo');
        presetDialogVisible.value = false;
        await loadPresetList();
      } catch (error) {
        console.error('Falha ao salvar o preset:', error);
        proxy.$modal.msgError('Falha ao salvar o preset');
      }
    }
  });
}

// chama o preset
const handleGotoPreset = async () => {
  if (!deviceRow.value || !deviceRow.value.id) {
    proxy.$modal.msgError('Selecione um dispositivo primeiro');
    return;
  }
  const presetIndex = selectedPresetIndex.value || newPresetIndex.value;
  if (!presetIndex) {
    proxy.$modal.msgWarning('Selecione ou digite um preset primeiro');
    return;
  }
  try {
    await gotoPreset(deviceRow.value.id, deviceRow.value.channel, presetIndex);
    proxy.$modal.msgSuccess('Preset chamado');
  } catch (error) {
    console.error('Falha ao chamar o preset:', error);
    proxy.$modal.msgError('Falha ao chamar o preset');
  }
}

// exclui o preset
const handleDeletePreset = async () => {
  if (!deviceRow.value || !deviceRow.value.id) {
    proxy.$modal.msgError('Selecione um dispositivo primeiro');
    return;
  }
  const presetIndex = selectedPresetIndex.value || newPresetIndex.value;
  if (!presetIndex) {
    proxy.$modal.msgWarning('Selecione ou digite um preset primeiro');
    return;
  }
  try {
    await proxy.$modal.confirm('Confirma a exclusão deste preset?');
    await deletePreset(deviceRow.value.id, deviceRow.value.channel, presetIndex);
    proxy.$modal.msgSuccess('Preset excluído');
    selectedPresetIndex.value = null;
    await loadPresetList();
  } catch (error) {
    if (error !== 'cancel') {
      console.error('Falha ao excluir o preset:', error);
      proxy.$modal.msgError('Falha ao excluir o preset');
    }
  }
}

// ==================== Iluminação e controle do limpador ====================

// controle de iluminação
const handleLightControl = async (value) => {
  if (!deviceRow.value || !deviceRow.value.id) {
    proxy.$modal.msgError('Selecione um dispositivo primeiro');
    lightOn.value = !value;
    return;
  }
  try {
    await controlLight(deviceRow.value.id, deviceRow.value.channel, value);
    proxy.$modal.msgSuccess(value ? 'Luz ligada' : 'Luz desligada');
  } catch (error) {
    console.error('Falha no controle de iluminação:', error);
    proxy.$modal.msgError('Falha no controle de iluminação');
    lightOn.value = !value;
  }
}

// controle do limpador
const handleWiperControl = async (value) => {
  if (!deviceRow.value || !deviceRow.value.id) {
    proxy.$modal.msgError('Selecione um dispositivo primeiro');
    wiperOn.value = !value;
    return;
  }
  try {
    await controlWiper(deviceRow.value.id, deviceRow.value.channel, value);
    proxy.$modal.msgSuccess(value ? 'Limpador ligado' : 'Limpador desligado');
  } catch (error) {
    console.error('Falha no controle do limpador:', error);
    proxy.$modal.msgError('Falha no controle do limpador');
    wiperOn.value = !value;
  }
}

// ==================== GB28181 recursos avançados ====================

// consulta a posição de vigília
const handleQueryHomePosition = async () => {
  if (!deviceRow.value || !deviceRow.value.gbDeviceId) {
    proxy.$modal.msgError('Selecione um dispositivo primeiro');
    return;
  }
  try {
    const res = await queryHomePosition(deviceRow.value.gbDeviceId, deviceRow.value.gbChannelId);
    if (res.data) {
      homePositionForm.presetId = res.data.presetId || 1;
      homePositionForm.dwellTime = res.data.dwellTime || 10;
      proxy.$modal.msgSuccess('Posição de vigília consultada');
    }
  } catch (error) {
    console.error('Falha ao consultar a posição de vigília:', error);
    proxy.$modal.msgError('Falha ao consultar a posição de vigília');
  }
}

// define a posição de vigília
const handleSetHomePosition = async () => {
  if (!deviceRow.value || !deviceRow.value.gbDeviceId) {
    proxy.$modal.msgError('Selecione um dispositivo primeiro');
    return;
  }
  try {
    await updateHomePosition(deviceRow.value.gbDeviceId, deviceRow.value.gbChannelId, {
      homePosition: {
        presetId: homePositionForm.presetId,
        dwellTime: homePositionForm.dwellTime
      }
    });
    proxy.$modal.msgSuccess('Posição de vigília salva');
  } catch (error) {
    console.error('Falha ao definir a posição de vigília:', error);
    proxy.$modal.msgError('Falha ao definir a posição de vigília');
  }
}

// Chamar Posição de vigília
const handleHomePositionControl = async () => {
  if (!deviceRow.value || !deviceRow.value.gbDeviceId) {
    proxy.$modal.msgError('Selecione um dispositivo primeiro');
    return;
  }
  try {
    await homePositionControl(deviceRow.value.gbDeviceId, deviceRow.value.gbChannelId);
    proxy.$modal.msgSuccess('Posição de vigília chamada');
  } catch (error) {
    console.error('Falha ao chamar a posição de vigília:', error);
    proxy.$modal.msgError('Falha ao chamar a posição de vigília');
  }
}

// Buscar Lista de tours
const handleQueryCruiseTrackList = async () => {
  if (!deviceRow.value || !deviceRow.value.gbDeviceId) {
    proxy.$modal.msgError('Selecione um dispositivo primeiro');
    return;
  }
  try {
    const res = await queryCruiseTrackList(deviceRow.value.gbDeviceId, deviceRow.value.gbChannelId);
    if (res.data) {
      cruiseTrackList.value = res.data;
      proxy.$modal.msgSuccess('Lista de tours consultada');
    }
  } catch (error) {
    console.error('Falha ao consultar a lista de tours:', error);
    proxy.$modal.msgError('Falha ao consultar a lista de tours');
  }
}

// Buscar Tour detalhes
const handleQueryCruiseTrack = async () => {
  if (!deviceRow.value || !deviceRow.value.gbDeviceId) {
    proxy.$modal.msgError('Selecione um dispositivo primeiro');
    return;
  }
  if (cruiseTrackForm.trackId === null || cruiseTrackForm.trackId === undefined) {
    proxy.$modal.msgWarning('Selecione o nº do tour');
    return;
  }
  try {
    const res = await queryCruiseTrack(deviceRow.value.gbDeviceId, deviceRow.value.gbChannelId, cruiseTrackForm.trackId);
    if (res.data) {
      proxy.$modal.msgSuccess('Detalhes do tour consultados');
    }
  } catch (error) {
    console.error('Falha ao consultar os detalhes do tour:', error);
    proxy.$modal.msgError('Falha ao consultar os detalhes do tour');
  }
}

// Buscar PTZ Localização
const handleQueryPTZPosition = async () => {
  if (!deviceRow.value || !deviceRow.value.gbDeviceId) {
    proxy.$modal.msgError('Selecione um dispositivo primeiro');
    return;
  }
  try {
    const res = await queryPTZPosition(deviceRow.value.gbDeviceId, deviceRow.value.gbChannelId);
    if (res.data) {
      ptzPosition.pan = res.data.pan;
      ptzPosition.tilt = res.data.tilt;
      ptzPosition.zoom = res.data.zoom;
      proxy.$modal.msgSuccess('Buscar PTZ posição');
    }
  } catch (error) {
    console.error('Buscar PTZ posição:', error);
    proxy.$modal.msgError('Buscar PTZ posição');
  }
}

// Controle PTZ preciso
const handlePtzPreciseControl = async () => {
  if (!deviceRow.value || !deviceRow.value.gbDeviceId) {
    proxy.$modal.msgError('Selecione um dispositivo primeiro');
    return;
  }
  try {
    await ptzPreciseControl(deviceRow.value.gbDeviceId, deviceRow.value.gbChannelId, {
      pan: ptzPreciseForm.pan,
      tilt: ptzPreciseForm.tilt,
      zoom: ptzPreciseForm.zoom
    });
    proxy.$modal.msgSuccess('Controle PTZ preciso Sucesso');
  } catch (error) {
    console.error('Controle PTZ preciso Falha:', error);
    proxy.$modal.msgError('Controle PTZ preciso Falha');
  }
}

// Iniciar tour
const handleStartCruise = async () => {
  if (!deviceRow.value || !deviceRow.value.gbDeviceId) {
    proxy.$modal.msgError('Selecione um dispositivo primeiro');
    return;
  }
  try {
    await startCruise(deviceRow.value.gbDeviceId, deviceRow.value.gbChannelId, cruiseTrackForm.trackId);
    proxy.$modal.msgSuccess('Tour iniciado');
  } catch (error) {
    console.error('Falha ao iniciar o tour:', error);
    proxy.$modal.msgError('Falha ao iniciar o tour');
  }
}

// Parar tour
const handleStopCruise = async () => {
  if (!deviceRow.value || !deviceRow.value.gbDeviceId) {
    proxy.$modal.msgError('Selecione um dispositivo primeiro');
    return;
  }
  try {
    await stopCruise(deviceRow.value.gbDeviceId, deviceRow.value.gbChannelId, cruiseTrackForm.trackId);
    proxy.$modal.msgSuccess('Tour parado');
  } catch (error) {
    console.error('Falha ao parar o tour:', error);
    proxy.$modal.msgError('Falha ao parar o tour');
  }
}

// Buscar GB28181 Status do cartão SD
const handleQueryGb28181SdCardStatus = async () => {
  if (!currentDeviceRow.value?.gbDeviceId) {
    proxy.$modal.msgError('O dispositivo não tem ID GB28181 configurado');
    return;
  }
  try {
    const response = await querySDCardStatus(currentDeviceRow.value.gbDeviceId, currentDeviceRow.value.gbChannelId);
    if (response.code === 200) {
      Object.assign(gb28181SdCardInfo, response.data || {});
      proxy.$modal.msgSuccess('Status do cartão SD consultado');
    } else {
      proxy.$modal.msgError(response.msg || 'Falha na consulta');
    }
  } catch (error) {
    console.error('Falha ao consultar o status do cartão SD:', error);
    proxy.$modal.msgError('Falha ao consultar o status do cartão SD');
  }
}

// Formatar GB28181 Armazenamento Cartão
const handleFormatGb28181SdCard = async () => {
  if (!currentDeviceRow.value?.gbDeviceId) {
    proxy.$modal.msgError('O dispositivo não tem ID GB28181 configurado');
    return;
  }
  
  try {
    await ElMessageBox.confirm(
      'Formatar o cartão SD? Todos os dados serão apagados.',
      'Atenção',
      {
        confirmButtonText: 'Confirmar',
        cancelButtonText: 'Cancelar',
        type: 'warning'
      }
    );
    
    const response = await formatSDCardControl(
      currentDeviceRow.value.gbDeviceId, 
      currentDeviceRow.value.gbChannelId, 
      gb28181SdCardForm.sdCardId
    );
    
    if (response.code === 200) {
      proxy.$modal.msgSuccess('Cartão SD formatado');
    } else {
      proxy.$modal.msgError(response.msg || 'Falha ao formatar');
    }
  } catch (error) {
    if (error !== 'cancel') {
      console.error('Falha ao formatar o cartão SD:', error);
      proxy.$modal.msgError('Falha ao formatar o cartão SD');
    }
  }
}

// ==================== dispositivo Dahua Sincronizar hora ====================

// Assinatura de catálogo
const handleSubscribeCatalog = async (row: QsDevice) => {
  if (row.deviceStatus !== 'ON') {
    proxy.$modal.msgWarning('Dispositivo offline: não é possível assinar o catálogo');
    return;
  }

  try {
    await subscribeCatalog(row.id!);
    proxy.$modal.msgSuccess('Catálogo assinado');
    // assinatura Sucesso depois Atualizar local Status
    row.subscribeCatalogStatus = 1;
  } catch (error) {
    console.error('Falha na assinatura de catálogo:', error);
    proxy.$modal.msgError('Falha na assinatura de catálogo');
  }
};

// Cancelar assinatura de catálogo
const handleUnsubscribeCatalog = async (row: QsDevice) => {
  if (row.deviceStatus !== 'ON') {
    proxy.$modal.msgWarning('Dispositivo offline: não é possível cancelar a assinatura');
    return;
  }

  try {
    await unsubscribeCatalog(row.id!);
    proxy.$modal.msgSuccess('Assinatura de catálogo cancelada');
    // cancela a assinatura depois Atualizar local Status
    row.subscribeCatalogStatus = 0;
  } catch (error) {
    console.error('Falha ao cancelar a assinatura de catálogo:', error);
    proxy.$modal.msgError('Falha ao cancelar a assinatura de catálogo');
  }
};

// abre Configuração do dispositivo diálogo
const openDeviceConfigDialog = (row: QsDevice) => {
  currentConfigDevice.value = row;
  deviceConfigData.value = {};
  selectedConfigTypes.value = [];
  deviceConfigDialogVisible.value = true;
};

// Obter Tipo de configuração Nome
const getConfigTypeName = (key: string): string => {
  return configTypeNameMap[key] || key;
};

// Obter configuração Nome do campo nome
const getConfigFieldName = (configType: string, fieldKey: string): string => {
  const fieldMap = configFieldNameMap[configType];
  return fieldMap ? (fieldMap[fieldKey] || fieldKey) : fieldKey;
};

// Buscar Configuração do dispositivo
const handleQueryDeviceConfig = async () => {
  if (!currentConfigDevice.value?.gbDeviceId) {
    proxy.$modal.msgError('O dispositivo não tem ID GB28181 configurado');
    return;
  }
  if (selectedConfigTypes.value.length === 0) {
    proxy.$modal.msgWarning('Selecione pelo menos um tipo de configuração');
    return;
  }

  try {
    deviceConfigLoading.value = true;
    const configTypeStr = selectedConfigTypes.value.join('/');
    const response = await queryDeviceConfig(currentConfigDevice.value.gbDeviceId, configTypeStr);

    if (response.code === 200 && response.data) {
      deviceConfigData.value = response.data;
      proxy.$modal.msgSuccess('Consulta realizada');
    } else {
      proxy.$modal.msgError(response.msg || 'Falha na consulta');
    }
  } catch (error) {
    console.error('Falha ao consultar a configuração do dispositivo:', error);
    proxy.$modal.msgError('Falha ao consultar a configuração do dispositivo');
  } finally {
    deviceConfigLoading.value = false;
  }
};

// Atualizar único configuração
const handleUpdateSingleConfig = async (configType: string) => {
  if (!currentConfigDevice.value?.gbDeviceId) {
    proxy.$modal.msgError('O dispositivo não tem ID GB28181 configurado');
    return;
  }

  try {
    updateConfigLoading.value[configType] = true;
    // monta o objeto de configuração
    const configParam: any = {
      cmdType: 'DeviceControl'
    };
    // Adicionar correspondente configuração item(ns)
    configParam[configType] = deviceConfigData.value[configType];
    const response = await updateDeviceConfig(currentConfigDevice.value.gbDeviceId, configParam);

    if (response.code === 200) {
      proxy.$modal.msgSuccess(`Atualizar${getConfigTypeName(configType)}Sucesso`);
    } else {
      proxy.$modal.msgError(response.msg || 'Falha ao atualizar');
    }
  } catch (error) {
    console.error('Falha ao atualizar a configuração do dispositivo:', error);
    proxy.$modal.msgError('Falha ao atualizar a configuração do dispositivo');
  } finally {
    updateConfigLoading.value[configType] = false;
  }
};

// Atualizar Todos configuração
const handleUpdateAllConfig = async () => {
  if (!currentConfigDevice.value?.gbDeviceId) {
    proxy.$modal.msgError('O dispositivo não tem ID GB28181 configurado');
    return;
  }

  try {
    updateAllConfigLoading.value = true;
    // monta o objeto de configuração
    const configParam: any = {
      cmdType: 'DeviceControl',
      ...deviceConfigData.value
    };
    const response = await updateDeviceConfig(currentConfigDevice.value.gbDeviceId, configParam);

    if (response.code === 200) {
      proxy.$modal.msgSuccess('Todas as configurações atualizadas');
    } else {
      proxy.$modal.msgError(response.msg || 'Falha ao atualizar');
    }
  } catch (error) {
    console.error('Falha ao atualizar todas as configurações:', error);
    proxy.$modal.msgError('Falha ao atualizar todas as configurações');
  } finally {
    updateAllConfigLoading.value = false;
  }
};

// Mais Ações Tratar
const handleMoreAction = (command: string, row: QsDevice) => {
  switch (command) {
    case 'edit':
      handleUpdate(row);
      break;
    case 'viewSnapshots':
      snapshotDialogRef.value?.openDialog(row.id!, row.deviceName);
      break;
    case 'delete':
      handleDelete(row);
      break;
    case 'refresh':
      handleRefreshDevice(row);
      break;
    case 'timeSync':
      if (row.deviceStatus !== 'ON') {
        proxy.$modal.msgWarning('Dispositivo offline: não é possível sincronizar a hora');
        return;
      }
      openTimeSyncDialog(row);
      break;
    case 'deviceInfo':
      if (row.deviceStatus !== 'ON') {
        proxy.$modal.msgWarning('Dispositivo offline: não é possível ver as informações');
        return;
      }
      openDeviceInfoDialog(row);
      break;
    case 'capture':
      if (row.deviceStatus !== 'ON') {
        proxy.$modal.msgWarning('Dispositivo offline: não é possível capturar imagem');
        return;
      }
      handleCapture(row);
      break;
    case 'reboot':
      if (row.deviceStatus !== 'ON') {
        proxy.$modal.msgWarning('Dispositivo offline: não é possível reiniciar');
        return;
      }
      handleReboot(row);
      break;
    case 'recordControl':
      if (row.deviceStatus !== 'ON') {
        proxy.$modal.msgWarning('Dispositivo offline: não é possível controlar a gravação');
        return;
      }
      handleRecordControl(row);
      break;
    case 'downloadRecord':
      if (row.deviceStatus !== 'ON') {
        proxy.$modal.msgWarning('Dispositivo offline: não é possível baixar a gravação');
        return;
      }
      openDownloadRecordDialog(row);
      break;
    case 'subscribeCatalog':
      handleSubscribeCatalog(row);
      break;
    case 'unsubscribeCatalog':
      handleUnsubscribeCatalog(row);
      break;
    case 'deviceConfig':
      if (row.deviceStatus !== 'ON') {
        proxy.$modal.msgWarning('Dispositivo offline: não é possível consultar a configuração');
        return;
      }
      openDeviceConfigDialog(row);
      break;
    case 'jt1078Params':
      if (row.deviceStatus !== 'ON') {
        proxy.$modal.msgWarning('Dispositivo offline: não é possível operar os parâmetros do terminal');
        return;
      }
      openJt1078ParamsDialog(row);
      break;
  }
}

// abre JT1078 diálogo de parâmetros do terminal
const openJt1078ParamsDialog = (row: QsDevice) => {
  currentDeviceRow.value = row;
  jt1078CurrentDevice.deviceId = row.deviceCode || '';
  jt1078CurrentDevice.mobileNo = row.jtMobileNo || '';
  // Limpar Parâmetro
  Object.keys(jt1078TerminalParams).forEach(key => {
    delete jt1078TerminalParams[key];
  });
  // Redefinir Configurações formulário
  Object.keys(jt1078SetParamsForm.parametersInt).forEach(key => {
    delete jt1078SetParamsForm.parametersInt[key];
  });
  Object.keys(jt1078SetParamsForm.parametersStr).forEach(key => {
    delete jt1078SetParamsForm.parametersStr[key];
  });
  jt1078TempParamId.value = 0;
  jt1078TempParamValue.value = 0;
  jt1078TempStrParamId.value = 0;
  jt1078TempStrParamValue.value = '';
  // Redefinir Consultar parâmetro específico formulário
  jt1078QuerySpecificForm.ids = '';
  Object.keys(jt1078QuerySpecificResult).forEach(key => {
    delete jt1078QuerySpecificResult[key];
  });
  jt1078QuerySpecificEditableParams.value = [];
  // Redefinir Controle do terminal formulário
  jt1078ControlForm.command = 1;
  jt1078ControlForm.parameter = '';
  jt1078ControlResult.value = null;
  // Redefinir aba
  jt1078ParamsTabActive.value = 'params';
  jt1078ParamsDialogVisible.value = true;
  // automático Consultar parâmetros
  nextTick(() => {
    handleQueryJt1078Params();
  });
};

// Excluir Parâmetro
const removeParam = (key: string) => {
  // de Resultado da consulta Excluir
  if (jt1078TerminalParams[key]) {
    delete jt1078TerminalParams[key];
  }
  // de número Parâmetro Excluir
  if (jt1078SetParamsForm.parametersInt[key]) {
    delete jt1078SetParamsForm.parametersInt[key];
  }
  // de caractere Parâmetro Excluir
  if (jt1078SetParamsForm.parametersStr[key]) {
    delete jt1078SetParamsForm.parametersStr[key];
  }
};

// Adicionar parâmetro numérico
const addIntParam = () => {
  if (jt1078TempParamId.value === null || jt1078TempParamId.value === undefined) {
    proxy.$modal.msgWarning('Digite o ID do parâmetro');
    return;
  }
  if (jt1078TempParamValue.value === null || jt1078TempParamValue.value === undefined) {
    proxy.$modal.msgWarning('Digite o valor do parâmetro');
    return;
  }
  const key = String(jt1078TempParamId.value);
  // adiciona ao resultado da busca (exibição unificada)
  jt1078TerminalParams[key] = jt1078TempParamValue.value;
  jt1078TempParamId.value = 0;
  jt1078TempParamValue.value = 0;
};

// Excluir número Parâmetro （ Manter com compatível conteúdo ）
const removeIntParam = (key: number) => {
  removeParam(String(key));
};

// Adicionar parâmetro de texto
const addStrParam = () => {
  if (jt1078TempStrParamId.value === null || jt1078TempStrParamId.value === undefined) {
    proxy.$modal.msgWarning('Digite o ID do parâmetro');
    return;
  }
  if (!jt1078TempStrParamValue.value) {
    proxy.$modal.msgWarning('Digite o valor do parâmetro');
    return;
  }
  const key = String(jt1078TempStrParamId.value);
  // adiciona ao resultado da busca (exibição unificada)
  jt1078TerminalParams[key] = jt1078TempStrParamValue.value;
  jt1078TempStrParamId.value = 0;
  jt1078TempStrParamValue.value = '';
};

// Excluir caractere Parâmetro （ Manter com compatível conteúdo ）
const removeStrParam = (key: number) => {
  removeParam(String(key));
};

// Buscar JT1078 Parâmetros do terminal
const handleQueryJt1078Params = async () => {
  if (!jt1078CurrentDevice.mobileNo) {
    proxy.$modal.msgError('O telefone do dispositivo é obrigatório');
    return;
  }

  try {
    jt1078ParamsLoading.value = true;
    const response = await queryTerminalParams({
      clientId: jt1078CurrentDevice.mobileNo
    });

    if (response.code === 200 && response.data) {
      // Limpar antigo Parâmetro
      Object.keys(jt1078TerminalParams).forEach(key => {
        delete jt1078TerminalParams[key];
      });
      // Limpar Configurações formulário
      Object.keys(jt1078SetParamsForm.parametersInt).forEach(key => {
        delete jt1078SetParamsForm.parametersInt[key];
      });
      Object.keys(jt1078SetParamsForm.parametersStr).forEach(key => {
        delete jt1078SetParamsForm.parametersStr[key];
      });
      // Copiar novo Parâmetro
      if (response.data.parameters) {
        Object.assign(jt1078TerminalParams, response.data.parameters);
      }
      proxy.$modal.msgSuccess('Parâmetros do terminal consultados');
    } else {
      proxy.$modal.msgError(response.msg || 'Falha na consulta');
    }
  } catch (error) {
    console.error('Falha ao consultar os parâmetros do terminal:', error);
    proxy.$modal.msgError('Falha ao consultar os parâmetros do terminal');
  } finally {
    jt1078ParamsLoading.value = false;
  }
};

// Buscar JT1078 Propriedades do terminal
const handleQueryJt1078Attribute = async () => {
  if (!jt1078CurrentDevice.mobileNo) {
    proxy.$modal.msgError('O telefone do dispositivo é obrigatório');
    return;
  }

  try {
    jt1078ParamsLoading.value = true;
    const response = await queryTerminalAttribute({
      clientId: jt1078CurrentDevice.mobileNo
    });

    if (response.code === 200 && response.data) {
      // Limpar antigo Propriedade
      Object.keys(jt1078TerminalAttribute).forEach(key => {
        delete jt1078TerminalAttribute[key];
      });
      // Copiar novo Propriedade
      Object.assign(jt1078TerminalAttribute, response.data);
      proxy.$modal.msgSuccess('Propriedades do terminal consultadas');
    } else {
      proxy.$modal.msgError(response.msg || 'Falha na consulta');
    }
  } catch (error) {
    console.error('Falha ao consultar as propriedades do terminal:', error);
    proxy.$modal.msgError('Falha ao consultar as propriedades do terminal');
  } finally {
    jt1078ParamsLoading.value = false;
  }
};

// Buscar JT1078 Localização
const handleQueryJt1078Location = async () => {
  if (!jt1078CurrentDevice.mobileNo) {
    proxy.$modal.msgError('O telefone do dispositivo é obrigatório');
    return;
  }

  try {
    jt1078ParamsLoading.value = true;
    const response = await queryLocation({
      clientId: jt1078CurrentDevice.mobileNo
    });

    if (response.code === 200 && response.data) {
      // Limpar antigo Localização
      Object.keys(jt1078Location).forEach(key => {
        delete jt1078Location[key];
      });
      // Copiar novo Localização
      Object.assign(jt1078Location, response.data);
      proxy.$modal.msgSuccess('Localização consultada');
    } else {
      proxy.$modal.msgError(response.msg || 'Falha na consulta');
    }
  } catch (error) {
    console.error('Falha ao consultar a localização:', error);
    proxy.$modal.msgError('Falha ao consultar a localização');
  } finally {
    jt1078ParamsLoading.value = false;
  }
};

// JT1078 Rastreamento temporário
const handleTempLocationTrack = async () => {
  if (!jt1078CurrentDevice.mobileNo) {
    proxy.$modal.msgError('O telefone do dispositivo é obrigatório');
    return;
  }

  try {
    jt1078ParamsLoading.value = true;
    const response = await tempLocationTrack({
      clientId: jt1078CurrentDevice.mobileNo,
      interval: jt1078TempLocationForm.interval,
      validityPeriod: jt1078TempLocationForm.validityPeriod
    });

    if (response.code === 200) {
      proxy.$modal.msgSuccess('Rastreamento temporário ativado');
    } else {
      proxy.$modal.msgError(response.msg || 'Falha no controle');
    }
  } catch (error) {
    console.error('Falha no rastreamento temporário de posição:', error);
    proxy.$modal.msgError('Falha no rastreamento temporário de posição');
  } finally {
    jt1078ParamsLoading.value = false;
  }
};

// JT1078 Confirmar alarme manualmente
const handleConfirmAlarm = async () => {
  if (!jt1078CurrentDevice.mobileNo) {
    proxy.$modal.msgError('O telefone do dispositivo é obrigatório');
    return;
  }

  try {
    jt1078ParamsLoading.value = true;
    const response = await confirmAlarm({
      clientId: jt1078CurrentDevice.mobileNo,
      responseSerialNo: jt1078AlarmConfirmForm.responseSerialNo,
      type: jt1078AlarmConfirmForm.type
    });

    if (response.code === 200) {
      proxy.$modal.msgSuccess('Alarme confirmado');
    } else {
      proxy.$modal.msgError(response.msg || 'Falha ao confirmar');
    }
  } catch (error) {
    console.error('Falha ao confirmar manualmente o alarme:', error);
    proxy.$modal.msgError('Falha ao confirmar manualmente o alarme');
  } finally {
    jt1078ParamsLoading.value = false;
  }
};

// JT1078 Verificação de enlace
const handleLinkCheck = async () => {
  if (!jt1078CurrentDevice.mobileNo) {
    proxy.$modal.msgError('O telefone do dispositivo é obrigatório');
    return;
  }

  try {
    jt1078ParamsLoading.value = true;
    const response = await linkCheck({
      clientId: jt1078CurrentDevice.mobileNo
    });

    if (response.code === 200) {
      jt1078LinkCheckResult.value = response.data;
      proxy.$modal.msgSuccess('Enlace verificado');
    } else {
      proxy.$modal.msgError(response.msg || 'Falha na verificação');
    }
  } catch (error) {
    console.error('Falha na verificação de enlace:', error);
    proxy.$modal.msgError('Falha na verificação de enlace');
  } finally {
    jt1078ParamsLoading.value = false;
  }
};

// JT1078 Envio de mensagem de texto
const handleSendText = async () => {
  if (!jt1078CurrentDevice.mobileNo) {
    proxy.$modal.msgError('O telefone do dispositivo é obrigatório');
    return;
  }

  if (!jt1078TextForm.content) {
    proxy.$modal.msgError('O conteúdo do texto é obrigatório');
    return;
  }

  try {
    jt1078ParamsLoading.value = true;
    let sign = 0;
    jt1078TextForm.signBits.forEach(bit => {
      sign |= bit;
    });
    const response = await sendText({
      clientId: jt1078CurrentDevice.mobileNo,
      sign: sign,
      type: jt1078TextForm.type,
      content: jt1078TextForm.content
    });

    if (response.code === 200) {
      proxy.$modal.msgSuccess('Mensagem de texto enviada');
    } else {
      proxy.$modal.msgError(response.msg || 'Falha ao enviar o comando');
    }
  } catch (error) {
    console.error('Falha ao enviar a mensagem de texto:', error);
    proxy.$modal.msgError('Falha ao enviar a mensagem de texto');
  } finally {
    jt1078ParamsLoading.value = false;
  }
};

// JT1078 Configuração de eventos
const handleEventSetting = async () => {
  if (!jt1078CurrentDevice.mobileNo) {
    proxy.$modal.msgError('O telefone do dispositivo é obrigatório');
    return;
  }

  try {
    jt1078ParamsLoading.value = true;
    const response = await eventSetting({
      clientId: jt1078CurrentDevice.mobileNo,
      type: jt1078EventForm.type,
      events: jt1078EventForm.events
    });

    if (response.code === 200) {
      proxy.$modal.msgSuccess('Eventos configurados');
    } else {
      proxy.$modal.msgError(response.msg || 'Falha ao salvar a configuração');
    }
  } catch (error) {
    console.error('Falha ao configurar os eventos:', error);
    proxy.$modal.msgError('Falha ao configurar os eventos');
  } finally {
    jt1078ParamsLoading.value = false;
  }
};

// JT1078 Enviar pergunta
const handleSendQuestion = async () => {
  if (!jt1078CurrentDevice.mobileNo) {
    proxy.$modal.msgError('O telefone do dispositivo é obrigatório');
    return;
  }

  if (!jt1078QuestionForm.content) {
    proxy.$modal.msgError('A pergunta é obrigatória');
    return;
  }

  try {
    jt1078ParamsLoading.value = true;
    let sign = 0;
    jt1078QuestionForm.signBits.forEach(bit => {
      sign |= bit;
    });
    const response = await sendQuestion({
      clientId: jt1078CurrentDevice.mobileNo,
      sign: sign,
      content: jt1078QuestionForm.content,
      options: jt1078QuestionForm.options
    });

    if (response.code === 200) {
      proxy.$modal.msgSuccess('Pergunta enviada');
    } else {
      proxy.$modal.msgError(response.msg || 'Falha ao enviar o comando');
    }
  } catch (error) {
    console.error('Falha ao enviar a pergunta:', error);
    proxy.$modal.msgError('Falha ao enviar a pergunta');
  } finally {
    jt1078ParamsLoading.value = false;
  }
};

// JT1078 Configuração do menu de informações
const handleMenuSetting = async () => {
  if (!jt1078CurrentDevice.mobileNo) {
    proxy.$modal.msgError('O telefone do dispositivo é obrigatório');
    return;
  }

  try {
    jt1078ParamsLoading.value = true;
    const response = await menuSetting({
      clientId: jt1078CurrentDevice.mobileNo,
      type: jt1078MenuForm.type,
      infos: jt1078MenuForm.infos
    });

    if (response.code === 200) {
      proxy.$modal.msgSuccess('Menu de informações configurado');
    } else {
      proxy.$modal.msgError(response.msg || 'Falha ao salvar a configuração');
    }
  } catch (error) {
    console.error('Falha ao configurar o menu de informações:', error);
    proxy.$modal.msgError('Falha ao configurar o menu de informações');
  } finally {
    jt1078ParamsLoading.value = false;
  }
};

// JT1078 Serviço de informações
const handleInfoService = async () => {
  if (!jt1078CurrentDevice.mobileNo) {
    proxy.$modal.msgError('O telefone do dispositivo é obrigatório');
    return;
  }

  if (!jt1078InfoServiceForm.content) {
    proxy.$modal.msgError('O conteúdo da informação é obrigatório');
    return;
  }

  try {
    jt1078ParamsLoading.value = true;
    const response = await infoService({
      clientId: jt1078CurrentDevice.mobileNo,
      type: jt1078InfoServiceForm.type,
      content: jt1078InfoServiceForm.content
    });

    if (response.code === 200) {
      proxy.$modal.msgSuccess('Serviço de informações executado');
    } else {
      proxy.$modal.msgError(response.msg || 'Falha no serviço');
    }
  } catch (error) {
    console.error('Falha no serviço de informações:', error);
    proxy.$modal.msgError('Falha no serviço de informações');
  } finally {
    jt1078ParamsLoading.value = false;
  }
};

// JT1078 Retorno de chamada
const handlePhoneCallback = async () => {
  if (!jt1078CurrentDevice.mobileNo) {
    proxy.$modal.msgError('O telefone do dispositivo é obrigatório');
    return;
  }

  if (!jt1078PhoneCallbackForm.phoneNumber) {
    proxy.$modal.msgError('O telefone é obrigatório');
    return;
  }

  try {
    jt1078ParamsLoading.value = true;
    const response = await phoneCallback({
      clientId: jt1078CurrentDevice.mobileNo,
      type: jt1078PhoneCallbackForm.type,
      phoneNumber: jt1078PhoneCallbackForm.phoneNumber
    });

    if (response.code === 200) {
      proxy.$modal.msgSuccess('Retorno de chamada enviado');
    } else {
      proxy.$modal.msgError(response.msg || 'Falha no retorno de chamada');
    }
  } catch (error) {
    console.error('Falha no retorno de chamada:', error);
    proxy.$modal.msgError('Falha no retorno de chamada');
  } finally {
    jt1078ParamsLoading.value = false;
  }
};

// JT1078 Configurar agenda telefônica
const handleSetPhoneBook = async () => {
  if (!jt1078CurrentDevice.mobileNo) {
    proxy.$modal.msgError('O telefone do dispositivo é obrigatório');
    return;
  }

  try {
    jt1078ParamsLoading.value = true;
    const response = await setPhoneBook({
      clientId: jt1078CurrentDevice.mobileNo,
      type: jt1078PhoneBookForm.type,
      contacts: jt1078PhoneBookForm.contacts
    });

    if (response.code === 200) {
      proxy.$modal.msgSuccess('Agenda telefônica configurada');
    } else {
      proxy.$modal.msgError(response.msg || 'Falha ao salvar a configuração');
    }
  } catch (error) {
    console.error('Falha ao configurar a agenda telefônica:', error);
    proxy.$modal.msgError('Falha ao configurar a agenda telefônica');
  } finally {
    jt1078ParamsLoading.value = false;
  }
};

// JT1078 Controle do veículo
const handleVehicleControl = async () => {
  if (!jt1078CurrentDevice.mobileNo) {
    proxy.$modal.msgError('O telefone do dispositivo é obrigatório');
    return;
  }

  try {
    jt1078ParamsLoading.value = true;
    const response = await vehicleControl({
      clientId: jt1078CurrentDevice.mobileNo,
      type: jt1078VehicleControlForm.type,
      param: jt1078VehicleControlForm.param
    });

    if (response.code === 200) {
      jt1078VehicleControlResult.value = response.data;
      proxy.$modal.msgSuccess('Comando enviado ao veículo');
    } else {
      proxy.$modal.msgError(response.msg || 'Falha no controle');
    }
  } catch (error) {
    console.error('Falha no controle do veículo:', error);
    proxy.$modal.msgError('Falha no controle do veículo');
  } finally {
    jt1078ParamsLoading.value = false;
  }
};

// JT1078 Definir área circular
const handleSetCircleArea = async () => {
  if (!jt1078CurrentDevice.mobileNo) {
    proxy.$modal.msgError('O telefone do dispositivo é obrigatório');
    return;
  }

  try {
    jt1078ParamsLoading.value = true;
    const response = await setCircleArea({
      clientId: jt1078CurrentDevice.mobileNo,
      action: jt1078CircleAreaForm.action,
      items: jt1078CircleAreaForm.items
    });

    if (response.code === 200) {
      proxy.$modal.msgSuccess('Área circular definida');
    } else {
      proxy.$modal.msgError(response.msg || 'Falha ao salvar a configuração');
    }
  } catch (error) {
    console.error('Falha ao definir a área circular:', error);
    proxy.$modal.msgError('Falha ao definir a área circular');
  } finally {
    jt1078ParamsLoading.value = false;
  }
};

// JT1078 Excluir área circular
const handleDeleteCircleArea = async () => {
  if (!jt1078CurrentDevice.mobileNo) {
    proxy.$modal.msgError('O telefone do dispositivo é obrigatório');
    return;
  }

  try {
    jt1078ParamsLoading.value = true;
    const response = await deleteCircleArea({
      clientId: jt1078CurrentDevice.mobileNo,
      id: jt1078DeleteCircleForm.ids
    });

    if (response.code === 200) {
      proxy.$modal.msgSuccess('Área circular excluída');
    } else {
      proxy.$modal.msgError(response.msg || 'Falha ao excluir');
    }
  } catch (error) {
    console.error('Falha ao excluir a área circular:', error);
    proxy.$modal.msgError('Falha ao excluir a área circular');
  } finally {
    jt1078ParamsLoading.value = false;
  }
};

// JT1078 Definir área retangular
const handleSetRectArea = async () => {
  if (!jt1078CurrentDevice.mobileNo) {
    proxy.$modal.msgError('O telefone do dispositivo é obrigatório');
    return;
  }

  try {
    jt1078ParamsLoading.value = true;
    const response = await setRectArea({
      clientId: jt1078CurrentDevice.mobileNo,
      action: jt1078RectAreaForm.action,
      items: jt1078RectAreaForm.items
    });

    if (response.code === 200) {
      proxy.$modal.msgSuccess('Área retangular definida');
    } else {
      proxy.$modal.msgError(response.msg || 'Falha ao salvar a configuração');
    }
  } catch (error) {
    console.error('Falha ao definir a área retangular:', error);
    proxy.$modal.msgError('Falha ao definir a área retangular');
  } finally {
    jt1078ParamsLoading.value = false;
  }
};

// JT1078 Excluir área retangular
const handleDeleteRectArea = async () => {
  if (!jt1078CurrentDevice.mobileNo) {
    proxy.$modal.msgError('O telefone do dispositivo é obrigatório');
    return;
  }

  try {
    jt1078ParamsLoading.value = true;
    const response = await deleteRectArea({
      clientId: jt1078CurrentDevice.mobileNo,
      id: jt1078DeleteRectForm.ids
    });

    if (response.code === 200) {
      proxy.$modal.msgSuccess('Área retangular excluída');
    } else {
      proxy.$modal.msgError(response.msg || 'Falha ao excluir');
    }
  } catch (error) {
    console.error('Falha ao excluir a área retangular:', error);
    proxy.$modal.msgError('Falha ao excluir a área retangular');
  } finally {
    jt1078ParamsLoading.value = false;
  }
};

// JT1078 Definir área poligonal
const handleSetPolygonArea = async () => {
  if (!jt1078CurrentDevice.mobileNo) {
    proxy.$modal.msgError('O telefone do dispositivo é obrigatório');
    return;
  }

  try {
    jt1078ParamsLoading.value = true;
    const response = await setPolygonArea({
      clientId: jt1078CurrentDevice.mobileNo,
      id: jt1078PolygonAreaForm.id,
      attribute: jt1078PolygonAreaForm.attribute,
      startTime: jt1078PolygonAreaForm.startTime,
      endTime: jt1078PolygonAreaForm.endTime,
      maxSpeed: jt1078PolygonAreaForm.maxSpeed,
      duration: jt1078PolygonAreaForm.duration,
      nightMaxSpeed: jt1078PolygonAreaForm.nightMaxSpeed,
      name: jt1078PolygonAreaForm.name,
      points: jt1078PolygonAreaForm.points
    });

    if (response.code === 200) {
      proxy.$modal.msgSuccess('Área poligonal definida');
    } else {
      proxy.$modal.msgError(response.msg || 'Falha ao salvar a configuração');
    }
  } catch (error) {
    console.error('Falha ao definir a área poligonal:', error);
    proxy.$modal.msgError('Falha ao definir a área poligonal');
  } finally {
    jt1078ParamsLoading.value = false;
  }
};

// JT1078 Excluir área poligonal
const handleDeletePolygonArea = async () => {
  if (!jt1078CurrentDevice.mobileNo) {
    proxy.$modal.msgError('O telefone do dispositivo é obrigatório');
    return;
  }

  try {
    jt1078ParamsLoading.value = true;
    const response = await deletePolygonArea({
      clientId: jt1078CurrentDevice.mobileNo,
      id: jt1078DeletePolygonForm.ids
    });

    if (response.code === 200) {
      proxy.$modal.msgSuccess('Área poligonal excluída');
    } else {
      proxy.$modal.msgError(response.msg || 'Falha ao excluir');
    }
  } catch (error) {
    console.error('Falha ao excluir a área poligonal:', error);
    proxy.$modal.msgError('Falha ao excluir a área poligonal');
  } finally {
    jt1078ParamsLoading.value = false;
  }
};

// JT1078 Definir rota
const handleSetRoute = async () => {
  if (!jt1078CurrentDevice.mobileNo) {
    proxy.$modal.msgError('O telefone do dispositivo é obrigatório');
    return;
  }

  try {
    jt1078ParamsLoading.value = true;
    const response = await setRoute({
      clientId: jt1078CurrentDevice.mobileNo,
      id: jt1078RouteForm.id,
      attribute: jt1078RouteForm.attribute,
      startTime: jt1078RouteForm.startTime,
      endTime: jt1078RouteForm.endTime,
      name: jt1078RouteForm.name,
      items: jt1078RouteForm.items
    });

    if (response.code === 200) {
      proxy.$modal.msgSuccess('Rota definida');
    } else {
      proxy.$modal.msgError(response.msg || 'Falha ao salvar a configuração');
    }
  } catch (error) {
    console.error('Falha ao definir a rota:', error);
    proxy.$modal.msgError('Falha ao definir a rota');
  } finally {
    jt1078ParamsLoading.value = false;
  }
};

// JT1078 Excluir rota
const handleDeleteRoute = async () => {
  if (!jt1078CurrentDevice.mobileNo) {
    proxy.$modal.msgError('O telefone do dispositivo é obrigatório');
    return;
  }

  try {
    jt1078ParamsLoading.value = true;
    const response = await deleteRoute({
      clientId: jt1078CurrentDevice.mobileNo,
      id: jt1078DeleteRouteForm.ids
    });

    if (response.code === 200) {
      proxy.$modal.msgSuccess('Rota excluída');
    } else {
      proxy.$modal.msgError(response.msg || 'Falha ao excluir');
    }
  } catch (error) {
    console.error('Falha ao excluir a rota:', error);
    proxy.$modal.msgError('Falha ao excluir a rota');
  } finally {
    jt1078ParamsLoading.value = false;
  }
};

// JT1078 Consultar áreas ou rotas
const handleQueryAreaOrRoute = async () => {
  if (!jt1078CurrentDevice.mobileNo) {
    proxy.$modal.msgError('O telefone do dispositivo é obrigatório');
    return;
  }

  try {
    jt1078ParamsLoading.value = true;
    const response = await queryAreaOrRoute({
      clientId: jt1078CurrentDevice.mobileNo,
      type: jt1078QueryAreaForm.type,
      id: jt1078QueryAreaForm.ids
    });

    if (response.code === 200) {
      jt1078QueryAreaResult.value = response.data;
      proxy.$modal.msgSuccess('Consulta realizada');
    } else {
      proxy.$modal.msgError(response.msg || 'Falha na consulta');
    }
  } catch (error) {
    console.error('Falha na consulta:', error);
    proxy.$modal.msgError('Falha na consulta');
  } finally {
    jt1078ParamsLoading.value = false;
  }
};

// JT1078 Comando de coleta do registrador de bordo
const handleTachographDataCollect = async () => {
  if (!jt1078CurrentDevice.mobileNo) {
    proxy.$modal.msgError('O telefone do dispositivo é obrigatório');
    return;
  }

  try {
    jt1078ParamsLoading.value = true;
    const response = await tachographDataCollect({
      clientId: jt1078CurrentDevice.mobileNo
    });

    if (response.code === 200) {
      proxy.$modal.msgSuccess('Comando de coleta do registrador enviado');
    } else {
      proxy.$modal.msgError(response.msg || 'Falha ao enviar');
    }
  } catch (error) {
    console.error('Falha ao enviar o comando de coleta do registrador de bordo:', error);
    proxy.$modal.msgError('Falha ao enviar o comando de coleta do registrador de bordo');
  } finally {
    jt1078ParamsLoading.value = false;
  }
};

// JT1078 Comando de envio de parâmetros ao registrador
const handleTachographParamSend = async () => {
  if (!jt1078CurrentDevice.mobileNo) {
    proxy.$modal.msgError('O telefone do dispositivo é obrigatório');
    return;
  }

  try {
    jt1078ParamsLoading.value = true;
    const response = await tachographParamSend({
      clientId: jt1078CurrentDevice.mobileNo,
      type: jt1078TachographParamSendForm.type,
      content: jt1078TachographParamSendForm.content
    });

    if (response.code === 200) {
      proxy.$modal.msgSuccess('Parâmetros do registrador enviados');
    } else {
      proxy.$modal.msgError(response.msg || 'Falha ao enviar');
    }
  } catch (error) {
    console.error('Falha ao enviar os parâmetros do registrador de bordo:', error);
    proxy.$modal.msgError('Falha ao enviar os parâmetros do registrador de bordo');
  } finally {
    jt1078ParamsLoading.value = false;
  }
};

// JT1078 solicitação dos dados do motorista
const handleReportDriverInfo = async () => {
  if (!jt1078CurrentDevice.mobileNo) {
    proxy.$modal.msgError('O telefone do dispositivo é obrigatório');
    return;
  }

  try {
    jt1078ParamsLoading.value = true;
    const response = await reportDriverInfo({
      clientId: jt1078CurrentDevice.mobileNo
    });

    if (response.code === 200) {
      jt1078DriverInfoResult.value = response.data;
      proxy.$modal.msgSuccess('Solicitação dos dados do motorista enviada');
    } else {
      proxy.$modal.msgError(response.msg || 'Falha na solicitação');
    }
  } catch (error) {
    console.error('Falha ao solicitar os dados do motorista:', error);
    proxy.$modal.msgError('Falha ao solicitar os dados do motorista');
  } finally {
    jt1078ParamsLoading.value = false;
  }
};

// JT1078 Consultar propriedades de áudio e vídeo
const handleQueryTerminalAVProperties = async () => {
  if (!jt1078CurrentDevice.mobileNo) {
    proxy.$modal.msgError('O telefone do dispositivo é obrigatório');
    return;
  }

  try {
    jt1078ParamsLoading.value = true;
    const response = await queryTerminalAVProperties({
      clientId: jt1078CurrentDevice.mobileNo
    });

    if (response.code === 200) {
      jt1078TerminalAVPropertiesResult.value = response.data;
      proxy.$modal.msgSuccess('Propriedades de áudio e vídeo consultadas');
    } else {
      proxy.$modal.msgError(response.msg || 'Falha na consulta');
    }
  } catch (error) {
    console.error('Falha ao consultar as propriedades de áudio e vídeo do terminal:', error);
    proxy.$modal.msgError('Falha ao consultar as propriedades de áudio e vídeo do terminal');
  } finally {
    jt1078ParamsLoading.value = false;
  }
};

// JT1078 Comando de foto imediata
const handleCameraShoot = async () => {
  if (!jt1078CurrentDevice.mobileNo) {
    proxy.$modal.msgError('O telefone do dispositivo é obrigatório');
    return;
  }

  try {
    jt1078ParamsLoading.value = true;
    const response = await cameraShoot({
      clientId: jt1078CurrentDevice.mobileNo,
      ...jt1078CameraShootForm
    });

    if (response.code === 200) {
      proxy.$modal.msgSuccess('Comando de foto imediata enviado');
    } else {
      proxy.$modal.msgError(response.msg || 'Falha ao enviar');
    }
  } catch (error) {
    console.error('Falha ao enviar o comando de foto imediata:', error);
    proxy.$modal.msgError('Falha ao enviar o comando de foto imediata');
  } finally {
    jt1078ParamsLoading.value = false;
  }
};

// JT1078 Busca de mídias armazenadas
const handleSearchMultimedia = async () => {
  if (!jt1078CurrentDevice.mobileNo) {
    proxy.$modal.msgError('O telefone do dispositivo é obrigatório');
    return;
  }

  try {
    jt1078ParamsLoading.value = true;
    const response = await searchMultimedia({
      clientId: jt1078CurrentDevice.mobileNo,
      ...jt1078SearchMultimediaForm
    });

    if (response.code === 200) {
      jt1078SearchMultimediaResult.value = response.data;
      proxy.$modal.msgSuccess('Mídias armazenadas encontradas');
    } else {
      proxy.$modal.msgError(response.msg || 'Falha na busca');
    }
  } catch (error) {
    console.error('Falha ao pesquisar as mídias armazenadas:', error);
    proxy.$modal.msgError('Falha ao pesquisar as mídias armazenadas');
  } finally {
    jt1078ParamsLoading.value = false;
  }
};

// JT1078 Upload de mídias armazenadas
const handleUploadMultimedia = async () => {
  if (!jt1078CurrentDevice.mobileNo) {
    proxy.$modal.msgError('O telefone do dispositivo é obrigatório');
    return;
  }

  try {
    jt1078ParamsLoading.value = true;
    const response = await uploadMultimedia({
      clientId: jt1078CurrentDevice.mobileNo,
      ...jt1078UploadMultimediaForm
    });

    if (response.code === 200) {
      proxy.$modal.msgSuccess('Comando de upload de mídias enviado');
    } else {
      proxy.$modal.msgError(response.msg || 'Falha ao enviar');
    }
  } catch (error) {
    console.error('Falha ao enviar as mídias armazenadas:', error);
    proxy.$modal.msgError('Falha ao enviar as mídias armazenadas');
  } finally {
    jt1078ParamsLoading.value = false;
  }
};

// JT1078 Comando de início de gravação de áudio
const handleStartRecording = async () => {
  if (!jt1078CurrentDevice.mobileNo) {
    proxy.$modal.msgError('O telefone do dispositivo é obrigatório');
    return;
  }

  try {
    jt1078ParamsLoading.value = true;
    const response = await startRecording({
      clientId: jt1078CurrentDevice.mobileNo,
      ...jt1078StartRecordingForm
    });

    if (response.code === 200) {
      proxy.$modal.msgSuccess('Comando de gravação de áudio enviado');
    } else {
      proxy.$modal.msgError(response.msg || 'Falha ao enviar');
    }
  } catch (error) {
    console.error('Falha ao enviar o comando de gravação de áudio:', error);
    proxy.$modal.msgError('Falha ao enviar o comando de gravação de áudio');
  } finally {
    jt1078ParamsLoading.value = false;
  }
};

// JT1078 Comando de busca e upload de uma mídia
const handleSearchUploadMultimedia = async () => {
  if (!jt1078CurrentDevice.mobileNo) {
    proxy.$modal.msgError('O telefone do dispositivo é obrigatório');
    return;
  }

  try {
    jt1078ParamsLoading.value = true;
    const response = await searchUploadMultimedia({
      clientId: jt1078CurrentDevice.mobileNo,
      ...jt1078SearchUploadMultimediaForm
    });

    if (response.code === 200) {
      proxy.$modal.msgSuccess('Comando de busca e upload de mídia enviado');
    } else {
      proxy.$modal.msgError(response.msg || 'Falha ao enviar');
    }
  } catch (error) {
    console.error('Falha ao enviar o comando de busca e upload de uma mídia:', error);
    proxy.$modal.msgError('Falha ao enviar o comando de busca e upload de uma mídia');
  } finally {
    jt1078ParamsLoading.value = false;
  }
};

// JT1078 Enviar pacote de atualização
const handleTerminalUpgrade = async () => {
  if (!jt1078CurrentDevice.mobileNo) {
    proxy.$modal.msgError('O telefone do dispositivo é obrigatório');
    return;
  }

  try {
    jt1078ParamsLoading.value = true;
    const response = await terminalUpgrade({
      clientId: jt1078CurrentDevice.mobileNo,
      ...jt1078TerminalUpgradeForm
    });

    if (response.code === 200) {
      proxy.$modal.msgSuccess('Pacote de atualização enviado');
    } else {
      proxy.$modal.msgError(response.msg || 'Falha ao enviar o comando');
    }
  } catch (error) {
    console.error('Falha ao enviar o pacote de atualização do terminal:', error);
    proxy.$modal.msgError('Falha ao enviar o pacote de atualização do terminal');
  } finally {
    jt1078ParamsLoading.value = false;
  }
};

// Configurações JT1078 Parâmetros do terminal
const handleSetJt1078Params = async () => {
  if (!jt1078CurrentDevice.mobileNo) {
    proxy.$modal.msgError('O telefone do dispositivo é obrigatório');
    return;
  }

  if (!hasModifiedParams.value) {
    proxy.$modal.msgWarning('Nenhum parâmetro foi alterado');
    return;
  }

  try {
    jt1078ParamsLoading.value = true;
    const requestData: any = {
        clientId: jt1078CurrentDevice.mobileNo,
        parametersLong: {} as Record<number, number>,
        parametersStr: {} as Record<number, string>
      };

    // percorre os Editar Parâmetro ， apenas envia Editar passou
    jt1078EditableParams.value.forEach(param => {
      const key = Number(param.key);
      let value = param.editableValue;
      
      // verifica define se é novo Adicionar ou é Editar passou
      const isModified = param.isNew || String(param.originalValue) !== String(value);
      if (!isModified) {
        return; // ignora os não Editar Parâmetro
      }
      
      // tenta interpretar JSON texto, mas somente quando originalValue interpreta apenas quando é um objeto
      let isObject = false;
      if (typeof value === 'string' && param.originalValue && typeof param.originalValue === 'object') {
        try {
          value = JSON.parse(value);
          isObject = true;
        } catch (e) {
          // não é JSON， mantém como está
        }
      }
      
      // parâmetros do tipo objeto são ignorados e não enviados (são objetos complexos e exigem tratamento próprio)
      if (isObject || (value && typeof value === 'object')) {
        console.warn('Parâmetros do tipo objeto foram ignorados:', key, value);
        return;
      }
      
      // tenta converter o valor em número; se conseguir, usa parametersLong, caso contrário usa parametersStr
      const numValue = Number(value);
      if (!isNaN(numValue) && value !== '' && value !== null && value !== undefined) {
        // é possível converter em número, usa parametersLong envia
        // garante que enviamos um número e não um texto
        requestData.parametersLong[key] = numValue;
      } else {
        // não é possível converter em número, usa parametersStr envia
        requestData.parametersStr[key] = String(value);
      }
    });

    // se não houver parâmetros, retorna direto
    const hasLongParams = Object.keys(requestData.parametersLong).length > 0;
    const hasStrParams = Object.keys(requestData.parametersStr).length > 0;
    
    if (!hasLongParams && !hasStrParams) {
      proxy.$modal.msgWarning('Nenhum parâmetro para salvar (tipo objeto não é editável)');
      return;
    }

    // limpa trata dados ， garante mantém não há parameters campos: mantém apenas os necessários
    const cleanRequestData: any = {
      clientId: requestData.clientId
    };
    
    if (hasLongParams) {
      cleanRequestData.parametersLong = requestData.parametersLong;
    }
    if (hasStrParams) {
      cleanRequestData.parametersStr = requestData.parametersStr;
    }

    console.log('Requisição de salvamento enviada:', cleanRequestData);
    
    const response = await setTerminalParams(cleanRequestData);

    if (response.code === 200) {
      proxy.$modal.msgSuccess('Parâmetros do terminal salvos');
      // após salvar, consulta novamente
      await handleQueryJt1078Params();
    } else {
      proxy.$modal.msgError(response.msg || 'Falha ao salvar a configuração');
    }
  } catch (error) {
    console.error('Falha ao definir os parâmetros do terminal:', error);
    proxy.$modal.msgError('Falha ao definir os parâmetros do terminal');
  } finally {
    jt1078ParamsLoading.value = false;
  }
};

// consulta um parâmetro específico do terminal
const handleQuerySpecificTerminalParams = async () => {
  if (!jt1078CurrentDevice.mobileNo) {
    proxy.$modal.msgError('O telefone do dispositivo é obrigatório');
    return;
  }

  if (!jt1078QuerySpecificForm.ids.trim()) {
    proxy.$modal.msgWarning('Digite o ID do parâmetro Lista');
    return;
  }

  try {
    jt1078ParamsLoading.value = true;

    // interpreta ID do parâmetro Lista
    const idArray = jt1078QuerySpecificForm.ids
      .split(',')
      .map(id => parseInt(id.trim()))
      .filter(id => !isNaN(id));

    if (idArray.length === 0) {
      proxy.$modal.msgWarning('ID do parâmetro Formato inválido');
      return;
    }

    const response = await querySpecificTerminalParams({
      clientId: jt1078CurrentDevice.mobileNo,
      id: idArray
    });

    if (response.code === 200 && response.data) {
      // Limpar antigo resultado
      Object.keys(jt1078QuerySpecificResult).forEach(key => {
        delete jt1078QuerySpecificResult[key];
      });
      // Copiar novo resultado
      if (response.data.parameters) {
        Object.assign(jt1078QuerySpecificResult, response.data.parameters);
      }
      // inicializa pode Editar Parâmetro
      jt1078QuerySpecificEditableParams.value = [];
      for (const [key, value] of Object.entries(jt1078QuerySpecificResult)) {
        let displayValue = value;
        let editableValue = value;
        if (value && typeof value === 'object') {
          displayValue = JSON.stringify(value, null, 2);
          editableValue = JSON.stringify(value, null, 2);
        }
        jt1078QuerySpecificEditableParams.value.push({
          key,
          value: displayValue,
          editableValue,
          originalValue: value,
          isNew: false
        });
      }
      proxy.$modal.msgSuccess('Parâmetro consultado');
    } else {
      proxy.$modal.msgError(response.msg || 'Falha na consulta');
    }
  } catch (error) {
    console.error('Falha ao consultar o parâmetro do terminal:', error);
    proxy.$modal.msgError('Falha ao consultar o parâmetro do terminal');
  } finally {
    jt1078ParamsLoading.value = false;
  }
};

// Controle do terminal
const handleTerminalControl = async () => {
  if (!jt1078CurrentDevice.mobileNo) {
    proxy.$modal.msgError('O telefone do dispositivo é obrigatório');
    return;
  }

  try {
    jt1078ParamsLoading.value = true;

    const requestData: any = {
      clientId: jt1078CurrentDevice.mobileNo,
      command: jt1078ControlForm.command
    };

    if (jt1078ControlForm.parameter.trim()) {
      requestData.parameter = jt1078ControlForm.parameter.trim();
    }

    const response = await terminalControl(requestData);

    if (response.code === 200) {
      jt1078ControlResult.value = {
        success: true,
        message: 'Comando enviado ao terminal'
      };
      proxy.$modal.msgSuccess('Comando enviado ao terminal');
    } else {
      jt1078ControlResult.value = {
        success: false,
        message: response.msg || 'Falha na execução'
      };
      proxy.$modal.msgError(response.msg || 'Falha na execução');
    }
  } catch (error) {
    console.error('Falha no controle do terminal:', error);
    jt1078ControlResult.value = {
      success: false,
      message: 'Falha ao executar o comando no terminal'
    };
    proxy.$modal.msgError('Falha ao executar o comando no terminal');
  } finally {
    jt1078ParamsLoading.value = false;
  }
};

// Salvar Consultar parâmetro específico Editar
const handleSetQuerySpecificParams = async () => {
  if (!jt1078CurrentDevice.mobileNo) {
    proxy.$modal.msgError('O telefone do dispositivo é obrigatório');
    return;
  }

  if (!hasQuerySpecificModifiedParams.value) {
    proxy.$modal.msgWarning('Nenhum parâmetro foi alterado');
    return;
  }

  try {
    jt1078ParamsLoading.value = true;
    const requestData: any = {
        clientId: jt1078CurrentDevice.mobileNo,
        parametersLong: {} as Record<number, number>,
        parametersStr: {} as Record<number, string>
      };

    // percorre os Editar Parâmetro ， apenas envia Editar passou
    jt1078QuerySpecificEditableParams.value.forEach(param => {
      const key = Number(param.key);
      let value = param.editableValue;
      
      // verifica define se é Editar passou
      const isModified = String(param.originalValue) !== String(value);
      if (!isModified) {
        return; // ignora os não Editar Parâmetro
      }
      
      // tenta interpretar JSON texto, mas somente quando originalValue interpreta apenas quando é um objeto
      let isObject = false;
      if (typeof value === 'string' && param.originalValue && typeof param.originalValue === 'object') {
        try {
          value = JSON.parse(value);
          isObject = true;
        } catch (e) {
          // não é JSON， mantém como está
        }
      }
      
      // parâmetros do tipo objeto são ignorados e não enviados (são objetos complexos e exigem tratamento próprio)
      if (isObject || (value && typeof value === 'object')) {
        console.warn('Parâmetros do tipo objeto foram ignorados:', key, value);
        return;
      }
      
      // tenta converter o valor em número; se conseguir, usa parametersLong, caso contrário usa parametersStr
      const numValue = Number(value);
      if (!isNaN(numValue) && value !== '' && value !== null && value !== undefined) {
        // é possível converter em número, usa parametersLong envia
        // garante que enviamos um número e não um texto
        requestData.parametersLong[key] = numValue;
      } else {
        // não é possível converter em número, usa parametersStr envia
        requestData.parametersStr[key] = String(value);
      }
    });

    // se não houver parâmetros, retorna direto
    const hasLongParams = Object.keys(requestData.parametersLong).length > 0;
    const hasStrParams = Object.keys(requestData.parametersStr).length > 0;
    
    if (!hasLongParams && !hasStrParams) {
      proxy.$modal.msgWarning('Nenhum parâmetro para salvar (tipo objeto não é editável)');
      return;
    }

    // limpa trata dados ， garante mantém não há parameters campos: mantém apenas os necessários
    const cleanRequestData: any = {
      clientId: requestData.clientId
    };
    
    if (hasLongParams) {
      cleanRequestData.parametersLong = requestData.parametersLong;
    }
    if (hasStrParams) {
      cleanRequestData.parametersStr = requestData.parametersStr;
    }

    console.log('Requisição de consulta de parâmetro enviada:', cleanRequestData);
    
    const response = await setTerminalParams(cleanRequestData);

    if (response.code === 200) {
      proxy.$modal.msgSuccess('Parâmetros do terminal salvos');
      // após salvar, consulta novamente
      await handleQuerySpecificTerminalParams();
    } else {
      proxy.$modal.msgError(response.msg || 'Falha ao salvar a configuração');
    }
  } catch (error) {
    console.error('Falha ao definir os parâmetros do terminal:', error);
    proxy.$modal.msgError('Falha ao definir os parâmetros do terminal');
  } finally {
    jt1078ParamsLoading.value = false;
  }
};

// atualiza o status e os canais do dispositivo (GB28181）
const handleRefreshDevice = async (row: QsDevice) => {
  if (!row.gbDeviceId) {
    proxy.$modal.msgError('O dispositivo não tem ID GB28181 configurado');
    return;
  }

  try {
    // Configurações Atualizar Status
    row.refreshing = true;
    refreshProgress.value = 0;
    refreshProgressDialogVisible.value = true;

    // modo simulado barra de progresso salta movimento
    const progressInterval = setInterval(() => {
      if (refreshProgress.value < 90) {
        refreshProgress.value += Math.floor(Math.random() * 10) + 1;
      }
    }, 300);

    // Chamar Atualizar endpoint
    const response = await refreshDevice(row.gbDeviceId);

    // Limpar barra de progresso Programado player
    clearInterval(progressInterval);

    if (response.code === 200) {
      // Configurações para 100%
      refreshProgress.value = 100;

      // Latência Fechar diálogo ， deixa Usuário vê e 100%
      setTimeout(() => {
        refreshProgressDialogVisible.value = false;
        proxy.$modal.msgSuccess('Atualizado com sucesso');
        // novamente novo Obter Dispositivo GB28181 Lista ， Atualizar Canal Informações
        getAllDevices().then((res) => {
          gb28181DeviceList.value = res.data;
        });
        // Atualizar Lista de dispositivos
        getList();
      }, 2000);
    } else {
      refreshProgressDialogVisible.value = false;
      proxy.$modal.msgError(response.msg || 'Falha ao atualizar');
    }
  } catch (error) {
    console.error('Falha ao atualizar:', error);
    refreshProgressDialogVisible.value = false;
    proxy.$modal.msgError('Falha ao atualizar');
  } finally {
    row.refreshing = false;
  }
}

// calcula Propriedade ： verifica define se deve O Exibir Snapshot Botão
const shouldShowCaptureBtn = computed(() => {
  const supportedTypes = ['1', '2', '3', '4', '5', '6', '13', '14']; // 1=RTSP, 2=RTMP, 3=FLV, 4=HLS, 5=ONVIF, 6=Arquivo de vídeo, 13=PUSH, 14=JT1078
  const deviceType = deviceRow.value?.type;
  return supportedTypes.includes(deviceType) && streamInfo.value?.app && streamInfo.value?.stream;
});

// Obter Dispositivo Lista de snapshots
function getDeviceSnapshotList() {
  deviceSnapshotLoading.value = true;
  listSnapshot({
    ...deviceSnapshotQuery,
    deviceId: deviceRow.value?.id
  }).then(response => {
    deviceSnapshotList.value = response.rows;
    deviceSnapshotTotal.value = response.total;
    deviceSnapshotLoading.value = false;
  }).catch(() => {
    deviceSnapshotLoading.value = false;
  });
}

// Excluir único Snapshots
function handleDeleteDeviceSnapshot(row: QsDeviceSnapshot) {
  proxy.$modal.confirm('Confirma a exclusão deste snapshot?').then(() => {
    return delSnapshot(row.id!);
  }).then(() => {
    getDeviceSnapshotList();
    proxy.$modal.msgSuccess("Excluído com sucesso");
  }).catch(() => {});
}

// Baixar Snapshot
// Baixar Snapshot
async function handleDownloadDeviceSnapshot(row: QsDeviceSnapshot) {
  if (row.fileUrl) {
    try {
      // usa fetch Obter blob， garante o download em vez da visualização
      const response = await fetch(row.fileUrl);
      if (!response.ok) {
        throw new Error('Falha ao baixar');
      }
      const blob = await response.blob();
      const url = window.URL.createObjectURL(blob);
      const link = document.createElement('a');
      link.href = url;
      // de URL extrai Nome do arquivo como Padrão Baixar nome
      const urlFileName = row.fileUrl.split('/').pop();
      link.download = row.fileName || urlFileName || 'snapshot.jpg';
      document.body.appendChild(link);
      link.click();
      document.body.removeChild(link);
      window.URL.revokeObjectURL(url);
    } catch (error) {
      console.error('Falha ao baixar:', error);
      ElMessage.error('Falha ao baixar. Tente novamente.');
    }
  }
}

// simples único Tamanho Formatar
function formatDeviceSnapshotFileSize(bytes: number | undefined): string {
  if (bytes === undefined) return '-';
  if (bytes === 0) return '0 B';
  const k = 1024;
  const sizes = ['B', 'KB', 'MB', 'GB'];
  const i = Math.floor(Math.log(bytes) / Math.log(k));
  return Math.round((bytes / Math.pow(k, i)) * 100) / 100 + ' ' + sizes[i];
}

// de Stream Snapshot
const handleCaptureFromStream = async () => {
  try {
    await proxy.$modal.confirm(`Confirma o snapshot do dispositivo "${deviceRow.value?.deviceName}"?`);
    
    captureLoading.value = true;
    let response;
    const deviceType = deviceRow.value?.type;
    const deviceId = deviceRow.value?.id!;
    const channelId = deviceRow.value?.channel || 0;
    
    // chama APIs diferentes conforme o tipo de dispositivo
    if (deviceType === '5') {
      // ONVIF Dispositivo
      response = await captureOnvifAndSave(deviceId, channelId, 'manual');
    } else if (deviceType === '7') {
      // dispositivo Hikvision
      response = await captureHaikangAndSave(deviceId, channelId, 'manual');
    } else if (deviceType === '8') {
      // Dispositivo Hikvision ISUP
      response = await captureHaiKangIsupAndSave(deviceId, channelId, 'manual');
    } else if (deviceType === '9') {
      // dispositivo Dahua
      response = await captureDaHuaAndSave(deviceId, channelId, 'manual');
    } else {
      // Outros Dispositivo （RTSP/RTMP/FLV/HLS etc.)
      if (!streamInfo.value?.app || !streamInfo.value?.stream) {
        proxy.$modal.msgError('Informações do stream incompletas: não é possível capturar');
        return;
      }
      response = await captureFromStream({
        deviceId: deviceId,
        app: streamInfo.value.app,
        stream: streamInfo.value.stream,
        snapshotType: 'manual'
      });
    }
    
    if (response.code === 200) {
      proxy.$modal.msgSuccess('Snapshot capturado e salvo');
      // Atualizar Lista de snapshots
      getDeviceSnapshotList();
    } else {
      proxy.$modal.msgError(response.msg || 'Falha ao capturar imagem');
    }
  } catch (error) {
    if (error !== 'cancel') {
      console.error('Falha ao capturar imagem:', error);
      proxy.$modal.msgError('Falha ao capturar imagem');
    }
  } finally {
    captureLoading.value = false;
  }
};

// Dispositivo Snapshot
const handleCapture = async (row: QsDevice) => {
  try {
    await proxy.$modal.confirm(`Confirma o snapshot do dispositivo "${row.deviceName}"?`);
    
    const channelId = row.channel || 0;
    let response;
    
    // chama APIs diferentes conforme o tipo de dispositivo
    if (row.type === '5') {
      // ONVIF Dispositivo
      response = await captureOnvifAndSave(row.id!, channelId, 'manual');
    } else if (row.type === '7') {
      // dispositivo Hikvision
      response = await captureHaikangAndSave(row.id!, channelId, 'manual');
    } else if (row.type === '8') {
      // Dispositivo Hikvision ISUP
      response = await captureHaiKangIsupAndSave(row.id!, channelId, 'manual');
    } else if (row.type === '9') {
      // dispositivo Dahua
      response = await captureDaHuaAndSave(row.id!, channelId, 'manual');
    } else {
      proxy.$modal.msgError('Tipo de dispositivo não suportado');
      return;
    }
    
    if (response.code === 200) {
      proxy.$modal.msgSuccess('Snapshot capturado e salvo');
    } else {
      proxy.$modal.msgError(response.msg || 'Falha ao capturar imagem');
    }
  } catch (error) {
    if (error !== 'cancel') {
      console.error('Falha ao capturar imagem:', error);
      proxy.$modal.msgError('Falha ao capturar imagem');
    }
  }
}

// Reiniciar Dispositivo （ Sim Hikvision/Dahua/Hikvision ISUP/GB28181/JT1078/ONVIF）
const handleReboot = async (row: QsDevice) => {
  try {
    await proxy.$modal.confirm(`Confirma reiniciar o dispositivo"${row.deviceName}"？`);
    
    let response;
    // chama APIs diferentes conforme o tipo de dispositivo
    if (row.type === '5') {
      // ONVIF Dispositivo
      response = await restartOnvifDevice(row.id!);
    } else if (row.type === '7') {
      // dispositivo Hikvision
      response = await rebootHaiKangDevice(row.id!);
    } else if (row.type === '8') {
      // Dispositivo Hikvision ISUP
      response = await rebootHaiKangIsupDevice(row.id!);
    } else if (row.type === '9') {
      // dispositivo Dahua
      response = await rebootDaHuaDevice(row.id!);
    } else if (row.type === '12') {
      // GB28181 Dispositivo
      if (!row.gbDeviceId) {
        proxy.$modal.msgError('O dispositivo não tem ID GB28181 configurado');
        return;
      }
      response = await rebootGb28181Device(row.gbDeviceId);
    } else if (row.type === '14') {
      // JT1078 Dispositivo - Controle do terminal Código do comando 4 Sim Reiniciar terminal （ Reiniciar ）
      if (!row.jtMobileNo) {
        proxy.$modal.msgError('O dispositivo não tem JT1078 Telefone');
        return;
      }
      response = await terminalControl({
        clientId: row.jtMobileNo,
        command: 4, // 4 indica Reiniciar terminal （ Reiniciar ）
        parameter: ''
      });
    } else {
      proxy.$modal.msgError('Tipo de dispositivo não suportado');
      return;
    }
    
    if (response.code === 200) {
      proxy.$modal.msgSuccess('Comando enviado. O dispositivo está reiniciando....');
    } else {
      proxy.$modal.msgError(response.msg || 'Falha ao reiniciar');
    }
  } catch (error) {
    if (error !== 'cancel') {
      console.error('Falha ao reiniciar o dispositivo:', error);
      proxy.$modal.msgError('Falha ao reiniciar o dispositivo');
    }
  }
}

// diálogo de controle de gravação
const recordDialogVisible = ref(false);
const recordDialogForm = ref({
  device: null as QsDevice | null,
  channelId: '',
  recordCmd: '1',
  streamNumber: 0
});
const gbChannelsList = ref<Gb28181Channel[]>([]);

// GB28181 diálogo de informações do dispositivo
const gb28181DeviceInfoDialogVisible = ref(false);
const gb28181DeviceInfoTabActive = ref('deviceInfo');
const gb28181DeviceInfoLoading = ref(false);
const gb28181DeviceInfo = ref({
  deviceId: '',
  cmdType: '',
  sn: '',
  deviceName: '',
  result: '',
  manufacturer: '',
  model: '',
  firmware: '',
  channel: null as number | null,
  extraInfo: [] as string[]
});
const gb28181DeviceStatus = ref({
  deviceId: '',
  cmdType: '',
  sn: '',
  result: '',
  online: '',
  status: '',
  reason: '',
  encode: '',
  record: '',
  deviceTime: '',
  alarmStatus: [] as Array<{ deviceId: string; dutyStatus: string }>,
  extraInfo: [] as string[]
});


// Buscar Informações do dispositivo dados
const queryDeviceInfoData = async () => {
  if (!currentDeviceRow.value?.gbDeviceId) {
    proxy.$modal.msgError('O dispositivo não tem ID GB28181 configurado');
    return;
  }
  gb28181DeviceInfoLoading.value = true;
  try {
    const response = await queryDeviceInfo(currentDeviceRow.value.gbDeviceId);
    if (response.code === 200 && response.data) {
      gb28181DeviceInfo.value = {
        deviceId: response.data.deviceId || '',
        cmdType: response.data.cmdType || '',
        sn: response.data.sn || '',
        deviceName: response.data.deviceName || '',
        result: response.data.result || '',
        manufacturer: response.data.manufacturer || '',
        model: response.data.model || '',
        firmware: response.data.firmware || '',
        channel: response.data.channel || null,
        extraInfo: response.data.extraInfo || []
      };
    } else {
      proxy.$modal.msgError(response.msg || 'Falha ao consultar as informações do dispositivo');
    }
  } catch (error) {
    console.error('Falha ao consultar as informações do dispositivo:', error);
    proxy.$modal.msgError('Falha ao consultar as informações do dispositivo');
  } finally {
    gb28181DeviceInfoLoading.value = false;
  }
};

// Buscar Status do dispositivo dados
const queryDeviceStatusData = async () => {
  if (!currentDeviceRow.value?.gbDeviceId) {
    proxy.$modal.msgError('O dispositivo não tem ID GB28181 configurado');
    return;
  }
  gb28181DeviceInfoLoading.value = true;
  try {
    const response = await queryDeviceStatus(currentDeviceRow.value.gbDeviceId);
    if (response.code === 200 && response.data) {
      gb28181DeviceStatus.value = {
        deviceId: response.data.deviceId || '',
        cmdType: response.data.cmdType || '',
        sn: response.data.sn || '',
        result: response.data.result || '',
        online: response.data.online || '',
        status: response.data.status || '',
        reason: response.data.reason || '',
        encode: response.data.encode || '',
        record: response.data.record || '',
        deviceTime: response.data.deviceTime || '',
        alarmStatus: response.data.alarmStatus || [],
        extraInfo: response.data.extraInfo || []
      };
    } else {
      proxy.$modal.msgError(response.msg || 'Falha ao consultar o status do dispositivo');
    }
  } catch (error) {
    console.error('Falha ao consultar o status do dispositivo:', error);
    proxy.$modal.msgError('Falha ao consultar o status do dispositivo');
  } finally {
    gb28181DeviceInfoLoading.value = false;
  }
};

// tratamento da troca de aba
const handleTabChange = (tabName: string) => {
  if (tabName === 'deviceInfo') {
    queryDeviceInfoData();
  } else if (tabName === 'deviceStatus') {
    queryDeviceStatusData();
  } else if (tabName === 'sdCard') {
    handleQueryGb28181SdCardStatus();
  }
};

// Atualizar Atual aba
const handleRefreshCurrentTab = () => {
  if (gb28181DeviceInfoTabActive.value === 'deviceInfo') {
    queryDeviceInfoData();
  } else if (gb28181DeviceInfoTabActive.value === 'deviceStatus') {
    queryDeviceStatusData();
  } else if (gb28181DeviceInfoTabActive.value === 'sdCard') {
    handleQueryGb28181SdCardStatus();
  }
};

// ONVIF tratamento da troca de aba
const handleOnvifTabChange = (tabName: string) => {
  if (tabName === 'deviceInfo') {
    handleRefreshOnvifDeviceInfo();
  } else if (tabName === 'storageConfigurations') {
    handleGetOnvifStorageConfigurations();
  } else if (tabName === 'storageCapabilities') {
    handleGetOnvifStorageCapabilities();
  } else if (tabName === 'storageState') {
    handleGetOnvifStorageState();
  } else if (tabName === 'networkInterfaces') {
    handleGetOnvifNetworkInterfaces();
  } else if (tabName === 'networkProtocols') {
    handleGetOnvifNetworkProtocols();
  } else if (tabName === 'videoSourceConfigs') {
    handleGetOnvifVideoSourceConfigs();
  } else if (tabName === 'videoEncoderConfigs') {
    handleGetOnvifVideoEncoderConfigs();
  } else if (tabName === 'audioSourceConfigs') {
    handleGetOnvifAudioSourceConfigs();
  } else if (tabName === 'audioEncoderConfigs') {
    handleGetOnvifAudioEncoderConfigs();
  } else if (tabName === 'videoOutputConfigs') {
    handleGetOnvifVideoOutputConfigs();
  }
};

// tratamento da troca de aba de informações do dispositivo
const handleDeviceInfoTabChange = (tabName: string) => {
  if (tabName === 'deviceInfo') {
    handleRefreshDeviceInfo();
  } else if (tabName === 'systemParam') {
    handleGetSystemParam();
  } else if (tabName === 'videoParam') {
    handleGetVideoParam();
  } else if (tabName === 'deviceVideoParam') {
    handleGetDeviceVideoParam();
  } else if (tabName === 'storageInfo') {
    handleGetStorageInfo();
  } else if (tabName === 'systemResourceInfo') {
    handleGetSystemResourceInfo();
  } else if (tabName === 'sdCardInfo') {
    handleGetSDCardInfo();
  } else if (tabName === 'bitrateInfo') {
    handleGetBitrateInfo();
  } else if (tabName === 'networkStatusInfo') {
    handleGetNetworkStatusInfo();
  } else if (tabName === 'softwareVersionInfo') {
    handleGetSoftwareVersionInfo();
  } else if (tabName === 'recordStateInfo') {
    handleGetRecordStateInfo();
  } else if (tabName === 'powerStateInfo') {
    handleGetPowerStateInfo();
  } else if (tabName === 'alarmArmInfo') {
    handleGetAlarmArmInfo();
  } else if (tabName === 'cameraInfo') {
    handleGetCameraInfo();
  } else if (tabName === 'rtspUrlInfo') {
    handleGetRtspUrlInfo();
  }
};

// Informações do dispositivo Hikvision tratamento da troca de aba
const handleHaikangDeviceInfoTabChange = (tabName: string) => {
  if (tabName === 'deviceInfo') {
    handleRefreshHaikangDeviceInfo();
  } else if (tabName === 'storageInfo') {
    handleGetHaikangStorageInfo();
  } else if (tabName === 'sdCardInfo') {
    handleGetHaikangSdCardInfo();
  } else if (tabName === 'bitrateInfo') {
    handleGetHaikangBitrateInfo();
  } else if (tabName === 'networkStatusInfo') {
    handleGetHaikangNetworkStatusInfo();
  } else if (tabName === 'softwareVersionInfo') {
    handleGetHaikangSoftwareVersionInfo();
  } else if (tabName === 'recordStateInfo') {
    handleGetHaikangRecordStateInfo();
  } else if (tabName === 'powerStateInfo') {
    handleGetHaikangPowerStateInfo();
  } else if (tabName === 'alarmArmInfo') {
    handleGetHaikangAlarmArmInfo();
  } else if (tabName === 'cameraInfo') {
    handleGetHaikangCameraInfo();
  } else if (tabName === 'rtspUrlInfo') {
    handleGetHaikangRtspUrlInfo();
  }
};

// Informações do dispositivo Hikvision ISUP tratamento da troca de aba
const handleHaikangIsupDeviceInfoTabChange = (tabName: string) => {
  if (tabName === 'deviceInfo') {
    handleRefreshHaikangIsupDeviceInfo();
  } else if (tabName === 'storageInfo') {
    handleGetHaikangIsupStorageInfo();
  } else if (tabName === 'sdCardInfo') {
    handleGetHaikangIsupSdCardInfo();
  } else if (tabName === 'bitrateInfo') {
    handleGetHaikangIsupBitrateInfo();
  } else if (tabName === 'networkStatus') {
    handleGetHaikangIsupNetworkStatusInfo();
  } else if (tabName === 'softwareVersion') {
    handleGetHaikangIsupSoftwareVersionInfo();
  } else if (tabName === 'powerState') {
    handleGetHaikangIsupPowerStateInfo();
  } else if (tabName === 'cameraInfo') {
    handleGetHaikangIsupCameraInfo();
  } else if (tabName === 'deviceConfig') {
    handleGetHaikangIsupDeviceConfig();
  } else if (tabName === 'versionInfo') {
    handleGetHaikangIsupVersionInfo();
  } else if (tabName === 'systemStatus') {
    handleGetHaikangIsupSystemStatus();
  }
};

// JT1078 tratamento da troca de aba de informações do dispositivo
const handleJt1078TabChange = (tabName: string) => {
  if (tabName === 'params') {
    handleQueryJt1078Params();
  } else if (tabName === 'terminalAVProperties') {
    handleQueryTerminalAVProperties();
  }
  // registra sentido ：querySpecific e control aba não precisa de automático Buscar ， porque para ele nós precisa de Usuário ativo O valor
};

// abre diálogo de controle de gravação
const handleRecordControl = async (row: QsDevice) => {
  if (row.type !== '12') {
    proxy.$modal.msgError('Suportado apenas em GB28181 para controle de gravação');
    return;
  }
  if (!row.gbDeviceId) {
    proxy.$modal.msgError('O dispositivo não tem ID GB28181 configurado');
    return;
  }
  if (!row.gbChannelId) {
    proxy.$modal.msgError('O dispositivo não tem GB28181 ID do canal');
    return;
  }
  // direto usa Dispositivo já Salvar gbChannelId
  recordDialogForm.value = {
    device: row,
    channelId: row.gbChannelId,
    recordCmd: '1',
    streamNumber: 0
  };
  recordDialogVisible.value = true;
};

// Enviar Controle de gravação
const submitRecordControl = async () => {
  if (!recordDialogForm.value.device || !recordDialogForm.value.channelId) {
    proxy.$modal.msgError('Selecione o dispositivo e o canal');
    return;
  }
  try {
    const response = await recordCmd(
      recordDialogForm.value.device.gbDeviceId!,
      recordDialogForm.value.channelId,
      recordDialogForm.value.recordCmd,
      recordDialogForm.value.streamNumber
    );
    if (response.code === 200) {
      proxy.$modal.msgSuccess('Comando de gravação enviado');
      recordDialogVisible.value = false;
    } else {
      proxy.$modal.msgError(response.msg || 'Falha no controle de gravação');
    }
  } catch (error) {
    console.error('Falha no controle de gravação:', error);
    proxy.$modal.msgError('Falha no controle de gravação');
  }
};

// diálogo de informações do dispositivo Reiniciar Botão Tratar
const handleDeviceInfoReboot = async () => {
  if (!currentDeviceRow.value) {
    proxy.$modal.msgError('Informações do dispositivo não carregadas');
    return;
  }
  await handleReboot(currentDeviceRow.value);
}

// diálogo de informações do dispositivo Sincronizar hora Botão Tratar
const handleDeviceInfoTimeSync = () => {
  if (!currentDeviceRow.value) {
    proxy.$modal.msgError('Informações do dispositivo não carregadas');
    return;
  }
  openTimeSyncDialog(currentDeviceRow.value);
}

// Atual Baixar Dispositivo linha
let currentDownloadDevice: QsDevice | null = null;

// modal de informações do dispositivo Hikvision
const haikangDeviceInfoDialogVisible = ref(false);
const haikangDeviceInfoTabActive = ref('deviceInfo');
const haikangDeviceInfoLoading = ref(false);

// Informações do dispositivo Hikvision dados
const haikangDeviceInfo = reactive({
  success: false,
  deviceName: '',
  deviceType: '',
  serialNumber: '',
  ipAddress: '',
  channelNum: undefined as number | undefined,
  analogChanNum: undefined as number | undefined,
  ipChanNum: undefined as number | undefined,
  dvrType: undefined as number | undefined,
  devType: undefined as number | undefined,
  devClass: undefined as number | undefined,
  alarmInPortNum: undefined as number | undefined,
  alarmOutPortNum: undefined as number | undefined,
  diskNum: undefined as number | undefined
});

// Hikvision Armazenamento
const haikangStorageInfo = reactive({
  diskList: [],
  diskCount: 0,
  success: false
});

// Hikvision Cartão SD
const haikangSdCardInfo = reactive({
  success: false,
  sdCardCount: undefined as number | undefined,
  sdCardList: []
});

// Hikvision Informações do stream
const haikangBitrateInfo = reactive({
  success: false,
  streamList: []
});

// Hikvision Status da rede Informações
const haikangNetworkStatusInfo = reactive({
  success: false,
  clientList: [],
  clientCount: undefined as number | undefined,
  bitRate: undefined as number | undefined,
  allBitRate: undefined as number | undefined,
  ipLinkNum: undefined as number | undefined,
  exceedMaxLink: undefined as number | undefined
});

// Hikvision Versão do software
const haikangSoftwareVersionInfo = reactive({
  success: false,
  deviceStatic: undefined as number | undefined,
  deviceStaticDesc: '',
  localDisplay: undefined as number | undefined,
  localDisplayDesc: ''
});

// Hikvision Status da gravação Informações
const haikangRecordStateInfo = reactive({
  success: false,
  channelRecordList: []
});

// Hikvision informações de alimentação
const haikangPowerStateInfo = reactive({
  success: false,
  deviceStatic: undefined as number | undefined,
  deviceStaticDesc: '',
  devicePowerStatus: undefined as number | undefined,
  localDisplay: undefined as number | undefined
});

// Hikvision Armamento de alarme
const haikangAlarmArmInfo = reactive({
  success: false,
  alarmInList: [],
  alarmOutList: []
});

// Hikvision propriedades da câmera
const haikangCameraInfo = reactive({
  success: false,
  cameraList: []
});

// Hikvision RTSP Informações da URL
const haikangRtspUrlInfo = reactive({
    success: false,
    rtspUrl: ''
});

// Informações do dispositivo Hikvision ISUP Modal
const haikangIsupDeviceInfoDialogVisible = ref(false);
const haikangIsupDeviceInfoTabActive = ref('deviceInfo');
const haikangIsupDeviceInfoLoading = ref(false);

// Informações do dispositivo Hikvision ISUP dados
const haikangIsupDeviceInfo = reactive({
    success: false,
    deviceName: '',
    deviceType: '',
    serialNumber: '',
    ipAddress: '',
    channelNum: undefined as number | undefined,
    analogChanNum: undefined as number | undefined,
    ipChanNum: undefined as number | undefined,
    dvrType: undefined as number | undefined,
    devType: undefined as number | undefined,
    devClass: undefined as number | undefined,
    alarmInPortNum: undefined as number | undefined,
    alarmOutPortNum: undefined as number | undefined,
    diskNum: undefined as number | undefined
});

// Hikvision ISUP Armazenamento
const haikangIsupStorageInfo = reactive({
    diskList: [],
    diskCount: 0,
    success: false
});

// Hikvision ISUP Cartão SD
const haikangIsupSdCardInfo = reactive({
    success: false,
    sdCardCount: undefined as number | undefined,
    sdCardList: []
});

// Hikvision ISUP Informações do stream
const haikangIsupBitrateInfo = reactive({
    success: false,
    streamList: []
});

// Hikvision ISUP Status da rede Informações
const haikangIsupNetworkStatusInfo = reactive({
    success: false,
    clientList: [],
    clientCount: undefined as number | undefined,
    bitRate: undefined as number | undefined,
    allBitRate: undefined as number | undefined,
    ipLinkNum: undefined as number | undefined,
    exceedMaxLink: undefined as number | undefined
});

// Hikvision ISUP Versão do software
const haikangIsupSoftwareVersionInfo = reactive({
    success: false,
    deviceStatic: undefined as number | undefined,
    deviceStaticDesc: '',
    localDisplay: undefined as number | undefined,
    localDisplayDesc: ''
});

// Hikvision ISUP informações de alimentação
const haikangIsupPowerStateInfo = reactive({
    success: false,
    deviceStatic: undefined as number | undefined,
    deviceStaticDesc: '',
    devicePowerStatus: undefined as number | undefined,
    localDisplay: undefined as number | undefined
});

// Hikvision ISUP propriedades da câmera
const haikangIsupCameraInfo = reactive({
    success: false,
    cameraList: []
});

// Hikvision ISUP Status do sistema Informações
const haikangIsupSystemStatusInfo = reactive({
    success: false,
    currentDeviceTime: '',
    deviceUpTime: 0,
    cpuList: [] as Array<{ cpuUtilization: number }>,
    memoryList: [] as Array<{ memoryDescription: string, memoryUsage: number, memoryAvailable: number }>,
    netPortStatusList: [] as Array<{ id: number, netPortDescription: string, linkStatus: string }>
});

// Hikvision ISUP Atualização remota
const haikangIsupUpgradeDialogVisible = ref(false);
const haikangIsupUpgradeLoading = ref(false);
const haikangIsupUpgradeForm = reactive({
  deviceId: null as number | null,
  ftpServerIp: '',
  ftpServerPort: 21,
  ftpAccount: '',
  ftpPassword: '',
  fileName: '',
  channel: 0
});
const haikangIsupUpgradeResult = reactive({
  success: false,
  message: '',
  upgradeResult: '',
  beforeInfo: {} as any
});

// Dispositivo Hikvision ISUP configuração
const haikangIsupDeviceConfig = reactive({
  success: false,
  deviceName: '',
  deviceDescription: '',
  deviceLocation: '',
  systemContact: '',
  model: '',
  serialNumber: '',
  macAddress: '',
  firmwareVersion: '',
  hardwareVersion: '',
  manufacturer: '',
  deviceType: ''
});

// Hikvision ISUP Versões
const haikangIsupVersionInfo = reactive({
  success: false,
  softwareVersion: '',
  encodeVersion: '',
  panelVersion: '',
  hardwareVersion: ''
});



// Obter Baixar diálogo Título
const getDownloadDialogTitle = () => {
  if (!currentDownloadDevice) {
    return 'Download de gravação do dispositivo';
  }
  const deviceType = String(currentDownloadDevice.type);
  if (deviceType === '9') {
    return 'Download de gravação Dahua';
  } else if (deviceType === '7') {
    return 'Hikvision SDK Download de gravação do dispositivo';
  } else if (deviceType === '8') {
    return 'Dispositivo Hikvision ISUP Baixar gravação';
  }
  return 'Download de gravação do dispositivo';
};

// abre Baixar gravação diálogo
const openDownloadRecordDialog = (row: QsDevice) => {
  currentDownloadDevice = row;
  downloadRecordForm.deviceId = row.id;
  downloadRecordForm.deviceName = row.deviceName || '';
  downloadRecordForm.channelId = row.channel || 0;
  
  // Padrão Configurações Horário para passou remove 10 min e atual em
  const now = new Date();
  const tenMinutesAgo = new Date(now.getTime() - 10 * 60 * 1000);
  
  downloadRecordForm.startTime = formatDateTime(tenMinutesAgo);
  downloadRecordForm.endTime = formatDateTime(now);
  downloadRecordForm.recordFileType = 0;
  
  downloadResult.value = null;
  downloadRecordDialogVisible.value = true;
}

// Formatar Data e hora
const formatDateTime = (date: Date) => {
  const year = date.getFullYear();
  const month = String(date.getMonth() + 1).padStart(2, '0');
  const day = String(date.getDate()).padStart(2, '0');
  const hour = String(date.getHours()).padStart(2, '0');
  const minute = String(date.getMinutes()).padStart(2, '0');
  const second = String(date.getSeconds()).padStart(2, '0');
  return `${year}-${month}-${day} ${hour}:${minute}:${second}`;
}

// Tratar Baixar gravação
const handleDownloadRecord = async () => {
  if (!downloadRecordForm.deviceId) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  if (!downloadRecordForm.startTime) {
    proxy.$modal.msgError('Selecione o início');
    return;
  }
  if (!downloadRecordForm.endTime) {
    proxy.$modal.msgError('Selecione o fim');
    return;
  }
  
  // validação Horário diferença define se excede passou 10 min
  const start = new Date(downloadRecordForm.startTime);
  const end = new Date(downloadRecordForm.endTime);
  const diffMinutes = (end.getTime() - start.getTime()) / (1000 * 60);
  
  if (diffMinutes > 10) {
    proxy.$modal.msgWarning('O intervalo de download não pode passar de 10 min');
    return;
  }
  if (diffMinutes <= 0) {
    proxy.$modal.msgError('O fim deve ser posterior ao início');
    return;
  }
  
  if (!currentDownloadDevice) {
    proxy.$modal.msgError('Selecione um dispositivo primeiro');
    return;
  }
  
  downloadRecordLoading.value = true;
  downloadResult.value = null;
  
  // Exibir carrega Aviso
  const loading = ElLoading.service({
    lock: true,
    text: "Baixando a gravação, aguarde...",
    background: "rgba(0, 0, 0, 0.7)",
  });
  
  try {
    const deviceType = String(currentDownloadDevice.type);
    const isDaHuaDevice = deviceType === '9'; // 9=Dahua SDK
    const isHaikangDevice = deviceType === '7' || deviceType === '8'; // 7=Hikvision SDK,8=Hikvision ISUP
    
    let blob: any;
    let extension: string = '.dav';
    
    if (isDaHuaDevice) {
      const request: DaHuaRecordDownloadRequest = {
        id: downloadRecordForm.deviceId,
        channelId: downloadRecordForm.channelId,
        startTime: downloadRecordForm.startTime,
        endTime: downloadRecordForm.endTime,
        recordFileType: downloadRecordForm.recordFileType
      };
      
      blob = await downloadDaHuaRecordDirect(request);
      extension = '.dav';
    } else if (isHaikangDevice) {
      const request = {
        id: downloadRecordForm.deviceId,
        channelId: downloadRecordForm.channelId,
        startTime: downloadRecordForm.startTime,
        endTime: downloadRecordForm.endTime,
        recordFileType: downloadRecordForm.recordFileType
      };
      
      if (deviceType === '8') {
        // Dispositivo Hikvision ISUP
        blob = await downloadHaikangIsupRecordDirect(request);
      } else {
        // Hikvision SDK Dispositivo
        blob = await downloadHaikangRecordDirect(request);
      }
      extension = '.mp4';
    } else {
      proxy.$modal.msgError('O download de gravação só é suportado em dispositivos Dahua e Hikvision');
      return;
    }
    
    // se size > 0， direto quando opera Arquivo Baixar
    if (blob.size > 0) {
      const fileName = `device_${downloadRecordForm.deviceId}_channel_${downloadRecordForm.channelId}_${downloadRecordForm.startTime.replace(/[:\s]/g, '-')}${extension}`;
      saveAs(blob, fileName);
      proxy.$modal.msgSuccess('Gravação baixada');
    } else {
      // tenta interpretar Erro Informações
      const text = await blob.text();
      try {
        const errorData = JSON.parse(text);
        proxy.$modal.msgError(errorData.msg || errorData.data?.errorMessage || 'Falha ao baixar a gravação');
      } catch (e) {
        proxy.$modal.msgError('Falha ao baixar a gravação');
      }
    }
  } catch (error) {
    console.error('Falha ao baixar a gravação:', error);
    proxy.$modal.msgError('Falha ao baixar a gravação');
  } finally {
    downloadRecordLoading.value = false;
    // Fechar carrega Aviso
    loading.close();
  }
}

// abre diálogo de informações do dispositivo
const openDeviceInfoDialog = (row: QsDevice) => {
  currentDeviceId.value = row.id;
  currentDeviceRow.value = row;
  
  const isOnvifDevice = row.type === '5';
  const isHaikangSdkDevice = row.type === '7';
  const isHaikangIsupDevice = row.type === '8';
  const isDaHuaDevice = row.type === '9';
  const isGB28181Device = row.type === '12';
  const isJT1078Device = row.type === '14';
  
  if (isOnvifDevice) {
    onvifDeviceInfoTabActive.value = 'deviceInfo';
    onvifDeviceInfo.success = false;
    onvifDeviceInfo.manufacturer = '';
    onvifDeviceInfo.model = '';
    onvifDeviceInfo.firmwareVersion = '';
    onvifDeviceInfo.streamUris = [];
    onvifDeviceInfo.profileCount = 0;
    onvifDeviceInfo.profiles = [];
    
    // Redefinir Armazenamento Status
    onvifStorageDevice.value = row;
    onvifStorageConfigurations.success = false;
    Object.keys(onvifStorageConfigurations).forEach(key => {
      if (key !== 'success') {
        delete onvifStorageConfigurations[key];
      }
    });
    onvifStorageCapabilities.success = false;
    Object.keys(onvifStorageCapabilities).forEach(key => {
      if (key !== 'success') {
        delete onvifStorageCapabilities[key];
      }
    });
    onvifStorageState.success = false;
    Object.keys(onvifStorageState).forEach(key => {
      if (key !== 'success') {
        delete onvifStorageState[key];
      }
    });
    
    onvifDeviceInfoDialogVisible.value = true;
    handleRefreshOnvifDeviceInfo();
    return;
  }
  
  if (isJT1078Device) {
    // abre JT1078 diálogo de parâmetros do terminal
    openJt1078ParamsDialog(row);
  } else if (isHaikangSdkDevice) {
    // abre Hikvision SDK modal de informações do dispositivo
    haikangDeviceInfoTabActive.value = 'deviceInfo';
    Object.assign(haikangDeviceInfo, {
      serialNumber: '',
      alarmInPortNum: undefined,
      alarmOutPortNum: undefined,
      diskNum: undefined,
      dvrType: undefined,
      channelNum: undefined,
      limitLoginTime: undefined,
      leftLogTimes: undefined,
      lockLeftTime: undefined
    });
    Object.assign(haikangStorageInfo, {
      diskList: [],
      diskCount: 0,
      success: false
    });
    Object.assign(haikangSdCardInfo, {
      success: false,
      exists: false
    });
    Object.assign(haikangBitrateInfo, {
      success: false,
      channelBitrates: []
    });
    Object.assign(haikangNetworkStatusInfo, {
      success: false
    });
    Object.assign(haikangSoftwareVersionInfo, {
      success: false
    });
    Object.assign(haikangRecordStateInfo, {
      success: false
    });
    Object.assign(haikangPowerStateInfo, {
      success: false
    });
    Object.assign(haikangAlarmArmInfo, {
      success: false
    });
    Object.assign(haikangCameraInfo, {
      success: false
    });
    Object.assign(haikangRtspUrlInfo, {
      success: false
    });
    haikangDeviceInfoDialogVisible.value = true;
    handleRefreshHaikangDeviceInfo();
  } else if (isHaikangIsupDevice) {
    // abre Informações do dispositivo Hikvision ISUP Modal
    haikangIsupDeviceInfoTabActive.value = 'deviceInfo';
    Object.assign(haikangIsupDeviceInfo, {
      serialNumber: '',
      alarmInPortNum: undefined,
      alarmOutPortNum: undefined,
      diskNum: undefined,
      dvrType: undefined,
      channelNum: undefined,
      limitLoginTime: undefined,
      leftLogTimes: undefined,
      lockLeftTime: undefined
    });
    Object.assign(haikangIsupStorageInfo, {
      diskList: [],
      diskCount: 0,
      success: false
    });
    Object.assign(haikangIsupSdCardInfo, {
      success: false,
      exists: false
    });
    Object.assign(haikangIsupBitrateInfo, {
      success: false,
      channelBitrates: []
    });
    Object.assign(haikangIsupNetworkStatusInfo, {
      success: false
    });
    Object.assign(haikangIsupSoftwareVersionInfo, {
      success: false
    });
    Object.assign(haikangIsupPowerStateInfo, {
      success: false
    });
    Object.assign(haikangIsupCameraInfo, {
      success: false
    });
    Object.assign(haikangIsupDeviceConfig, {
      success: false,
      deviceName: '',
      deviceDescription: '',
      deviceLocation: '',
      systemContact: '',
      model: '',
      serialNumber: '',
      macAddress: '',
      firmwareVersion: '',
      hardwareVersion: '',
      manufacturer: '',
      deviceType: ''
    });
    Object.assign(haikangIsupVersionInfo, {
      success: false,
      softwareVersion: '',
      encodeVersion: '',
      panelVersion: '',
      hardwareVersion: ''
    });
    haikangIsupDeviceInfoDialogVisible.value = true;
    handleRefreshHaikangIsupDeviceInfo();
  } else if (isDaHuaDevice) {
    // abre Informações do dispositivo Dahua Modal
    deviceInfoTabActive.value = 'deviceInfo';
    Object.assign(deviceInfo, {
      serialNumber: '',
      alarmInPortNum: undefined,
      alarmOutPortNum: undefined,
      diskNum: undefined,
      dvrType: undefined,
      channelNum: undefined,
      limitLoginTime: undefined,
      leftLogTimes: undefined,
      lockLeftTime: undefined
    });
    Object.assign(systemParam, {
      videoStandard: undefined,
      country: ''
    });
    Object.assign(videoParam, {
      channelId: 0,
      streamType: 0,
      formatType: undefined,
      videoEnable: undefined,
      compression: undefined,
      width: undefined,
      height: undefined,
      bitRateControl: undefined,
      bitRate: undefined,
      frameRate: undefined,
      iframeInterval: undefined,
      imageQuality: undefined
    });
    Object.assign(deviceVideoParam, {
      channelId: 0,
      brightness: undefined,
      contrast: undefined,
      saturation: undefined,
      chroma: undefined,
      sharpness: undefined,
      hue: undefined,
      gain: undefined,
      blackWhiteMode: undefined
    });
    storageInfo.storageDevices = [];
    Object.assign(systemResourceInfo, {
      success: false,
      cpuUsage: 0,
      memoryUsage: 0
    });
    Object.assign(sdCardInfo, {
      success: false,
      exists: false
    });
    Object.assign(bitrateInfo, {
      success: false,
      channelBitrates: []
    });
    Object.assign(networkStatusInfo, {
      success: false
    });
    Object.assign(softwareVersionInfo, {
      success: false
    });
    deviceInfoDialogVisible.value = true;
    handleRefreshDeviceInfo();
  } else if (isGB28181Device) {
    // abre GB28181 modal de informações do dispositivo
    gb28181DeviceInfoTabActive.value = 'deviceInfo';
    Object.assign(gb28181DeviceInfo, {
      deviceId: '',
      cmdType: '',
      sn: '',
      deviceName: '',
      result: '',
      manufacturer: '',
      model: '',
      firmware: '',
      channel: null,
      extraInfo: []
    });
    Object.assign(gb28181DeviceStatus, {
      deviceId: '',
      cmdType: '',
      sn: '',
      result: '',
      online: '',
      status: '',
      reason: '',
      encode: '',
      record: '',
      deviceTime: '',
      alarmStatus: [],
      extraInfo: []
    });
    Object.assign(gb28181SdCardForm, {
      sdCardId: 0
    });
    Object.assign(gb28181SdCardInfo, {});
    gb28181DeviceInfoDialogVisible.value = true;
    queryDeviceInfoData();
  }
}

// Obter Parâmetros do sistema
const handleGetSystemParam = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    deviceInfoLoading.value = true;
    const isHaikangDevice = currentDeviceRow.value.type === '7' || currentDeviceRow.value.type === '8';
    const isDaHuaDevice = currentDeviceRow.value.type === '9';
    let res;
    
    if (isHaikangDevice) {
      res = await getHaiKangSystemParam(currentDeviceId.value);
    } else if (isDaHuaDevice) {
      res = await getDaHuaSystemParam(currentDeviceId.value);
    }
    
    if (res.data) {
      Object.assign(systemParam, res.data);
      proxy.$modal.msgSuccess('Parâmetros do sistema obtidos');
    }
  } catch (error) {
    console.error('Falha ao obter os parâmetros do sistema:', error);
    proxy.$modal.msgError('Falha ao obter os parâmetros do sistema');
  } finally {
    deviceInfoLoading.value = false;
  }
}

// Obter Parâmetros de vídeo
const handleGetVideoParam = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    deviceInfoLoading.value = true;
    const isHaikangDevice = currentDeviceRow.value.type === '7' || currentDeviceRow.value.type === '8';
    const isDaHuaDevice = currentDeviceRow.value.type === '9';
    let res;
    
    if (isHaikangDevice) {
      res = await getHaiKangVideoParam(currentDeviceId.value, videoParam.channelId, videoParam.streamType);
    } else if (isDaHuaDevice) {
      res = await getDaHuaVideoParam(currentDeviceId.value, videoParam.channelId, videoParam.streamType);
    }
    
    if (res.data) {
      Object.assign(videoParam, res.data);
      proxy.$modal.msgSuccess('Parâmetros de vídeo obtidos');
    }
  } catch (error) {
    console.error('Falha ao obter os parâmetros de vídeo:', error);
    proxy.$modal.msgError('Falha ao obter os parâmetros de vídeo');
  } finally {
    deviceInfoLoading.value = false;
  }
}

// Configurações Parâmetros de vídeo
const handleSetVideoParam = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    deviceInfoLoading.value = true;
    const res = await setDaHuaVideoParam(currentDeviceId.value, videoParam.channelId, videoParam.streamType, videoParam);
    if (res.code === 200) {
      proxy.$modal.msgSuccess('Parâmetros de vídeo salvos');
    } else {
      proxy.$modal.msgError(res.msg || 'Falha ao definir os parâmetros de vídeo');
    }
  } catch (error) {
    console.error('Falha ao definir os parâmetros de vídeo:', error);
    proxy.$modal.msgError('Falha ao definir os parâmetros de vídeo');
  } finally {
    deviceInfoLoading.value = false;
  }
}

// Obter Parâmetros de vídeo do dispositivo
const handleGetDeviceVideoParam = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    deviceInfoLoading.value = true;
    const res = await getDaHuaDeviceVideoParam(currentDeviceId.value, deviceVideoParam.channelId);
    if (res.data) {
      Object.assign(deviceVideoParam, res.data);
      proxy.$modal.msgSuccess('Parâmetros de vídeo do dispositivo obtidos');
    }
  } catch (error) {
    console.error('Falha ao obter os parâmetros de vídeo do dispositivo:', error);
    proxy.$modal.msgError('Falha ao obter os parâmetros de vídeo do dispositivo');
  } finally {
    deviceInfoLoading.value = false;
  }
}

// Configurações Parâmetros de vídeo do dispositivo
const handleSetDeviceVideoParam = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    deviceInfoLoading.value = true;
    const res = await setDaHuaDeviceVideoParam(currentDeviceId.value, deviceVideoParam.channelId, deviceVideoParam);
    if (res.code === 200) {
      proxy.$modal.msgSuccess('Parâmetros de vídeo do dispositivo salvos');
    } else {
      proxy.$modal.msgError(res.msg || 'Falha ao definir os parâmetros de vídeo do dispositivo');
    }
  } catch (error) {
    console.error('Falha ao definir os parâmetros de vídeo do dispositivo:', error);
    proxy.$modal.msgError('Falha ao definir os parâmetros de vídeo do dispositivo');
  } finally {
    deviceInfoLoading.value = false;
  }
}

// obtém as informações de armazenamento
const handleGetStorageInfo = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    deviceInfoLoading.value = true;
    const isHaikangDevice = currentDeviceRow.value.type === '7' || currentDeviceRow.value.type === '8';
    const isDaHuaDevice = currentDeviceRow.value.type === '9';
    let res;
    
    if (isHaikangDevice) {
      res = await getHaiKangStorageInfo(currentDeviceId.value);
    } else if (isDaHuaDevice) {
      res = await getDaHuaStorageInfo(currentDeviceId.value);
    }
    
    if (res.data) {
      storageInfo.storageDevices = res.data.storageDevices || [];
      proxy.$modal.msgSuccess('Informações de armazenamento obtidas');
    }
  } catch (error) {
    console.error('Falha ao obter as informações de armazenamento:', error);
    proxy.$modal.msgError('Falha ao obter as informações de armazenamento');
  } finally {
    deviceInfoLoading.value = false;
  }
}

// Obter Recursos do sistema Informações
const handleGetSystemResourceInfo = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    deviceInfoLoading.value = true;
    const isHaikangDevice = currentDeviceRow.value.type === '7' || currentDeviceRow.value.type === '8';
    const isDaHuaDevice = currentDeviceRow.value.type === '9';
    let res;
    
    if (isHaikangDevice) {
      // Recursos do sistema não implementados para Hikvision
      proxy.$modal.msgInfo('Recursos do sistema não implementados para Hikvision');
      return;
    } else if (isDaHuaDevice) {
      res = await getDaHuaSystemResourceInfo(currentDeviceId.value);
    }
    
    if (res.data) {
      Object.assign(systemResourceInfo, res.data);
      proxy.$modal.msgSuccess('Recursos do sistema obtidos');
    }
  } catch (error) {
    console.error('Falha ao obter os recursos do sistema:', error);
    proxy.$modal.msgError('Falha ao obter os recursos do sistema');
  } finally {
    deviceInfoLoading.value = false;
  }
}

// Obter informações do cartão SD
// Obter Disco Status Texto
const getDiskStatusText = (diskStatus: number | undefined, status: number | undefined) => {
  if (diskStatus !== undefined) {
    const statusMap: Record<number, string> = {
      0: 'Desconhecido',
      1: 'Normal',
      2: 'Falha',
      3: 'Não formatado',
      4: 'Formatando',
      5: 'Verificando',
      6: 'Em repouso',
      7: 'Offline'
    };
    return statusMap[diskStatus] || `Status(${diskStatus})`;
  }
  if (status !== undefined) {
    return `Status(${status})`;
  }
  return '-';
};

const getDiskStatusType = (diskStatus: number | undefined, status: number | undefined) => {
  const targetStatus = diskStatus !== undefined ? diskStatus : status;
  if (targetStatus === undefined) return 'info';
  
  const typeMap: Record<number, string> = {
    0: 'info',
    1: 'success',
    2: 'danger',
    3: 'warning',
    4: 'warning',
    5: 'warning',
    6: 'info',
    7: 'danger'
  };
  return typeMap[targetStatus] || 'info';
};

const getProgressColor = (percentage: number | undefined) => {
  if (percentage === undefined) return '#409EFF';
  if (percentage < 50) return '#67C23A';
  if (percentage < 80) return '#E6A23C';
  return '#F56C6C';
};

const handleGetSDCardInfo = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    deviceInfoLoading.value = true;
    const isHaikangDevice = currentDeviceRow.value.type === '7' || currentDeviceRow.value.type === '8';
    const isDaHuaDevice = currentDeviceRow.value.type === '9';
    let res;
    
    if (isHaikangDevice) {
      res = await getHaiKangSDCardInfo(currentDeviceId.value);
    } else if (isDaHuaDevice) {
      res = await getDaHuaSDCardInfo(currentDeviceId.value);
    }
    
    if (res.data) {
      Object.assign(sdCardInfo, res.data);
      proxy.$modal.msgSuccess('Informações do cartão SD obtidas');
    }
  } catch (error) {
    console.error('Falha ao obter as informações do cartão SD:', error);
    proxy.$modal.msgError('Falha ao obter as informações do cartão SD');
  } finally {
    deviceInfoLoading.value = false;
  }
}

// Obter Informações do stream
const handleGetBitrateInfo = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    deviceInfoLoading.value = true;
    const isHaikangDevice = currentDeviceRow.value.type === '7' || currentDeviceRow.value.type === '8';
    const isDaHuaDevice = currentDeviceRow.value.type === '9';
    let res;
    
    if (isHaikangDevice) {
      res = await getHaiKangBitrateInfo(currentDeviceId.value);
    } else if (isDaHuaDevice) {
      res = await getDaHuaBitrateInfo(currentDeviceId.value);
    }
    
    if (res.data) {
      Object.assign(bitrateInfo, res.data);
      proxy.$modal.msgSuccess('Informações do stream obtidas');
    }
  } catch (error) {
    console.error('Falha ao obter as informações do stream:', error);
    proxy.$modal.msgError('Falha ao obter as informações do stream');
  } finally {
    deviceInfoLoading.value = false;
  }
}

// obtém o status da rede
const handleGetNetworkStatusInfo = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    deviceInfoLoading.value = true;
    const isHaikangDevice = currentDeviceRow.value.type === '7' || currentDeviceRow.value.type === '8';
    const isDaHuaDevice = currentDeviceRow.value.type === '9';
    let res;
    
    if (isHaikangDevice) {
      res = await getHaiKangNetworkStatusInfo(currentDeviceId.value);
    } else if (isDaHuaDevice) {
      res = await getDaHuaNetworkStatusInfo(currentDeviceId.value);
    }
    
    if (res.data) {
      Object.assign(networkStatusInfo, res.data);
      proxy.$modal.msgSuccess('Status da rede obtido');
    }
  } catch (error) {
    console.error('Falha ao obter o status da rede:', error);
    proxy.$modal.msgError('Falha ao obter o status da rede');
  } finally {
    deviceInfoLoading.value = false;
  }
}

// obtém a versão do software
const handleGetSoftwareVersionInfo = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    deviceInfoLoading.value = true;
    const isHaikangDevice = currentDeviceRow.value.type === '7' || currentDeviceRow.value.type === '8';
    const isDaHuaDevice = currentDeviceRow.value.type === '9';
    let res;
    
    if (isHaikangDevice) {
      res = await getHaiKangSoftwareVersionInfo(currentDeviceId.value);
    } else if (isDaHuaDevice) {
      res = await getDaHuaSoftwareVersionInfo(currentDeviceId.value);
    }
    
    if (res.data) {
      Object.assign(softwareVersionInfo, res.data);
      proxy.$modal.msgSuccess('Versão do software obtida');
    }
  } catch (error) {
    console.error('Falha ao obter a versão do software:', error);
    proxy.$modal.msgError('Falha ao obter a versão do software');
  } finally {
    deviceInfoLoading.value = false;
  }
}

const handleGetRecordStateInfo = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    deviceInfoLoading.value = true;
    const isHaikangDevice = currentDeviceRow.value.type === '7' || currentDeviceRow.value.type === '8';
    const isDaHuaDevice = currentDeviceRow.value.type === '9';
    let res;
    
    if (isHaikangDevice) {
      res = await getHaiKangRecordStateInfo(currentDeviceId.value);
    } else if (isDaHuaDevice) {
      res = await getDaHuaRecordStateInfo(currentDeviceId.value);
    }
    
    if (res.data) {
      Object.assign(recordStateInfo, res.data);
      proxy.$modal.msgSuccess('Status da gravação obtido');
    }
  } catch (error) {
    console.error('Falha ao obter o status da gravação:', error);
    proxy.$modal.msgError('Falha ao obter o status da gravação');
  } finally {
    deviceInfoLoading.value = false;
  }
}

const handleGetPowerStateInfo = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    deviceInfoLoading.value = true;
    const isHaikangDevice = currentDeviceRow.value.type === '7' || currentDeviceRow.value.type === '8';
    const isDaHuaDevice = currentDeviceRow.value.type === '9';
    let res;
    
    if (isHaikangDevice) {
      res = await getHaiKangPowerStateInfo(currentDeviceId.value);
    } else if (isDaHuaDevice) {
      res = await getDaHuaPowerStateInfo(currentDeviceId.value);
    }
    
    if (res.data) {
      Object.assign(powerStateInfo, res.data);
      proxy.$modal.msgSuccess('Status da alimentação obtido');
    }
  } catch (error) {
    console.error('Falha ao obter o status da alimentação:', error);
    proxy.$modal.msgError('Falha ao obter o status da alimentação');
  } finally {
    deviceInfoLoading.value = false;
  }
}

const handleGetAlarmArmInfo = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    deviceInfoLoading.value = true;
    const isHaikangDevice = currentDeviceRow.value.type === '7' || currentDeviceRow.value.type === '8';
    const isDaHuaDevice = currentDeviceRow.value.type === '9';
    let res;
    
    if (isHaikangDevice) {
      res = await getHaiKangAlarmArmInfo(currentDeviceId.value);
    } else if (isDaHuaDevice) {
      res = await getDaHuaAlarmArmInfo(currentDeviceId.value);
    }
    
    if (res.data) {
      Object.assign(alarmArmInfo, res.data);
      proxy.$modal.msgSuccess('Armamento de alarme obtido');
    }
  } catch (error) {
    console.error('Falha ao obter o armamento de alarme:', error);
    proxy.$modal.msgError('Falha ao obter o armamento de alarme');
  } finally {
    deviceInfoLoading.value = false;
  }
}

const handleGetCameraInfo = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    deviceInfoLoading.value = true;
    const isHaikangDevice = currentDeviceRow.value.type === '7' || currentDeviceRow.value.type === '8';
    const isDaHuaDevice = currentDeviceRow.value.type === '9';
    let res;
    
    if (isHaikangDevice) {
      res = await getHaiKangCameraInfo(currentDeviceId.value);
    } else if (isDaHuaDevice) {
      res = await getDaHuaCameraInfo(currentDeviceId.value);
    }
    
    if (res.data) {
      Object.assign(cameraInfo, res.data);
      proxy.$modal.msgSuccess('Propriedades da câmera obtidas');
    }
  } catch (error) {
    console.error('Falha ao obter as propriedades da câmera:', error);
    proxy.$modal.msgError('Falha ao obter as propriedades da câmera');
  } finally {
    deviceInfoLoading.value = false;
  }
}

const handleGetRtspUrlInfo = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    deviceInfoLoading.value = true;
    const isHaikangDevice = currentDeviceRow.value.type === '7' || currentDeviceRow.value.type === '8';
    const isDaHuaDevice = currentDeviceRow.value.type === '9';
    let res;
    
    if (isHaikangDevice) {
      res = await getHaiKangRtspUrlInfo(currentDeviceId.value);
    } else if (isDaHuaDevice) {
      res = await getDaHuaRtspUrlInfo(currentDeviceId.value);
    }
    
    if (res.data) {
      Object.assign(rtspUrlInfo, res.data);
      proxy.$modal.msgSuccess('Obter RTSP Informações da URL Sucesso');
    }
  } catch (error) {
    console.error('Obter RTSP informações da URL:', error);
    proxy.$modal.msgError('Obter RTSP informações da URL');
  } finally {
    deviceInfoLoading.value = false;
  }
}

// atualiza as informações do dispositivo
const handleRefreshDeviceInfo = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    deviceInfoLoading.value = true;
    const isHaikangDevice = currentDeviceRow.value.type === '7' || currentDeviceRow.value.type === '8';
    const isDaHuaDevice = currentDeviceRow.value.type === '9';
    let res;
    
    if (isHaikangDevice) {
      res = await getHaiKangDeviceInfo(currentDeviceId.value);
    } else if (isDaHuaDevice) {
      res = await getDaHuaDeviceInfo(currentDeviceId.value);
    }
    
    if (res.data) {
      Object.assign(deviceInfo, res.data);
      proxy.$modal.msgSuccess('Informações do dispositivo obtidas');
    }
  } catch (error) {
    console.error('Falha ao obter as informações do dispositivo:', error);
    proxy.$modal.msgError('Falha ao obter as informações do dispositivo');
  } finally {
    deviceInfoLoading.value = false;
  }
}

// Informações do dispositivo Hikvision - atualiza as informações do dispositivo
const handleRefreshHaikangDeviceInfo = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    haikangDeviceInfoLoading.value = true;
    const res = await getHaiKangDeviceInfo(currentDeviceId.value);
    if (res.data) {
      Object.assign(haikangDeviceInfo, res.data);
      proxy.$modal.msgSuccess('Informações do dispositivo obtidas');
    }
  } catch (error) {
    console.error('Falha ao obter as informações do dispositivo:', error);
    proxy.$modal.msgError('Falha ao obter as informações do dispositivo');
  } finally {
    haikangDeviceInfoLoading.value = false;
  }
}

// Informações do dispositivo Hikvision - obtém as informações de armazenamento
const handleGetHaikangStorageInfo = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    haikangDeviceInfoLoading.value = true;
    const res = await getHaiKangStorageInfo(currentDeviceId.value);
    if (res.data) {
      Object.assign(haikangStorageInfo, res.data);
      proxy.$modal.msgSuccess('Informações de armazenamento obtidas');
    }
  } catch (error) {
    console.error('Falha ao obter as informações de armazenamento:', error);
    proxy.$modal.msgError('Falha ao obter as informações de armazenamento');
  } finally {
    haikangDeviceInfoLoading.value = false;
  }
}

// Informações do dispositivo Hikvision - Obter informações do cartão SD
const handleGetHaikangSdCardInfo = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    haikangDeviceInfoLoading.value = true;
    const res = await getHaiKangSDCardInfo(currentDeviceId.value);
    if (res.data) {
      Object.assign(haikangSdCardInfo, res.data);
      proxy.$modal.msgSuccess('Informações do cartão SD obtidas');
    }
  } catch (error) {
    console.error('Falha ao obter as informações do cartão SD:', error);
    proxy.$modal.msgError('Falha ao obter as informações do cartão SD');
  } finally {
    haikangDeviceInfoLoading.value = false;
  }
}

// Informações do dispositivo Hikvision - obtém o bitrate
const handleGetHaikangBitrateInfo = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    haikangDeviceInfoLoading.value = true;
    const res = await getHaiKangBitrateInfo(currentDeviceId.value);
    if (res.data) {
      Object.assign(haikangBitrateInfo, res.data);
      proxy.$modal.msgSuccess('Bitrate obtido');
    }
  } catch (error) {
    console.error('Falha ao obter o bitrate:', error);
    proxy.$modal.msgError('Falha ao obter o bitrate');
  } finally {
    haikangDeviceInfoLoading.value = false;
  }
}

// Informações do dispositivo Hikvision - obtém o status da rede
const handleGetHaikangNetworkStatusInfo = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    haikangDeviceInfoLoading.value = true;
    const res = await getHaiKangNetworkStatusInfo(currentDeviceId.value);
    if (res.data) {
      Object.assign(haikangNetworkStatusInfo, res.data);
      proxy.$modal.msgSuccess('Status da rede obtido');
    }
  } catch (error) {
    console.error('Falha ao obter o status da rede:', error);
    proxy.$modal.msgError('Falha ao obter o status da rede');
  } finally {
    haikangDeviceInfoLoading.value = false;
  }
}

// Informações do dispositivo Hikvision - obtém a versão do software
const handleGetHaikangSoftwareVersionInfo = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    haikangDeviceInfoLoading.value = true;
    const res = await getHaiKangSoftwareVersionInfo(currentDeviceId.value);
    if (res.data) {
      Object.assign(haikangSoftwareVersionInfo, res.data);
      proxy.$modal.msgSuccess('Versão do software obtida');
    }
  } catch (error) {
    console.error('Falha ao obter a versão do software:', error);
    proxy.$modal.msgError('Falha ao obter a versão do software');
  } finally {
    haikangDeviceInfoLoading.value = false;
  }
}

// Informações do dispositivo Hikvision - Obter Status da gravação Informações
const handleGetHaikangRecordStateInfo = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    haikangDeviceInfoLoading.value = true;
    const res = await getHaiKangRecordStateInfo(currentDeviceId.value);
    if (res.data) {
      Object.assign(haikangRecordStateInfo, res.data);
      proxy.$modal.msgSuccess('Status da gravação obtido');
    }
  } catch (error) {
    console.error('Falha ao obter o status da gravação:', error);
    proxy.$modal.msgError('Falha ao obter o status da gravação');
  } finally {
    haikangDeviceInfoLoading.value = false;
  }
}

// Informações do dispositivo Hikvision - Obter informações de alimentação
const handleGetHaikangPowerStateInfo = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    haikangDeviceInfoLoading.value = true;
    const res = await getHaiKangPowerStateInfo(currentDeviceId.value);
    if (res.data) {
      Object.assign(haikangPowerStateInfo, res.data);
      proxy.$modal.msgSuccess('Status da alimentação obtido');
    }
  } catch (error) {
    console.error('Falha ao obter o status da alimentação:', error);
    proxy.$modal.msgError('Falha ao obter o status da alimentação');
  } finally {
    haikangDeviceInfoLoading.value = false;
  }
}

// Informações do dispositivo Hikvision - Obter Armamento de alarme
const handleGetHaikangAlarmArmInfo = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    haikangDeviceInfoLoading.value = true;
    const res = await getHaiKangAlarmArmInfo(currentDeviceId.value);
    if (res.data) {
      Object.assign(haikangAlarmArmInfo, res.data);
      proxy.$modal.msgSuccess('Armamento de alarme obtido');
    }
  } catch (error) {
    console.error('Falha ao obter o armamento de alarme:', error);
    proxy.$modal.msgError('Falha ao obter o armamento de alarme');
  } finally {
    haikangDeviceInfoLoading.value = false;
  }
}

// Informações do dispositivo Hikvision - Obter propriedades da câmera
const handleGetHaikangCameraInfo = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    haikangDeviceInfoLoading.value = true;
    const res = await getHaiKangCameraInfo(currentDeviceId.value);
    if (res.data) {
      Object.assign(haikangCameraInfo, res.data);
      proxy.$modal.msgSuccess('Propriedades da câmera obtidas');
    }
  } catch (error) {
    console.error('Falha ao obter as propriedades da câmera:', error);
    proxy.$modal.msgError('Falha ao obter as propriedades da câmera');
  } finally {
    haikangDeviceInfoLoading.value = false;
  }
}

// Informações do dispositivo Hikvision - Obter RTSP Informações da URL
const handleGetHaikangRtspUrlInfo = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    haikangDeviceInfoLoading.value = true;
    const res = await getHaiKangRtspUrlInfo(currentDeviceId.value);
    if (res.data) {
      Object.assign(haikangRtspUrlInfo, res.data);
      proxy.$modal.msgSuccess('Obter RTSP Informações da URL Sucesso');
    }
  } catch (error) {
    console.error('Obter RTSP informações da URL:', error);
    proxy.$modal.msgError('Obter RTSP informações da URL');
  } finally {
    haikangDeviceInfoLoading.value = false;
  }
}

// Informações do dispositivo Hikvision ISUP - atualiza as informações do dispositivo
const handleRefreshHaikangIsupDeviceInfo = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    haikangIsupDeviceInfoLoading.value = true;
    const res = await getHaiKangIsupDeviceInfo(currentDeviceId.value);
    if (res.data) {
      Object.assign(haikangIsupDeviceInfo, res.data);
      proxy.$modal.msgSuccess('Informações do dispositivo obtidas');
    }
  } catch (error) {
    console.error('Falha ao obter as informações do dispositivo:', error);
    proxy.$modal.msgError('Falha ao obter as informações do dispositivo');
  } finally {
    haikangIsupDeviceInfoLoading.value = false;
  }
}

// Dispositivo ONVIF Informações - atualiza as informações do dispositivo
const handleRefreshOnvifDeviceInfo = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    onvifDeviceInfoLoading.value = true;
    const res = await getOnvifDeviceInfo(currentDeviceId.value);
    
    // de res.data extrai os dados reais, compatível com os dois formatos de resposta
    const data = res.data || res;
    
    if (data.success !== undefined ? data.success : true) {
      onvifDeviceInfo.success = true;
      onvifDeviceInfo.manufacturer = data.manufacturer || '';
      onvifDeviceInfo.model = data.model || '';
      onvifDeviceInfo.firmwareVersion = data.firmwareVersion || '';
      
      // Tratar Endereço do stream dados - o back-end retorna um array de textos; é preciso converter em array de objetos
      const streamUris = data.streamUris || [];
      onvifDeviceInfo.streamUris = streamUris.map((uri, index) => ({
        uri: uri,
        type: index === 0 ? 'main' : 'sub'  // na um Padrão Sim Stream principal ， depois continua Sim Stream secundário
      }));
      
      onvifDeviceInfo.profileCount = data.profileCount || 0;
      
      // Tratar Profiles dados - o back-end retorna um array de textos; é preciso converter em array de objetos
      const profiles = data.profiles || [];
      onvifDeviceInfo.profiles = profiles.map((token, index) => ({
        token: token,
        name: `Profile ${index + 1}`
      }));
      
      proxy.$modal.msgSuccess('Informações do dispositivo obtidas');
    } else {
      proxy.$modal.msgError(data.message || 'Falha ao obter as informações do dispositivo');
    }
  } catch (error) {
    console.error('Falha ao obter as informações do dispositivo:', error);
    proxy.$modal.msgError('Falha ao obter as informações do dispositivo');
  } finally {
    onvifDeviceInfoLoading.value = false;
  }
}

// Armazenamento ONVIF - Obter Configuração de armazenamento
const handleGetOnvifStorageConfigurations = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    onvifStorageLoading.value = true;
    const res = await getOnvifStorageConfigurations(currentDeviceId.value);
    
    // de res.data extrai os dados reais, compatível com os dois formatos de resposta
    const data = res.data || res;
    
    // limpa e define os novos dados
    Object.keys(onvifStorageConfigurations).forEach(key => {
      delete onvifStorageConfigurations[key];
    });
    onvifStorageConfigurations.success = true;
    Object.assign(onvifStorageConfigurations, data);
    
    proxy.$modal.msgSuccess('Configuração de armazenamento obtida');
  } catch (error) {
    console.error('Falha ao obter a configuração de armazenamento:', error);
    proxy.$modal.msgError('Falha ao obter a configuração de armazenamento');
  } finally {
    onvifStorageLoading.value = false;
  }
}

// Armazenamento ONVIF - Obter Capacidade de armazenamento
const handleGetOnvifStorageCapabilities = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    onvifStorageLoading.value = true;
    const res = await getOnvifStorageCapabilities(currentDeviceId.value);
    
    // de res.data extrai os dados reais, compatível com os dois formatos de resposta
    const data = res.data || res;
    
    // limpa e define os novos dados
    Object.keys(onvifStorageCapabilities).forEach(key => {
      delete onvifStorageCapabilities[key];
    });
    onvifStorageCapabilities.success = true;
    Object.assign(onvifStorageCapabilities, data);
    
    proxy.$modal.msgSuccess('Capacidade de armazenamento obtida');
  } catch (error) {
    console.error('Falha ao obter a capacidade de armazenamento:', error);
    proxy.$modal.msgError('Falha ao obter a capacidade de armazenamento');
  } finally {
    onvifStorageLoading.value = false;
  }
}

// Armazenamento ONVIF - Obter Status do armazenamento
const handleGetOnvifStorageState = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    onvifStorageLoading.value = true;
    const res = await getOnvifStorageState(currentDeviceId.value);
    
    // de res.data extrai os dados reais, compatível com os dois formatos de resposta
    const data = res.data || res;
    
    // limpa e define os novos dados
    Object.keys(onvifStorageState).forEach(key => {
      delete onvifStorageState[key];
    });
    onvifStorageState.success = true;
    Object.assign(onvifStorageState, data);
    
    proxy.$modal.msgSuccess('Status do armazenamento obtido');
  } catch (error) {
    console.error('Falha ao obter o status do armazenamento:', error);
    proxy.$modal.msgError('Falha ao obter o status do armazenamento');
  } finally {
    onvifStorageLoading.value = false;
  }
}

// ONVIF Configuração de rede - Obter Configuração da interface de rede
const handleGetOnvifNetworkInterfaces = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    onvifStorageLoading.value = true;
    const res = await getOnvifNetworkInterfaces(currentDeviceId.value);
    
    // de res.data extrai os dados reais, compatível com os dois formatos de resposta
    const data = res.data || res;
    
    // limpa e define os novos dados
    Object.keys(onvifNetworkInterfaces).forEach(key => {
      delete onvifNetworkInterfaces[key];
    });
    onvifNetworkInterfaces.success = true;
    Object.assign(onvifNetworkInterfaces, data);
    
    proxy.$modal.msgSuccess('Configuração da interface de rede obtida');
  } catch (error) {
    console.error('Falha ao obter a configuração da interface de rede:', error);
    proxy.$modal.msgError('Falha ao obter a configuração da interface de rede');
  } finally {
    onvifStorageLoading.value = false;
  }
}

// ONVIF Configuração de rede - Obter Configuração dos protocolos de rede
const handleGetOnvifNetworkProtocols = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    onvifStorageLoading.value = true;
    const res = await getOnvifNetworkProtocols(currentDeviceId.value);
    
    // de res.data extrai os dados reais, compatível com os dois formatos de resposta
    const data = res.data || res;
    
    // limpa e define os novos dados
    Object.keys(onvifNetworkProtocols).forEach(key => {
      delete onvifNetworkProtocols[key];
    });
    onvifNetworkProtocols.success = true;
    Object.assign(onvifNetworkProtocols, data);
    
    proxy.$modal.msgSuccess('Configuração dos protocolos obtida');
  } catch (error) {
    console.error('Falha ao obter a configuração dos protocolos de rede:', error);
    proxy.$modal.msgError('Falha ao obter a configuração dos protocolos de rede');
  } finally {
    onvifStorageLoading.value = false;
  }
}

// Configuração de mídia ONVIF - Obter Configuração da fonte de vídeo
const handleGetOnvifVideoSourceConfigs = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    onvifStorageLoading.value = true;
    const res = await getOnvifVideoSourceConfigs(currentDeviceId.value);
    
    // de res.data extrai os dados reais, compatível com os dois formatos de resposta
    const data = res.data || res;
    
    // limpa e define os novos dados
    Object.keys(onvifVideoSourceConfigs).forEach(key => {
      delete onvifVideoSourceConfigs[key];
    });
    onvifVideoSourceConfigs.success = true;
    Object.assign(onvifVideoSourceConfigs, data);
    
    proxy.$modal.msgSuccess('Configuração da fonte de vídeo obtida');
  } catch (error) {
    console.error('Falha ao obter a configuração da fonte de vídeo:', error);
    proxy.$modal.msgError('Falha ao obter a configuração da fonte de vídeo');
  } finally {
    onvifStorageLoading.value = false;
  }
}

// Configuração de mídia ONVIF - Obter Configuração do codificador de vídeo
const handleGetOnvifVideoEncoderConfigs = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    onvifStorageLoading.value = true;
    const res = await getOnvifVideoEncoderConfigs(currentDeviceId.value);
    
    // de res.data extrai os dados reais, compatível com os dois formatos de resposta
    const data = res.data || res;
    
    // limpa e define os novos dados
    Object.keys(onvifVideoEncoderConfigs).forEach(key => {
      delete onvifVideoEncoderConfigs[key];
    });
    onvifVideoEncoderConfigs.success = true;
    Object.assign(onvifVideoEncoderConfigs, data);
    
    proxy.$modal.msgSuccess('Configuração do codificador de vídeo obtida');
  } catch (error) {
    console.error('Falha ao obter a configuração do codificador de vídeo:', error);
    proxy.$modal.msgError('Falha ao obter a configuração do codificador de vídeo');
  } finally {
    onvifStorageLoading.value = false;
  }
}

// Configuração de mídia ONVIF - Obter Configuração da fonte de áudio
const handleGetOnvifAudioSourceConfigs = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    onvifStorageLoading.value = true;
    const res = await getOnvifAudioSourceConfigs(currentDeviceId.value);
    
    // de res.data extrai os dados reais, compatível com os dois formatos de resposta
    const data = res.data || res;
    
    // limpa e define os novos dados
    Object.keys(onvifAudioSourceConfigs).forEach(key => {
      delete onvifAudioSourceConfigs[key];
    });
    onvifAudioSourceConfigs.success = true;
    Object.assign(onvifAudioSourceConfigs, data);
    
    proxy.$modal.msgSuccess('Configuração da fonte de áudio obtida');
  } catch (error) {
    console.error('Falha ao obter a configuração da fonte de áudio:', error);
    proxy.$modal.msgError('Falha ao obter a configuração da fonte de áudio');
  } finally {
    onvifStorageLoading.value = false;
  }
}

// Configuração de mídia ONVIF - Obter Configuração do codificador de áudio
const handleGetOnvifAudioEncoderConfigs = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    onvifStorageLoading.value = true;
    const res = await getOnvifAudioEncoderConfigs(currentDeviceId.value);
    
    // de res.data extrai os dados reais, compatível com os dois formatos de resposta
    const data = res.data || res;
    
    // limpa e define os novos dados
    Object.keys(onvifAudioEncoderConfigs).forEach(key => {
      delete onvifAudioEncoderConfigs[key];
    });
    onvifAudioEncoderConfigs.success = true;
    Object.assign(onvifAudioEncoderConfigs, data);
    
    proxy.$modal.msgSuccess('Configuração do codificador de áudio obtida');
  } catch (error) {
    console.error('Falha ao obter a configuração do codificador de áudio:', error);
    proxy.$modal.msgError('Falha ao obter a configuração do codificador de áudio');
  } finally {
    onvifStorageLoading.value = false;
  }
}

// Configuração de mídia ONVIF - Obter Configuração da saída de vídeo
const handleGetOnvifVideoOutputConfigs = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    onvifStorageLoading.value = true;
    const res = await getOnvifVideoOutputConfigs(currentDeviceId.value);
    
    // de res.data extrai os dados reais, compatível com os dois formatos de resposta
    const data = res.data || res;
    
    // limpa e define os novos dados
    Object.keys(onvifVideoOutputConfigs).forEach(key => {
      delete onvifVideoOutputConfigs[key];
    });
    onvifVideoOutputConfigs.success = true;
    Object.assign(onvifVideoOutputConfigs, data);
    
    proxy.$modal.msgSuccess('Configuração da saída de vídeo obtida');
  } catch (error) {
    console.error('Falha ao obter a configuração da saída de vídeo:', error);
    proxy.$modal.msgError('Falha ao obter a configuração da saída de vídeo');
  } finally {
    onvifStorageLoading.value = false;
  }
}

// Informações do dispositivo Hikvision ISUP - obtém as informações de armazenamento
const handleGetHaikangIsupStorageInfo = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    haikangIsupDeviceInfoLoading.value = true;
    const res = await getHaiKangIsupStorageInfo(currentDeviceId.value);
    if (res.data) {
      Object.assign(haikangIsupStorageInfo, res.data);
      proxy.$modal.msgSuccess('Informações de armazenamento obtidas');
    }
  } catch (error) {
    console.error('Falha ao obter as informações de armazenamento:', error);
    proxy.$modal.msgError('Falha ao obter as informações de armazenamento');
  } finally {
    haikangIsupDeviceInfoLoading.value = false;
  }
}

// Informações do dispositivo Hikvision ISUP - Obter informações do cartão SD
const handleGetHaikangIsupSdCardInfo = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    haikangIsupDeviceInfoLoading.value = true;
    const res = await getHaiKangIsupSDCardInfo(currentDeviceId.value);
    if (res.data) {
      Object.assign(haikangIsupSdCardInfo, res.data);
      proxy.$modal.msgSuccess('Informações do cartão SD obtidas');
    }
  } catch (error) {
    console.error('Falha ao obter as informações do cartão SD:', error);
    proxy.$modal.msgError('Falha ao obter as informações do cartão SD');
  } finally {
    haikangIsupDeviceInfoLoading.value = false;
  }
}

// Informações do dispositivo Hikvision ISUP - obtém o bitrate
const handleGetHaikangIsupBitrateInfo = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    haikangIsupDeviceInfoLoading.value = true;
    const res = await getHaiKangIsupBitrateInfo(currentDeviceId.value);
    if (res.data) {
      Object.assign(haikangIsupBitrateInfo, res.data);
      proxy.$modal.msgSuccess('Bitrate obtido');
    }
  } catch (error) {
    console.error('Falha ao obter o bitrate:', error);
    proxy.$modal.msgError('Falha ao obter o bitrate');
  } finally {
    haikangIsupDeviceInfoLoading.value = false;
  }
}

// Informações do dispositivo Hikvision ISUP - obtém o status da rede
const handleGetHaikangIsupNetworkStatusInfo = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    haikangIsupDeviceInfoLoading.value = true;
    const res = await getHaiKangIsupNetworkStatusInfo(currentDeviceId.value);
    if (res.data) {
      Object.assign(haikangIsupNetworkStatusInfo, res.data);
      proxy.$modal.msgSuccess('Status da rede obtido');
    }
  } catch (error) {
    console.error('Falha ao obter o status da rede:', error);
    proxy.$modal.msgError('Falha ao obter o status da rede');
  } finally {
    haikangIsupDeviceInfoLoading.value = false;
  }
}

// Informações do dispositivo Hikvision ISUP - obtém a versão do software
const handleGetHaikangIsupSoftwareVersionInfo = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    haikangIsupDeviceInfoLoading.value = true;
    const res = await getHaiKangIsupSoftwareVersionInfo(currentDeviceId.value);
    if (res.data) {
      Object.assign(haikangIsupSoftwareVersionInfo, res.data);
      proxy.$modal.msgSuccess('Versão do software obtida');
    }
  } catch (error) {
    console.error('Falha ao obter a versão do software:', error);
    proxy.$modal.msgError('Falha ao obter a versão do software');
  } finally {
    haikangIsupDeviceInfoLoading.value = false;
  }
}

// Informações do dispositivo Hikvision ISUP - Obter informações de alimentação
const handleGetHaikangIsupPowerStateInfo = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    haikangIsupDeviceInfoLoading.value = true;
    const res = await getHaiKangIsupPowerStateInfo(currentDeviceId.value);
    if (res.data) {
      Object.assign(haikangIsupPowerStateInfo, res.data);
      proxy.$modal.msgSuccess('Status da alimentação obtido');
    }
  } catch (error) {
    console.error('Falha ao obter o status da alimentação:', error);
    proxy.$modal.msgError('Falha ao obter o status da alimentação');
  } finally {
    haikangIsupDeviceInfoLoading.value = false;
  }
}

// Informações do dispositivo Hikvision ISUP - Obter propriedades da câmera
const handleGetHaikangIsupCameraInfo = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    haikangIsupDeviceInfoLoading.value = true;
    const res = await getHaiKangIsupCameraInfo(currentDeviceId.value);
    if (res.data) {
      Object.assign(haikangIsupCameraInfo, res.data);
      proxy.$modal.msgSuccess('Propriedades da câmera obtidas');
    }
  } catch (error) {
    console.error('Falha ao obter as propriedades da câmera:', error);
    proxy.$modal.msgError('Falha ao obter as propriedades da câmera');
  } finally {
    haikangIsupDeviceInfoLoading.value = false;
  }
}

// Obter Hikvision ISUP Status do sistema Informações
const handleGetHaikangIsupSystemStatus = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    haikangIsupDeviceInfoLoading.value = true;
    const res = await getHaiKangIsupSystemStatus(currentDeviceId.value);
    console.log('Resposta do status do sistema:', res);
    if (res.data) {
      // se houver data objeto ， otimiza antes usa data
      if (res.data.data) {
        Object.assign(haikangIsupSystemStatusInfo, res.data.data);
      } else {
        // direto usa topo camada campo
        Object.assign(haikangIsupSystemStatusInfo, res.data);
      }
      haikangIsupSystemStatusInfo.success = true;
      proxy.$modal.msgSuccess('Status do sistema obtido');
    }
  } catch (error) {
    console.error('Falha ao obter o status do sistema:', error);
    proxy.$modal.msgError('Falha ao obter o status do sistema');
  } finally {
    haikangIsupDeviceInfoLoading.value = false;
  }
}

// Obter Dispositivo Hikvision ISUP configuração
const handleGetHaikangIsupDeviceConfig = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    haikangIsupDeviceInfoLoading.value = true;
    const res = await getHaiKangIsupDeviceConfig(currentDeviceId.value);
    console.log('Resposta da configuração do dispositivo:', res);
    if (res.data) {
      if (res.data.data) {
        Object.assign(haikangIsupDeviceConfig, res.data.data);
      } else {
        Object.assign(haikangIsupDeviceConfig, res.data);
      }
      haikangIsupDeviceConfig.success = true;
      proxy.$modal.msgSuccess('Configuração do dispositivo obtida');
    }
  } catch (error) {
    console.error('Falha ao obter a configuração do dispositivo:', error);
    proxy.$modal.msgError('Falha ao obter a configuração do dispositivo');
  } finally {
    haikangIsupDeviceInfoLoading.value = false;
  }
}

// Configurações Dispositivo Hikvision ISUP configuração
const handleSetHaikangIsupDeviceConfig = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    haikangIsupDeviceInfoLoading.value = true;
    const res = await setHaiKangIsupDeviceConfig(currentDeviceId.value, haikangIsupDeviceConfig);
    if (res.code === 200) {
      proxy.$modal.msgSuccess('Configuração do dispositivo salva');
    } else {
      proxy.$modal.msgError('Falha ao salvar a configuração do dispositivo');
    }
  } catch (error) {
    console.error('Falha ao salvar a configuração do dispositivo:', error);
    proxy.$modal.msgError('Falha ao salvar a configuração do dispositivo');
  } finally {
    haikangIsupDeviceInfoLoading.value = false;
  }
}

// Obter a versão do Hikvision ISUP
const handleGetHaikangIsupVersionInfo = async () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    haikangIsupDeviceInfoLoading.value = true;
    const res = await getHaiKangIsupVersionInfo(currentDeviceId.value);
    console.log('Resposta das versões:', res);
    if (res.data) {
      if (res.data.data) {
        Object.assign(haikangIsupVersionInfo, res.data.data);
      } else {
        Object.assign(haikangIsupVersionInfo, res.data);
      }
      haikangIsupVersionInfo.success = true;
      proxy.$modal.msgSuccess('Versões obtidas');
    }
  } catch (error) {
    console.error('Falha ao obter as versões:', error);
    proxy.$modal.msgError('Falha ao obter as versões');
  } finally {
    haikangIsupDeviceInfoLoading.value = false;
  }
}

// abre Hikvision ISUP Atualização remota diálogo
const openHaikangIsupUpgradeDialog = () => {
  if (!currentDeviceId.value) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  haikangIsupUpgradeForm.deviceId = currentDeviceId.value;
  haikangIsupUpgradeForm.ftpServerIp = '';
  haikangIsupUpgradeForm.ftpServerPort = 21;
  haikangIsupUpgradeForm.ftpAccount = '';
  haikangIsupUpgradeForm.ftpPassword = '';
  haikangIsupUpgradeForm.fileName = '';
  haikangIsupUpgradeForm.channel = 0;
  haikangIsupUpgradeResult.success = false;
  haikangIsupUpgradeResult.message = '';
  haikangIsupUpgradeResult.upgradeResult = '';
  haikangIsupUpgradeResult.beforeInfo = {};
  haikangIsupUpgradeDialogVisible.value = true;
}

// executa linha Hikvision ISUP Atualização remota
const handleHaikangIsupUpgrade = async () => {
  if (!haikangIsupUpgradeForm.deviceId) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  if (!haikangIsupUpgradeForm.ftpServerIp) {
    proxy.$modal.msgError('FTPIP do servidor é obrigatório');
    return;
  }
  if (!haikangIsupUpgradeForm.fileName) {
    proxy.$modal.msgError('O nome do arquivo de atualização é obrigatório');
    return;
  }
  try {
    haikangIsupUpgradeLoading.value = true;
    const res = await upgradeHaiKangIsupDevice(haikangIsupUpgradeForm);
    if (res.data) {
      Object.assign(haikangIsupUpgradeResult, res.data);
      if (res.data.success) {
        proxy.$modal.msgSuccess('Comando enviado. Aguarde o dispositivo concluir a atualização.');
      } else {
        proxy.$modal.msgError('Falha na atualização: ' + res.data.message);
      }
    }
  } catch (error) {
    console.error('Falha na atualização remota:', error);
    proxy.$modal.msgError('Falha na atualização remota');
  } finally {
    haikangIsupUpgradeLoading.value = false;
  }
}



// abre Sincronizar hora diálogo
const openTimeSyncDialog = (row: QsDevice) => {
  timeSyncForm.deviceId = row.id;
  timeSyncForm.deviceIp = row.ipAddress || '';
  timeSyncForm.deviceType = row.type || '';
  timeSyncForm.deviceTime = '';
  timeSyncForm.syncTime = '';
  timeSyncForm.syncType = false;
  timeSyncDialogVisible.value = true;
}

// Obter Hora do dispositivo （ Sim Hikvision/Dahua/Hikvision ISUP/ONVIF）
const handleGetTime = async () => {
  if (!timeSyncForm.deviceId) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    timeSyncLoading.value = true;
    let res;
    // chama APIs diferentes conforme o tipo de dispositivo
    if (timeSyncForm.deviceType === '7') {
      // dispositivo Hikvision
      res = await getHaiKangDevTime(timeSyncForm.deviceId);
    } else if (timeSyncForm.deviceType === '8') {
      // Dispositivo Hikvision ISUP
      res = await getHaiKangIsupDevTime(timeSyncForm.deviceId);
    } else if (timeSyncForm.deviceType === '9') {
      // dispositivo Dahua
      res = await getDaHuaTime(timeSyncForm.deviceIp);
    } else if (timeSyncForm.deviceType === '5') {
      // Dispositivo ONVIF
      res = await getOnvifDeviceTime(timeSyncForm.deviceId);
    } else {
      proxy.$modal.msgError('Tipo de dispositivo não suportado');
      return;
    }
    timeSyncForm.deviceTime = res.data || '';
    proxy.$modal.msgSuccess('Hora obtida');
  } catch (error) {
    console.error('Falha ao obter a hora do dispositivo:', error);
    proxy.$modal.msgError('Falha ao obter a hora do dispositivo');
  } finally {
    timeSyncLoading.value = false;
  }
}

// Usar a hora atual
const handleSetCurrentTime = () => {
  const now = new Date();
  const year = now.getFullYear();
  const month = String(now.getMonth() + 1).padStart(2, '0');
  const day = String(now.getDate()).padStart(2, '0');
  const hours = String(now.getHours()).padStart(2, '0');
  const minutes = String(now.getMinutes()).padStart(2, '0');
  const seconds = String(now.getSeconds()).padStart(2, '0');
  timeSyncForm.syncTime = `${year}-${month}-${day} ${hours}:${minutes}:${seconds}`;
}

// Hora da execução Sincronizar （ Sim Hikvision/Dahua/Hikvision ISUP/ONVIF）
const handleTimeSync = async () => {
  if (!timeSyncForm.deviceId) {
    proxy.$modal.msgError('O ID do dispositivo é obrigatório');
    return;
  }
  try {
    timeSyncLoading.value = true;
    let response;
    // chama APIs diferentes conforme o tipo de dispositivo
    if (timeSyncForm.deviceType === '7') {
      // dispositivo Hikvision （ apenas Sim Do servidor para o dispositivo ）
      if (!timeSyncForm.syncTime) {
        proxy.$modal.msgError('Selecione a hora de sincronização');
        return;
      }
      response = await setHaiKangDevTime(timeSyncForm.deviceId, timeSyncForm.syncTime);
    } else if (timeSyncForm.deviceType === '8') {
      // Dispositivo Hikvision ISUP
      if (!timeSyncForm.syncTime) {
        proxy.$modal.msgError('Selecione a hora de sincronização');
        return;
      }
      response = await setHaiKangIsupDevTime(timeSyncForm.deviceId, timeSyncForm.syncTime);
    } else if (timeSyncForm.deviceType === '9') {
      // dispositivo Dahua
      if (!timeSyncForm.syncTime) {
        proxy.$modal.msgError('Selecione a hora de sincronização');
        return;
      }
      response = await setDaHuaTime(timeSyncForm.deviceId, timeSyncForm.syncTime, timeSyncForm.syncType);
    } else if (timeSyncForm.deviceType === '5') {
      // Dispositivo ONVIF： direto envia recursivo yyyy-MM-dd HH:mm:ss formato Horário ， por back-end Tratar h área converte troca
      response = await syncOnvifDeviceTime(timeSyncForm.deviceId, timeSyncForm.syncTime);
    } else {
      proxy.$modal.msgError('Tipo de dispositivo não suportado');
      return;
    }
    if (response.code === 200) {
      proxy.$modal.msgSuccess('Hora sincronizada');
      timeSyncDialogVisible.value = false;
    } else {
      proxy.$modal.msgError(response.msg || 'Falha na sincronização de hora');
    }
  } catch (error) {
    console.error('Falha na sincronização de hora:', error);
    proxy.$modal.msgError('Falha na sincronização de hora');
  } finally {
    timeSyncLoading.value = false;
  }
}

// observa a abertura do diálogo de reprodução e carrega a lista de presets
watch(easyPlayerOpen, (newVal) => {
  if (newVal && isPtz.value && isPresetSupported.value) {
    setTimeout(() => {
      loadPresetList();
    }, 500);
  }
});

// Escuta tab Alternar ， quando Alternar e Snapshots h automático carrega dados
watch(tabActiveName, (newVal) => {
  if (newVal === 'snapshots') {
    deviceSnapshotQuery.pageNum = 1;
    getDeviceSnapshotList();
  }
});
</script>

<style lang="scss">
/* lista suspensa Menu estilo - não scoped， usa em teleport e body elemento */
.device-dropdown-menu {
  border-radius: 10px !important;
  border: 1px solid var(--el-border-color-lighter) !important;
  box-shadow: 0 6px 20px rgba(0, 0, 0, 0.08) !important;
  padding: 6px !important;
  min-width: 120px !important;
}

.device-dropdown-menu .el-dropdown-menu__item {
  border-radius: 6px !important;
  margin: 2px 0 !important;
  padding: 10px 14px !important;
  display: flex !important;
  align-items: center !important;
  gap: 8px !important;
  font-size: 14px !important;
  color: var(--el-text-color-primary) !important;
  transition: all 0.2s ease !important;
}

.device-dropdown-menu .el-dropdown-menu__item:hover {
  background-color: var(--el-color-primary-light-9) !important;
  color: var(--el-color-primary) !important;
  transform: translateX(2px) !important;
}

.device-dropdown-menu .el-dropdown-menu__item.is-danger {
  color: var(--el-color-danger) !important;
}

.device-dropdown-menu .el-dropdown-menu__item.is-danger:hover {
  background-color: var(--el-color-danger-light-9) !important;
  color: var(--el-color-danger) !important;
}

.device-dropdown-menu .time-sync-item {
  color: var(--el-color-primary) !important;
  font-weight: 500 !important;
}

.device-dropdown-menu .time-sync-item:hover {
  background-color: var(--el-color-primary-light-9) !important;
}

.device-dropdown-menu .el-dropdown-menu__item .el-icon {
  font-size: 16px !important;
}

/* Atualizar diálogo de progresso estilo */
.refresh-progress-dialog {
  .el-dialog__header {
    padding: 20px 24px 10px;
    border-bottom: 1px solid var(--el-border-color-lighter);
    margin: 0 !important;
  }

  .dialog-header {
    display: flex;
    align-items: center;
    gap: 10px;
  }

  .header-icon {
    animation: rotateIcon 3s linear infinite;
  }

  .header-title {
    font-size: 16px;
    font-weight: 600;
    color: var(--el-text-color-primary);
  }

  .el-dialog__body {
    padding: 24px;
  }

  .refresh-progress-content {
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: 20px;
  }

  .progress-wrapper {
    display: flex;
    justify-content: center;
    animation: pulse 2s ease-in-out infinite;
  }

  .progress-info {
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: 8px;
  }

  .progress-text {
    display: flex;
    align-items: center;
    gap: 6px;
    font-size: 14px;
    color: var(--el-text-color-regular);
    margin: 0;
  }

  .text-icon {
    animation: spin 1.5s linear infinite;
    color: var(--el-color-primary);
  }

  .progress-percentage {
    font-size: 32px;
    font-weight: 700;
    color: var(--el-color-primary);
    margin: 0;
    text-shadow: 0 2px 8px rgba(64, 158, 255, 0.2);
  }

  .progress-tip {
    font-size: 13px;
    color: var(--el-text-color-secondary);
    margin: 0;
    display: flex;
    align-items: center;
    gap: 4px;

    &.success {
      color: var(--el-color-success);
    }

    .success-icon {
      color: var(--el-color-success);
      font-size: 16px;
    }
  }
}

@keyframes rotateIcon {
  from { transform: rotate(0deg); }
  to { transform: rotate(360deg); }
}

@keyframes spin {
  from { transform: rotate(0deg); }
  to { transform: rotate(360deg); }
}

@keyframes pulse {
  0%, 100% { transform: scale(1); }
  50% { transform: scale(1.02); }
}
</style>

<style lang="scss" scoped>
/* ========== base conteúdo player ========== */
.app-container {
  padding: 16px;
  animation: fadeIn 0.4s ease-out;
  max-height: calc(100vh - 32px);
  overflow-y: auto;
}

/* estilização da barra de rolagem */
.app-container::-webkit-scrollbar {
  width: 8px;
  height: 8px;
}

.app-container::-webkit-scrollbar-track {
  background: var(--el-fill-color-lighter);
  border-radius: 4px;
}

.app-container::-webkit-scrollbar-thumb {
  background: var(--el-border-color);
  border-radius: 4px;
  transition: background 0.3s;

  &:hover {
    background: var(--el-text-color-secondary);
  }
}

@keyframes fadeIn {
  from {
    opacity: 0;
    transform: translateY(10px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

.search-box {
  margin-bottom: 16px;
}

/* ========== formulário de busca ========== */
.query-form {
  padding: 10px 15px;
  background: var(--el-bg-color-overlay);
  border-radius: 10px;
  border: 1px solid var(--el-border-color-lighter);
  box-shadow: 0 2px 8px 0 rgba(0, 0, 0, 0.04);
  margin-bottom: 0 !important;
  animation: fadeInUp 0.4s ease-out 0.15s both;
  display: flex;
  flex-wrap: wrap;
  align-items: flex-end;
  gap: 10px;

  :deep(.el-form-item) {
    margin-bottom: 0;
    margin-right: 0;
  }

  :deep(.el-input__wrapper),
  :deep(.el-select .el-input__wrapper) {
    box-shadow: 0 0 0 1px var(--el-border-color-light) inset;
    transition: all 0.3s;

    &:hover,
    &:focus-within {
      box-shadow: 0 0 0 1px var(--el-color-primary-light-5) inset;
    }

    &:focus-within {
      box-shadow: 0 0 0 1px var(--el-color-primary) inset, 0 0 0 3px var(--el-color-primary-light-8);
    }
  }
}

@keyframes fadeInUp {
  from {
    opacity: 0;
    transform: translateY(12px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

.search-btn {
  transition: all 0.3s;

  &:hover {
    transform: translateY(-1px);
    box-shadow: 0 4px 12px var(--el-color-primary-light-7);
  }

  &:active {
    transform: translateY(0);
  }
}

.reset-btn {
  transition: all 0.3s;

  &:hover {
    transform: translateY(-1px);
    box-shadow: 0 4px 12px rgba(0, 0, 0, 0.06);
  }

  &:active {
    transform: translateY(0);
  }
}

/* ========== barra de ferramentas ========== */
.toolbar-row {
  padding: 4px 0;
  animation: fadeInUp 0.4s ease-out 0.2s both;
}

.action-buttons {
  display: flex;
  gap: 12px;
  margin-top: 12px;
  align-items: center;
}

.action-btn {
  transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);

  &:not(:disabled):hover {
    transform: translateY(-2px);
    box-shadow: 0 6px 16px rgba(0, 0, 0, 0.1);
  }

  &:not(:disabled):active {
    transform: translateY(0);
  }

  &:disabled {
    opacity: 0.5;
    cursor: not-allowed;
  }
}

.delete-btn:not(:disabled):hover {
  box-shadow: 0 6px 16px var(--el-color-danger-light-7);
}

/* área dos botões */
.form-actions {
  margin-left: auto !important;
  margin-right: 0 !important;
  padding-left: 16px;
  border-left: 1px solid var(--el-border-color-lighter);
  margin-left: 12px !important;

  .button-group {
    display: flex;
    gap: 12px;
  }
}

.view-switch {
  display: flex;
  align-items: center;
  justify-content: center;
}

.view-switch :deep(.el-radio-group) {
  background: var(--el-fill-color-lighter);
  border-radius: 6px;
  padding: 2px;
  box-shadow: none;
  border: none;
  display: flex;
}

.view-switch :deep(.el-radio-button) {
  margin: 0;
}

.view-switch :deep(.el-radio-button__inner) {
  border: none;
  border-radius: 4px;
  padding: 6px 10px;
  transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
  background: transparent;
  color: var(--el-text-color-secondary);
  font-weight: 500;
  position: relative;
}

.view-switch :deep(.el-radio-button__inner:hover) {
  color: var(--el-color-primary);
  background: var(--el-fill-color-light);
  transform: translateY(-1px);
}

.view-switch :deep(.el-radio-button__orig-radio:checked + .el-radio-button__inner) {
  background: var(--el-bg-color);
  color: var(--el-color-primary);
  box-shadow: 0 2px 6px rgba(0, 0, 0, 0.12);
  transform: translateY(-1px);
}

.view-switch :deep(.el-icon) {
  font-size: 16px;
  vertical-align: middle;
  transition: transform 0.3s cubic-bezier(0.4, 0, 0.2, 1);
}

.view-switch :deep(.el-radio-button__inner:hover .el-icon) {
  transform: scale(1.1);
}

.view-switch :deep(.el-radio-button__orig-radio:checked + .el-radio-button__inner .el-icon) {
  transform: scale(1.15);
}

/* estilo da visão em cartões */
.card-view {
  padding: 8px 0;
}

/* 5 layout de grade em colunas */
.card-grid {
  display: grid;
  grid-template-columns: repeat(5, 1fr);
  gap: 16px;
}

@media (max-width: 1600px) {
  .card-grid { grid-template-columns: repeat(4, 1fr); }
}
@media (max-width: 1200px) {
  .card-grid { grid-template-columns: repeat(3, 1fr); }
}
@media (max-width: 768px) {
  .card-grid { grid-template-columns: repeat(2, 1fr); }
}
@media (max-width: 480px) {
  .card-grid { grid-template-columns: 1fr; }
}

.device-card {
  position: relative;
  background: var(--el-bg-color);
  border: 1px solid var(--el-border-color-lighter);
  border-radius: 16px;
  overflow: hidden;
  transition: all 0.4s cubic-bezier(0.4, 0, 0.2, 1);
  animation: cardFadeIn 0.5s ease-out forwards;
  opacity: 0;
  transform: translateY(16px);
  box-shadow: 
    0 1px 2px rgba(0,0,0,0.04),
    0 4px 8px rgba(0,0,0,0.04),
    0 8px 16px rgba(0,0,0,0.02);
}

.device-card:nth-child(1) { animation-delay: 0.02s; }
.device-card:nth-child(2) { animation-delay: 0.04s; }
.device-card:nth-child(3) { animation-delay: 0.06s; }
.device-card:nth-child(4) { animation-delay: 0.08s; }
.device-card:nth-child(5) { animation-delay: 0.10s; }
.device-card:nth-child(6) { animation-delay: 0.12s; }
.device-card:nth-child(7) { animation-delay: 0.14s; }
.device-card:nth-child(8) { animation-delay: 0.16s; }
.device-card:nth-child(9) { animation-delay: 0.18s; }
.device-card:nth-child(10) { animation-delay: 0.20s; }

@keyframes cardFadeIn {
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

.device-card:hover {
  transform: translateY(-6px);
  box-shadow: var(--el-box-shadow-light);
  border-color: var(--el-color-primary-light-5);
}

.device-card.is-selected {
  border-color: var(--el-color-primary);
  box-shadow: 
    0 0 0 3px var(--el-color-primary-light-9),
    0 8px 24px -4px rgba(var(--el-color-primary-rgb), 0.2),
    0 4px 12px rgba(var(--el-color-primary-rgb), 0.1);
}

/* área do cabeçalho (substitui a área da imagem) */
.card-header-area {
  position: relative;
  padding: 16px;
  background: linear-gradient(135deg, var(--el-color-primary-light-9) 0%, var(--el-fill-color-lighter) 100%);
  border-bottom: 1px solid var(--el-border-color-lighter);
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 10px;
  min-height: 64px;
}

.card-header-area .card-checkbox {
  position: relative;
  top: auto;
  left: auto;
  z-index: 2;
}

.card-header-area .card-checkbox :deep(.el-checkbox__inner) {
  border-radius: 6px;
  width: 18px;
  height: 18px;
  transition: all 0.2s ease;
}

.header-content {
  flex: 1;
  display: flex;
  align-items: center;
  gap: 8px;
  min-width: 0;
}

.header-icon {
  font-size: 20px;
  color: var(--el-color-primary);
  flex-shrink: 0;
  animation: iconPulse 2s ease-in-out infinite;
  filter: drop-shadow(0 0 4px rgba(var(--el-color-primary-rgb), 0.3));
}

@keyframes iconPulse {
  0%, 100% { transform: scale(1); }
  50% { transform: scale(1.15); }
}

.header-title {
  font-size: 14px;
  font-weight: 600;
  color: var(--el-text-color-primary);
  margin: 0;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
  line-height: 1.4;
}

.header-tag {
  flex-shrink: 0;
}

/* área de informações */
.card-info {
  padding: 14px 16px 10px;
}

.info-tags {
  display: flex;
  flex-wrap: wrap;
  gap: 6px;
  margin-bottom: 10px;
}

.info-tag {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  padding: 3px 10px;
  border-radius: 6px;
  background: var(--el-fill-color-lighter);
  border: 1px solid var(--el-border-color-lighter);
  font-size: 11.5px;
  line-height: 1.5;
  backdrop-filter: blur(4px);
  transition: all 0.2s ease;
}

.info-tag:hover {
  border-color: var(--el-color-primary-light-5);
  background: var(--el-color-primary-light-9);
}

.type-tag {
  margin-left: auto;
}

.tag-label {
  color: var(--el-text-color-secondary);
  font-weight: 500;
}

.tag-val {
  color: var(--el-text-color-primary);
  font-weight: 500;
}

/* Canal/nó em linha própria */
.info-channel {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 6px 10px;
  margin-bottom: 10px;
  border-radius: 6px;
  background: var(--el-fill-color-lighter);
  border: 1px solid var(--el-border-color-lighter);
  font-size: 12px;
  transition: all 0.2s ease;
}

.info-channel:hover {
  border-color: var(--el-color-primary-light-5);
  background: var(--el-color-primary-light-9);
}

.channel-label {
  color: var(--el-text-color-secondary);
  font-weight: 500;
  flex-shrink: 0;
}

.channel-val {
  color: var(--el-text-color-primary);
  font-weight: 500;
  flex: 1;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
  text-align: right;
}

.info-footer {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 8px;
}

/* coluna de ações */
.card-toolbar {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 8px;
  padding: 10px 16px 14px;
  border-top: 1px solid var(--el-border-color-lighter);
}

.card-toolbar .el-button.btn-play {
  flex-shrink: 0;
  min-width: 72px;
  box-shadow: 0 2px 8px rgba(var(--el-color-primary-rgb), 0.25) !important;
  transition: all 0.3s ease;
}

.card-toolbar .el-button.btn-play:not(:disabled):hover {
  box-shadow: 0 4px 14px rgba(var(--el-color-primary-rgb), 0.4) !important;
  transform: translateY(-1px);
}

.toolbar-actions {
  display: flex;
  align-items: center;
  gap: 6px;
}

.toolbar-actions .el-button {
  padding: 7px 10px;
  height: auto;
  font-size: 14px;
  transition: all 0.2s ease;
}

.toolbar-actions .el-button:hover {
  transform: scale(1.08);
}

/* otimização do contêiner da tabela */
.table-wrapper {
  background: var(--el-bg-color-overlay);
  border-radius: 10px;
  border: 1px solid var(--el-border-color-lighter);
  box-shadow: 0 2px 8px 0 rgba(0, 0, 0, 0.04);
  overflow: hidden;
  animation: fadeInUp 0.4s ease-out 0.25s both;
  transition: box-shadow 0.3s;
}

.table-wrapper:hover {
  box-shadow: 0 4px 16px 0 rgba(0, 0, 0, 0.06);
}

.custom-table {
  --el-table-header-bg-color: var(--el-fill-color-light);

  :deep(.el-table__header-wrapper) {
    th {
      background-color: var(--el-fill-color-light) !important;
      color: var(--el-text-color-primary);
      font-weight: 600;
      font-size: 13px;
      letter-spacing: 0.3px;
      transition: background-color 0.3s;
    }
  }

  :deep(.el-table__body-wrapper) {
    .el-table__row {
      transition: all 0.25s ease;
      animation: rowFadeIn 0.4s ease-out both;

      @for $i from 1 through 20 {
        &:nth-child(#{$i}) {
          animation-delay: #{$i * 0.03 + 0.25}s;
        }
      }

      &:hover {
        background-color: var(--el-color-primary-light-9) !important;
        transform: scale(1.002);
      }

      &.current-row {
        background-color: var(--el-color-primary-light-9) !important;
      }
    }
  }

  :deep(.el-table__empty-block) {
    padding: 40px 0;
  }
}

@keyframes rowFadeIn {
  from {
    opacity: 0;
    transform: translateX(-10px);
  }
  to {
    opacity: 1;
    transform: translateX(0);
  }
}

/* badge de código */
.id-badge {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  min-width: 28px;
  height: 22px;
  padding: 0 8px;
  background: var(--el-color-primary-light-9);
  color: var(--el-color-primary);
  border-radius: 11px;
  font-size: 12px;
  font-weight: 600;
  transition: all 0.3s;

  .el-table__row:hover & {
    background: var(--el-color-primary-light-8);
    transform: scale(1.05);
  }
}

/* otimização da paginação */
:deep(.el-pagination) {
  padding: 12px 0;
  animation: fadeInUp 0.4s ease-out 0.3s both;
}

:deep(.el-pagination__total) {
  color: var(--el-text-color-secondary);
}

:deep(.el-pagination__sizes) .el-input__wrapper {
  box-shadow: 0 0 0 1px var(--el-border-color-light) inset;
}

:deep(.el-pager li) {
  transition: all 0.3s;
}

:deep(.el-pager li:hover:not(.is-active)) {
  color: var(--el-color-primary);
  transform: translateY(-1px);
}

:deep(.el-pager li.is-active) {
  box-shadow: 0 2px 8px var(--el-color-primary-light-5);
}

/* ========== player diálogo ========== */
.play-dialog {
  :deep(.el-dialog) {
    border-radius: 16px;
    background: var(--el-bg-color-page);
    backdrop-filter: blur(20px);
    border: 1px solid var(--el-border-color-lighter);
    box-shadow: var(--el-box-shadow-light);
    overflow: hidden;
  }

  :deep(.el-dialog__header) {
    padding: 16px 20px;
    margin-right: 0;
    border-bottom: 1px solid var(--el-border-color-lighter);
  }

  :deep(.el-dialog__title) {
    font-size: 15px;
    font-weight: 600;
    color: var(--el-text-color-primary);
  }

  :deep(.el-dialog__headerbtn) {
    top: 14px;
    right: 16px;
    width: 30px;
    height: 30px;
    border-radius: 6px;
    transition: all 0.2s;
  }

  :deep(.el-dialog__headerbtn:hover) {
    background: var(--el-fill-color-light);
  }

  :deep(.el-dialog__close) {
    color: var(--el-text-color-secondary);
    font-size: 18px;
  }

  :deep(.el-dialog__headerbtn:hover .el-dialog__close) {
    color: var(--el-color-primary);
  }

  :deep(.el-dialog__body) {
    padding: 0;
  }
}

.player-container {
  width: 100%;
  display: flex;
  align-items: center;
  justify-content: center;
  background-color: #000;
  position: relative;
}

.player-controls {
  height: 20px;
  width: 100%;
  display: grid;
  grid-template-columns: 140px auto 140px;
  background-color: rgb(0, 0, 0);
}

.player-progress {
  width: 100%;
  height: 8px;
  margin: 6px 0;
  border-radius: 4px;
  border: 1px solid #505050;
  background-color: rgb(56, 56, 56);
  cursor: pointer;
  position: relative;
}

.player-time {
  color: #FFFFFF;
  text-align: center;
  font-size: 14px;
  line-height: 20px;
  display: flex;
  align-items: center;
  justify-content: center;
}

.player-progress-bar {
  width: 100%;
  height: 6px;
  background-color: var(--el-color-primary);
  border-radius: 4px;
  transition: width 0.1s linear;
}

.player-progress-tooltip {
  width: fit-content;
  text-align: center;
  position: absolute;
  top: -35px;
  color: rgb(217, 217, 217);
  font-size: 14px;
  text-shadow: -1px -1px 0 black, 1px -1px 0 black, -1px 1px 0 black, 1px 1px 0 black;
  pointer-events: none;
  white-space: nowrap;
  z-index: 99;
}

.player-toolbar {
  height: 48px;
  background-color: #1a1a1a;
  display: flex;
  justify-content: space-between;
  align-items: center;
  width: 100%;
  padding: 0 16px;
}

.player-toolbar-left,
.player-toolbar-center,
.player-toolbar-right {
  display: flex;
  align-items: center;
}

.toolbar-btn {
  margin-left: 4px;
  background: rgba(255, 255, 255, 0.1);
  border: none;
  color: #fff;
  transition: all 0.2s;

  &:hover {
    background: rgba(255, 255, 255, 0.2);
  }

  &.primary {
    background: var(--el-color-primary);
  }

  &.danger {
    background: rgba(var(--el-color-danger-rgb), 0.2);
  }

  &.speed-btn {
    border-radius: 12px;
    padding: 0 8px;
    height: 24px;
    display: flex;
    align-items: center;
    gap: 2px;
    font-size: 12px;
  }
}

/* ========== Controle PTZ estilo ========== */
.player {
  width: 100%;
  height: 450px;
}

::v-deep(.el-icon) {
  height: auto !important;
}

.control-wrapper {
  position: relative;
  width: 100px;
  height: 100px;
  max-width: 100px;
  max-height: 100px;
  border-radius: 100%;
  margin-top: 24px;
  margin-left: 8px;
  float: left;
}

.control-btn {
  display: flex;
  justify-content: center;
  position: absolute;
  width: 44%;
  height: 44%;
  border-radius: 5px;
  border: 1px solid var(--el-color-primary-light-3);
  box-sizing: border-box;
  transition: all 0.3s linear;
}

.control-btn:hover {
  cursor: pointer;
}

.control-btn .icon {
  width: 100%;
  font-size: 20px;
  color: var(--el-color-primary-light-3);
  display: flex;
  justify-content: center;
  align-items: center;
}

.control-btn .icon:hover {
  cursor: pointer;
}

.control-zoom-btn:hover {
  cursor: pointer;
}

.control-round {
  position: absolute;
  top: 21%;
  left: 21%;
  width: 58%;
  height: 58%;
  background: var(--el-bg-color);
  border-radius: 100%;
}

.control-round-inner {
  position: absolute;
  left: 13%;
  top: 13%;
  display: flex;
  justify-content: center;
  align-items: center;
  width: 70%;
  height: 70%;
  font-size: 40px;
  color: var(--el-color-primary-light-3);
  border: 1px solid var(--el-color-primary-light-3);
  border-radius: 100%;
  transition: all 0.3s linear;
}

.control-inner-btn {
  position: absolute;
  width: 60%;
  height: 60%;
  background: var(--el-fill-color-lighter);
}

.control-top {
  top: -12px;
  left: 27%;
  transform: rotate(-45deg);
  border-radius: 5px 100% 5px 0;
}

.control-top .icon {
  transform: rotate(45deg);
  border-radius: 5px 100% 5px 0;
}

.control-top .control-inner {
  left: -1px;
  bottom: 0;
  border-top: 1px solid var(--el-color-primary-light-3);
  border-right: 1px solid var(--el-color-primary-light-3);
  border-radius: 0 100% 0 0;
}

.control-top .fa {
  transform: rotate(45deg) translateY(-7px);
}

.control-left {
  top: 27%;
  left: -12px;
  transform: rotate(45deg);
  border-radius: 5px 0 5px 100%;
}

.control-left .icon {
  transform: rotate(-45deg);
}

.control-left .control-inner {
  right: -1px;
  top: -1px;
  border-bottom: 1px solid var(--el-color-primary-light-3);
}

/* ========== Informações do dispositivo Dahua estilo do diálogo ========== */
:deep(.glass-dialog.device-info-dialog .el-dialog) {
  border-radius: 20px;
  background: var(--el-bg-color-page);
  backdrop-filter: blur(20px) saturate(1.3);
  -webkit-backdrop-filter: blur(20px) saturate(1.3);
  border: 1px solid var(--el-border-color-lighter);
  box-shadow: var(--el-box-shadow-light);
  overflow: hidden;
  animation: dialogEnter 0.45s cubic-bezier(0.4, 0, 0.2, 1);
}

@keyframes dialogEnter {
  from {
    opacity: 0;
    transform: translateY(-20px) scale(0.96);
  }
  to {
    opacity: 1;
    transform: translateY(0) scale(1);
  }
}

/* cabeçalho */
:deep(.glass-dialog.device-info-dialog .el-dialog__header) {
  padding: 20px 24px 16px;
  margin-right: 0;
  border-bottom: 1px solid var(--el-border-color-lighter);
  position: relative;
}

:deep(.glass-dialog.device-info-dialog .el-dialog__header::after) {
  content: '';
  position: absolute;
  bottom: 0;
  left: 24px;
  width: 60px;
  height: 3px;
  background: linear-gradient(90deg, var(--el-color-primary), var(--el-color-primary-light-5));
  border-radius: 2px;
}

:deep(.glass-dialog.device-info-dialog .el-dialog__title) {
  font-size: 16px;
  font-weight: 600;
  color: var(--el-text-color-primary);
  letter-spacing: 0.3px;
}

:deep(.glass-dialog.device-info-dialog .el-dialog__headerbtn) {
  top: 18px;
  right: 20px;
  width: 32px;
  height: 32px;
  border-radius: 8px;
  transition: all 0.25s cubic-bezier(0.4, 0, 0.2, 1);
}

:deep(.glass-dialog.device-info-dialog .el-dialog__headerbtn:hover) {
  background: var(--el-fill-color-light);
  transform: rotate(90deg);
}

:deep(.glass-dialog.device-info-dialog .el-dialog__close) {
  color: var(--el-text-color-secondary);
  font-size: 20px;
  transition: color 0.25s;
}

:deep(.glass-dialog.device-info-dialog .el-dialog__headerbtn:hover .el-dialog__close) {
  color: var(--el-color-primary);
}

/* principal corpo */
:deep(.glass-dialog.device-info-dialog .el-dialog__body) {
  padding: 0;
}

/* aba estilo */
:deep(.glass-dialog.device-info-dialog .el-tabs) {
  border: none;
}

:deep(.glass-dialog.device-info-dialog .el-tabs--border-card) {
  border: none;
  box-shadow: none;
}

:deep(.glass-dialog.device-info-dialog .el-tabs__header) {
  margin: 0;
  background: var(--el-fill-color-lighter);
  border: none;
  padding: 0 24px;
}

:deep(.glass-dialog.device-info-dialog .el-tabs__nav-wrap::after) {
  display: none;
}

:deep(.glass-dialog.device-info-dialog .el-tabs__nav) {
  border: none;
}

:deep(.glass-dialog.device-info-dialog .el-tabs__item) {
  padding: 14px 20px;
  font-size: 14px;
  font-weight: 500;
  color: var(--el-text-color-secondary);
  border: none;
  background: transparent;
  transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
  position: relative;
}

:deep(.glass-dialog.device-info-dialog .el-tabs__item:hover) {
  color: var(--el-color-primary);
  background: var(--el-fill-color-light);
}

:deep(.glass-dialog.device-info-dialog .el-tabs__item.is-active) {
  color: var(--el-color-primary);
  background: var(--el-bg-color);
  font-weight: 600;
}

:deep(.glass-dialog.device-info-dialog .el-tabs__active-bar) {
  height: 3px;
  background: linear-gradient(90deg, var(--el-color-primary), var(--el-color-primary-light-5));
  border-radius: 2px 2px 0 0;
}

:deep(.glass-dialog.device-info-dialog .el-tabs__content) {
  padding: 24px;
  background: var(--el-bg-color);
}

/* Descrição Lista otimização */
:deep(.glass-dialog.device-info-dialog .el-descriptions) {
  border-radius: 12px;
  overflow: hidden;
  box-shadow: 0 1px 3px rgba(0, 0, 0, 0.04);
  animation: fadeInUp 0.4s ease-out;
}

:deep(.glass-dialog.device-info-dialog .el-descriptions__header) {
  background: var(--el-fill-color-light);
}

:deep(.glass-dialog.device-info-dialog .el-descriptions__label) {
  background: var(--el-fill-color-lighter);
  font-weight: 600;
  color: var(--el-text-color-primary);
  padding: 14px 16px;
}

:deep(.glass-dialog.device-info-dialog .el-descriptions__body .el-descriptions__cell) {
  padding: 14px 16px;
}

/* otimização da tabela */
:deep(.glass-dialog.device-info-dialog .el-table) {
  border-radius: 12px;
  overflow: hidden;
  box-shadow: 0 1px 3px rgba(0, 0, 0, 0.04);
}

:deep(.glass-dialog.device-info-dialog .el-table__header-wrapper th) {
  background: var(--el-fill-color-light) !important;
  font-weight: 600;
  color: var(--el-text-color-primary);
  padding: 14px 0;
}

:deep(.glass-dialog.device-info-dialog .el-table__body-wrapper tr) {
  transition: all 0.25s ease;
}

:deep(.glass-dialog.device-info-dialog .el-table__body-wrapper tr:hover) {
  background-color: var(--el-color-primary-light-9) !important;
}

:deep(.glass-dialog.device-info-dialog .el-table__body-wrapper td) {
  padding: 12px 0;
}

/* Recolher face painel otimização */
:deep(.glass-dialog.device-info-dialog .el-collapse) {
  border: none;
}

:deep(.glass-dialog.device-info-dialog .el-collapse-item) {
  border: 1px solid var(--el-border-color-lighter);
  border-radius: 12px;
  margin-bottom: 12px;
  overflow: hidden;
  transition: all 0.3s ease;
}

:deep(.glass-dialog.device-info-dialog .el-collapse-item:last-child) {
  margin-bottom: 0;
}

:deep(.glass-dialog.device-info-dialog .el-collapse-item:hover) {
  border-color: var(--el-color-primary-light-5);
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.06);
}

:deep(.glass-dialog.device-info-dialog .el-collapse-item__header) {
  padding: 14px 18px;
  background: var(--el-fill-color-lighter);
  font-weight: 600;
  transition: all 0.3s ease;
}

:deep(.glass-dialog.device-info-dialog .el-collapse-item__wrap) {
  background: var(--el-bg-color);
  border: none;
}

:deep(.glass-dialog.device-info-dialog .el-collapse-item__content) {
  padding: 18px;
}

/* formulário otimização */
:deep(.glass-dialog.device-info-dialog .el-form-item) {
  margin-bottom: 20px;
}

:deep(.glass-dialog.device-info-dialog .el-form-item__label) {
  font-weight: 600;
  color: var(--el-text-color-primary);
}

:deep(.glass-dialog.device-info-dialog .el-input__wrapper) {
  border-radius: 10px;
  transition: all 0.3s ease;
}

:deep(.glass-dialog.device-info-dialog .el-select .el-input__wrapper:hover) {
  box-shadow: 0 0 0 1px var(--el-color-primary-light-5) inset;
}

:deep(.glass-dialog.device-info-dialog .el-select .el-input__wrapper.is-focus) {
  box-shadow: 0 0 0 1px var(--el-color-primary) inset, 0 0 0 3px var(--el-color-primary-light-8);
}

/* Botão rodapé Área */
:deep(.glass-dialog.device-info-dialog .dialog-footer) {
  display: flex;
  justify-content: flex-end;
  gap: 12px;
  padding-top: 24px;
  border-top: 1px solid var(--el-border-color-lighter);
  margin-top: 24px;
}

:deep(.glass-dialog.device-info-dialog .dialog-footer .el-button) {
  border-radius: 10px;
  padding: 10px 24px;
  font-weight: 500;
  transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
}

:deep(.glass-dialog.device-info-dialog .dialog-footer .el-button:not(:disabled):hover) {
  transform: translateY(-2px);
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
}

:deep(.glass-dialog.device-info-dialog .dialog-footer .el-button--primary:not(:disabled):hover) {
  box-shadow: 0 4px 14px rgba(var(--el-color-primary-rgb), 0.3);
}

:deep(.glass-dialog.device-info-dialog .dialog-footer .el-button--success:not(:disabled):hover) {
  box-shadow: 0 4px 14px rgba(var(--el-color-success-rgb), 0.3);
}

/* barra de progresso otimização */
:deep(.glass-dialog.device-info-dialog .el-progress-bar__outer) {
  border-radius: 10px;
  background: var(--el-fill-color-lighter);
}

:deep(.glass-dialog.device-info-dialog .el-progress-bar__inner) {
  border-radius: 10px;
}

/* Rótulo otimização */
:deep(.glass-dialog.device-info-dialog .el-tag) {
  border-radius: 8px;
  padding: 6px 12px;
  font-weight: 500;
  font-size: 13px;
}

/* estado vazio otimização */
:deep(.glass-dialog.device-info-dialog .el-empty) {
  padding: 40px 0;
}

/* animação de carregamento */
:deep(.glass-dialog.device-info-dialog .el-loading-mask) {
  border-radius: 12px;
}

/* ajuste para o modo escuro */
@media (prefers-color-scheme: dark) {
  :deep(.glass-dialog.device-info-dialog .el-dialog) {
    border-color: var(--el-border-color);
  }
  
  :deep(.glass-dialog.device-info-dialog .el-dialog__header) {
    border-color: var(--el-border-color);
  }
  
  :deep(.glass-dialog.device-info-dialog .dialog-footer) {
    border-color: var(--el-border-color);
  }
}

.control-left .fa {
  transform: rotate(-45deg) translateX(-7px);
}

.control-right {
  top: 27%;
  right: -12px;
  transform: rotate(45deg);
  border-radius: 5px 100% 5px 0;
}

.control-right .icon {
  transform: rotate(-45deg);
}

.control-right .control-inner {
  left: -1px;
  bottom: -1px;
  border-top: 1px solid var(--el-color-primary-light-3);
  border-right: 1px solid var(--el-color-primary-light-3);
  border-radius: 0 100% 0 0;
}

.control-right .fa {
  transform: rotate(-45deg) translateX(7px);
}

.control-bottom {
  left: 27%;
  bottom: -12px;
  transform: rotate(45deg);
  border-radius: 0 5px 100% 5px;
}

.control-bottom .icon {
  transform: rotate(-45deg);
}

.control-bottom .control-inner {
  top: -1px;
  left: -1px;
  border-bottom: 1px solid var(--el-color-primary-light-3);
  border-right: 1px solid var(--el-color-primary-light-3);
  border-radius: 0 0 100% 0;
}

.control-bottom .fa {
  transform: rotate(-45deg) translateY(7px);
}

.trank {
  width: 100%;
  height: 185px;
  text-align: left;
  padding: 0 10%;
  overflow: auto;
}

.trankInfo {
  width: 100%;
  padding: 0 10%;
}

.ptz-btn-box {
  display: grid;
  grid-template-columns: 1fr 1fr;
  padding: 0 32px;
  height: 48px;
  line-height: 64px;
}

/* ========== formulário Cartão estilo do cartão ========== */
.form-card {
  margin-bottom: 16px;
  background: rgba(255, 255, 255, 0.6);
  backdrop-filter: blur(12px) saturate(1.2);
  -webkit-backdrop-filter: blur(12px) saturate(1.2);
  border: 1px solid rgba(255, 255, 255, 0.4);
  border-radius: 16px;
  box-shadow:
    0 1px 3px rgba(0, 0, 0, 0.03),
    0 4px 12px rgba(0, 0, 0, 0.04),
    0 8px 24px rgba(0, 0, 0, 0.02);
  transition: all 0.3s ease;
  animation: cardEnter 0.5s cubic-bezier(0.4, 0, 0.2, 1) backwards;
}

.form-card:hover {
  box-shadow:
    0 4px 8px rgba(0, 0, 0, 0.05),
    0 8px 24px rgba(0, 0, 0, 0.06),
    0 16px 48px rgba(0, 0, 0, 0.04);
  transform: translateY(-2px);
  border-color: rgba(var(--el-color-primary-rgb), 0.25);
}

.form-card:last-child {
  margin-bottom: 0;
}

@keyframes cardEnter {
  from {
    opacity: 0;
    transform: translateY(16px) scale(0.98);
  }
  to {
    opacity: 1;
    transform: translateY(0) scale(1);
  }
}

:deep(.el-card__header) {
  background: transparent;
  border-bottom: 1px solid rgba(0, 0, 0, 0.04);
  padding: 14px 20px;
}

:deep(.el-card__header span) {
  color: var(--el-text-color-primary) !important;
}

:deep(.el-form-item) {
  margin-bottom: 20px;
}

:deep(.el-input) {
  transition: all 0.2s ease;
}

:deep(.el-input:hover .el-input__wrapper) {
  box-shadow: 0 0 0 1px var(--el-input-border-color, #c0c4cc) inset;
}

:deep(.el-button--primary.is-plain) {
  transition: all 0.2s ease;
}

:deep(.el-button--primary.is-plain:hover) {
  transform: translateY(-1px);
}



:deep(.el-radio-group .el-radio) {
  margin-right: 24px;
}

/* ========== vidro diálogo ========== */
.glass-dialog.device-dialog :deep(.el-dialog) {
  background: rgba(255, 255, 255, 0.78);
  backdrop-filter: blur(20px) saturate(1.3);
  -webkit-backdrop-filter: blur(20px) saturate(1.3);
  border-radius: 20px;
  border: 1px solid rgba(255, 255, 255, 0.4);
  box-shadow:
    0 8px 32px rgba(0, 0, 0, 0.08),
    0 2px 8px rgba(0, 0, 0, 0.04),
    0 0 0 1px rgba(255, 255, 255, 0.5) inset;
  animation: dialogEnter 0.45s cubic-bezier(0.4, 0, 0.2, 1);
}

@keyframes dialogEnter {
  from {
    opacity: 0;
    transform: translateY(-20px) scale(0.96);
  }
  to {
    opacity: 1;
    transform: translateY(0) scale(1);
  }
}

.glass-dialog.device-dialog :deep(.el-dialog__header) {
  border-bottom: 1px solid rgba(0, 0, 0, 0.04);
  padding: 18px 24px;
  margin-right: 0;
}

.glass-dialog.device-dialog :deep(.el-dialog__header .el-dialog__title) {
  color: var(--el-text-color-primary);
  font-weight: 600;
  font-size: 16px;
  letter-spacing: 0.3px;
}

.glass-dialog.device-dialog :deep(.el-dialog__headerbtn) {
  transition: all 0.3s cubic-bezier(0.34, 1.56, 0.64, 1);
}

.glass-dialog.device-dialog :deep(.el-dialog__headerbtn:hover) {
  background: rgba(var(--el-color-primary-rgb), 0.1);
  transform: rotate(90deg) scale(1.1);
}

.glass-dialog.device-dialog :deep(.el-dialog__body) {
  padding: 16px 24px;
}

.glass-dialog.device-dialog :deep(.el-dialog__footer) {
  border-top: 1px solid rgba(0, 0, 0, 0.04);
  padding: 16px 24px;
}

.glass-dialog.device-dialog :deep(.el-dialog__footer .el-button) {
  min-width: 88px;
  transition: all 0.25s cubic-bezier(0.34, 1.56, 0.64, 1);
  height: 36px;
}

.glass-dialog.device-dialog :deep(.el-dialog__footer .el-button--primary:hover) {
  transform: translateY(-2px);
  box-shadow: 0 4px 14px rgba(var(--el-color-primary-rgb), 0.35);
}

.glass-dialog.device-dialog :deep(.el-dialog__footer .el-button:not(.el-button--primary):hover) {
  transform: translateY(-2px);
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.08);
}

/* ========== campo de entrada focus brilho ========== */
.glass-dialog.device-dialog :deep(.el-input__wrapper) {
  transition: all 0.25s ease;
}

.glass-dialog.device-dialog :deep(.el-input__wrapper.is-focus) {
  box-shadow: 0 0 0 1px var(--el-color-primary) inset, 0 0 10px rgba(var(--el-color-primary-rgb), 0.12);
}

/* ========== formulário item(ns) animação de entrada ========== */
.glass-dialog.device-dialog :deep(.el-form-item) {
  animation: formItemEnter 0.4s cubic-bezier(0.4, 0, 0.2, 1) backwards;
}

@keyframes formItemEnter {
  from {
    opacity: 0;
    transform: translateX(-8px);
  }
  to {
    opacity: 1;
    transform: translateX(0);
  }
}

/* ========== ajuste para o modo escuro ========== */
html.dark {
  .query-form {
    border-color: var(--el-border-color);
    box-shadow: 0 2px 12px 0 rgba(0, 0, 0, 0.2);
  }

  .table-wrapper {
    border-color: var(--el-border-color);
    box-shadow: 0 2px 12px 0 rgba(0, 0, 0, 0.2);
  }

  .table-wrapper:hover {
    box-shadow: 0 4px 20px 0 rgba(0, 0, 0, 0.3);
  }

  .custom-table :deep(.el-table__header-wrapper th) {
    background-color: var(--el-bg-color-overlay) !important;
  }

  .custom-table :deep(.el-table__row:hover) {
    background-color: rgba(255, 255, 255, 0.06) !important;
  }

  .custom-table :deep(.el-table__cell),
  .custom-table :deep(.el-table__cell *),
  .custom-table :deep(.el-link),
  .custom-table :deep(.el-link *),
  .custom-table :deep(.el-text),
  .custom-table :deep(.el-text *) {
    color: #ffffff !important;
  }

  .player-toolbar {
    background: linear-gradient(to bottom, #0d0d0d, #1a1a1a);
  }

  /* diálogo do player no modo escuro */
  .play-dialog :deep(.el-dialog) {
    background: var(--el-bg-color-page);
    border-color: var(--el-border-color);
    box-shadow: var(--el-box-shadow-dark);
  }

  .play-dialog :deep(.el-dialog__header) {
    border-bottom-color: var(--el-border-color);
  }

  /* realce do cartão no modo escuro */
  .device-card {
    box-shadow: var(--el-box-shadow-dark);
  }

  .device-card:hover {
    box-shadow: 
      0 4px 8px rgba(0,0,0,0.35),
      0 12px 24px rgba(0,0,0,0.3),
      0 24px 48px rgba(0,0,0,0.2);
    border-color: var(--el-color-primary-light-3);
  }

  .device-card.is-selected {
    border-color: var(--el-color-primary);
    box-shadow:
      0 0 0 3px var(--el-color-primary-light-9),
      0 8px 24px -4px rgba(var(--el-color-primary-rgb), 0.25),
      0 4px 12px rgba(var(--el-color-primary-rgb), 0.15);
  }

  .card-header-area {
    background: linear-gradient(135deg, rgba(var(--el-color-primary-rgb), 0.12) 0%, var(--el-fill-color) 100%);
  }

  /* vidro diálogo modo escuro */
  .glass-dialog.device-dialog :deep(.el-dialog) {
    background: var(--el-bg-color-overlay);
    border-color: var(--el-border-color);
    box-shadow: var(--el-box-shadow-dark);
  }

  /* device/index.vue especial tem modo escuro estilo */
  .glass-dialog.device-dialog :deep(.el-dialog) {
    background: rgba(30, 30, 40, 0.78);
    border-color: rgba(255, 255, 255, 0.08);
    box-shadow:
      0 8px 32px rgba(0, 0, 0, 0.25),
      0 2px 8px rgba(0, 0, 0, 0.15),
      0 0 0 1px rgba(255, 255, 255, 0.05) inset;
  }

  .glass-dialog.device-dialog :deep(.el-dialog__header) {
    border-bottom-color: rgba(255, 255, 255, 0.06);
  }

  .glass-dialog.device-dialog :deep(.el-dialog__footer) {
    border-top-color: rgba(255, 255, 255, 0.06);
  }

  .glass-dialog.device-dialog :deep(.el-input__wrapper.is-focus) {
    box-shadow: 0 0 0 1px var(--el-color-primary) inset, 0 0 12px rgba(var(--el-color-primary-rgb), 0.2);
  }

  .form-card {
    background: rgba(30, 30, 40, 0.55);
    border-color: rgba(255, 255, 255, 0.06);
    box-shadow:
      0 1px 3px rgba(0, 0, 0, 0.2),
      0 4px 12px rgba(0, 0, 0, 0.15),
      0 8px 24px rgba(0, 0, 0, 0.1);
  }

  .form-card:hover {
    box-shadow:
      0 4px 8px rgba(0, 0, 0, 0.25),
      0 8px 24px rgba(0, 0, 0, 0.2),
      0 16px 48px rgba(0, 0, 0, 0.15);
  }

  :deep(.el-card__header) {
    border-bottom-color: rgba(255, 255, 255, 0.06);
  }

  .card-checkbox :deep(.el-checkbox__inner) {
    background: rgba(30, 30, 30, 0.85);
    border-color: rgba(255, 255, 255, 0.4);
  }

  .card-checkbox :deep(.el-checkbox__inner:hover) {
    background: rgba(50, 50, 50, 0.9);
    border-color: rgba(255, 255, 255, 0.6);
  }

  .device-card:hover {
    box-shadow: 
      0 4px 8px rgba(0,0,0,0.35),
      0 12px 24px rgba(0,0,0,0.3),
      0 24px 48px rgba(0,0,0,0.2);
    border-color: var(--el-color-primary-light-3);
  }

  .device-card.is-selected {
    border-color: var(--el-color-primary);
    box-shadow:
      0 0 0 3px var(--el-color-primary-light-9),
      0 8px 24px -4px rgba(var(--el-color-primary-rgb), 0.25),
      0 4px 12px rgba(var(--el-color-primary-rgb), 0.15);
  }
}


:deep(.el-tab-pane) {
  padding-top: 8px;
}

.mb8 {
  margin-bottom: 16px;
}

/* PTZ recurso face painel estilo */
.ptz-function-panel {
  text-align: left;
  height: 100%;
}

.ptz-tabs {
  width: 100%;
  height: 100%;
}

:deep(.ptz-tabs .el-tabs__header) {
  margin-bottom: 0;
}

/* Preset face painel estilo */
.preset-panel {
  padding: 10px;
}

.preset-select {
  width: 100%;
  margin-bottom: 10px;
}

.preset-buttons {
  display: flex;
  gap: 8px;
  margin-bottom: 8px;
}

.preset-buttons .el-button {
  flex: 1;
}

.refresh-btn {
  width: 100%;
  display: flex;
  justify-content: center;
  align-items: center;
  gap: 4px;
}

/* controle face painel estilo */
.control-panel {
  padding: 15px 10px;
  display: flex;
}

.control-btn-on,
.control-btn-off {
  width: 100%;
}

/* área de mídia */
.card-media {
  position: relative;
  width: 100%;
  aspect-ratio: 16 / 9;
  background: linear-gradient(135deg, var(--el-fill-color-lighter) 0%, var(--el-fill-color) 100%);
  overflow: hidden;
}

.media-inner {
  width: 100%;
  height: 100%;
  display: flex;
  align-items: center;
  justify-content: center;
}

/* deixa image-preview / el-image ocupa cheio área de mídia */
.media-inner > * {
  width: 100% !important;
  height: 100% !important;
}

/* sobrescreve ImagePreview interior do componente arredondado ângulo e sombra sombra */
.media-inner :deep(.el-image) {
  border-radius: 0 !important;
  box-shadow: none !important;
}

/* conecta gerencia imagem reduz coloca animação */
.media-inner :deep(.el-image__inner) {
  transition: transform 0.6s cubic-bezier(0.4, 0, 0.2, 1) !important;
}

.media-inner :deep(.el-image__inner:hover) {
  transform: none !important;
}

.device-card:hover .media-inner :deep(.el-image__inner) {
  transform: scale(1.08) !important;
}

.snapshot-placeholder {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  width: 100%;
  height: 100%;
  color: var(--el-text-color-placeholder);
  gap: 6px;
}

.snapshot-placeholder .el-icon {
  font-size: 40px;
  opacity: 0.4;
}

.snapshot-placeholder span {
  font-size: 12px;
}

/* barra de informações em vidro no rodapé */
.media-glass-bar {
  position: absolute;
  bottom: 0;
  left: 0;
  right: 0;
  padding: 12px 14px;
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 10px;
  z-index: 3;
  background: linear-gradient(
    to top,
    rgba(0, 0, 0, 0.65) 0%,
    rgba(0, 0, 0, 0.4) 55%,
    transparent 100%
  );
  backdrop-filter: blur(6px);
  -webkit-backdrop-filter: blur(6px);
}

.card-checkbox {
  position: absolute;
  top: 12px;
  left: 12px;
  z-index: 10;
}

.card-checkbox :deep(.el-checkbox__inner) {
  border-radius: 6px;
  width: 18px;
  height: 18px;
  background: rgba(255, 255, 255, 0.25);
  border-color: rgba(255, 255, 255, 0.5);
  box-shadow: 0 2px 6px rgba(0, 0, 0, 0.15);
  transition: all 0.2s ease;
}

.card-checkbox :deep(.el-checkbox__inner:hover) {
  background: rgba(255, 255, 255, 0.4);
  border-color: rgba(255, 255, 255, 0.7);
}

.card-checkbox :deep(.el-checkbox__input.is-checked .el-checkbox__inner) {
  background-color: var(--el-color-primary);
  border-color: var(--el-color-primary);
}

.card-checkbox :deep(.el-checkbox__inner::after) {
  left: 8px;
  top: 8px;
  border-color: #fff;
}

.bar-device-name {
  flex: 1;
  font-size: 14px;
  font-weight: 600;
  color: #ffffff;
  margin: 0;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
  text-shadow: 0 1px 4px rgba(0, 0, 0, 0.5);
  min-width: 0;
}

/* Status indicador player - Alta para compara envia luz versão */
.status-indicator {
  display: flex;
  align-items: center;
  gap: 5px;
  padding: 4px 10px;
  border-radius: 20px;
  font-size: 11px;
  font-weight: 600;
  flex-shrink: 0;
  letter-spacing: 0.5px;
}

.status-indicator.online {
  background: rgba(103, 194, 58, 0.92);
  color: #ffffff;
  border: 1px solid rgba(255, 255, 255, 0.35);
  animation: statusGlowOnline 3s ease-in-out infinite;
}

.status-indicator.offline {
  background: rgba(245, 108, 108, 0.92);
  color: #ffffff;
  border: 1px solid rgba(255, 255, 255, 0.35);
  animation: statusGlowOffline 4s ease-in-out infinite;
}

.status-dot {
  width: 7px;
  height: 7px;
  border-radius: 50%;
  background: currentColor;
  box-shadow: 0 0 6px currentColor;
}

.status-dot.pulse {
  animation: dotPulse 2s ease-in-out infinite;
}

.status-dot.breathe {
  animation: dotBreathe 3s ease-in-out infinite;
}

@keyframes dotPulse {
  0%, 100% {
    opacity: 1;
    box-shadow: 0 0 4px #fff, 0 0 10px currentColor;
    transform: scale(1);
  }
  50% {
    opacity: 0.85;
    box-shadow: 0 0 10px #fff, 0 0 20px currentColor;
    transform: scale(1.4);
  }
}

@keyframes dotBreathe {
  0%, 100% {
    opacity: 0.5;
    box-shadow: 0 0 2px currentColor;
    transform: scale(1);
  }
  50% {
    opacity: 0.9;
    box-shadow: 0 0 8px currentColor;
    transform: scale(1.25);
  }
}

@keyframes statusGlowOnline {
  0%, 100% {
    box-shadow: 
      0 0 0 1px rgba(103, 194, 58, 0.3),
      0 4px 14px rgba(103, 194, 58, 0.45),
      inset 0 1px 0 rgba(255, 255, 255, 0.3);
  }
  50% {
    box-shadow: 
      0 0 0 1px rgba(103, 194, 58, 0.3),
      0 4px 22px rgba(103, 194, 58, 0.65),
      inset 0 1px 0 rgba(255, 255, 255, 0.3);
  }
}

@keyframes statusGlowOffline {
  0%, 100% {
    box-shadow: 
      0 0 0 1px rgba(245, 108, 108, 0.3),
      0 4px 14px rgba(245, 108, 108, 0.45),
      inset 0 1px 0 rgba(255, 255, 255, 0.3);
  }
  50% {
    box-shadow: 
      0 0 0 1px rgba(245, 108, 108, 0.3),
      0 4px 22px rgba(245, 108, 108, 0.55),
      inset 0 1px 0 rgba(255, 255, 255, 0.3);
  }
}

/* área de informações */
.card-info {
  padding: 14px 16px 10px;
}

.info-tags {
  display: flex;
  flex-wrap: wrap;
  gap: 6px;
  margin-bottom: 10px;
}

.info-tag {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  padding: 3px 10px;
  border-radius: 6px;
  background: var(--el-fill-color-lighter);
  border: 1px solid var(--el-border-color-lighter);
  font-size: 11.5px;
  line-height: 1.5;
  backdrop-filter: blur(4px);
  transition: all 0.2s ease;
}

.info-tag:hover {
  border-color: var(--el-color-primary-light-5);
  background: var(--el-color-primary-light-9);
}

.type-tag {
  margin-left: auto;
}

.tag-label {
  color: var(--el-text-color-secondary);
  font-weight: 500;
}

.tag-val {
  color: var(--el-text-color-primary);
  font-weight: 500;
}

/* Canal isolado 1 linha */
.info-channel {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 6px 10px;
  margin-bottom: 10px;
  border-radius: 6px;
  background: var(--el-fill-color-lighter);
  border: 1px solid var(--el-border-color-lighter);
  font-size: 12px;
  transition: all 0.2s ease;
}

.info-channel:hover {
  border-color: var(--el-color-primary-light-5);
  background: var(--el-color-primary-light-9);
}

.channel-label {
  color: var(--el-text-color-secondary);
  font-weight: 500;
  flex-shrink: 0;
}

.channel-val {
  color: var(--el-text-color-primary);
  font-weight: 500;
  flex: 1;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
  text-align: right;
}

.info-footer {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 8px;
}

.remark {
  font-size: 12px;
  color: var(--el-text-color-secondary);
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
  flex: 1;
  text-align: right;
}

/* coluna de ações */
.card-toolbar {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 8px;
  padding: 10px 16px 14px;
  border-top: 1px solid var(--el-border-color-lighter);
}

.btn-play {
  flex-shrink: 0;
  min-width: 72px;
  box-shadow: 0 2px 8px rgba(64, 158, 255, 0.25);
  transition: all 0.3s ease;
}

.btn-play:not(:disabled):hover {
  box-shadow: 0 4px 14px rgba(var(--el-color-primary-rgb), 0.4);
  transform: translateY(-1px);
}

.toolbar-actions {
  display: flex;
  align-items: center;
  gap: 6px;
}

.toolbar-actions .el-button {
  padding: 7px 10px;
  height: auto;
  font-size: 14px;
  transition: all 0.2s ease;
}

.toolbar-actions .el-button:hover {
  transform: scale(1.08);
}

/* ===== estilo dos botões da visão em cartões - ícone branco ===== */
/* botão Reproduzir */
.card-toolbar .btn-play {
  color: #ffffff !important;
}

.card-toolbar .btn-play .el-icon {
  color: #ffffff !important;
}

/* botões de ação - força a sobrescrita text bg estilo */
.toolbar-actions .el-button--primary,
.toolbar-actions .el-button--primary[text],
.toolbar-actions .el-button--primary[text][bg] {
  color: #ffffff !important;
  background-color: var(--el-color-primary) !important;
  border-color: var(--el-color-primary) !important;
}

.toolbar-actions .el-button--danger,
.toolbar-actions .el-button--danger[text],
.toolbar-actions .el-button--danger[text][bg] {
  color: #ffffff !important;
  background-color: var(--el-color-danger) !important;
  border-color: var(--el-color-danger) !important;
}

.toolbar-actions .el-button--success,
.toolbar-actions .el-button--success[text],
.toolbar-actions .el-button--success[text][bg] {
  color: #ffffff !important;
  background-color: var(--el-color-success) !important;
  border-color: var(--el-color-success) !important;
}

.toolbar-actions .el-button .el-icon {
  color: #ffffff !important;
}

/* no hover, um pouco mais claro */
.toolbar-actions .el-button--primary:hover,
.toolbar-actions .el-button--primary[text]:hover,
.toolbar-actions .el-button--primary[text][bg]:hover {
  background-color: var(--el-color-primary-light-3) !important;
  border-color: var(--el-color-primary-light-3) !important;
  color: #ffffff !important;
}

.toolbar-actions .el-button--primary:hover .el-icon {
  color: #ffffff !important;
}

.toolbar-actions .el-button--danger:hover,
.toolbar-actions .el-button--danger[text]:hover,
.toolbar-actions .el-button--danger[text][bg]:hover {
  background-color: var(--el-color-danger-light-3) !important;
  border-color: var(--el-color-danger-light-3) !important;
  color: #ffffff !important;
}

.toolbar-actions .el-button--danger:hover .el-icon {
  color: #ffffff !important;
}

.toolbar-actions .el-button--success:hover,
.toolbar-actions .el-button--success[text]:hover,
.toolbar-actions .el-button--success[text][bg]:hover {
  background-color: var(--el-color-success-light-3) !important;
  border-color: var(--el-color-success-light-3) !important;
  color: #ffffff !important;
}

.toolbar-actions .el-button--success:hover .el-icon {
  color: #ffffff !important;
}

/* ===== Reproduzir diálogo vidro simulado estado ===== */
.glass-dialog.play-dialog :deep(.el-dialog),
.glass-dialog.access-dialog :deep(.el-dialog) {
  background: rgba(255, 255, 255, 0.78);
  backdrop-filter: blur(20px) saturate(1.3);
  -webkit-backdrop-filter: blur(20px) saturate(1.3);
  border-radius: 20px;
  border: 1px solid rgba(255, 255, 255, 0.4);
  box-shadow:
    0 8px 32px rgba(0, 0, 0, 0.08),
    0 2px 8px rgba(0, 0, 0, 0.04),
    0 0 0 1px rgba(255, 255, 255, 0.5) inset;
  animation: dialogEnter 0.45s cubic-bezier(0.4, 0, 0.2, 1);
}

@keyframes dialogEnter {
  from {
    opacity: 0;
    transform: translateY(-20px) scale(0.96);
  }
  to {
    opacity: 1;
    transform: translateY(0) scale(1);
  }
}

.glass-dialog.play-dialog :deep(.el-dialog__header),
.glass-dialog.access-dialog :deep(.el-dialog__header) {
  border-bottom: 1px solid rgba(0, 0, 0, 0.04);
  padding: 18px 24px;
  margin-right: 0;
}

.glass-dialog.play-dialog :deep(.el-dialog__header .el-dialog__title),
.glass-dialog.access-dialog :deep(.el-dialog__header .el-dialog__title) {
  color: var(--el-text-color-primary);
  font-weight: 600;
  font-size: 16px;
  letter-spacing: 0.3px;
}

.glass-dialog.play-dialog :deep(.el-dialog__headerbtn),
.glass-dialog.access-dialog :deep(.el-dialog__headerbtn) {
  transition: all 0.3s cubic-bezier(0.34, 1.56, 0.64, 1);
}

.glass-dialog.play-dialog :deep(.el-dialog__headerbtn:hover),
.glass-dialog.access-dialog :deep(.el-dialog__headerbtn:hover) {
  background: rgba(var(--el-color-primary-rgb), 0.1);
  transform: rotate(90deg) scale(1.1);
}

.glass-dialog.play-dialog :deep(.el-dialog__body),
.glass-dialog.access-dialog :deep(.el-dialog__body) {
  padding: 16px 24px;
}

.glass-dialog.play-dialog :deep(.el-dialog__footer),
.glass-dialog.access-dialog :deep(.el-dialog__footer) {
  border-top: 1px solid rgba(0, 0, 0, 0.04);
  padding: 16px 24px;
}

/* ===== Reproduzir diálogo interno campo de entrada focus brilho ===== */
.glass-dialog.play-dialog :deep(.el-input__wrapper),
.glass-dialog.access-dialog :deep(.el-input__wrapper) {
  transition: all 0.25s ease;
}

.glass-dialog.play-dialog :deep(.el-input__wrapper.is-focus),
.glass-dialog.access-dialog :deep(.el-input__wrapper.is-focus) {
  box-shadow: 0 0 0 1px var(--el-color-primary) inset, 0 0 10px rgba(var(--el-color-primary-rgb), 0.12);
}

/* ===== Controle PTZ efeito de vidro ===== */
.control-round {
  background: var(--el-bg-color);
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
}

.control-round-inner {
  background: var(--el-bg-color);
  box-shadow: 0 2px 8px rgba(var(--el-color-primary-rgb), 0.1);
}

.control-inner-btn {
  background: var(--el-fill-color-lighter);
}

.control-btn:hover {
  background: rgba(var(--el-color-primary-rgb), 0.06);
  box-shadow: 0 0 12px rgba(var(--el-color-primary-rgb), 0.15);
}

.control-zoom-btn {
  color: var(--el-color-primary-light-3);
  transition: all 0.25s ease;
}

.control-zoom-btn:hover {
  color: var(--el-color-primary);
  transform: scale(1.15);
  filter: drop-shadow(0 0 6px rgba(var(--el-color-primary-rgb), 0.3));
}

/* ===== Preset face painel animação ===== */
.preset-panel {
  animation: panelFadeIn 0.4s cubic-bezier(0.4, 0, 0.2, 1);
}

@keyframes panelFadeIn {
  from {
    opacity: 0;
    transform: translateY(8px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

/* ===== modo escuro ===== */
html.dark .glass-dialog.play-dialog :deep(.el-dialog),
html.dark .glass-dialog.access-dialog :deep(.el-dialog) {
  background: rgba(30, 30, 40, 0.78);
  border-color: rgba(255, 255, 255, 0.08);
  box-shadow:
    0 8px 32px rgba(0, 0, 0, 0.25),
    0 2px 8px rgba(0, 0, 0, 0.15),
    0 0 0 1px rgba(255, 255, 255, 0.05) inset;
}

html.dark .glass-dialog.play-dialog :deep(.el-dialog__header),
html.dark .glass-dialog.access-dialog :deep(.el-dialog__header) {
  border-bottom-color: rgba(255, 255, 255, 0.06);
}

html.dark .glass-dialog.play-dialog :deep(.el-dialog__footer),
html.dark .glass-dialog.access-dialog :deep(.el-dialog__footer) {
  border-top-color: rgba(255, 255, 255, 0.06);
}

html.dark .glass-dialog.play-dialog :deep(.el-input__wrapper.is-focus),
html.dark .glass-dialog.access-dialog :deep(.el-input__wrapper.is-focus) {
  box-shadow: 0 0 0 1px var(--el-color-primary) inset, 0 0 12px rgba(var(--el-color-primary-rgb), 0.2);
}

html.dark .control-round {
  background: var(--el-bg-color);
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.2);
}

html.dark .control-round-inner {
  background: var(--el-bg-color);
  box-shadow: 0 2px 8px rgba(var(--el-color-primary-rgb), 0.15);
}

html.dark .control-inner-btn {
  background: var(--el-fill-color-darker);
}

html.dark .control-btn:hover {
  background: rgba(var(--el-color-primary-rgb), 0.1);
}

/* ===== search-box estilo ===== */
.search-box {
  margin-bottom: 16px;
}

/* ===== formulário de busca otimização estilo ===== */
.query-form {
  padding: 10px 15px;
  background: var(--el-bg-color-overlay);
  border-radius: 10px;
  border: 1px solid var(--el-border-color-lighter);
  box-shadow: 0 2px 8px 0 rgba(0, 0, 0, 0.04);
  margin-bottom: 0 !important;
  animation: fadeInUp 0.4s ease-out 0.15s both;
  display: flex;
  flex-wrap: wrap;
  align-items: flex-end;
  gap: 10px;
}

.query-form :deep(.el-form-item) {
  margin-bottom: 0;
  margin-right: 0;
}

.query-form :deep(.el-input__wrapper),
.query-form :deep(.el-select .el-input__wrapper) {
  box-shadow: 0 0 0 1px var(--el-border-color-light) inset;
  transition: all 0.3s;
}

.query-form :deep(.el-input__wrapper:hover),
.query-form :deep(.el-input__wrapper:focus-within),
.query-form :deep(.el-select .el-input__wrapper:hover),
.query-form :deep(.el-select .el-input__wrapper:focus-within) {
  box-shadow: 0 0 0 1px var(--el-color-primary-light-5) inset;
}

.query-form :deep(.el-input__wrapper:focus-within),
.query-form :deep(.el-select .el-input__wrapper:focus-within) {
  box-shadow: 0 0 0 1px var(--el-color-primary) inset, 0 0 0 3px var(--el-color-primary-light-8);
}

@keyframes fadeInUp {
  from {
    opacity: 0;
    transform: translateY(12px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

.form-actions {
  margin-left: auto !important;
  margin-right: 0 !important;
  padding-left: 16px;
  border-left: 1px solid var(--el-border-color-lighter);
  margin-left: 12px !important;
}

.button-group {
  display: flex;
  gap: 12px;
}

.search-btn {
  transition: all 0.3s;
}

.search-btn:hover {
  transform: translateY(-1px);
  box-shadow: 0 4px 12px var(--el-color-primary-light-7);
}

.search-btn:active {
  transform: translateY(0);
}

.reset-btn {
  transition: all 0.3s;
}

.reset-btn:hover {
  transform: translateY(-1px);
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.06);
}

.reset-btn:active {
  transform: translateY(0);
}

/* ===== otimização do estilo da barra de ferramentas ===== */
.toolbar-row {
  padding: 4px 0;
  animation: fadeInUp 0.4s ease-out 0.2s both;
}

.action-buttons {
  display: flex;
  gap: 12px;
  margin-top: 12px;
  align-items: center;
}

.action-btn {
  transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
}

.action-btn:not(:disabled):hover {
  transform: translateY(-2px);
  box-shadow: 0 6px 16px rgba(0, 0, 0, 0.1);
}

.action-btn:not(:disabled):active {
  transform: translateY(0);
}

.add-btn:hover {
  box-shadow: 0 4px 14px rgba(var(--el-color-primary-rgb), 0.35);
}

.edit-btn:hover {
  box-shadow: 0 4px 12px rgba(103, 194, 58, 0.35);
}

.delete-btn:hover {
  box-shadow: 0 4px 12px rgba(245, 108, 108, 0.35);
}

/* otimização do contêiner da tabela */
.table-wrapper {
  margin-top: 12px;
  background: var(--el-bg-color-overlay);
  border-radius: 10px;
  border: 1px solid var(--el-border-color-lighter);
  box-shadow: 0 2px 8px 0 rgba(0, 0, 0, 0.04);
  overflow: hidden;
  animation: fadeInUp 0.4s ease-out 0.25s both;
  transition: box-shadow 0.3s;
}

.table-wrapper:hover {
  box-shadow: 0 4px 16px 0 rgba(0, 0, 0, 0.06);
}

.custom-table {
  --el-table-header-bg-color: var(--el-fill-color-light);

  :deep(.el-table__header-wrapper) {
    th {
      background-color: var(--el-fill-color-light) !important;
      color: var(--el-text-color-primary);
      font-weight: 600;
      font-size: 13px;
      letter-spacing: 0.3px;
      transition: background-color 0.3s;
    }
  }

  :deep(.el-table__body-wrapper) {
    .el-table__row {
      transition: all 0.25s ease;
      animation: rowFadeIn 0.4s ease-out both;

      &:hover {
        background-color: var(--el-color-primary-light-9) !important;
        transform: scale(1.002);
      }

      &.current-row {
        background-color: var(--el-color-primary-light-9) !important;
      }
    }
  }

  :deep(.el-table__empty-block) {
    padding: 40px 0;
  }
}

@keyframes rowFadeIn {
  from {
    opacity: 0;
    transform: translateX(-10px);
  }
  to {
    opacity: 1;
    transform: translateX(0);
  }
}

/* badge de código */
.id-badge {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  min-width: 28px;
  height: 22px;
  padding: 0 8px;
  background: var(--el-color-primary-light-9);
  color: var(--el-color-primary);
  border-radius: 11px;
  font-size: 12px;
  font-weight: 600;
  transition: all 0.3s;

  .el-table__row:hover & {
    background: var(--el-color-primary-light-8);
    transform: scale(1.05);
  }
}

/* otimização da paginação */
:deep(.el-pagination) {
  padding: 12px 0;
  animation: fadeInUp 0.4s ease-out 0.3s both;
}

:deep(.el-pagination__total) {
  color: var(--el-text-color-secondary);
}

:deep(.el-pagination__sizes) .el-input__wrapper {
  box-shadow: 0 0 0 1px var(--el-border-color-light) inset;
}

:deep(.el-pager li) {
  transition: all 0.3s;
}

:deep(.el-pager li:hover:not(.is-active)) {
  color: var(--el-color-primary);
  transform: translateY(-1px);
}

:deep(.el-pager li.is-active) {
  box-shadow: 0 2px 8px var(--el-color-primary-light-5);
}

/* ===== ajuste para o modo escuro ===== */
html.dark {
  .query-form {
    border-color: var(--el-border-color);
    box-shadow: 0 2px 12px 0 rgba(0, 0, 0, 0.2);
  }

  .form-actions {
    border-left-color: rgba(255, 255, 255, 0.08);
  }

  .table-wrapper {
    border-color: var(--el-border-color);
    box-shadow: 0 2px 12px 0 rgba(0, 0, 0, 0.2);
  }

  .table-wrapper:hover {
    box-shadow: 0 4px 20px 0 rgba(0, 0, 0, 0.3);
  }

  .custom-table :deep(.el-table__header-wrapper th) {
    background-color: var(--el-bg-color-overlay) !important;
  }

  .custom-table :deep(.el-table__row:hover) {
    background-color: rgba(255, 255, 255, 0.06) !important;
  }

  .custom-table :deep(.el-table__cell),
  .custom-table :deep(.el-table__cell *),
  .custom-table :deep(.el-link),
  .custom-table :deep(.el-link *),
  .custom-table :deep(.el-text),
  .custom-table :deep(.el-text *) {
    color: #ffffff !important;
  }
}

/* ===== formulário verifica centro Informações estilo ===== */
.core-info {
  padding: 8px 0;
  margin-bottom: 8px;
}

/* ===== Expandir/recebe inicia Botão estilo ===== */
.expand-toggle {
  display: flex;
  justify-content: center;
  margin: 8px 0 16px 0;
  padding: 8px 0;
  border-top: 1px dashed var(--el-border-color-lighter);
}

.expand-toggle .el-button {
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 13px;
  transition: all 0.3s ease;
}

.expand-toggle .el-button:hover {
  transform: translateY(-1px);
}

.expand-toggle .el-icon {
  transition: transform 0.3s ease;
}

.table-actions {
  display: flex;
  align-items: center;
  gap: 6px;
  justify-content: center;
  flex-wrap: wrap;
}

.table-actions .el-button {
  padding: 7px 10px;
  height: auto;
  font-size: 14px;
  transition: all 0.2s ease;
}

.table-actions .el-button:hover {
  transform: scale(1.08);
}

.table-actions .el-button .el-icon {
  color: #ffffff !important;
}

.table-actions .el-button--primary,
.table-actions .el-button--primary[text],
.table-actions .el-button--primary[text][bg] {
  color: #ffffff !important;
  background-color: var(--el-color-primary) !important;
  border-color: var(--el-color-primary) !important;
}

.table-actions .el-button--success,
.table-actions .el-button--success[text],
.table-actions .el-button--success[text][bg] {
  color: #ffffff !important;
  background-color: var(--el-color-success) !important;
  border-color: var(--el-color-success) !important;
}

.table-actions .el-button--danger,
.table-actions .el-button--danger[text],
.table-actions .el-button--danger[text][bg] {
  color: #ffffff !important;
  background-color: var(--el-color-danger) !important;
  border-color: var(--el-color-danger) !important;
}

.table-actions .el-button--info,
.table-actions .el-button--info[text],
.table-actions .el-button--info[text][bg] {
  color: #ffffff !important;
  background-color: var(--el-color-info) !important;
  border-color: var(--el-color-info) !important;
}

/* ===== Alta nível configuração Área estilo ===== */
.advanced-config {
  padding: 16px;
  background: var(--el-fill-color-lighter);
  border-radius: 12px;
  border: 1px solid var(--el-border-color-lighter);
  animation: slideDown 0.3s ease-out;
}

@keyframes slideDown {
  from {
    opacity: 0;
    transform: translateY(-10px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

/* ===== configuração min área estilo ===== */
.config-section {
  margin-bottom: 20px;
}

.config-section:last-child {
  margin-bottom: 0;
}

.config-section .section-title {
  font-size: 14px;
  font-weight: 600;
  color: var(--el-text-color-primary);
  margin-bottom: 12px;
  padding-bottom: 8px;
  border-bottom: 1px solid var(--el-border-color-lighter);
  display: flex;
  align-items: center;
  gap: 6px;
}

.config-section .section-title::before {
  content: '';
  width: 4px;
  height: 14px;
  background: var(--el-color-primary);
  border-radius: 2px;
}

/* ===== responsivo distribui escopo otimização ===== */
@media (max-width: 768px) {
  .query-form {
    padding: 8px 10px;
  }
  
  .form-actions {
    padding-left: 10px;
    margin-left: 8px !important;
  }
  
  .button-group {
    gap: 8px;
  }
  
  .action-buttons {
    gap: 8px;
    flex-wrap: wrap;
  }
  
  .advanced-config {
    padding: 12px;
  }
}

/* ===== ajuste para o modo escuro - formulário estilo ===== */
html.dark {
  .expand-toggle {
    border-top-color: rgba(255, 255, 255, 0.08);
  }
  
  .advanced-config {
    background: rgba(255, 255, 255, 0.03);
    border-color: rgba(255, 255, 255, 0.08);
  }
  
  .config-section .section-title {
    border-bottom-color: rgba(255, 255, 255, 0.06);
  }
}

/* ========== Informações do dispositivo instrumento tabela painel Alta nível estilo ========== */
.device-info-dashboard {
  padding: 4px;
}

/* instrumento tabela painel cabeçalho */
.dashboard-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 20px;
  padding: 0 4px;
  animation: fadeInDown 0.5s cubic-bezier(0.4, 0, 0.2, 1) both;
}

@keyframes fadeInDown {
  from {
    opacity: 0;
    transform: translateY(-12px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

.dashboard-title {
  display: flex;
  align-items: center;
  gap: 10px;
  font-size: 16px;
  font-weight: 600;
  color: var(--el-text-color-primary);
}

.dashboard-title .dashboard-icon {
  width: 36px;
  height: 36px;
  border-radius: 10px;
  background: linear-gradient(135deg, var(--el-color-primary) 0%, var(--el-color-primary-light-3) 100%);
  color: #fff;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 18px;
  box-shadow: 0 4px 12px rgba(var(--el-color-primary-rgb), 0.3);
  animation: iconFloat 3s ease-in-out infinite;
}

@keyframes iconFloat {
  0%, 100% { transform: translateY(0); }
  50% { transform: translateY(-3px); }
}

.dashboard-badge {
  display: flex;
  align-items: center;
  gap: 6px;
  padding: 6px 14px;
  border-radius: 20px;
  background: var(--el-fill-color-lighter);
  border: 1px solid var(--el-border-color-lighter);
  font-size: 13px;
  font-weight: 500;
  color: var(--el-text-color-secondary);
  transition: all 0.3s ease;
}

.dashboard-badge:hover {
  border-color: var(--el-color-primary-light-5);
  background: var(--el-color-primary-light-9);
  color: var(--el-color-primary);
  transform: translateY(-1px);
}

/* Cartão cartão grade */
.info-cards-grid {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 14px;
}

.info-cards-grid.cols-3 {
  grid-template-columns: repeat(3, 1fr);
}

@media (max-width: 768px) {
  .info-cards-grid,
  .info-cards-grid.cols-3 {
    grid-template-columns: repeat(2, 1fr);
    gap: 10px;
  }
}

@media (max-width: 480px) {
  .info-cards-grid,
  .info-cards-grid.cols-3 {
    grid-template-columns: 1fr;
  }
}

/* Informações Cartão cartão */
.info-card {
  position: relative;
  display: flex;
  align-items: center;
  gap: 14px;
  padding: 16px 18px;
  border-radius: 14px;
  background: var(--el-bg-color-overlay);
  border: 1px solid var(--el-border-color-lighter);
  overflow: hidden;
  animation: cardPopIn 0.5s cubic-bezier(0.4, 0, 0.2, 1) both;
  transition: all 0.35s cubic-bezier(0.4, 0, 0.2, 1);
  cursor: default;
}

@keyframes cardPopIn {
  from {
    opacity: 0;
    transform: translateY(16px) scale(0.96);
  }
  to {
    opacity: 1;
    transform: translateY(0) scale(1);
  }
}

.info-card:hover {
  transform: translateY(-4px) scale(1.01);
  box-shadow: 0 12px 28px rgba(0, 0, 0, 0.08);
  border-color: transparent;
}

/* brilho efeito */
.info-card-glow {
  position: absolute;
  top: -50%;
  right: -50%;
  width: 100%;
  height: 100%;
  border-radius: 50%;
  opacity: 0;
  transition: opacity 0.4s ease;
  pointer-events: none;
  filter: blur(24px);
}

.info-card:hover .info-card-glow {
  opacity: 0.12;
}

/* Cartão cartão Ícone */
.info-card-icon {
  width: 44px;
  height: 44px;
  border-radius: 12px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 20px;
  flex-shrink: 0;
  transition: all 0.35s cubic-bezier(0.4, 0, 0.2, 1);
  color: #fff;
}

.info-card:hover .info-card-icon {
  transform: scale(1.1) rotate(-4deg);
  box-shadow: 0 6px 16px rgba(0, 0, 0, 0.15);
}

/* Cartão cartão Conteúdo */
.info-card-content {
  flex: 1;
  min-width: 0;
  z-index: 1;
}

.info-card-label {
  font-size: 12px;
  font-weight: 500;
  color: var(--el-text-color-secondary);
  margin-bottom: 4px;
  transition: color 0.3s ease;
}

.info-card:hover .info-card-label {
  color: var(--el-text-color-primary);
}

.info-card-value {
  font-size: 15px;
  font-weight: 600;
  color: var(--el-text-color-primary);
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
  transition: all 0.3s ease;
}

.info-card:hover .info-card-value {
  transform: translateX(2px);
}

/* cor do tema - primary */
.info-card.primary .info-card-icon {
  background: linear-gradient(135deg, #409eff 0%, #79bbff 100%);
  box-shadow: 0 4px 12px rgba(64, 158, 255, 0.3);
}
.info-card.primary .info-card-glow { background: #409eff; }
.info-card.primary:hover { border-color: rgba(64, 158, 255, 0.3); }

/* cor do tema - success */
.info-card.success .info-card-icon {
  background: linear-gradient(135deg, #67c23a 0%, #95d475 100%);
  box-shadow: 0 4px 12px rgba(103, 194, 58, 0.3);
}
.info-card.success .info-card-glow { background: #67c23a; }
.info-card.success:hover { border-color: rgba(103, 194, 58, 0.3); }

/* cor do tema - warning */
.info-card.warning .info-card-icon {
  background: linear-gradient(135deg, #e6a23c 0%, #f3d19e 100%);
  box-shadow: 0 4px 12px rgba(230, 162, 60, 0.3);
}
.info-card.warning .info-card-glow { background: #e6a23c; }
.info-card.warning:hover { border-color: rgba(230, 162, 60, 0.3); }

/* cor do tema - danger */
.info-card.danger .info-card-icon {
  background: linear-gradient(135deg, #f56c6c 0%, #fab6b6 100%);
  box-shadow: 0 4px 12px rgba(245, 108, 108, 0.3);
}
.info-card.danger .info-card-glow { background: #f56c6c; }
.info-card.danger:hover { border-color: rgba(245, 108, 108, 0.3); }

/* cor do tema - info */
.info-card.info .info-card-icon {
  background: linear-gradient(135deg, #909399 0%, #c8c9cc 100%);
  box-shadow: 0 4px 12px rgba(144, 147, 153, 0.3);
}
.info-card.info .info-card-glow { background: #909399; }
.info-card.info:hover { border-color: rgba(144, 147, 153, 0.3); }

/* cor do tema - purple */
.info-card.purple .info-card-icon {
  background: linear-gradient(135deg, #8e44ad 0%, #bb8fce 100%);
  box-shadow: 0 4px 12px rgba(142, 68, 173, 0.3);
}
.info-card.purple .info-card-glow { background: #8e44ad; }
.info-card.purple:hover { border-color: rgba(142, 68, 173, 0.3); }

/* cor do tema - teal */
.info-card.teal .info-card-icon {
  background: linear-gradient(135deg, #1abc9c 0%, #76d7c4 100%);
  box-shadow: 0 4px 12px rgba(26, 188, 156, 0.3);
}
.info-card.teal .info-card-glow { background: #1abc9c; }
.info-card.teal:hover { border-color: rgba(26, 188, 156, 0.3); }

/* cor do tema - orange */
.info-card.orange .info-card-icon {
  background: linear-gradient(135deg, #e67e22 0%, #f5b041 100%);
  box-shadow: 0 4px 12px rgba(230, 126, 34, 0.3);
}
.info-card.orange .info-card-glow { background: #e67e22; }
.info-card.orange:hover { border-color: rgba(230, 126, 34, 0.3); }

/* cor do tema - pink */
.info-card.pink .info-card-icon {
  background: linear-gradient(135deg, #e84393 0%, #fd79a8 100%);
  box-shadow: 0 4px 12px rgba(232, 67, 147, 0.3);
}
.info-card.pink .info-card-glow { background: #e84393; }
.info-card.pink:hover { border-color: rgba(232, 67, 147, 0.3); }

/* cor do tema - cyan */
.info-card.cyan .info-card-icon {
  background: linear-gradient(135deg, #00bcd4 0%, #4dd0e1 100%);
  box-shadow: 0 4px 12px rgba(0, 188, 212, 0.3);
}
.info-card.cyan .info-card-glow { background: #00bcd4; }
.info-card.cyan:hover { border-color: rgba(0, 188, 212, 0.3); }

/* cor do tema - lime */
.info-card.lime .info-card-icon {
  background: linear-gradient(135deg, #cddc39 0%, #dce775 100%);
  box-shadow: 0 4px 12px rgba(205, 220, 57, 0.3);
}
.info-card.lime .info-card-glow { background: #cddc39; }
.info-card.lime:hover { border-color: rgba(205, 220, 57, 0.3); }

/* cor do tema - indigo */
.info-card.indigo .info-card-icon {
  background: linear-gradient(135deg, #3f51b5 0%, #7986cb 100%);
  box-shadow: 0 4px 12px rgba(63, 81, 181, 0.3);
}
.info-card.indigo .info-card-glow { background: #3f51b5; }
.info-card.indigo:hover { border-color: rgba(63, 81, 181, 0.3); }

/* ========== aba Conteúdo face painel sistema 1 estilo ========== */
.tab-content-wrapper {
  position: relative;
  padding: 24px 20px 20px;
  animation: fadeInUp 0.4s cubic-bezier(0.4, 0, 0.2, 1) both;
  overflow: hidden;
}

/* diálogo de parâmetros do terminal conteúdo player */
.terminal-params-dialog-wrapper {
  position: relative;
  padding: 24px 20px 20px;
  animation: fadeInUp 0.4s cubic-bezier(0.4, 0, 0.2, 1) both;
  overflow: hidden;
}

/* Parâmetros do terminal tabela conteúdo player */
.terminal-params-table-wrapper {
  max-height: 300px;
  overflow-y: auto;
  border: 1px solid var(--el-border-color);
  border-radius: 4px;
}

.terminal-params-table-wrapper::-webkit-scrollbar {
  width: 8px;
}

.terminal-params-table-wrapper::-webkit-scrollbar-track {
  background: var(--el-fill-color-lighter);
  border-radius: 4px;
}

.terminal-params-table-wrapper::-webkit-scrollbar-thumb {
  background: var(--el-border-color);
  border-radius: 4px;
  transition: background 0.3s;
}

.terminal-params-table-wrapper::-webkit-scrollbar-thumb:hover {
  background: var(--el-text-color-secondary);
}

.tab-content-wrapper::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  height: 3px;
  background: linear-gradient(90deg, var(--el-color-primary), var(--el-color-primary-light-3), var(--el-color-success-light-3), var(--el-color-primary));
  background-size: 200% 100%;
  animation: gradientFlow 3s linear infinite;
  border-radius: 2px 2px 0 0;
}

@keyframes gradientFlow {
  0% { background-position: 0% 50%; }
  100% { background-position: 200% 50%; }
}

/* face painel cabeçalho */
.panel-header {
  display: flex;
  align-items: center;
  gap: 10px;
  margin-bottom: 20px;
  padding-bottom: 14px;
  border-bottom: 1px solid var(--el-border-color-lighter);
  animation: fadeInDown 0.45s ease both;
}

.panel-header .el-icon {
  width: 32px;
  height: 32px;
  border-radius: 10px;
  background: linear-gradient(135deg, var(--el-color-primary) 0%, var(--el-color-primary-light-3) 100%);
  color: #fff;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 16px;
  box-shadow: 0 4px 10px rgba(var(--el-color-primary-rgb), 0.25);
}

.panel-header span {
  font-size: 15px;
  font-weight: 600;
  color: var(--el-text-color-primary);
}

/* min trecho Título */
.panel-section-title {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 14px;
  font-weight: 600;
  color: var(--el-text-color-primary);
  margin-bottom: 14px;
  padding-left: 10px;
  position: relative;
  animation: fadeInLeft 0.4s ease both;
}

.panel-section-title::before {
  content: '';
  position: absolute;
  left: 0;
  top: 50%;
  transform: translateY(-50%);
  width: 3px;
  height: 14px;
  background: linear-gradient(180deg, var(--el-color-primary), var(--el-color-primary-light-5));
  border-radius: 2px;
}

@keyframes fadeInLeft {
  from {
    opacity: 0;
    transform: translateX(-8px);
  }
  to {
    opacity: 1;
    transform: translateX(0);
  }
}

/* dados formulário estilização */
.data-form {
  padding: 4px;
}

.data-form .el-form-item {
  margin-bottom: 18px;
  animation: formItemEnter 0.4s cubic-bezier(0.4, 0, 0.2, 1) both;
}

.data-form .el-form-item:nth-child(1) { animation-delay: 0.05s; }
.data-form .el-form-item:nth-child(2) { animation-delay: 0.10s; }
.data-form .el-form-item:nth-child(3) { animation-delay: 0.15s; }
.data-form .el-form-item:nth-child(4) { animation-delay: 0.20s; }
.data-form .el-form-item:nth-child(5) { animation-delay: 0.25s; }
.data-form .el-form-item:nth-child(6) { animation-delay: 0.30s; }
.data-form .el-form-item:nth-child(7) { animation-delay: 0.35s; }
.data-form .el-form-item:nth-child(8) { animation-delay: 0.40s; }
.data-form .el-form-item:nth-child(9) { animation-delay: 0.45s; }
.data-form .el-form-item:nth-child(10) { animation-delay: 0.50s; }

.data-form .el-form-item__label {
  font-weight: 600;
  color: var(--el-text-color-primary);
}

/* diálogo de informações do dispositivo tabela realce */
:deep(.glass-dialog.device-info-dialog .el-table) {
  border-radius: 12px;
  overflow: hidden;
  box-shadow: 0 1px 4px rgba(0, 0, 0, 0.06);
  animation: fadeInUp 0.5s ease both;
}

:deep(.glass-dialog.device-info-dialog .el-table__header-wrapper th) {
  background: linear-gradient(180deg, var(--el-fill-color-light) 0%, var(--el-fill-color) 100%) !important;
  font-weight: 600;
  color: var(--el-text-color-primary);
  padding: 14px 0;
  font-size: 13px;
  letter-spacing: 0.3px;
}

:deep(.glass-dialog.device-info-dialog .el-table__body-wrapper tr) {
  transition: all 0.25s ease;
}

:deep(.glass-dialog.device-info-dialog .el-table__body-wrapper tr:hover) {
  background-color: var(--el-color-primary-light-9) !important;
  transform: scale(1.002);
}

:deep(.glass-dialog.device-info-dialog .el-table__body-wrapper td) {
  padding: 12px 0;
  transition: all 0.2s ease;
}

/* Descrição Lista realce */
:deep(.glass-dialog.device-info-dialog .el-descriptions) {
  border-radius: 12px;
  overflow: hidden;
  box-shadow: 0 1px 4px rgba(0, 0, 0, 0.06);
  animation: fadeInUp 0.5s ease both;
}

:deep(.glass-dialog.device-info-dialog .el-descriptions__label) {
  background: linear-gradient(180deg, var(--el-fill-color-lighter) 0%, var(--el-fill-color) 100%);
  font-weight: 600;
  color: var(--el-text-color-primary);
  padding: 14px 16px;
  transition: all 0.3s ease;
}

:deep(.glass-dialog.device-info-dialog .el-descriptions__body .el-descriptions__cell) {
  padding: 14px 16px;
  transition: all 0.2s ease;
}

:deep(.glass-dialog.device-info-dialog .el-descriptions__row:hover .el-descriptions__cell) {
  background-color: var(--el-color-primary-light-9);
}

/* Recolher face painel realce */
:deep(.glass-dialog.device-info-dialog .el-collapse) {
  border: none;
  animation: fadeInUp 0.5s ease both;
}

:deep(.glass-dialog.device-info-dialog .el-collapse-item) {
  border: 1px solid var(--el-border-color-lighter);
  border-radius: 12px;
  margin-bottom: 12px;
  overflow: hidden;
  transition: all 0.3s ease;
  box-shadow: 0 1px 3px rgba(0, 0, 0, 0.04);
}

:deep(.glass-dialog.device-info-dialog .el-collapse-item:last-child) {
  margin-bottom: 0;
}

:deep(.glass-dialog.device-info-dialog .el-collapse-item:hover) {
  border-color: var(--el-color-primary-light-5);
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.08);
  transform: translateY(-1px);
}

:deep(.glass-dialog.device-info-dialog .el-collapse-item__header) {
  padding: 14px 18px;
  background: linear-gradient(180deg, var(--el-fill-color-lighter) 0%, var(--el-fill-color) 100%);
  font-weight: 600;
  font-size: 14px;
  transition: all 0.3s ease;
}

:deep(.glass-dialog.device-info-dialog .el-collapse-item__wrap) {
  background: var(--el-bg-color);
  border: none;
}

:deep(.glass-dialog.device-info-dialog .el-collapse-item__content) {
  padding: 18px;
}

/* campo de entrada realce */
:deep(.glass-dialog.device-info-dialog .el-input__wrapper) {
  border-radius: 10px;
  transition: all 0.3s ease;
}

:deep(.glass-dialog.device-info-dialog .el-input__wrapper.is-focus) {
  box-shadow: 0 0 0 1px var(--el-color-primary) inset, 0 0 10px rgba(var(--el-color-primary-rgb), 0.12);
}

/* Rótulo realce */
:deep(.glass-dialog.device-info-dialog .el-tag) {
  border-radius: 8px;
  padding: 6px 12px;
  font-weight: 500;
  font-size: 13px;
  transition: all 0.3s ease;
}

:deep(.glass-dialog.device-info-dialog .el-tag:hover) {
  transform: translateY(-1px);
  box-shadow: 0 4px 10px rgba(0, 0, 0, 0.08);
}

/* barra de progresso realce */
:deep(.glass-dialog.device-info-dialog .el-progress-bar__outer) {
  border-radius: 10px;
  background: var(--el-fill-color-lighter);
}

:deep(.glass-dialog.device-info-dialog .el-progress-bar__inner) {
  border-radius: 10px;
  transition: width 0.6s cubic-bezier(0.4, 0, 0.2, 1);
}

/* estado vazio realce - Alta nível define calcula */
:deep(.glass-dialog.device-info-dialog .el-empty) {
  padding: 60px 0 50px;
  animation: emptyAppear 0.6s cubic-bezier(0.4, 0, 0.2, 1) both;
  position: relative;
  overflow: hidden;
}

@keyframes emptyAppear {
  from {
    opacity: 0;
    transform: translateY(20px) scale(0.96);
  }
  to {
    opacity: 1;
    transform: translateY(0) scale(1);
  }
}

/* fundo cenário monta decora arredondado */
:deep(.glass-dialog.device-info-dialog .el-empty::before) {
  content: '';
  position: absolute;
  top: 50%;
  left: 50%;
  transform: translate(-50%, -55%);
  width: 140px;
  height: 140px;
  background: radial-gradient(circle, var(--el-color-primary-light-8) 0%, transparent 70%);
  border-radius: 50%;
  opacity: 0.5;
  animation: emptyAura 4s ease-in-out infinite;
  pointer-events: none;
  z-index: 0;
}

:deep(.glass-dialog.device-info-dialog .el-empty::after) {
  content: '';
  position: absolute;
  top: 50%;
  left: 50%;
  transform: translate(-50%, -55%);
  width: 200px;
  height: 200px;
  background: radial-gradient(circle, var(--el-color-primary-light-9) 0%, transparent 60%);
  border-radius: 50%;
  opacity: 0.3;
  animation: emptyAura 4s ease-in-out infinite 1s;
  pointer-events: none;
  z-index: 0;
}

@keyframes emptyAura {
  0%, 100% {
    transform: translate(-50%, -55%) scale(1);
    opacity: 0.5;
  }
  50% {
    transform: translate(-50%, -55%) scale(1.3);
    opacity: 0.2;
  }
}

/* Ícone realce */
:deep(.glass-dialog.device-info-dialog .el-empty__image) {
  position: relative;
  z-index: 1;
  filter: drop-shadow(0 6px 16px rgba(var(--el-color-primary-rgb), 0.2));
  animation: emptyFloat 3s ease-in-out infinite;
}

/* para SVG Ícone acima cor */
:deep(.glass-dialog.device-info-dialog .el-empty__image svg) {
  fill: url(#emptyGradient) !important;
}

:deep(.glass-dialog.device-info-dialog .el-empty__image svg path) {
  fill: var(--el-color-primary-light-3) !important;
  opacity: 0.7;
}

@keyframes emptyFloat {
  0%, 100% {
    transform: translateY(0) rotate(0deg);
  }
  33% {
    transform: translateY(-10px) rotate(1deg);
  }
  66% {
    transform: translateY(-4px) rotate(-1deg);
  }
}

/* texto realce */
:deep(.glass-dialog.device-info-dialog .el-empty__description) {
  position: relative;
  z-index: 1;
  margin-top: 24px;
  font-size: 15px;
  font-weight: 500;
  color: var(--el-text-color-secondary);
  letter-spacing: 0.8px;
  text-shadow: 0 1px 2px rgba(0, 0, 0, 0.04);
}

/* rodapé monta decora Ponto */
:deep(.glass-dialog.device-info-dialog .el-empty__description::after) {
  content: '';
  display: block;
  width: 24px;
  height: 3px;
  background: linear-gradient(90deg, transparent, var(--el-color-primary-light-5), transparent);
  border-radius: 2px;
  margin: 16px auto 0;
  animation: emptyLine 2s ease-in-out infinite;
}

@keyframes emptyLine {
  0%, 100% {
    opacity: 0.4;
    transform: scaleX(1);
  }
  50% {
    opacity: 0.8;
    transform: scaleX(1.3);
  }
}

/* Atenção Aviso realce */
:deep(.glass-dialog.device-info-dialog .el-alert) {
  border-radius: 12px;
  animation: shakeIn 0.5s cubic-bezier(0.4, 0, 0.2, 1) both;
}

@keyframes shakeIn {
  from {
    opacity: 0;
    transform: translateX(-10px);
  }
  to {
    opacity: 1;
    transform: translateX(0);
  }
}

/* ajuste para o modo escuro */
html.dark {
  .info-card {
    background: rgba(255, 255, 255, 0.04);
    border-color: rgba(255, 255, 255, 0.06);
  }
  
  .info-card:hover {
    background: rgba(255, 255, 255, 0.06);
    box-shadow: 0 12px 28px rgba(0, 0, 0, 0.25);
  }
  
  .dashboard-badge {
    background: rgba(255, 255, 255, 0.04);
    border-color: rgba(255, 255, 255, 0.06);
  }
  
  .dashboard-badge:hover {
    background: rgba(var(--el-color-primary-rgb), 0.12);
  }

  .panel-header {
    border-bottom-color: rgba(255, 255, 255, 0.06);
  }

  .panel-section-title::before {
    background: linear-gradient(180deg, var(--el-color-primary-light-3), var(--el-color-primary-light-5));
  }

  :deep(.glass-dialog.device-info-dialog .el-descriptions__label) {
    background: linear-gradient(180deg, rgba(255,255,255,0.04) 0%, rgba(255,255,255,0.02) 100%);
  }

  :deep(.glass-dialog.device-info-dialog .el-collapse-item__header) {
    background: linear-gradient(180deg, rgba(255,255,255,0.04) 0%, rgba(255,255,255,0.02) 100%);
  }

  :deep(.glass-dialog.device-info-dialog .el-table__header-wrapper th) {
    background: linear-gradient(180deg, rgba(255,255,255,0.04) 0%, rgba(255,255,255,0.02) 100%) !important;
  }
}

/* === GB28181 Atualizar dispositivos diálogo de progresso - centraliza Versão === */
:deep(.refresh-progress-dialog .el-dialog__body) {
  padding: 0;
}

.refresh-progress-center {
  padding: 36px 24px 28px;
  display: flex;
  flex-direction: column;
  align-items: center;
  background: #fff;
  border-radius: 12px;
}

.refresh-header {
  display: flex;
  align-items: center;
  gap: 10px;
  margin-bottom: 28px;
}

.refresh-icon-wrapper {
  width: 42px;
  height: 42px;
  border-radius: 10px;
  background: var(--el-color-primary);
  display: flex;
  align-items: center;
  justify-content: center;
  box-shadow: 0 4px 12px rgba(var(--el-color-primary-rgb), 0.25);
}

.refresh-icon {
  color: #fff;
  font-size: 22px;
}

.refresh-icon.spinning {
  animation: spin 1s linear infinite;
}

@keyframes spin {
  from { transform: rotate(0deg); }
  to { transform: rotate(360deg); }
}

.refresh-title {
  margin: 0;
  font-size: 18px;
  font-weight: 600;
  color: #303133;
}

.progress-circle-wrapper {
  position: relative;
  margin-bottom: 28px;
}

.progress-circle-wrapper :deep(.el-progress-circle__path) {
  transition: stroke-dashoffset 0.3s ease;
}

.progress-percent {
  position: absolute;
  top: 50%;
  left: 50%;
  transform: translate(-50%, -50%);
  display: flex;
  align-items: baseline;
  gap: 2px;
}

.percent-num {
  font-size: 36px;
  font-weight: 700;
  line-height: 1;
  color: var(--el-color-primary);
}

.percent-unit {
  font-size: 18px;
  font-weight: 600;
  color: #909399;
}

.refresh-steps {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
  margin-bottom: 20px;
  width: 100%;
}

.step-item {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 6px;
  opacity: 0.4;
  transition: all 0.3s ease;
}

.step-item.active {
  opacity: 1;
}

.step-item.completed {
  opacity: 1;
}

.step-icon {
  font-size: 20px;
  color: #c0c4cc;
  transition: all 0.3s ease;
}

.step-item.active .step-icon,
.step-item.completed .step-icon {
  color: var(--el-color-primary);
}

.step-item.completed .step-icon {
  color: #67c23a;
}

.step-text {
  font-size: 12px;
  color: #909399;
  font-weight: 500;
  white-space: nowrap;
}

.step-item.active .step-text,
.step-item.completed .step-text {
  color: #606266;
}

.step-divider {
  width: 32px;
  height: 2px;
  background: #e4e7ed;
  border-radius: 1px;
  transition: all 0.3s ease;
}

.refresh-tip {
  text-align: center;
  padding-top: 4px;
}

.tip-content {
  margin: 0;
  font-size: 13px;
  color: #909399;
  font-weight: 400;
}

/* Configuração do dispositivo estilo do diálogo */
.device-config-dialog {
  :deep(.el-dialog__body) {
    padding: 20px 24px;
  }
}

.device-config-header {
  margin-bottom: 20px;
}

.device-info-row {
  display: flex;
  flex-wrap: wrap;
  gap: 16px 24px;
}

.device-info-item {
  font-size: 14px;
  color: var(--el-text-color-regular);
}

.query-form {
  position: relative;
  margin-bottom: 0;
  padding: 14px 20px 14px 18px !important;
  background: var(--el-bg-color) !important;
  border-radius: 10px !important;
  border: 1px solid var(--el-border-color-lighter) !important;
  box-shadow: 0 2px 12px rgba(0, 0, 0, 0.06) !important;
  overflow: hidden;

  &::before {
    content: '';
    position: absolute;
    left: 0;
    top: 12px;
    bottom: 12px;
    width: 3px;
    background: linear-gradient(to bottom, var(--el-color-primary), var(--el-color-primary-light-5));
    border-radius: 0 3px 3px 0;
  }

  :deep(.el-form-item) {
    margin-bottom: 0;
  }

  :deep(.el-form-item__label) {
    font-weight: 500;
    color: var(--el-text-color-primary);
    padding-right: 10px;
  }

  .query-actions {
    display: flex;
    align-items: center;
    gap: 8px;
    width: 100%;
  }

  :deep(.el-button--primary) {
    height: 34px;
    padding: 0 18px;
    font-size: 13px;
    font-weight: 500;
    border-radius: 6px;
    transition: all 0.25s ease;
    flex-shrink: 0;

    &:not(:disabled):hover {
      transform: translateY(-1px);
      box-shadow: 0 6px 16px rgba(64, 158, 255, 0.4);
    }

    &:not(:disabled):active {
      transform: translateY(0);
    }

    .el-icon {
      font-size: 14px;
      margin-right: 4px;
    }
  }

  :deep(.el-button.is-link) {
    height: 34px;
    padding: 0 8px;
    font-size: 13px;
    font-weight: 400;
    flex-shrink: 0;

    &:not(.is-disabled):hover {
      color: var(--el-color-danger);
    }
  }

  :deep(.el-select) {
    width: 100%;

    .el-input__wrapper {
      height: 34px;
      border-radius: 6px;
      box-shadow: 0 0 0 1px var(--el-border-color) inset;
      transition: all 0.2s ease;

      &:hover {
        box-shadow: 0 0 0 1px var(--el-border-color-hover) inset;
      }

      &.is-focus {
        box-shadow: 0 0 0 1px var(--el-color-primary) inset !important;
      }
    }

    .el-input__inner {
      font-size: 13px;
    }
  }
}

.config-content {
  max-height: 520px;
  overflow-y: auto;
  padding: 4px;
  background: var(--el-fill-color-lighter);
  border-radius: 8px;
}

.config-collapse {
  :deep(.el-collapse-item__header) {
    background: var(--el-bg-color);
    border-radius: 6px;
    margin-bottom: 8px;
    padding-left: 16px;
    padding-right: 16px;
    border: 1px solid var(--el-border-color-lighter);
    transition: all 0.3s ease;

    &:hover {
      background: var(--el-fill-color-light);
      border-color: var(--el-border-color);
    }
  }

  :deep(.el-collapse-item__wrap) {
    border: none;
    border-radius: 6px;
    margin-bottom: 8px;
    background: transparent;
  }

  :deep(.el-collapse-item__content) {
    padding: 0;
  }
}

.collapse-title {
  display: flex;
  align-items: center;
  width: 100%;
}

.title-icon {
  color: var(--el-color-primary);
  font-size: 18px;
  margin-right: 8px;
}

.title-text {
  font-size: 15px;
  font-weight: 600;
  color: var(--el-text-color-primary);
}

.config-card {
  background: var(--el-bg-color);
  border-radius: 8px;
  padding: 20px;
  margin-bottom: 8px;
  border: 1px solid var(--el-border-color-lighter);
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.04);
}

.config-form {
  margin-bottom: 16px;
}

.config-actions {
  display: flex;
  justify-content: flex-end;
  padding-top: 12px;
  border-top: 1px solid var(--el-border-color-lighter);
}

.dialog-footer {
  display: flex;
  justify-content: flex-end;
  gap: 12px;
}

/* estilização da barra de rolagem */
.config-content::-webkit-scrollbar {
  width: 6px;
}

.config-content::-webkit-scrollbar-track {
  background: var(--el-fill-color-lighter);
  border-radius: 3px;
}

.config-content::-webkit-scrollbar-thumb {
  background: var(--el-border-color);
  border-radius: 3px;

  &:hover {
    background: var(--el-text-color-secondary);
  }
}

/* Snapshots botões de ação estilo */
.snapshot-actions .el-button {
  transition: all 0.2s ease;
}

.snapshot-actions .el-button:hover {
  transform: scale(1.08);
}

/* força os ícones em branco */
.snapshot-actions .el-button .el-icon {
  color: #ffffff !important;
}

.snapshot-actions .el-button--success,
.snapshot-actions .el-button--success[text],
.snapshot-actions .el-button--success[text][bg] {
  color: #ffffff !important;
  background-color: var(--el-color-success) !important;
  border-color: var(--el-color-success) !important;
}

/* ========== Status do armazenamento Cartão estilo do cartão ========== */
.storage-state-card {
  background: linear-gradient(135deg, #f5f7fa 0%, #fff 100%);
  border-radius: 12px;
  padding: 20px;
  margin-bottom: 16px;
  border: 1px solid var(--el-border-color-lighter);
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.06);
  transition: all 0.3s ease;
  
  &:last-child {
    margin-bottom: 0;
  }
  
  &:hover {
    box-shadow: 0 4px 16px rgba(0, 0, 0, 0.1);
    transform: translateY(-2px);
  }
}

.storage-state-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 16px;
}

.storage-state-name {
  font-size: 16px;
  font-weight: 600;
  color: var(--el-text-color-primary);
}

.storage-stats {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 16px;
  margin-bottom: 20px;
}

.stat-item {
  text-align: center;
  padding: 12px;
  background: rgba(255, 255, 255, 0.8);
  border-radius: 8px;
}

.stat-label {
  display: block;
  font-size: 13px;
  color: var(--el-text-color-secondary);
  margin-bottom: 6px;
}

.stat-value {
  display: block;
  font-size: 18px;
  font-weight: 600;
  color: var(--el-color-primary);
}

.storage-progress {
  margin-bottom: 12px;
}

.storage-updated {
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 13px;
  color: var(--el-text-color-secondary);
  padding-top: 12px;
  border-top: 1px dashed var(--el-border-color-lighter);
}

/* ========== Protocolo de rede Cartão estilo do cartão ========== */
.protocol-cards {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
  gap: 16px;
}

.protocol-card {
  display: flex;
  align-items: center;
  gap: 16px;
  padding: 20px;
  background: linear-gradient(135deg, #f5f7fa 0%, #fff 100%);
  border-radius: 12px;
  border: 1px solid var(--el-border-color-lighter);
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.06);
  transition: all 0.3s ease;
  
  &:hover {
    box-shadow: 0 4px 16px rgba(0, 0, 0, 0.1);
    transform: translateY(-2px);
  }
}

.protocol-icon {
  width: 56px;
  height: 56px;
  border-radius: 12px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 28px;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
  flex-shrink: 0;
  
  &.http {
    background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  }
  
  &.https {
    background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
  }
  
  &.rtsp {
    background: linear-gradient(135deg, #4facfe 0%, #00f2fe 100%);
  }
}

.protocol-info {
  flex: 1;
  min-width: 0;
}

.protocol-name {
  font-size: 18px;
  font-weight: 600;
  color: var(--el-text-color-primary);
  margin-bottom: 10px;
}

.protocol-details {
  display: flex;
  flex-wrap: wrap;
  gap: 12px;
  align-items: center;
}

.detail-item {
  display: flex;
  align-items: center;
  gap: 4px;
  font-size: 14px;
  color: var(--el-text-color-secondary);
  
  .el-icon {
    font-size: 14px;
  }
}

.snapshot-actions .el-button--danger,
.snapshot-actions .el-button--danger[text],
.snapshot-actions .el-button--danger[text][bg] {
  color: #ffffff !important;
  background-color: var(--el-color-danger) !important;
  border-color: var(--el-color-danger) !important;
}
</style>

