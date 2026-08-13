package com.ruoyi.gb28181.api.common.enums;

import org.dom4j.Element;
import org.springframework.util.ObjectUtils;


/**
 * @author gaofuwang
 * @date 2023/01/18/ 10:09:00
 * @since 1.0
 */
public enum DeviceControlType {

    /**
     * 云台控制
     * 上下左右，预置位，扫描，辅助功能，巡航
     */
    PTZ("PTZCmd","Controle PTZ"),
    /**
     * 远程启动
     */
    TELE_BOOT("TeleBoot","Inicialização remota"),
    /**
     * 录像控制
     */
    RECORD("RecordCmd","Controle de gravação"),
    /**
     * 布防撤防
     */
    GUARD("GuardCmd","Armar/desarmar"),
    /**
     * 告警控制
     */
    ALARM("AlarmCmd","alarme controle"),
    /**
     * 强制关键帧
     */
    I_FRAME("IFameCmd","força controla fecha chave quadro"),
    /**
     * 拉框放大
     */
    DRAG_ZOOM_IN("DragZoomIn","puxa campo Ampliar"),
    /**
     * 拉框缩小
     */
    DRAG_ZOOM_OUT("DragZoomOut","puxa campo Reduzir"),
    /**
     * 看守位
     */
    HOME_POSITION("HomePosition","Posição de vigília");

    private final String val;

    private final String desc;

    DeviceControlType(String val, String desc) {
        this.val = val;
        this.desc = desc;
    }

    public String getVal() {
        return val;
    }

    public String getDesc() {
        return desc;
    }

    public static DeviceControlType typeOf(Element rootElement) {
        for (DeviceControlType item : DeviceControlType.values()) {
            if (!ObjectUtils.isEmpty(rootElement.element(item.val)) || !ObjectUtils.isEmpty(rootElement.elements(item.val))) {
                return item;
            }
        }
        return null;
    }
}
