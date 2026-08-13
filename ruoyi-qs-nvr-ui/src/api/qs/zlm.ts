import request from '@/utils/request'
import {MediaInfo, MediaServer, PullConfig, RTPServerParam, Snap, StreamContent} from "@/types/api";
import {AjaxResult} from "@/types";

// reprodução por pull do stream
export function streamPullPlay(data: PullConfig): Promise<AjaxResult<StreamContent>> {
    return request({
        url: '/zlm/streamPullPlay',
        method: 'post',
        data,
        timeout: 20000
    })
}

// Parar reprodução por pull do stream
export function stopStreamPullPlay(data: PullConfig) {
    return request({
        url: '/zlm/stopStreamPullPlay',
        method: 'post',
        data,
        timeout: 20000
    })
}

// Obter Snapshot
export function getSnap(data: Snap) {
    return request({
        url: '/zlm/getSnap',
        method: 'post',
        data,
        timeout: 20000
    })
}

// rtp Reproduzir
export function rtpPlay(data: RTPServerParam): Promise<AjaxResult<StreamContent>> {
    return request({
        url: '/zlm/rtpPlay',
        method: 'post',
        data,
        timeout: 20000
    })
}

// Parar rtp Reproduzir
export function stopRtpPlay(data: RTPServerParam) {
    return request({
        url: '/zlm/stopRtpPlay',
        method: 'post',
        data,
        timeout: 20000
    })
}

// Dahua Reprodução
export function rtpPlayback(data: RTPServerParam): Promise<AjaxResult<StreamContent>> {
    return request({
        url: '/zlm/rtpPlayback',
        method: 'post',
        data,
        timeout: 20000
    })
}

// Parar Dahua Reprodução
export function stopRtpPlayback(data: RTPServerParam) {
    return request({
        url: '/zlm/stopRtpPlayback',
        method: 'post',
        data,
        timeout: 20000
    })
}

// ONVIF Reprodução reprodução por pull do stream
export function onvifPlayback(data: any): Promise<AjaxResult<StreamContent>> {
    return request({
        url: '/zlm/onvifPlayback',
        method: 'post',
        data,
        timeout: 20000
    })
}

// Parar ONVIF reprodução por pull do stream
export function stopOnvifPlayback(data: any) {
    return request({
        url: '/zlm/stopStreamPullPlay',
        method: 'post',
        data,
        timeout: 20000
    })
}


// Obter Stream Servidor de mídia player Lista
export function getMediaServerList(): Promise<AjaxResult<MediaServer[]>> {
    return request({
        url: '/zlm/list',
        method: 'get',
    })
}

// Remover Stream Servidor de mídia
export function delMediaServer(id: string) {
    return request({
        url: '/zlm/delete/' + id,
        method: 'delete',
    })
}

// Salvar Stream Servidor de mídia
export function saveMediaServer(data: MediaServer) {
    return request({
        url: '/zlm/save',
        method: 'post',
        data
    })
}

// testa testa Stream Servidor de mídia
export function checkMediaServer(ip: string, port: number, secret: string, type: string) {
    return request({
        url: '/zlm/check',
        method: 'get',
        params: {
            ip,
            port,
            secret,
            type,
        }
    })
}

// Obter Stream Servidor de mídia
export function getMediaServer(id: string): Promise<AjaxResult<MediaServer>> {
    return request({
        url: '/zlm/one/' + id,
        method: 'get',
    })
}

// Obter Stream Informações
export function getMediaInfo(app: string, stream: string, mediaServerId: string): Promise<AjaxResult<MediaInfo>> {
    return request({
        url: '/zlm/media_info',
        method: 'get',
        params: {
            app,
            stream,
            mediaServerId,
        }
    })
}

// carrega Arquivo forma Endereço de reprodução
export function loadRecord(id: string): Promise<AjaxResult<StreamContent>> {
    return request({
        url: '/zlm/loadRecord/' + id,
        method: 'get',
    })
}

// encerra o stream do arquivo e monta o endereço de reprodução
export function closeStreams(id: string): Promise<AjaxResult> {
    return request({
        url: '/zlm/closeStreams/' + id,
        method: 'get',
    })
}

/**
 * Obter Carga Informações
 */
export function getMediaLoad(): Promise<AjaxResult> {
    return request({
        url: '/zlm/server/media_server/load',
        method: 'get',
    })
}

/**
 * Reiniciar Stream mídia
 */
export function restartServer(id): Promise<AjaxResult> {
    return request({
        url: '/zlm/restartServer/' + id,
        method: 'get',
    })
}

/**
 * obtém todos os servidores de mídia online
 */
export function getAllOnlineMediaServe(): Promise<AjaxResult> {
    return request({
        url: '/zlm/getAllOnlineMediaServe',
        method: 'get',
    })
}

/**
 * Gerar envia Endereço do stream
 */
export function getStreamPushAddress(id: number, callId: string): Promise<AjaxResult> {
    return request({
        url: '/zlm/getStreamPushAddress/' + id,
        method: 'get',
        params: {
            callId
        }
    })
}

/**
 * envia Stream Reproduzir
 */
export function streamPullPush(id: number): Promise<AjaxResult> {
    return request({
        url: '/zlm/streamPullPush',
        method: 'get',
        params: {
            id
        }
    })
}

/**
 * gb28181 Reproduzir
 */
export function startGb28181Play(id: number): Promise<AjaxResult<StreamContent>> {
    return request({
        url: '/zlm/startGb28181Play/' + id,
        method: 'get',
    })
}

/**
 * gb28181 Parar Ponto reproduz
 */
export function stopGb28181Play(id: number): Promise<AjaxResult> {
    return request({
        url: '/zlm/stopGb28181Play/' + id,
        method: 'get',
    })
}

/**
 * gb28181 Reprodução
 */
export function startGb28181Playback(id: number, startTime: string, endTime: string): Promise<AjaxResult<StreamContent>> {
    return request({
        url: '/zlm/startGb28181Playback/' + id,
        method: 'get',
        params: { startTime, endTime },
        timeout: 20000
    })
}

/**
 * gb28181 Parar Reprodução
 */
export function stopGb28181Playback(id: number): Promise<AjaxResult> {
    return request({
        url: '/zlm/stopGb28181Playback/' + id,
        method: 'get',
    })
}

/**
 * jt1078 Reproduzir
 */
export function startJt1078Play(id: number): Promise<AjaxResult<StreamContent>> {
    return request({
        url: '/zlm/startJt1078Play/' + id,
        method: 'get',
    })
}

/**
 * jt1078 Parar Ponto reproduz
 */
export function stopJt1078Play(id: number): Promise<AjaxResult> {
    return request({
        url: '/zlm/stopJt1078Play/' + id,
        method: 'get',
    })
}
