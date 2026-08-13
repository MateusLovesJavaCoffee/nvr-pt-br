package com.ruoyi.qs.domain;

import lombok.Getter;

/**
 * 收录行业编码
 */
public enum IndustryCodeTypeEnum {
    SOCIAL_SECURITY_ROAD("00", "Segurança pública - via pública", "vias urbanas, comércio, áreas públicas e áreas críticas"),
    SOCIAL_SECURITY_COMMUNITY("01", "Segurança pública - comunidade", "condomínios, edifícios e afins"),
    SOCIAL_SECURITY__INTERNAL("02", "Segurança pública - interno ", "prédios administrativos e salas de custódia"),
    SOCIAL_SECURITY_OTHER("03", "Segurança pública - outros", ""),
    TRAFFIC_ROAD("04", "Trânsito - via pública ", "vias arteriais, rodovias federais e monitoramento de tráfego"),
    TRAFFIC_BAYONET("05", "Trânsito - ponto de fiscalização", "cruzamentos, “radar eletrônico”, postos e praças de pedágio"),
    TRAFFIC_INTERNAL("06", "Trânsito - interno", "prédios administrativos de trânsito"),
    TRAFFIC_OTHER("07", "Trânsito - outros", ""),
    CITY_MANAGEMENT("08", "Gestão urbana", ""),
    HEALTH_ENVIRONMENTAL_PROTECTION("09", "Saúde e meio ambiente", ""),
    COMMODITY_INSPECTION_CUSTOMHOUSE("10", "Aduana e inspeção comercial", ""),
    EDUCATION_SECTOR("11", "Educação", ""),
    CIVIL_AVIATION("12", "Aviação civil", ""),
    RAILWAY("13", "Ferrovias", ""),
    SHIPPING("14", "Navegação", ""),
    AGRICULTURE_FORESTRY_ANIMAL_HUSBANDRY_FISHING("40", "Agricultura, silvicultura, pecuária e pesca", ""),
    MINING("41", "Mineração", ""),
    MANUFACTURING_INDUSTRY("42", "Indústria", ""),
    ELECTRICITY_HEAT_GAS_AND_WATER_PRODUCTION_AND_SUPPLY("43", "Energia, gás e saneamento", ""),
    CONSTRUCTION("44", "Construção civil", ""),
    WHOLESALE_AND_RETAIL("45", "Comércio atacadista e varejista", ""),
    ;

    /**
     * 接入类型码
     */
    @Getter
    private String name;

    /**
     * 名称
     */
    @Getter
    private String code;

    /**
     * 备注
     */
    @Getter
    private String notes;

    IndustryCodeTypeEnum(String code, String name, String notes) {
        this.name = name;
        this.code = code;
        this.notes = notes;
    }
}
