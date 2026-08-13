package com.ruoyi.qs.domain;

/**
 * 收录行业编码
 */
public enum NetworkIdentificationTypeEnum {
    PUBLIC_SECURITY_VIDEO_TRANSMISSION_NETWORK("0", "Rede de transmissão de vídeo da segurança pública"),
    PUBLIC_SECURITY_VIDEO_TRANSMISSION_NETWORK2("1", "Rede de transmissão de vídeo da segurança pública"),
    INDUSTRY_SPECIFIC_NETWORK("2", "Rede privada setorial"),
    POLITICAL_AND_LEGAL_INFORMATION_NETWORK("3", "Rede de informação judiciária"),
    PUBLIC_SECURITY_MOBILE_INFORMATION_NETWORK("4", "Rede móvel da segurança pública"),
    PUBLIC_SECURITY_INFORMATION_NETWORK("5", "Rede de informação da segurança pública"),
    ELECTRONIC_GOVERNMENT_EXTRANET("6", "Rede externa de governo eletrônico"),
    PUBLIC_NETWORKS_SUCH_AS_THE_INTERNET("7", "Internet e outras redes públicas"),
    Dedicated_Line("8", "专线"),
    RESERVE("9", "Reservado"),
    ;

    /**
     * 接入类型码
     */
    private String name;

    /**
     * 名称
     */
    private String code;


    NetworkIdentificationTypeEnum(String code, String name) {
        this.name = name;
        this.code = code;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getCode() {
        return code;
    }

    public void setCode(String code) {
        this.code = code;
    }

}
