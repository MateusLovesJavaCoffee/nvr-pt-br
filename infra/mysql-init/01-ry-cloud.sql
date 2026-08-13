USE `ry-cloud`;
/*
 Navicat Premium Data Transfer

 Source Server         : local
 Source Server Type    : MySQL
 Source Server Version : 50744
 Source Host           : 127.0.0.1:3306
 Source Schema         : ry-cloud

 Target Server Type    : MySQL
 Target Server Version : 50744
 File Encoding         : 65001

 Date: 31/05/2026 21:53:34
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for gen_table
-- ----------------------------
DROP TABLE IF EXISTS `gen_table`;
CREATE TABLE `gen_table`  (
  `table_id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT 'Código',
  `table_name` varchar(200) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'Nome da tabela',
  `table_comment` varchar(500) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'Descrição da tabela',
  `sub_table_name` varchar(64) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Tabela filha relacionada',
  `sub_table_fk_name` varchar(64) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Chave estrangeira da tabela filha',
  `class_name` varchar(100) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'Nome da classe de entidade',
  `tpl_category` varchar(200) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT 'crud' COMMENT 'usa modo painel （crud único tabela Ações tree árvore tabela Ações ）',
  `tpl_web_type` varchar(30) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'Dispositivo modo painel tipo (element-ui Modelo element-plus Modelo ）',
  `package_name` varchar(100) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Pacote de destino',
  `module_name` varchar(30) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Nome do módulo',
  `business_name` varchar(30) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Nome da funcionalidade',
  `function_name` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Descrição da funcionalidade',
  `function_author` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Gerar recurso Autor',
  `gen_type` char(1) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '0' COMMENT 'Forma de geração （0zip Arquivo .zip 1 Caminho personalizado ）',
  `gen_path` varchar(200) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '/' COMMENT 'Gerar caminho （ não preenche Padrão item(ns) item caminho ）',
  `options` varchar(1000) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'seu ele Gerar Opção',
  `create_by` varchar(64) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'Criado por',
  `create_time` datetime NULL DEFAULT NULL COMMENT 'Criado em',
  `update_by` varchar(64) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'quem atualizou',
  `update_time` datetime NULL DEFAULT NULL COMMENT 'Atualizado em',
  `remark` varchar(500) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Observação',
  PRIMARY KEY (`table_id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 7 CHARACTER SET = utf8 COLLATE = utf8_bin COMMENT = 'Gerador de código negócio serviço tabela' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of gen_table
-- ----------------------------

-- ----------------------------
-- Table structure for gen_table_column
-- ----------------------------
DROP TABLE IF EXISTS `gen_table_column`;
CREATE TABLE `gen_table_column`  (
  `column_id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT 'Código',
  `table_id` bigint(20) NULL DEFAULT NULL COMMENT 'pertence propriedade tabela Código',
  `column_name` varchar(200) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'coluna Nome',
  `column_comment` varchar(500) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'coluna Descrição',
  `column_type` varchar(100) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'coluna Tipo',
  `java_type` varchar(500) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'JAVA Tipo',
  `java_field` varchar(200) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'JAVA Nome do campo',
  `is_pk` char(1) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'define se chave primária （1 sim)',
  `is_increment` char(1) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'define se próprio adiciona （1 sim)',
  `is_required` char(1) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'define se Obrigatório （1 sim)',
  `is_insert` char(1) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'define se é Inserir campo （1 sim)',
  `is_edit` char(1) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'define se Editar campo （1 sim)',
  `is_list` char(1) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'define se Lista campo （1 sim)',
  `is_query` char(1) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'define se Buscar campo （1 sim)',
  `query_type` varchar(200) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT 'EQ' COMMENT 'Tipo de busca （ igual a, diferente de, grande em 、 pequeno em 、 faixa ）',
  `html_type` varchar(200) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Componente （ Campo de texto 、 Área de texto 、 Lista suspensa 、 Caixa de seleção 、 Botão de opção 、 Seletor de data ）',
  `dict_type` varchar(200) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'Tipo de dicionário',
  `sort` int(11) NULL DEFAULT NULL COMMENT 'Ordem',
  `create_by` varchar(64) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'Criado por',
  `create_time` datetime NULL DEFAULT NULL COMMENT 'Criado em',
  `update_by` varchar(64) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'quem atualizou',
  `update_time` datetime NULL DEFAULT NULL COMMENT 'Atualizado em',
  PRIMARY KEY (`column_id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 104 CHARACTER SET = utf8 COLLATE = utf8_bin COMMENT = 'Gerador de código negócio serviço tabela campo' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of gen_table_column
-- ----------------------------

-- ----------------------------
-- Table structure for qrtz_blob_triggers
-- ----------------------------
DROP TABLE IF EXISTS `qrtz_blob_triggers`;
CREATE TABLE `qrtz_blob_triggers`  (
  `sched_name` varchar(120) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'chama grau Nome',
  `trigger_name` varchar(200) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'qrtz_triggers tabela trigger_name externo chave',
  `trigger_group` varchar(200) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'qrtz_triggers tabela trigger_group externo chave',
  `blob_data` blob NULL COMMENT 'armazena coloca mantém duradouro converte Trigger objeto',
  PRIMARY KEY (`sched_name`, `trigger_name`, `trigger_group`) USING BTREE,
  CONSTRAINT `qrtz_blob_triggers_ibfk_1` FOREIGN KEY (`sched_name`, `trigger_name`, `trigger_group`) REFERENCES `qrtz_triggers` (`sched_name`, `trigger_name`, `trigger_group`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB CHARACTER SET = utf8 COLLATE = utf8_bin COMMENT = 'Blob Tipo dispara player tabela' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of qrtz_blob_triggers
-- ----------------------------

-- ----------------------------
-- Table structure for qrtz_calendars
-- ----------------------------
DROP TABLE IF EXISTS `qrtz_calendars`;
CREATE TABLE `qrtz_calendars`  (
  `sched_name` varchar(120) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'chama grau Nome',
  `calendar_name` varchar(200) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'dia percorre Nome',
  `calendar` blob NOT NULL COMMENT 'armazena coloca mantém duradouro converte calendar objeto',
  PRIMARY KEY (`sched_name`, `calendar_name`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8 COLLATE = utf8_bin COMMENT = 'dia percorre Informações tabela' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of qrtz_calendars
-- ----------------------------

-- ----------------------------
-- Table structure for qrtz_cron_triggers
-- ----------------------------
DROP TABLE IF EXISTS `qrtz_cron_triggers`;
CREATE TABLE `qrtz_cron_triggers`  (
  `sched_name` varchar(120) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'chama grau Nome',
  `trigger_name` varchar(200) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'qrtz_triggers tabela trigger_name externo chave',
  `trigger_group` varchar(200) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'qrtz_triggers tabela trigger_group externo chave',
  `cron_expression` varchar(200) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'cron Expressão',
  `time_zone_id` varchar(80) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'h área',
  PRIMARY KEY (`sched_name`, `trigger_name`, `trigger_group`) USING BTREE,
  CONSTRAINT `qrtz_cron_triggers_ibfk_1` FOREIGN KEY (`sched_name`, `trigger_name`, `trigger_group`) REFERENCES `qrtz_triggers` (`sched_name`, `trigger_name`, `trigger_group`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB CHARACTER SET = utf8 COLLATE = utf8_bin COMMENT = 'Cron Tipo dispara player tabela' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of qrtz_cron_triggers
-- ----------------------------

-- ----------------------------
-- Table structure for qrtz_fired_triggers
-- ----------------------------
DROP TABLE IF EXISTS `qrtz_fired_triggers`;
CREATE TABLE `qrtz_fired_triggers`  (
  `sched_name` varchar(120) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'chama grau Nome',
  `entry_id` varchar(95) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'chama grau player instância id',
  `trigger_name` varchar(200) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'qrtz_triggers tabela trigger_name externo chave',
  `trigger_group` varchar(200) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'qrtz_triggers tabela trigger_group externo chave',
  `instance_name` varchar(200) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'chama grau player instância nome',
  `fired_time` bigint(13) NOT NULL COMMENT 'dispara Horário',
  `sched_time` bigint(13) NOT NULL COMMENT 'Programado player controla define Horário',
  `priority` int(11) NOT NULL COMMENT 'otimiza antes nível',
  `state` varchar(16) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'Status',
  `job_name` varchar(200) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Nome da tarefa',
  `job_group` varchar(200) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Grupo da tarefa',
  `is_nonconcurrent` varchar(1) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Concorrente',
  `requests_recovery` varchar(1) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'aceita retomada de execução',
  PRIMARY KEY (`sched_name`, `entry_id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8 COLLATE = utf8_bin COMMENT = 'já dispara dispara player tabela' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of qrtz_fired_triggers
-- ----------------------------

-- ----------------------------
-- Table structure for qrtz_job_details
-- ----------------------------
DROP TABLE IF EXISTS `qrtz_job_details`;
CREATE TABLE `qrtz_job_details`  (
  `sched_name` varchar(120) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'chama grau Nome',
  `job_name` varchar(200) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'Nome da tarefa',
  `job_group` varchar(200) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'Grupo da tarefa',
  `description` varchar(250) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'descrição',
  `job_class_name` varchar(250) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'executa linha tarefa tipo Nome',
  `is_durable` varchar(1) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'define se mantém duradouro converte',
  `is_nonconcurrent` varchar(1) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'Concorrente',
  `is_update_data` varchar(1) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'define se Atualizar dados',
  `requests_recovery` varchar(1) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'aceita retomada de execução',
  `job_data` blob NULL COMMENT 'armazena coloca mantém duradouro converte job objeto',
  PRIMARY KEY (`sched_name`, `job_name`, `job_group`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8 COLLATE = utf8_bin COMMENT = 'Detalhes da tarefa Informações tabela' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of qrtz_job_details
-- ----------------------------

-- ----------------------------
-- Table structure for qrtz_locks
-- ----------------------------
DROP TABLE IF EXISTS `qrtz_locks`;
CREATE TABLE `qrtz_locks`  (
  `sched_name` varchar(120) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'chama grau Nome',
  `lock_name` varchar(40) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'Nome do lock pessimista',
  PRIMARY KEY (`sched_name`, `lock_name`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8 COLLATE = utf8_bin COMMENT = 'tabela de locks pessimistas' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of qrtz_locks
-- ----------------------------

-- ----------------------------
-- Table structure for qrtz_paused_trigger_grps
-- ----------------------------
DROP TABLE IF EXISTS `qrtz_paused_trigger_grps`;
CREATE TABLE `qrtz_paused_trigger_grps`  (
  `sched_name` varchar(120) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'chama grau Nome',
  `trigger_group` varchar(200) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'qrtz_triggers tabela trigger_group externo chave',
  PRIMARY KEY (`sched_name`, `trigger_group`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8 COLLATE = utf8_bin COMMENT = 'Pausada dispara player tabela' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of qrtz_paused_trigger_grps
-- ----------------------------

-- ----------------------------
-- Table structure for qrtz_scheduler_state
-- ----------------------------
DROP TABLE IF EXISTS `qrtz_scheduler_state`;
CREATE TABLE `qrtz_scheduler_state`  (
  `sched_name` varchar(120) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'chama grau Nome',
  `instance_name` varchar(200) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'instância Nome',
  `last_checkin_time` bigint(13) NOT NULL COMMENT 'acima vez verifica Horário',
  `checkin_interval` bigint(13) NOT NULL COMMENT 'verifica intervalo separa Horário',
  PRIMARY KEY (`sched_name`, `instance_name`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8 COLLATE = utf8_bin COMMENT = 'chama grau player Status tabela' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of qrtz_scheduler_state
-- ----------------------------

-- ----------------------------
-- Table structure for qrtz_simple_triggers
-- ----------------------------
DROP TABLE IF EXISTS `qrtz_simple_triggers`;
CREATE TABLE `qrtz_simple_triggers`  (
  `sched_name` varchar(120) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'chama grau Nome',
  `trigger_name` varchar(200) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'qrtz_triggers tabela trigger_name externo chave',
  `trigger_group` varchar(200) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'qrtz_triggers tabela trigger_group externo chave',
  `repeat_count` bigint(7) NOT NULL COMMENT 'novamente copia vez número estatística',
  `repeat_interval` bigint(12) NOT NULL COMMENT 'novamente copia intervalo separa Horário',
  `times_triggered` bigint(10) NOT NULL COMMENT 'já já dispara vez número',
  PRIMARY KEY (`sched_name`, `trigger_name`, `trigger_group`) USING BTREE,
  CONSTRAINT `qrtz_simple_triggers_ibfk_1` FOREIGN KEY (`sched_name`, `trigger_name`, `trigger_group`) REFERENCES `qrtz_triggers` (`sched_name`, `trigger_name`, `trigger_group`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB CHARACTER SET = utf8 COLLATE = utf8_bin COMMENT = 'simples único dispara player Informações tabela' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of qrtz_simple_triggers
-- ----------------------------

-- ----------------------------
-- Table structure for qrtz_simprop_triggers
-- ----------------------------
DROP TABLE IF EXISTS `qrtz_simprop_triggers`;
CREATE TABLE `qrtz_simprop_triggers`  (
  `sched_name` varchar(120) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'chama grau Nome',
  `trigger_name` varchar(200) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'qrtz_triggers tabela trigger_name externo chave',
  `trigger_group` varchar(200) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'qrtz_triggers tabela trigger_group externo chave',
  `str_prop_1` varchar(512) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'String Tipo trigger na um Parâmetro',
  `str_prop_2` varchar(512) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'String Tipo trigger na 2 Parâmetro',
  `str_prop_3` varchar(512) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'String Tipo trigger na 3 Parâmetro',
  `int_prop_1` int(11) NULL DEFAULT NULL COMMENT 'int Tipo trigger na um Parâmetro',
  `int_prop_2` int(11) NULL DEFAULT NULL COMMENT 'int Tipo trigger na 2 Parâmetro',
  `long_prop_1` bigint(20) NULL DEFAULT NULL COMMENT 'long Tipo trigger na um Parâmetro',
  `long_prop_2` bigint(20) NULL DEFAULT NULL COMMENT 'long Tipo trigger na 2 Parâmetro',
  `dec_prop_1` decimal(13, 4) NULL DEFAULT NULL COMMENT 'decimal Tipo trigger na um Parâmetro',
  `dec_prop_2` decimal(13, 4) NULL DEFAULT NULL COMMENT 'decimal Tipo trigger na 2 Parâmetro',
  `bool_prop_1` varchar(1) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Boolean Tipo trigger na um Parâmetro',
  `bool_prop_2` varchar(1) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Boolean Tipo trigger na 2 Parâmetro',
  PRIMARY KEY (`sched_name`, `trigger_name`, `trigger_group`) USING BTREE,
  CONSTRAINT `qrtz_simprop_triggers_ibfk_1` FOREIGN KEY (`sched_name`, `trigger_name`, `trigger_group`) REFERENCES `qrtz_triggers` (`sched_name`, `trigger_name`, `trigger_group`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB CHARACTER SET = utf8 COLLATE = utf8_bin COMMENT = 'Sincronizar equipamento controla linha bloqueia tabela' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of qrtz_simprop_triggers
-- ----------------------------

-- ----------------------------
-- Table structure for qrtz_triggers
-- ----------------------------
DROP TABLE IF EXISTS `qrtz_triggers`;
CREATE TABLE `qrtz_triggers`  (
  `sched_name` varchar(120) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'chama grau Nome',
  `trigger_name` varchar(200) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'dispara player nome',
  `trigger_group` varchar(200) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'dispara player pertence a grupo nome',
  `job_name` varchar(200) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'qrtz_job_details tabela job_name externo chave',
  `job_group` varchar(200) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'qrtz_job_details tabela job_group externo chave',
  `description` varchar(250) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'descrição',
  `next_fire_time` bigint(13) NULL DEFAULT NULL COMMENT 'acima 1 vez dispara Horário （ ms ）',
  `prev_fire_time` bigint(13) NULL DEFAULT NULL COMMENT 'abaixo 1 vez dispara Horário （ Por padrão,-1 indica não dispara ）',
  `priority` int(11) NULL DEFAULT NULL COMMENT 'otimiza antes nível',
  `trigger_state` varchar(16) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'dispara player Status',
  `trigger_type` varchar(8) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'dispara player Tipo',
  `start_time` bigint(13) NOT NULL COMMENT 'Início',
  `end_time` bigint(13) NULL DEFAULT NULL COMMENT 'Fim',
  `calendar_name` varchar(200) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'dia processo Nome da tabela',
  `misfire_instr` smallint(2) NULL DEFAULT NULL COMMENT 'política de execução compensatória',
  `job_data` blob NULL COMMENT 'armazena coloca mantém duradouro converte job objeto',
  PRIMARY KEY (`sched_name`, `trigger_name`, `trigger_group`) USING BTREE,
  INDEX `sched_name`(`sched_name`, `job_name`, `job_group`) USING BTREE,
  CONSTRAINT `qrtz_triggers_ibfk_1` FOREIGN KEY (`sched_name`, `job_name`, `job_group`) REFERENCES `qrtz_job_details` (`sched_name`, `job_name`, `job_group`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB CHARACTER SET = utf8 COLLATE = utf8_bin COMMENT = 'dispara player Detalhes Informações tabela' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of qrtz_triggers
-- ----------------------------

-- ----------------------------
-- Table structure for qs_common_group
-- ----------------------------
DROP TABLE IF EXISTS `qs_common_group`;
CREATE TABLE `qs_common_group`  (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'id',
  `device_id` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'código GB28181 da região',
  `name` varchar(255) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'Nome da área',
  `parent_id` int(11) NULL DEFAULT NULL COMMENT 'pai min grupo ID',
  `parent_device_id` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'código GB28181 da região pai ID',
  `business_group` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'pertence a Grupos GB28181 Código',
  `create_time` datetime NOT NULL COMMENT 'Criado em',
  `update_time` datetime NULL DEFAULT NULL COMMENT 'Editar Horário',
  `civil_code` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Regiões',
  `alias` varchar(255) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'outro nome ， este outro nome para único 1 valor ， pode com para conecta na 3 modo Sim Armazenamento para modo ID',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `id`(`id`) USING BTREE,
  UNIQUE INDEX `uk_common_group_device_platform`(`device_id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 19 CHARACTER SET = utf8 COLLATE = utf8_bin ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of qs_common_group
-- ----------------------------
INSERT INTO `qs_common_group` VALUES (16, '12010201032157000001', 'Grupo de exemplo', NULL, NULL, '12010201032157000001', '2026-04-14 23:08:03', NULL, '12010112', NULL);
INSERT INTO `qs_common_group` VALUES (18, '11010101002157000002', 'Grupo de exemplo 2', NULL, NULL, '11010101002157000002', '2026-05-15 13:00:50', NULL, '12010112', NULL);

-- ----------------------------
-- Table structure for qs_common_region
-- ----------------------------
DROP TABLE IF EXISTS `qs_common_region`;
CREATE TABLE `qs_common_region`  (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'id',
  `device_id` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'código GB28181 da região',
  `name` varchar(255) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'Nome da área',
  `parent_id` int(11) NULL DEFAULT NULL COMMENT 'pai Área ID',
  `parent_device_id` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'código GB28181 da região pai ID',
  `create_time` datetime NOT NULL COMMENT 'Criado em',
  `update_time` datetime NULL DEFAULT NULL COMMENT 'Editar Horário',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `id`(`id`) USING BTREE,
  UNIQUE INDEX `uk_common_region_device_id`(`device_id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 14 CHARACTER SET = utf8 COLLATE = utf8_bin ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of qs_common_region
-- ----------------------------
INSERT INTO `qs_common_region` VALUES (8, '12010112', 'Região de exemplo 1', NULL, NULL, '2026-04-14 15:43:43', '2026-04-14 15:43:54');
INSERT INTO `qs_common_region` VALUES (13, '11010502', 'Região de exemplo 2', NULL, NULL, '2026-05-15 13:05:39', NULL);

-- ----------------------------
-- Table structure for qs_device
-- ----------------------------
DROP TABLE IF EXISTS `qs_device`;
CREATE TABLE `qs_device`  (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT 'chave primária ID',
  `device_code` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT 'Dispositivo único 1 identificador',
  `device_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'Nome do dispositivo',
  `ip_address` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'IP Endereço',
  `port` int(10) NULL DEFAULT NULL COMMENT 'Porta',
  `rtsp_port` int(11) NULL DEFAULT 554 COMMENT 'Porta RTSP',
  `user_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'Usuário',
  `password` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'Senha',
  `type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT 'HIKVISION' COMMENT 'Tipo de conexão do stream(1=RTSP,2=RTMP,3=FLV,4=HLS,5=ONVIF,6=Arquivo de vídeo,7=Hikvision SDK,8=Hikvision ISUP,9=Dahua SDK,10=Uniview SDK,11=Tiandy SDK,12=GB28181,13=PUSH,14=JT1078)',
  `device_type` int(2) NULL DEFAULT NULL COMMENT 'Tipo de dispositivo(0=IPC, 1=NVR)',
  `live_address` varchar(1024) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'Endereço do stream ao vivo',
  `channel` int(5) NULL DEFAULT NULL COMMENT 'Nº do canal',
  `alarm_channel_id` int(10) NULL DEFAULT NULL COMMENT 'Alarme Nº do canal',
  `status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT 'DEACTIVATE' COMMENT 'Status(ENABLE/DEACTIVATE)',
  `stream_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'Tipo de stream(1=Stream principal,2=Stream secundário,3=Terceiro stream)',
  `longitude` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'Longitude',
  `latitude` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'Latitude',
  `gb_code` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'Código GB28181',
  `protocol` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT 'TCP' COMMENT 'Protocolo de transporte(UDP/TCP)',
  `device_status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'Status do dispositivo(OFFLINE=Offline,ON=Online)',
  `online_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'Tipo de conexão(1=Cadastro manual, 2=Registro ativo)',
  `enable_audio` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'Ativar Áudio(0=Fechado, 1=Ativar)',
  `enable_mp4` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'Ativar mp4 Gravar(0=Fechado, 1=Ativar)',
  `stream_status` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '0' COMMENT 'Stream Status(0=Parar,1=Ao vivo)',
  `media_serverId` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'Atual puxa Stream usa Stream Servidor de mídia ID',
  `stream_key` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'puxa Stream proxy h zlm Voltar key， usa em Parar puxa Stream proxy',
  `enable_disable_none_reader` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'define se Sem espectadores h automático Inativo(0=não Tratar, 1=Inativo)',
  `snap` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'Snapshot',
  `flv_type` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'flv tipo (ws/flv）',
  `onvif_auth` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'omvif Tipo de autenticação （1=WS-UsernameToken,2=Digest）',
  `onvif_host_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'onvif Host nome',
  `record_plan_id` bigint(20) NULL DEFAULT NULL COMMENT 'Gravar programação id',
  `gb_civil_code` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'GB28181-região administrativa',
  `gb_business_group_id` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'GB28181-definição serviço min grupo',
  `gb_parent_id` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'GB28181-nó pai ID',
  `manufacturer` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'Fabricante',
  `address` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'Local de instalação',
  `ptz_type` int(10) NULL DEFAULT NULL COMMENT 'tipo de estrutura da câmera,identifica o tipo de câmera: 1-Speed dome; 2-Mini dome; 3-Bullet fixa; 4-Bullet motorizada;5-mini dome motorizado;6-panorâmica do dispositivo multissensor/Canal combinado;7-canais divididos do dispositivo multissensor',
  `gb_device_id` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'Dispositivo GB28181 id',
  `gb_channel_id` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'Canal GB28181 id',
  `stream_mode` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'modo de transmissão do fluxo de dados',
  `jt_mobile_no` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'JT808/JT1078 Telefone',
  `jt_plate_no` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'JT808/JT1078 Placa',
  `jt_plate_color` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'JT808/JT1078 Cor da placa',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT 'Criado por',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Criado em',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT 'quem atualizou',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Atualizado em',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'Observação',
  `playback_stream_status` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '0' COMMENT 'Reprodução Stream Status(0=Parar,1=Reprodução)',
  `playback_media_server_id` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'Reprodução usa Stream Servidor de mídia ID',
  `playback_stream_key` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'Reprodução h zlm Voltar key， usa em Parar Reprodução',
  `gb_manufacturer` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'Dispositivo GB28181 Fabricante',
  `gb_model` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'Dispositivo GB28181 Modelo',
  `gb_owner` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'Dispositivo GB28181 pertence propriedade',
  `gb_block` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'GB28181 zona de alarme',
  `gb_address` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'GB28181 Local de instalação',
  `gb_parental` int(11) NULL DEFAULT NULL COMMENT 'tem dispositivos filhos ：1-Sim ，0-Não',
  `gb_safety_way` int(11) NULL DEFAULT NULL COMMENT 'modo de segurança da sinalização',
  `gb_register_way` int(11) NULL DEFAULT NULL COMMENT 'Forma de registro',
  `gb_cert_num` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'nº de série do certificado',
  `gb_certifiable` int(11) NULL DEFAULT NULL COMMENT 'indicador de certificado válido ：1-tem efeito ，0-sem efeito',
  `gb_err_code` int(11) NULL DEFAULT NULL COMMENT 'código de motivo inválido',
  `gb_end_time` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'fim da validade do certificado',
  `gb_secrecy` int(11) NULL DEFAULT NULL COMMENT 'propriedade de sigilo ：0-não sigiloso ，1-sigiloso',
  `gb_ip_address` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'GB28181 IP Endereço',
  `gb_port` int(11) NULL DEFAULT NULL COMMENT 'GB28181 Porta',
  `gb_password` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'GB28181 Senha',
  `gb_status` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'Dispositivo GB28181 Status',
  `gb_longitude_double` double NULL DEFAULT NULL COMMENT 'GB28181 Longitude',
  `gb_latitude_double` double NULL DEFAULT NULL COMMENT 'GB28181 Latitude',
  `gb_position_type` int(11) NULL DEFAULT NULL COMMENT 'câmera Localização Tipo',
  `gb_room_type` int(11) NULL DEFAULT NULL COMMENT 'instalação da câmera Localização Propriedade ：1-externa ，2-interna',
  `gb_use_type` int(11) NULL DEFAULT NULL COMMENT 'câmera usa caminho Propriedade ：1-gestão segurança ，2-cruza geral ，3-novamente Ponto',
  `gb_supply_light_type` int(11) NULL DEFAULT NULL COMMENT 'iluminação auxiliar da câmera Propriedade ：1-sem iluminação auxiliar ，2-iluminação infravermelha ，3-iluminação branca ，4-iluminação a laser ，9-Outros',
  `gb_direction_type` int(11) NULL DEFAULT NULL COMMENT 'câmera monitora vídeo Direção Propriedade',
  `gb_resolution` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'resoluções suportadas pela câmera',
  `gb_download_speed` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'velocidade de download',
  `gb_svc_space_support_mod` int(11) NULL DEFAULT NULL COMMENT 'espaço aéreo Código capacidade',
  `gb_svc_time_support_mode` int(11) NULL DEFAULT NULL COMMENT 'h domínio Código capacidade',
  `gps_altitude` double NULL DEFAULT NULL COMMENT 'GPS Altura',
  `gps_speed` double NULL DEFAULT NULL COMMENT 'GPS Velocidade',
  `gps_direction` double NULL DEFAULT NULL COMMENT 'GPS Direção',
  `gps_time` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'GPS Horário',
  `enable_broadcast` int(11) NULL DEFAULT NULL COMMENT 'define se Sim para descreve ：1-Sim ，0-Não',
  `subscribe_catalog_status` int(11) NULL DEFAULT NULL COMMENT 'Assinatura de catálogo Status ：0-não assinado ，1-assinatura',
  `subscribe_alarm_status` int(11) NULL DEFAULT NULL COMMENT 'Alarme assinatura Status ：0-não assinado ，1-assinatura',
  `subscribe_time` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'assinatura Horário',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_device_code`(`device_code`) USING BTREE COMMENT 'Dispositivo Código único 1',
  INDEX `idx_brand`(`type`) USING BTREE,
  INDEX `idx_status`(`status`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 38 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = 'Vídeo monitoramento Dispositivo conecta entrada tabela' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of qs_device
-- ----------------------------
INSERT INTO `qs_device` VALUES (29, 'device_2052609229205897216', 'Grupo de exemplo-GB28181-224', '192.168.1.224', 40178, 554, NULL, NULL, '12', NULL, NULL, NULL, NULL, 'ENABLE', '1', NULL, NULL, '11010101001327000008', 'TCP', 'OFFLINE', NULL, '0', '0', '0', NULL, NULL, '0', 'http://127.0.0.1:9300/statics/snap/gb28181-device_2052609229205897216.jpg', NULL, '1', NULL, NULL, '11010502', '11010101002157000002', '11010101002157000002', NULL, NULL, NULL, '34020000001110000001', '11000000011320000001', 'TCP-PASSIVE', NULL, NULL, NULL, '1', '2026-05-08 12:39:10', '', '2026-05-29 22:31:35', NULL, '0', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL);
INSERT INTO `qs_device` VALUES (35, 'device_2059865909983514624', 'Grupo de exemplo-GB28181-164', '192.168.1.164', 5060, 554, NULL, NULL, '12', NULL, NULL, NULL, NULL, 'ENABLE', '1', NULL, NULL, NULL, 'TCP', 'OFFLINE', NULL, '0', '0', '0', NULL, NULL, '0', 'http://127.0.0.1:9300/statics/snap/gb28181-device_2059865909983514624.jpg', NULL, '1', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '34020000001110000008', '34020000001320000028', 'TCP-PASSIVE', NULL, NULL, NULL, '1', '2026-05-28 13:14:38', '', '2026-05-29 12:44:39', NULL, '0', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `qs_device` VALUES (36, 'device_2060236869861421056', 'Grupo de exemplo-1078', NULL, NULL, 554, NULL, NULL, '14', NULL, NULL, 1, NULL, 'ENABLE', '1', NULL, NULL, NULL, 'TCP', 'OFFLINE', NULL, '0', '0', '0', NULL, NULL, '0', NULL, NULL, '1', NULL, NULL, NULL, NULL, NULL, '70307', NULL, NULL, NULL, NULL, 'TCP-PASSIVE', '19978019429', 'Guangdong A18888', '1', '1', '2026-05-29 13:48:42', '', '2026-05-29 22:31:35', NULL, '0', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `qs_device` VALUES (37, 'device_2060363569035259904', 'cs-rtmp', NULL, NULL, 554, NULL, NULL, '2', NULL, 'rtmp://liteavapp.qcloud.com/live/liteavdemoplayerstreamid', NULL, NULL, 'ENABLE', '1', NULL, NULL, NULL, 'TCP', 'ON', NULL, '0', '0', '0', NULL, NULL, '0', 'http://127.0.0.1:9300/statics/snap/rtmp-device_2060363569035259904.jpg', NULL, '1', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'TCP-PASSIVE', NULL, NULL, NULL, '1', '2026-05-29 22:12:09', '', '2026-05-31 00:40:11', NULL, '0', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);

-- ----------------------------
-- Table structure for qs_device_alarm
-- ----------------------------
DROP TABLE IF EXISTS `qs_device_alarm`;
CREATE TABLE `qs_device_alarm`  (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT 'chave primária ID',
  `device_id` bigint(20) NULL DEFAULT NULL COMMENT 'Dispositivo ID',
  `device_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT 'Código do dispositivo',
  `device_name` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT 'Nome do dispositivo',
  `alarm_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT 'Tipo de alarme',
  `alarm_level` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT 'Prioridade',
  `sdk_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT 'SDK Tipo',
  `channel` int(11) NULL DEFAULT NULL COMMENT 'Nº do canal',
  `alarm_time` datetime NULL DEFAULT NULL COMMENT 'Data do alarme',
  `alarm_content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT 'Descrição do alarme',
  `image_url` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT 'Imagem do alarme URL',
  `handled` tinyint(1) NULL DEFAULT 0 COMMENT 'define se Tratado （0-Não ，1-sim)',
  `handler` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT 'Tratar pessoa',
  `handle_time` datetime NULL DEFAULT NULL COMMENT 'Tratar Horário',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT '' COMMENT 'Criado por',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Criado em',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT '' COMMENT 'quem atualizou',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Atualizado em',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT 'Observação',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_device_id`(`device_id`) USING BTREE,
  INDEX `idx_device_code`(`device_code`) USING BTREE,
  INDEX `idx_alarm_type`(`alarm_type`) USING BTREE,
  INDEX `idx_alarm_level`(`alarm_level`) USING BTREE,
  INDEX `idx_sdk_type`(`sdk_type`) USING BTREE,
  INDEX `idx_alarm_time`(`alarm_time`) USING BTREE,
  INDEX `idx_handled`(`handled`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 292 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = 'Dispositivo alarme tabela' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of qs_device_alarm
-- ----------------------------
INSERT INTO `qs_device_alarm` VALUES (247, 24, 'haikang_isup_AZ7528184', 'Grupo de exemplo-Hikvision isup', 'motion', 'medium', 'hik_isup', 1, '2026-05-20 20:29:32', 'detecção e movimento item rótulo', 'http://127.0.0.1:9300/statics/haikang_isup_snapshot/haikang_0_0_20260520202931498.jpg', 0, NULL, NULL, '', '2026-05-20 20:29:32', '', '2026-05-20 20:29:33', NULL);
INSERT INTO `qs_device_alarm` VALUES (248, 24, 'haikang_isup_AZ7528184', 'Grupo de exemplo-Hikvision isup', 'motion', 'medium', 'hik_isup', 1, '2026-05-20 20:29:33', 'detecção e movimento item rótulo', 'http://127.0.0.1:9300/statics/haikang_isup_snapshot/haikang_0_0_20260520202932779.jpg', 0, NULL, NULL, '', '2026-05-20 20:29:33', '', '2026-05-20 20:29:33', NULL);
INSERT INTO `qs_device_alarm` VALUES (249, 24, 'haikang_isup_AZ7528184', 'Grupo de exemplo-Hikvision isup', 'motion', 'medium', 'hik_isup', 1, '2026-05-20 20:29:34', 'detecção e movimento item rótulo', 'http://127.0.0.1:9300/statics/haikang_isup_snapshot/haikang_0_0_20260520202933949.jpg', 0, NULL, NULL, '', '2026-05-20 20:29:34', '', '2026-05-20 20:29:34', NULL);
INSERT INTO `qs_device_alarm` VALUES (250, 32, 'device_2053049634913263616', 'Grupo de exemplo-Dahua SDK-80', 'motion_ex', 'medium', 'dahua', 1, '2026-05-20 20:29:53', 'detecção e movimento item rótulo', 'http://127.0.0.1:9300/statics/dahua_snapshot/32_1_20260520201849744.jpg', 0, NULL, NULL, '', '2026-05-20 20:29:53', '', '2026-05-20 20:29:54', NULL);
INSERT INTO `qs_device_alarm` VALUES (273, 22, 'device_2049465991368282112', 'Grupo de exemplo-Hikvision SDK', 'motion', 'medium', 'hik', 2, '2026-05-20 22:29:40', 'Detecção de movimento', NULL, 0, NULL, NULL, '', '2026-05-20 22:29:40', '', '2026-05-20 22:29:39', NULL);
INSERT INTO `qs_device_alarm` VALUES (274, 22, 'device_2049465991368282112', 'Grupo de exemplo-Hikvision SDK', 'motion', 'medium', 'hik', 2, '2026-05-20 22:29:41', 'Detecção de movimento', NULL, 0, NULL, NULL, '', '2026-05-20 22:29:41', '', '2026-05-20 22:29:40', NULL);
INSERT INTO `qs_device_alarm` VALUES (275, 22, 'device_2049465991368282112', 'Grupo de exemplo-Hikvision SDK', 'motion', 'medium', 'hik', 2, '2026-05-20 22:29:42', 'Detecção de movimento', NULL, 0, NULL, NULL, '', '2026-05-20 22:29:42', '', '2026-05-20 22:29:41', NULL);
INSERT INTO `qs_device_alarm` VALUES (276, 22, 'device_2049465991368282112', 'Grupo de exemplo-Hikvision SDK', 'motion', 'medium', 'hik', 2, '2026-05-20 22:29:43', 'Detecção de movimento', NULL, 0, NULL, NULL, '', '2026-05-20 22:29:43', '', '2026-05-20 22:29:42', NULL);
INSERT INTO `qs_device_alarm` VALUES (277, 22, 'device_2049465991368282112', 'Grupo de exemplo-Hikvision SDK', 'motion', 'medium', 'hik', 2, '2026-05-20 22:29:44', 'Detecção de movimento', NULL, 0, NULL, NULL, '', '2026-05-20 22:29:44', '', '2026-05-20 22:29:43', NULL);
INSERT INTO `qs_device_alarm` VALUES (278, 22, 'device_2049465991368282112', 'Grupo de exemplo-Hikvision SDK', 'motion', 'medium', 'hik', 2, '2026-05-20 22:29:45', 'Detecção de movimento', NULL, 0, NULL, NULL, '', '2026-05-20 22:29:45', '', '2026-05-20 22:29:44', NULL);
INSERT INTO `qs_device_alarm` VALUES (279, 22, 'device_2049465991368282112', 'Grupo de exemplo-Hikvision SDK', 'motion', 'medium', 'hik', 2, '2026-05-20 22:29:46', 'Detecção de movimento', NULL, 0, NULL, NULL, '', '2026-05-20 22:29:46', '', '2026-05-20 22:29:45', NULL);
INSERT INTO `qs_device_alarm` VALUES (280, 22, 'device_2049465991368282112', 'Grupo de exemplo-Hikvision SDK', 'motion', 'medium', 'hik', 2, '2026-05-20 22:29:47', 'Detecção de movimento', NULL, 0, NULL, NULL, '', '2026-05-20 22:29:47', '', '2026-05-20 22:29:46', NULL);
INSERT INTO `qs_device_alarm` VALUES (281, 22, 'device_2049465991368282112', 'Grupo de exemplo-Hikvision SDK', 'motion', 'medium', 'hik', 2, '2026-05-20 22:30:06', 'Detecção de movimento', NULL, 0, NULL, NULL, '', '2026-05-20 22:30:06', '', '2026-05-20 22:30:05', NULL);
INSERT INTO `qs_device_alarm` VALUES (282, 22, 'device_2049465991368282112', 'Grupo de exemplo-Hikvision SDK', 'motion', 'medium', 'hik', 2, '2026-05-20 22:30:07', 'Detecção de movimento', NULL, 1, 'admin', '2026-05-21 00:20:08', '', '2026-05-20 22:30:07', 'admin', '2026-05-21 00:20:08', NULL);
INSERT INTO `qs_device_alarm` VALUES (283, 22, 'device_2049465991368282112', 'Grupo de exemplo-Hikvision SDK', 'motion', 'medium', 'hik', 2, '2026-05-20 22:30:08', 'Detecção de movimento', NULL, 1, 'admin', '2026-05-21 00:20:08', '', '2026-05-20 22:30:08', 'admin', '2026-05-21 00:20:08', NULL);
INSERT INTO `qs_device_alarm` VALUES (284, 22, 'device_2049465991368282112', 'Grupo de exemplo-Hikvision SDK', 'motion', 'medium', 'hik', 2, '2026-05-20 22:30:09', 'Detecção de movimento', NULL, 1, 'admin', '2026-05-21 00:20:08', '', '2026-05-20 22:30:09', 'admin', '2026-05-21 00:20:08', NULL);
INSERT INTO `qs_device_alarm` VALUES (285, 22, 'device_2049465991368282112', 'Grupo de exemplo-Hikvision SDK', 'motion', 'medium', 'hik', 2, '2026-05-20 22:30:10', 'Detecção de movimento', NULL, 1, 'admin', '2026-05-21 00:20:08', '', '2026-05-20 22:30:10', 'admin', '2026-05-21 00:20:08', NULL);
INSERT INTO `qs_device_alarm` VALUES (286, 22, 'device_2049465991368282112', 'Grupo de exemplo-Hikvision SDK', 'motion', 'medium', 'hik', 2, '2026-05-20 22:30:11', 'Detecção de movimento', NULL, 1, 'admin', '2026-05-21 00:20:08', '', '2026-05-20 22:30:11', 'admin', '2026-05-21 00:20:08', NULL);
INSERT INTO `qs_device_alarm` VALUES (287, 22, 'device_2049465991368282112', 'Grupo de exemplo-Hikvision SDK', 'motion', 'medium', 'hik', 2, '2026-05-20 22:30:12', 'Detecção de movimento', NULL, 1, 'admin', '2026-05-21 00:20:08', '', '2026-05-20 22:30:12', 'admin', '2026-05-21 00:20:08', NULL);
INSERT INTO `qs_device_alarm` VALUES (288, 22, 'device_2049465991368282112', 'Grupo de exemplo-Hikvision SDK', 'motion', 'medium', 'hik', 2, '2026-05-20 22:30:13', 'Detecção de movimento', NULL, 1, 'admin', '2026-05-21 00:20:08', '', '2026-05-20 22:30:13', 'admin', '2026-05-21 00:20:08', NULL);
INSERT INTO `qs_device_alarm` VALUES (289, 22, 'device_2049465991368282112', 'Grupo de exemplo-Hikvision SDK', 'motion', 'medium', 'hik', 2, '2026-05-20 22:30:14', 'Detecção de movimento', NULL, 1, 'admin', '2026-05-21 00:20:08', '', '2026-05-20 22:30:14', 'admin', '2026-05-21 00:20:08', NULL);
INSERT INTO `qs_device_alarm` VALUES (290, 22, 'device_2049465991368282112', 'Grupo de exemplo-Hikvision SDK', 'motion', 'medium', 'hik', 2, '2026-05-20 22:30:15', 'Detecção de movimento', NULL, 1, 'admin', '2026-05-21 00:20:08', '', '2026-05-20 22:30:15', 'admin', '2026-05-21 00:20:08', NULL);
INSERT INTO `qs_device_alarm` VALUES (291, 22, 'device_2049465991368282112', 'Grupo de exemplo-Hikvision SDK', 'motion', 'medium', 'hik', 2, '2026-05-20 22:30:16', 'Detecção de movimento', NULL, 1, 'admin', '2026-05-21 00:20:08', '', '2026-05-20 22:30:16', 'admin', '2026-05-21 00:20:08', NULL);

-- ----------------------------
-- Table structure for qs_device_snapshot
-- ----------------------------
DROP TABLE IF EXISTS `qs_device_snapshot`;
CREATE TABLE `qs_device_snapshot`  (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT 'chave primária ID',
  `device_id` bigint(20) NOT NULL COMMENT 'Dispositivos vinculados ID',
  `device_code` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'Código do dispositivo',
  `device_name` varchar(256) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'Nome do dispositivo',
  `file_url` varchar(1024) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT 'imagem acessa questão Endereço',
  `file_path` varchar(1024) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'imagem Armazenamento caminho',
  `file_size` bigint(20) NULL DEFAULT NULL COMMENT 'Tamanho do arquivo(texto nó)',
  `file_name` varchar(256) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'Nome do arquivo',
  `file_type` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'Tipo de arquivo(jpg/png etc.)',
  `snapshot_type` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'Tipo de snapshot',
  `sdk_type` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'SDK Tipo',
  `channel` int(11) NULL DEFAULT NULL COMMENT 'Nº do canal',
  `capture_time` datetime NULL DEFAULT NULL COMMENT 'Hora do snapshot',
  `width` int(11) NULL DEFAULT NULL COMMENT 'imagem Largura',
  `height` int(11) NULL DEFAULT NULL COMMENT 'imagem Altura',
  `latitude` decimal(10, 6) NULL DEFAULT NULL COMMENT 'Latitude',
  `longitude` decimal(10, 6) NULL DEFAULT NULL COMMENT 'Longitude',
  `remark` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'Observação',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT 'Criado por',
  `create_time` datetime NULL DEFAULT NULL COMMENT 'Criado em',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT 'quem atualizou',
  `update_time` datetime NULL DEFAULT NULL COMMENT 'Atualizado em',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_device_id`(`device_id`) USING BTREE,
  INDEX `idx_device_code`(`device_code`) USING BTREE,
  INDEX `idx_capture_time`(`capture_time`) USING BTREE,
  INDEX `idx_sdk_type`(`sdk_type`) USING BTREE,
  INDEX `idx_create_time`(`create_time`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 4 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = 'Snapshots tabela' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of qs_device_snapshot
-- ----------------------------
INSERT INTO `qs_device_snapshot` VALUES (2, 37, 'device_2060363569035259904', 'cs-rtmp', 'http://127.0.0.1:9300/statics/snap/rtmp-device_2060363569035259904.jpg', 'D:/ruoyi/uploadPath/snap/rtmp-device_2060363569035259904.jpg', 68623, 'rtmp-device_2060363569035259904.jpg', 'jpg', 'manual', 'stream', 0, '2026-05-31 00:06:06', NULL, NULL, NULL, NULL, NULL, 'admin', '2026-05-31 00:06:06', '', NULL);
INSERT INTO `qs_device_snapshot` VALUES (3, 37, 'device_2060363569035259904', 'cs-rtmp', 'http://127.0.0.1:9300/statics/snap/rtmp-device_2060363569035259904.jpg', 'D:/ruoyi/uploadPath/snap/rtmp-device_2060363569035259904.jpg', 66139, 'rtmp-device_2060363569035259904.jpg', 'jpg', 'manual', 'stream', 0, '2026-05-31 00:06:24', NULL, NULL, NULL, NULL, NULL, 'admin', '2026-05-31 00:06:24', '', NULL);

-- ----------------------------
-- Table structure for qs_gb28181_platform
-- ----------------------------
DROP TABLE IF EXISTS `qs_gb28181_platform`;
CREATE TABLE `qs_gb28181_platform`  (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'chave primária ID',
  `enable` tinyint(1) NULL DEFAULT 0 COMMENT 'Ativo ：0-Inativo ，1-Ativo',
  `name` varchar(255) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Nome da plataforma',
  `server_gb_id` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Código GB28181 da plataforma （SIP Servidor ID）',
  `server_gb_domain` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Domínio da plataforma （SIP domínio ）',
  `server_ip` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Plataforma Servidor IP Endereço',
  `server_port` int(11) NULL DEFAULT NULL COMMENT 'Plataforma Porta do servidor',
  `device_gb_id` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Código GB28181 do dispositivo （ local SIP Dispositivo ID）',
  `device_ip` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Dispositivo IP Endereço',
  `device_port` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Porta do dispositivo',
  `username` varchar(255) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'SIP Usuário de autenticação',
  `password` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'SIP Senha de autenticação',
  `expires` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Validade do registro （ s ）',
  `keep_timeout` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Timeout de heartbeat Horário （ s ）',
  `transport` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Protocolo de transporte ：UDP/TCP',
  `civil_code` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Regiões Código',
  `manufacturer` varchar(255) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Fabricante do dispositivo',
  `model` varchar(255) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Modelo',
  `address` varchar(255) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Local de instalação',
  `character_set` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Codificação de caracteres ：GB2312/UTF-8',
  `ptz` tinyint(1) NULL DEFAULT 0 COMMENT 'define se suporta PTZ controle ：0-Não ，1-Sim',
  `rtcp` tinyint(1) NULL DEFAULT 0 COMMENT 'Ativo RTCP：0-Não ，1-Sim',
  `status` tinyint(1) NULL DEFAULT 0 COMMENT 'Status ：0-Offline ，1-Online',
  `catalog_group` int(11) NULL DEFAULT NULL COMMENT 'Pasta min grupo',
  `register_way` int(11) NULL DEFAULT NULL COMMENT 'Forma de registro ：1-IP registra ，2-DNS dinâmico ，3-Registro ativo',
  `secrecy` int(11) NULL DEFAULT NULL COMMENT 'propriedade de sigilo',
  `create_time` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Criado em',
  `update_time` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Atualizado em',
  `as_message_channel` tinyint(1) NULL DEFAULT 0 COMMENT 'define se como Canal de mensagens ：0-Não ，1-Sim',
  `catalog_with_platform` int(11) NULL DEFAULT 1 COMMENT 'define se Buscar Plataforma Pasta ：0-Não ，1-Sim',
  `catalog_with_group` int(11) NULL DEFAULT 1 COMMENT 'define se Consultar catálogo por grupo ：0-Não ，1-Sim',
  `catalog_with_region` int(11) NULL DEFAULT 1 COMMENT 'define se Consultar catálogo por região ：0-Não ，1-Sim',
  `auto_push_channel` tinyint(1) NULL DEFAULT 1 COMMENT 'define se Envio automático de canais ：0-Não ，1-Sim',
  `send_stream_ip` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'envia Stream IP Endereço',
  `server_id` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Stream Servidor de mídia player ID',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_platform_unique_server_gb_id`(`server_gb_id`) USING BTREE COMMENT 'Código GB28181 da plataforma único 1 Índice'
) ENGINE = InnoDB AUTO_INCREMENT = 5 CHARACTER SET = utf8 COLLATE = utf8_bin COMMENT = 'GB28181 Configuração da plataforma tabela' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of qs_gb28181_platform
-- ----------------------------
INSERT INTO `qs_gb28181_platform` VALUES (4, 0, 'Grupo de exemplo Cascateamento GB28181', '41010500002000000001', '4101050000', '139.9.214.221', 8116, '34020000001320000001', '192.168.1.200', '8116', '34020000001320000001', '12345678', '3600', '60', 'UDP', NULL, NULL, NULL, NULL, 'GB2312', 1, 1, 0, NULL, NULL, NULL, '2026-05-13 18:30:20.113', '2026-05-21 11:49:27.732', 1, 1, 1, 1, 1, NULL, NULL);

-- ----------------------------
-- Table structure for qs_gb28181_platform_channel
-- ----------------------------
DROP TABLE IF EXISTS `qs_gb28181_platform_channel`;
CREATE TABLE `qs_gb28181_platform_channel`  (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'id',
  `platform_id` bigint(20) NULL DEFAULT NULL COMMENT 'GB28181 nível vincula id',
  `device_id` bigint(20) NULL DEFAULT NULL COMMENT 'Dispositivo id',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Criado em',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Atualizado em',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `id`(`id`) USING BTREE,
  UNIQUE INDEX `uk_platform_gb_channel_platform_id_catalog_id_device_channel_id`(`platform_id`, `device_id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 13 CHARACTER SET = utf8 COLLATE = utf8_bin ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of qs_gb28181_platform_channel
-- ----------------------------
INSERT INTO `qs_gb28181_platform_channel` VALUES (1, 4, 2, '2026-05-14 15:14:46', NULL);
INSERT INTO `qs_gb28181_platform_channel` VALUES (2, 4, 23, '2026-05-14 16:17:56', NULL);
INSERT INTO `qs_gb28181_platform_channel` VALUES (3, 4, 22, '2026-05-14 16:17:56', NULL);
INSERT INTO `qs_gb28181_platform_channel` VALUES (4, 4, 33, '2026-05-14 22:00:22', NULL);
INSERT INTO `qs_gb28181_platform_channel` VALUES (5, 4, 32, '2026-05-14 23:33:31', NULL);
INSERT INTO `qs_gb28181_platform_channel` VALUES (6, 4, 29, '2026-05-15 09:24:31', NULL);
INSERT INTO `qs_gb28181_platform_channel` VALUES (7, 4, 19, '2026-05-15 09:24:31', NULL);
INSERT INTO `qs_gb28181_platform_channel` VALUES (8, 4, 20, '2026-05-15 09:24:31', NULL);
INSERT INTO `qs_gb28181_platform_channel` VALUES (9, 4, 21, '2026-05-15 09:24:31', NULL);
INSERT INTO `qs_gb28181_platform_channel` VALUES (10, 4, 30, '2026-05-15 09:24:31', NULL);
INSERT INTO `qs_gb28181_platform_channel` VALUES (11, 4, 24, '2026-05-15 09:24:31', NULL);
INSERT INTO `qs_gb28181_platform_channel` VALUES (12, 4, 31, '2026-05-15 09:24:31', NULL);

-- ----------------------------
-- Table structure for qs_jt808_driver_checkin
-- ----------------------------
DROP TABLE IF EXISTS `qs_jt808_driver_checkin`;
CREATE TABLE `qs_jt808_driver_checkin`  (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT 'chave primária ID',
  `mobile_no` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT 'Telefone',
  `driver_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'Nome do motorista',
  `driver_id_card` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'CPF do motorista',
  `license_number` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'Nº da CNH',
  `ic_card_number` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'IC Cartão número',
  `organization` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'pertence a equipamento monta',
  `checkin_type` int(11) NULL DEFAULT 1 COMMENT 'Tipo de registro ：1-entrada 2-saída 3-temporário',
  `checkin_time` datetime NOT NULL COMMENT 'Data do registro',
  `longitude` double NULL DEFAULT NULL COMMENT 'Longitude',
  `latitude` double NULL DEFAULT NULL COMMENT 'Latitude',
  `address` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'Local do registro',
  `photo_url` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'Foto do registro URL',
  `status` int(11) NULL DEFAULT 1 COMMENT 'Status ：0-sem efeito 1-tem efeito',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'Observação',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Criado em',
  `device_id` bigint(20) NULL DEFAULT NULL COMMENT 'Dispositivo ID',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_mobile_no`(`mobile_no`) USING BTREE,
  INDEX `idx_checkin_time`(`checkin_time`) USING BTREE,
  INDEX `idx_driver_id_card`(`driver_id_card`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = 'tabela de registro de ponto dos motoristas' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of qs_jt808_driver_checkin
-- ----------------------------

-- ----------------------------
-- Table structure for qs_jt808_event
-- ----------------------------
DROP TABLE IF EXISTS `qs_jt808_event`;
CREATE TABLE `qs_jt808_event`  (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT 'chave primária ID',
  `mobile_no` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT 'Telefone',
  `event_id` int(11) NOT NULL COMMENT 'Evento ID',
  `event_type` int(11) NOT NULL COMMENT 'Evento Tipo',
  `event_content` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'Evento Conteúdo',
  `event_time` datetime NOT NULL COMMENT 'Evento Horário',
  `longitude` double NULL DEFAULT NULL COMMENT 'Longitude',
  `latitude` double NULL DEFAULT NULL COMMENT 'Latitude',
  `altitude` int(11) NULL DEFAULT NULL COMMENT 'Altitude',
  `speed` int(11) NULL DEFAULT NULL COMMENT 'Velocidade',
  `direction` int(11) NULL DEFAULT NULL COMMENT 'Direção',
  `status` int(11) NULL DEFAULT 0 COMMENT 'Status ：0-Pendente 1-Tratado',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'Observação',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Criado em',
  `device_id` bigint(20) NULL DEFAULT NULL COMMENT 'Dispositivo ID',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_mobile_no`(`mobile_no`) USING BTREE,
  INDEX `idx_event_time`(`event_time`) USING BTREE,
  INDEX `idx_event_type`(`event_type`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = 'JT808 Evento registra tabela' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of qs_jt808_event
-- ----------------------------

-- ----------------------------
-- Table structure for qs_jt808_location
-- ----------------------------
DROP TABLE IF EXISTS `qs_jt808_location`;
CREATE TABLE `qs_jt808_location`  (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT 'chave primária ID',
  `mobile_no` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT 'Telefone',
  `warn_bit` int(11) NULL DEFAULT NULL COMMENT 'alarme Sinalizador',
  `status` int(11) NULL DEFAULT NULL COMMENT 'Status',
  `latitude` double NULL DEFAULT NULL COMMENT 'Latitude',
  `longitude` double NULL DEFAULT NULL COMMENT 'Longitude',
  `altitude` int(11) NULL DEFAULT NULL COMMENT 'Altitude',
  `speed` int(11) NULL DEFAULT NULL COMMENT 'Velocidade',
  `direction` int(11) NULL DEFAULT NULL COMMENT 'Direção',
  `device_time` datetime NULL DEFAULT NULL COMMENT 'Hora do dispositivo',
  `mcc` int(11) NULL DEFAULT NULL COMMENT 'movimento País código',
  `mnc` int(11) NULL DEFAULT NULL COMMENT 'movimento Rede código',
  `lac` int(11) NULL DEFAULT NULL COMMENT 'Localização Área código',
  `cell_id` int(11) NULL DEFAULT NULL COMMENT 'base estação pequeno área número',
  `gps_satellites` int(11) NULL DEFAULT NULL COMMENT 'GPS Nº de satélites',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Criado em',
  `device_id` bigint(20) NULL DEFAULT NULL COMMENT 'Dispositivo ID',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_mobile_no`(`mobile_no`) USING BTREE,
  INDEX `idx_device_time`(`device_time`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = 'Localização tabela' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of qs_jt808_location
-- ----------------------------

-- ----------------------------
-- Table structure for sys_config
-- ----------------------------
DROP TABLE IF EXISTS `sys_config`;
CREATE TABLE `sys_config`  (
  `config_id` int(5) NOT NULL AUTO_INCREMENT COMMENT 'Parâmetro chave primária',
  `config_name` varchar(100) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'Nome do parâmetro',
  `config_key` varchar(100) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'Chave do parâmetro',
  `config_value` varchar(500) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'Valor do parâmetro',
  `config_type` char(1) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT 'N' COMMENT 'Do sistema （Y Sim N não)',
  `create_by` varchar(64) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'Criado por',
  `create_time` datetime NULL DEFAULT NULL COMMENT 'Criado em',
  `update_by` varchar(64) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'quem atualizou',
  `update_time` datetime NULL DEFAULT NULL COMMENT 'Atualizado em',
  `remark` varchar(500) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Observação',
  PRIMARY KEY (`config_id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 9 CHARACTER SET = utf8 COLLATE = utf8_bin COMMENT = 'Parâmetro configuração tabela' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of sys_config
-- ----------------------------
INSERT INTO `sys_config` VALUES (1, 'Layout - tema padrão', 'sys.index.skinName', 'skin-blue', 'Y', 'admin', '2026-03-27 13:52:39', '', NULL, 'azul (skin-blue), verde (skin-green), roxo (skin-purple), vermelho (skin-red), amarelo (skin-yellow)');
INSERT INTO `sys_config` VALUES (2, 'Usuários - senha inicial da conta', 'sys.user.initPassword', '123456', 'Y', 'admin', '2026-03-27 13:52:39', '', NULL, 'Senha inicial 123456');
INSERT INTO `sys_config` VALUES (3, 'Layout - tema do menu lateral', 'sys.index.sideTheme', 'theme-dark', 'Y', 'admin', '2026-03-27 13:52:39', '', NULL, 'Tema escurotheme-dark，Tema clarotheme-light');
INSERT INTO `sys_config` VALUES (4, 'Autoatendimento - permitir cadastro de usuários', 'sys.account.registerUser', 'false', 'Y', 'admin', '2026-03-27 13:52:39', '', NULL, 'está ativo registra Usuário recurso （true Ativar ，false Fechado ）');
INSERT INTO `sys_config` VALUES (5, 'Login - lista de bloqueio', 'sys.login.blackIPList', '', 'Y', 'admin', '2026-03-27 13:52:39', '', NULL, 'Configurações login IP preto nome único limite ， vários corresponde item(ns) com;min separa ， Sim corresponde （*geral configura 、 rede trecho ）');
INSERT INTO `sys_config` VALUES (6, 'Usuários - política de troca da senha inicial', 'sys.account.initPasswordModify', '1', 'Y', 'admin', '2026-03-27 13:52:39', '', NULL, '0： inicial Senha Editar política ignora Fechado ， não há qualquer Aviso ，1： fornece avisa Usuário ， se não Editar inicial Senha ， então em login h então vai fornece avisa Alterar senha diálogo');
INSERT INTO `sys_config` VALUES (7, 'Usuários - período de validade da senha', 'sys.account.passwordValidateDays', '0', 'Y', 'admin', '2026-03-27 13:52:39', '', NULL, 'Senha Atualizar semana data （ preenche escreve Número ， dados inicializa valor para 0 não limite ， se Editar obrigatório precisa para grande em 0 pequeno em 365 correto inteiro número ） ， se excede passou este semana data login Sistema h ， então em login h então vai fornece avisa Alterar senha diálogo');
INSERT INTO `sys_config` VALUES (8, 'Parâmetros padrão do mapa', 'sys.map.param', '-50.1633,-25.0945,15', 'Y', 'admin', '2026-02-26 11:54:42', 'admin', '2026-02-26 11:54:51', 'Longitude ， Latitude ， compara exemplo escala nível');

-- ----------------------------
-- Table structure for sys_dept
-- ----------------------------
DROP TABLE IF EXISTS `sys_dept`;
CREATE TABLE `sys_dept`  (
  `dept_id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT 'Departamento id',
  `parent_id` bigint(20) NULL DEFAULT 0 COMMENT 'pai Departamento id',
  `ancestors` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'ancestral nível Lista',
  `dept_name` varchar(30) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'Nome do departamento',
  `order_num` int(4) NULL DEFAULT 0 COMMENT 'Ordem de exibição',
  `leader` varchar(20) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Responsável',
  `phone` varchar(11) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Telefone',
  `email` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'E-mail',
  `status` char(1) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '0' COMMENT 'Situação （0 Ativo 1 inativo)',
  `del_flag` char(1) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '0' COMMENT 'Sinalizador de exclusão （0 representa tabela existe 2 representa tabela Excluir ）',
  `create_by` varchar(64) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'Criado por',
  `create_time` datetime NULL DEFAULT NULL COMMENT 'Criado em',
  `update_by` varchar(64) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'quem atualizou',
  `update_time` datetime NULL DEFAULT NULL COMMENT 'Atualizado em',
  PRIMARY KEY (`dept_id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 110 CHARACTER SET = utf8 COLLATE = utf8_bin COMMENT = 'Departamento tabela' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of sys_dept
-- ----------------------------
INSERT INTO `sys_dept` VALUES (100, 0, '0', 'QS Tecnologia', 0, 'RuoYi', '15888888888', 'ry@qq.com', '0', '0', 'admin', '2026-03-27 13:52:39', '', NULL);
INSERT INTO `sys_dept` VALUES (101, 100, '0,100', 'Matriz', 1, 'RuoYi', '15888888888', 'ry@qq.com', '0', '0', 'admin', '2026-03-27 13:52:39', '', NULL);
INSERT INTO `sys_dept` VALUES (102, 100, '0,100', 'Filial', 2, 'RuoYi', '15888888888', 'ry@qq.com', '0', '0', 'admin', '2026-03-27 13:52:39', '', NULL);
INSERT INTO `sys_dept` VALUES (103, 101, '0,100,101', 'P&D', 1, 'RuoYi', '15888888888', 'ry@qq.com', '0', '0', 'admin', '2026-03-27 13:52:39', '', NULL);
INSERT INTO `sys_dept` VALUES (104, 101, '0,100,101', 'Comercial', 2, 'RuoYi', '15888888888', 'ry@qq.com', '0', '0', 'admin', '2026-03-27 13:52:39', '', NULL);
INSERT INTO `sys_dept` VALUES (105, 101, '0,100,101', 'Qualidade', 3, 'RuoYi', '15888888888', 'ry@qq.com', '0', '0', 'admin', '2026-03-27 13:52:39', '', NULL);
INSERT INTO `sys_dept` VALUES (106, 101, '0,100,101', 'Financeiro', 4, 'RuoYi', '15888888888', 'ry@qq.com', '0', '0', 'admin', '2026-03-27 13:52:39', '', NULL);
INSERT INTO `sys_dept` VALUES (107, 101, '0,100,101', 'Operações', 5, 'RuoYi', '15888888888', 'ry@qq.com', '0', '0', 'admin', '2026-03-27 13:52:39', '', NULL);
INSERT INTO `sys_dept` VALUES (108, 102, '0,100,102', 'Comercial', 1, 'RuoYi', '15888888888', 'ry@qq.com', '0', '0', 'admin', '2026-03-27 13:52:39', '', NULL);
INSERT INTO `sys_dept` VALUES (109, 102, '0,100,102', 'Financeiro', 2, 'RuoYi', '15888888888', 'ry@qq.com', '0', '0', 'admin', '2026-03-27 13:52:39', '', NULL);

-- ----------------------------
-- Table structure for sys_dict_data
-- ----------------------------
DROP TABLE IF EXISTS `sys_dict_data`;
CREATE TABLE `sys_dict_data`  (
  `dict_code` bigint(20) NOT NULL AUTO_INCREMENT COMMENT 'dicionário Código',
  `dict_sort` int(4) NULL DEFAULT 0 COMMENT 'Ordem',
  `dict_label` varchar(100) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'Rótulo',
  `dict_value` varchar(100) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'Valor',
  `dict_type` varchar(100) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'Tipo de dicionário',
  `css_class` varchar(100) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Classe CSS （ Outros estilo Estendido ）',
  `list_class` varchar(100) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'tabela Estilo da tag',
  `is_default` char(1) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT 'N' COMMENT 'define se Padrão （Y Sim N não)',
  `status` char(1) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '0' COMMENT 'status (0 Ativo 1 inativo)',
  `create_by` varchar(64) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'Criado por',
  `create_time` datetime NULL DEFAULT NULL COMMENT 'Criado em',
  `update_by` varchar(64) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'quem atualizou',
  `update_time` datetime NULL DEFAULT NULL COMMENT 'Atualizado em',
  `remark` varchar(500) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Observação',
  PRIMARY KEY (`dict_code`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 127 CHARACTER SET = utf8 COLLATE = utf8_bin COMMENT = 'Itens do dicionário tabela' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of sys_dict_data
-- ----------------------------
INSERT INTO `sys_dict_data` VALUES (1, 1, 'Masculino', '0', 'sys_user_sex', '', '', 'Y', '0', 'admin', '2026-03-27 13:52:39', '', NULL, 'Sexo Masculino');
INSERT INTO `sys_dict_data` VALUES (2, 2, 'Feminino', '1', 'sys_user_sex', '', '', 'N', '0', 'admin', '2026-03-27 13:52:39', '', NULL, 'Sexo Feminino');
INSERT INTO `sys_dict_data` VALUES (3, 3, 'Desconhecido', '2', 'sys_user_sex', '', '', 'N', '0', 'admin', '2026-03-27 13:52:39', '', NULL, 'Sexo Desconhecido');
INSERT INTO `sys_dict_data` VALUES (4, 1, 'Exibir', '0', 'sys_show_hide', '', 'primary', 'Y', '0', 'admin', '2026-03-27 13:52:39', '', NULL, 'Exibir Menu');
INSERT INTO `sys_dict_data` VALUES (5, 2, 'Oculto', '1', 'sys_show_hide', '', 'danger', 'N', '0', 'admin', '2026-03-27 13:52:39', '', NULL, 'Oculto Menu');
INSERT INTO `sys_dict_data` VALUES (6, 1, 'Ativo', '0', 'sys_normal_disable', '', 'primary', 'Y', '0', 'admin', '2026-03-27 13:52:39', '', NULL, 'Ativo Status');
INSERT INTO `sys_dict_data` VALUES (7, 2, 'Inativo', '1', 'sys_normal_disable', '', 'danger', 'N', '0', 'admin', '2026-03-27 13:52:39', '', NULL, 'Inativo Status');
INSERT INTO `sys_dict_data` VALUES (8, 1, 'Ativo', '0', 'sys_job_status', '', 'primary', 'Y', '0', 'admin', '2026-03-27 13:52:39', '', NULL, 'Ativo Status');
INSERT INTO `sys_dict_data` VALUES (9, 2, 'Pausada', '1', 'sys_job_status', '', 'danger', 'N', '0', 'admin', '2026-03-27 13:52:39', '', NULL, 'Inativo Status');
INSERT INTO `sys_dict_data` VALUES (10, 1, 'Padrão', 'DEFAULT', 'sys_job_group', '', '', 'Y', '0', 'admin', '2026-03-27 13:52:39', '', NULL, 'Padrão min grupo');
INSERT INTO `sys_dict_data` VALUES (11, 2, 'Sistema', 'SYSTEM', 'sys_job_group', '', '', 'N', '0', 'admin', '2026-03-27 13:52:39', '', NULL, 'Sistema min grupo');
INSERT INTO `sys_dict_data` VALUES (12, 1, 'Sim', 'Y', 'sys_yes_no', '', 'primary', 'Y', '0', 'admin', '2026-03-27 13:52:39', '', NULL, 'Sistema Padrão Sim');
INSERT INTO `sys_dict_data` VALUES (13, 2, 'Não', 'N', 'sys_yes_no', '', 'danger', 'N', '0', 'admin', '2026-03-27 13:52:39', '', NULL, 'Sistema Padrão Não');
INSERT INTO `sys_dict_data` VALUES (14, 1, 'Notificação', '1', 'sys_notice_type', '', 'warning', 'Y', '0', 'admin', '2026-03-27 13:52:39', '', NULL, 'Notificação');
INSERT INTO `sys_dict_data` VALUES (15, 2, 'Aviso', '2', 'sys_notice_type', '', 'success', 'N', '0', 'admin', '2026-03-27 13:52:39', '', NULL, 'Aviso');
INSERT INTO `sys_dict_data` VALUES (16, 1, 'Ativo', '0', 'sys_notice_status', '', 'primary', 'Y', '0', 'admin', '2026-03-27 13:52:39', '', NULL, 'Ativo Status');
INSERT INTO `sys_dict_data` VALUES (17, 2, 'Fechado', '1', 'sys_notice_status', '', 'danger', 'N', '0', 'admin', '2026-03-27 13:52:39', '', NULL, 'Fechado Status');
INSERT INTO `sys_dict_data` VALUES (18, 99, 'Outros', '0', 'sys_oper_type', '', 'info', 'N', '0', 'admin', '2026-03-27 13:52:39', '', NULL, 'Outros Ações');
INSERT INTO `sys_dict_data` VALUES (19, 1, 'Criar', '1', 'sys_oper_type', '', 'info', 'N', '0', 'admin', '2026-03-27 13:52:39', '', NULL, 'Criar Ações');
INSERT INTO `sys_dict_data` VALUES (20, 2, 'Editar', '2', 'sys_oper_type', '', 'info', 'N', '0', 'admin', '2026-03-27 13:52:39', '', NULL, 'Editar Ações');
INSERT INTO `sys_dict_data` VALUES (21, 3, 'Excluir', '3', 'sys_oper_type', '', 'danger', 'N', '0', 'admin', '2026-03-27 13:52:39', '', NULL, 'Excluir Ações');
INSERT INTO `sys_dict_data` VALUES (22, 4, 'Autorizar', '4', 'sys_oper_type', '', 'primary', 'N', '0', 'admin', '2026-03-27 13:52:39', '', NULL, 'Autorizar Ações');
INSERT INTO `sys_dict_data` VALUES (23, 5, 'Exportar', '5', 'sys_oper_type', '', 'warning', 'N', '0', 'admin', '2026-03-27 13:52:39', '', NULL, 'Exportar Ações');
INSERT INTO `sys_dict_data` VALUES (24, 6, 'Importar', '6', 'sys_oper_type', '', 'warning', 'N', '0', 'admin', '2026-03-27 13:52:39', '', NULL, 'Importar Ações');
INSERT INTO `sys_dict_data` VALUES (25, 7, 'Desconectar', '7', 'sys_oper_type', '', 'danger', 'N', '0', 'admin', '2026-03-27 13:52:39', '', NULL, 'Desconectar Ações');
INSERT INTO `sys_dict_data` VALUES (26, 8, 'Gerar código', '8', 'sys_oper_type', '', 'warning', 'N', '0', 'admin', '2026-03-27 13:52:39', '', NULL, 'Gerar Ações');
INSERT INTO `sys_dict_data` VALUES (27, 9, 'Limpar dados', '9', 'sys_oper_type', '', 'danger', 'N', '0', 'admin', '2026-03-27 13:52:39', '', NULL, 'Limpar Ações');
INSERT INTO `sys_dict_data` VALUES (28, 1, 'Sucesso', '0', 'sys_common_status', '', 'primary', 'N', '0', 'admin', '2026-03-27 13:52:39', '', NULL, 'Ativo Status');
INSERT INTO `sys_dict_data` VALUES (29, 2, 'Falha', '1', 'sys_common_status', '', 'danger', 'N', '0', 'admin', '2026-03-27 13:52:39', '', NULL, 'Inativo Status');
INSERT INTO `sys_dict_data` VALUES (100, 1, 'Ativo', 'ENABLE', 'qs_status', NULL, 'success', 'N', '0', 'admin', '2026-03-27 16:01:48', 'admin', '2026-03-28 15:28:09', NULL);
INSERT INTO `sys_dict_data` VALUES (101, 2, 'Inativo', 'DEACTIVATE', 'qs_status', NULL, 'danger', 'N', '0', 'admin', '2026-03-27 16:02:14', 'admin', '2026-03-28 15:27:56', NULL);
INSERT INTO `sys_dict_data` VALUES (102, 1, 'RTSP', '1', 'qs_live_stream_type', NULL, 'primary', 'N', '0', 'admin', '2026-03-27 16:03:17', '', NULL, NULL);
INSERT INTO `sys_dict_data` VALUES (103, 2, 'RTMP', '2', 'qs_live_stream_type', NULL, 'primary', 'N', '0', 'admin', '2026-03-27 16:03:33', 'admin', '2026-03-27 16:04:03', NULL);
INSERT INTO `sys_dict_data` VALUES (104, 3, 'FLV', '3', 'qs_live_stream_type', NULL, 'primary', 'N', '0', 'admin', '2026-03-27 16:03:44', '', NULL, NULL);
INSERT INTO `sys_dict_data` VALUES (105, 4, 'HLS', '4', 'qs_live_stream_type', NULL, 'primary', 'N', '0', 'admin', '2026-03-27 16:03:58', '', NULL, NULL);
INSERT INTO `sys_dict_data` VALUES (106, 5, 'ONVIF', '5', 'qs_live_stream_type', NULL, 'primary', 'N', '0', 'admin', '2026-03-27 16:04:17', '', NULL, NULL);
INSERT INTO `sys_dict_data` VALUES (107, 6, 'Arquivo de vídeo', '6', 'qs_live_stream_type', NULL, 'primary', 'N', '0', 'admin', '2026-03-27 16:04:33', '', NULL, NULL);
INSERT INTO `sys_dict_data` VALUES (108, 7, 'Hikvision SDK', '7', 'qs_live_stream_type', NULL, 'primary', 'N', '0', 'admin', '2026-03-27 16:04:45', '', NULL, NULL);
INSERT INTO `sys_dict_data` VALUES (109, 8, 'Hikvision ISUP', '8', 'qs_live_stream_type', NULL, 'primary', 'N', '0', 'admin', '2026-03-27 16:04:56', '', NULL, NULL);
INSERT INTO `sys_dict_data` VALUES (110, 9, 'Dahua SDK', '9', 'qs_live_stream_type', NULL, 'primary', 'N', '0', 'admin', '2026-03-27 16:05:15', '', NULL, NULL);
INSERT INTO `sys_dict_data` VALUES (111, 10, 'Uniview SDK', '10', 'qs_live_stream_type', NULL, 'primary', 'N', '1', 'admin', '2026-03-27 16:05:30', 'admin', '2026-04-15 14:29:20', NULL);
INSERT INTO `sys_dict_data` VALUES (112, 11, 'Tiandy SDK', '11', 'qs_live_stream_type', NULL, 'primary', 'N', '1', 'admin', '2026-03-27 16:05:41', 'admin', '2026-04-15 14:29:12', NULL);
INSERT INTO `sys_dict_data` VALUES (113, 12, 'GB28181', '12', 'qs_live_stream_type', NULL, 'primary', 'N', '0', 'admin', '2026-03-27 16:05:54', 'admin', '2026-04-25 13:38:11', NULL);
INSERT INTO `sys_dict_data` VALUES (114, 13, 'PUSH', '13', 'qs_live_stream_type', NULL, 'primary', 'N', '0', 'admin', '2026-03-27 16:06:10', 'admin', '2026-04-25 13:38:06', NULL);
INSERT INTO `sys_dict_data` VALUES (115, 14, 'JT1078', '14', 'qs_live_stream_type', NULL, 'primary', 'N', '0', 'admin', '2026-03-27 16:06:22', 'admin', '2026-04-26 20:31:03', NULL);
INSERT INTO `sys_dict_data` VALUES (116, 1, 'Stream principal', '1', 'qs_stream_type', NULL, 'primary', 'N', '0', 'admin', '2026-03-30 12:34:27', '', NULL, NULL);
INSERT INTO `sys_dict_data` VALUES (117, 2, 'Stream secundário', '2', 'qs_stream_type', NULL, 'warning', 'N', '0', 'admin', '2026-03-30 12:34:39', '', NULL, NULL);
INSERT INTO `sys_dict_data` VALUES (118, 3, 'Terceiro stream', '3', 'qs_stream_type', NULL, 'info', 'N', '0', 'admin', '2026-03-30 12:34:48', '', NULL, NULL);
INSERT INTO `sys_dict_data` VALUES (119, 1, 'UDP', 'UDP', 'qs_protocol', NULL, 'info', 'N', '0', 'admin', '2026-03-30 12:35:05', '', NULL, NULL);
INSERT INTO `sys_dict_data` VALUES (120, 2, 'TCP', 'TCP', 'qs_protocol', NULL, 'primary', 'N', '0', 'admin', '2026-03-30 12:35:15', '', NULL, NULL);
INSERT INTO `sys_dict_data` VALUES (121, 1, 'Offline', 'OFFLINE', 'qs_device_status', NULL, 'danger', 'N', '0', 'admin', '2026-03-30 12:35:31', '', NULL, NULL);
INSERT INTO `sys_dict_data` VALUES (122, 2, 'Online', 'ON', 'qs_device_status', NULL, 'success', 'N', '0', 'admin', '2026-03-30 12:35:43', '', NULL, NULL);
INSERT INTO `sys_dict_data` VALUES (123, 1, 'Cadastro manual', '1', 'qs_online_type', NULL, 'primary', 'N', '0', 'admin', '2026-03-30 14:14:46', '', NULL, NULL);
INSERT INTO `sys_dict_data` VALUES (124, 2, 'Registro ativo', '2', 'qs_online_type', NULL, 'primary', 'N', '0', 'admin', '2026-03-30 14:14:55', '', NULL, NULL);
INSERT INTO `sys_dict_data` VALUES (125, 1, 'WS-UsernameToken', '1', 'qs_onvif_auth', NULL, 'primary', 'N', '0', 'admin', '2026-04-09 22:06:08', 'admin', '2026-04-09 22:06:37', NULL);
INSERT INTO `sys_dict_data` VALUES (126, 2, 'Digest', '2', 'qs_onvif_auth', NULL, 'primary', 'N', '0', 'admin', '2026-04-09 22:06:28', '', NULL, NULL);

-- ----------------------------
-- Table structure for sys_dict_type
-- ----------------------------
DROP TABLE IF EXISTS `sys_dict_type`;
CREATE TABLE `sys_dict_type`  (
  `dict_id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT 'dicionário chave primária',
  `dict_name` varchar(100) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'Nome do dicionário',
  `dict_type` varchar(100) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'Tipo de dicionário',
  `status` char(1) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '0' COMMENT 'status (0 Ativo 1 inativo)',
  `create_by` varchar(64) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'Criado por',
  `create_time` datetime NULL DEFAULT NULL COMMENT 'Criado em',
  `update_by` varchar(64) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'quem atualizou',
  `update_time` datetime NULL DEFAULT NULL COMMENT 'Atualizado em',
  `remark` varchar(500) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Observação',
  PRIMARY KEY (`dict_id`) USING BTREE,
  UNIQUE INDEX `dict_type`(`dict_type`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 107 CHARACTER SET = utf8 COLLATE = utf8_bin COMMENT = 'Tipo de dicionário tabela' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of sys_dict_type
-- ----------------------------
INSERT INTO `sys_dict_type` VALUES (1, 'Sexo do usuário', 'sys_user_sex', '0', 'admin', '2026-03-27 13:52:39', '', NULL, 'Sexo do usuário Lista');
INSERT INTO `sys_dict_type` VALUES (2, 'Situação do menu', 'sys_show_hide', '0', 'admin', '2026-03-27 13:52:39', '', NULL, 'Situação do menu Lista');
INSERT INTO `sys_dict_type` VALUES (3, 'Interruptor do sistema', 'sys_normal_disable', '0', 'admin', '2026-03-27 13:52:39', '', NULL, 'Interruptor do sistema Lista');
INSERT INTO `sys_dict_type` VALUES (4, 'Situação da tarefa', 'sys_job_status', '0', 'admin', '2026-03-27 13:52:39', '', NULL, 'Situação da tarefa Lista');
INSERT INTO `sys_dict_type` VALUES (5, 'Grupo da tarefa', 'sys_job_group', '0', 'admin', '2026-03-27 13:52:39', '', NULL, 'Grupo da tarefa Lista');
INSERT INTO `sys_dict_type` VALUES (6, 'Sim/Não do sistema', 'sys_yes_no', '0', 'admin', '2026-03-27 13:52:39', '', NULL, 'Sim/Não do sistema Lista');
INSERT INTO `sys_dict_type` VALUES (7, 'Tipo de aviso', 'sys_notice_type', '0', 'admin', '2026-03-27 13:52:39', '', NULL, 'Tipo de aviso Lista');
INSERT INTO `sys_dict_type` VALUES (8, 'Situação do aviso', 'sys_notice_status', '0', 'admin', '2026-03-27 13:52:39', '', NULL, 'Situação do aviso Lista');
INSERT INTO `sys_dict_type` VALUES (9, 'Tipo de operação', 'sys_oper_type', '0', 'admin', '2026-03-27 13:52:39', '', NULL, 'Tipo de operação Lista');
INSERT INTO `sys_dict_type` VALUES (10, 'Situação do sistema', 'sys_common_status', '0', 'admin', '2026-03-27 13:52:39', '', NULL, 'Resultado Lista');
INSERT INTO `sys_dict_type` VALUES (100, 'Status do dispositivo', 'qs_status', '0', 'admin', '2026-03-27 16:01:17', 'admin', '2026-03-30 12:32:25', 'Status do dispositivo Lista');
INSERT INTO `sys_dict_type` VALUES (101, 'Tipo de conexão do stream', 'qs_live_stream_type', '0', 'admin', '2026-03-27 16:02:51', 'admin', '2026-03-30 12:32:34', 'Tipo de conexão do stream Lista');
INSERT INTO `sys_dict_type` VALUES (102, 'Tipo de stream', 'qs_stream_type', '0', 'admin', '2026-03-30 12:32:17', '', NULL, 'Tipo de stream Lista');
INSERT INTO `sys_dict_type` VALUES (103, 'Protocolo de transporte', 'qs_protocol', '0', 'admin', '2026-03-30 12:33:46', '', NULL, 'Protocolo de transporte Lista');
INSERT INTO `sys_dict_type` VALUES (104, 'Status do dispositivo', 'qs_device_status', '0', 'admin', '2026-03-30 12:34:08', '', NULL, 'Status do dispositivo Lista');
INSERT INTO `sys_dict_type` VALUES (105, 'Tipo de conexão', 'qs_online_type', '0', 'admin', '2026-03-30 14:14:29', '', NULL, 'Tipo de conexão Lista');
INSERT INTO `sys_dict_type` VALUES (106, 'Tipo de autenticação ONVIF', 'qs_onvif_auth', '0', 'admin', '2026-04-09 22:05:39', '', NULL, 'Tipo de autenticação ONVIF Lista');

-- ----------------------------
-- Table structure for sys_job
-- ----------------------------
DROP TABLE IF EXISTS `sys_job`;
CREATE TABLE `sys_job`  (
  `job_id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT 'tarefa ID',
  `job_name` varchar(64) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL DEFAULT '' COMMENT 'Nome da tarefa',
  `job_group` varchar(64) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL DEFAULT 'DEFAULT' COMMENT 'Grupo da tarefa',
  `invoke_target` varchar(500) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'Método a invocar',
  `cron_expression` varchar(255) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'cron Expressão cron',
  `misfire_policy` varchar(20) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '3' COMMENT 'programação executa linha Erro política ignora （1 Executar imediatamente 2 Executar uma vez 3 Descartar execução ）',
  `concurrent` char(1) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '1' COMMENT 'Concorrente executa linha （0 Permitir 1 Bloquear ）',
  `status` char(1) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '0' COMMENT 'status (0 Ativo 1 Pausada ）',
  `create_by` varchar(64) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'Criado por',
  `create_time` datetime NULL DEFAULT NULL COMMENT 'Criado em',
  `update_by` varchar(64) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'quem atualizou',
  `update_time` datetime NULL DEFAULT NULL COMMENT 'Atualizado em',
  `remark` varchar(500) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'Observação Informações',
  PRIMARY KEY (`job_id`, `job_name`, `job_group`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 109 CHARACTER SET = utf8 COLLATE = utf8_bin COMMENT = 'Tarefas agendadas chama grau tabela' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of sys_job
-- ----------------------------
INSERT INTO `sys_job` VALUES (100, 'Hikvision SDK Status do dispositivo tarefa', 'SYSTEM', 'haiKangTask.task', '0 * * * * ?', '1', '1', '1', 'admin', '2026-03-28 15:08:44', 'admin', '2026-05-08 16:10:42', '');
INSERT INTO `sys_job` VALUES (101, 'Hikvision isup Status do dispositivo tarefa', 'SYSTEM', 'haiKangIsupTask.task', '0 * * * * ?', '1', '1', '1', 'admin', '2026-03-30 13:40:49', 'admin', '2026-05-07 21:47:49', '');
INSERT INTO `sys_job` VALUES (102, 'Dahua SDK Status do dispositivo tarefa', 'SYSTEM', 'daHuaTask.task', '0 * * * * ?', '1', '1', '1', 'admin', '2026-03-30 22:49:53', 'admin', '2026-05-07 21:47:50', '');
INSERT INTO `sys_job` VALUES (103, 'Status do dispositivo tarefa', 'SYSTEM', 'qsDeviceTask.task', '0 * * * * ?', '1', '1', '1', 'admin', '2026-04-10 02:35:01', 'admin', '2026-05-07 21:47:52', '');
INSERT INTO `sys_job` VALUES (104, 'Status do dispositivo ONVIF', 'SYSTEM', 'onvifTask.task', '0 * * * * ?', '1', '1', '1', 'admin', '2026-04-10 12:41:29', 'admin', '2026-05-07 21:47:54', '');
INSERT INTO `sys_job` VALUES (105, 'Programado Buscar aguarda Excluir Gravação Arquivo', 'SYSTEM', 'cloudRecordTask.task', '0 0 0 * * ?', '1', '1', '1', 'admin', '2026-04-11 13:33:40', '', '2026-05-07 21:47:56', '');
INSERT INTO `sys_job` VALUES (106, 'Programação de gravação tarefa', 'SYSTEM', 'recordPlanTask.task', '0 0/10 * * * ?', '1', '1', '1', 'admin', '2026-04-12 22:53:58', 'admin', '2026-05-07 21:47:57', '');
INSERT INTO `sys_job` VALUES (107, 'GB28181 Status do dispositivo Sincronizar tarefa', 'SYSTEM', 'gb28181Task.task', '0 * * * * ?', '1', '1', '1', 'admin', '2026-04-26 22:41:58', 'admin', '2026-05-07 21:47:59', '');
INSERT INTO `sys_job` VALUES (108, 'JT1078 Status do dispositivo Sincronizar tarefa', 'SYSTEM', 'jt1078Task.task', '0 * * * * ?', '1', '1', '1', 'admin', '2026-04-26 22:42:46', 'admin', '2026-05-07 21:48:00', '');

-- ----------------------------
-- Table structure for sys_job_log
-- ----------------------------
DROP TABLE IF EXISTS `sys_job_log`;
CREATE TABLE `sys_job_log`  (
  `job_log_id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT 'tarefa Log ID',
  `job_name` varchar(64) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'Nome da tarefa',
  `job_group` varchar(64) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'Grupo da tarefa',
  `invoke_target` varchar(500) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'Método a invocar',
  `job_message` varchar(500) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Log',
  `status` char(1) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '0' COMMENT 'Status da execução （0 Ativo 1 falha)',
  `exception_info` varchar(2000) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'Detalhes do erro',
  `start_time` datetime NULL DEFAULT NULL COMMENT 'executa linha Início',
  `end_time` datetime NULL DEFAULT NULL COMMENT 'executa linha Fim',
  `create_time` datetime NULL DEFAULT NULL COMMENT 'Criado em',
  PRIMARY KEY (`job_log_id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 30 CHARACTER SET = utf8 COLLATE = utf8_bin COMMENT = 'Tarefas agendadas Log de execuções tabela' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of sys_job_log
-- ----------------------------

-- ----------------------------
-- Table structure for sys_logininfor
-- ----------------------------
DROP TABLE IF EXISTS `sys_logininfor`;
CREATE TABLE `sys_logininfor`  (
  `info_id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT 'acessa questão ID',
  `user_name` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'conta do usuário',
  `ipaddr` varchar(128) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'login IP Endereço',
  `status` char(1) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '0' COMMENT 'Resultado （0 Sucesso 1 falha)',
  `msg` varchar(255) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'Aviso Informações',
  `access_time` datetime NULL DEFAULT NULL COMMENT 'Data do acesso',
  PRIMARY KEY (`info_id`) USING BTREE,
  INDEX `idx_sys_logininfor_s`(`status`) USING BTREE,
  INDEX `idx_sys_logininfor_lt`(`access_time`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 198 CHARACTER SET = utf8 COLLATE = utf8_bin COMMENT = 'Sistema acessa questão registra' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of sys_logininfor
-- ----------------------------

-- ----------------------------
-- Table structure for sys_menu
-- ----------------------------
DROP TABLE IF EXISTS `sys_menu`;
CREATE TABLE `sys_menu`  (
  `menu_id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT 'Menu ID',
  `menu_name` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'Nome do menu',
  `parent_id` bigint(20) NULL DEFAULT 0 COMMENT 'pai Menu ID',
  `order_num` int(4) NULL DEFAULT 0 COMMENT 'Ordem de exibição',
  `path` varchar(200) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'Caminho da rota',
  `component` varchar(255) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Caminho do componente',
  `query` varchar(255) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Parâmetros da rota',
  `route_name` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'Nome da rota',
  `is_frame` int(1) NULL DEFAULT 1 COMMENT 'define se é Link externo （0 Sim 1 não)',
  `is_cache` int(1) NULL DEFAULT 0 COMMENT 'Manter em cache （0 Em cache 1 Sem cache ）',
  `menu_type` char(1) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'Tipo de menu （M Pasta C Menu F Botão ）',
  `visible` char(1) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '0' COMMENT 'Situação do menu （0 Exibir 1 Oculto ）',
  `status` char(1) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '0' COMMENT 'Situação do menu （0 Ativo 1 inativo)',
  `perms` varchar(100) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Chave de permissão',
  `icon` varchar(100) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '#' COMMENT 'Ícone do menu',
  `create_by` varchar(64) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'Criado por',
  `create_time` datetime NULL DEFAULT NULL COMMENT 'Criado em',
  `update_by` varchar(64) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'quem atualizou',
  `update_time` datetime NULL DEFAULT NULL COMMENT 'Atualizado em',
  `remark` varchar(500) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'Observação',
  PRIMARY KEY (`menu_id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2013 CHARACTER SET = utf8 COLLATE = utf8_bin COMMENT = 'Permissões de menu tabela' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of sys_menu
-- ----------------------------
INSERT INTO `sys_menu` VALUES (1, 'Sistema', 0, 12, 'system', NULL, '', '', 1, 0, 'M', '0', '0', '', 'system', 'admin', '2026-03-27 13:52:39', 'admin', '2026-05-17 21:33:11', 'Sistema Pasta');
INSERT INTO `sys_menu` VALUES (2, 'Monitoramento', 0, 13, 'monitor', NULL, '', '', 1, 0, 'M', '0', '0', '', 'monitor', 'admin', '2026-03-27 13:52:39', 'admin', '2026-05-17 21:33:17', 'Monitoramento Pasta');
INSERT INTO `sys_menu` VALUES (3, 'Ferramentas', 0, 14, 'tool', NULL, '', '', 1, 0, 'M', '0', '0', '', 'tool', 'admin', '2026-03-27 13:52:39', 'admin', '2026-05-17 21:33:21', 'Ferramentas Pasta');
INSERT INTO `sys_menu` VALUES (100, 'Usuários', 1, 1, 'user', 'system/user/index', '', '', 1, 0, 'C', '0', '0', 'system:user:list', 'user', 'admin', '2026-03-27 13:52:39', '', NULL, 'Usuários Menu');
INSERT INTO `sys_menu` VALUES (101, 'Perfis', 1, 2, 'role', 'system/role/index', '', '', 1, 0, 'C', '0', '0', 'system:role:list', 'peoples', 'admin', '2026-03-27 13:52:39', '', NULL, 'Perfis Menu');
INSERT INTO `sys_menu` VALUES (102, 'Menus', 1, 3, 'menu', 'system/menu/index', '', '', 1, 0, 'C', '0', '0', 'system:menu:list', 'tree-table', 'admin', '2026-03-27 13:52:39', '', NULL, 'Menus Menu');
INSERT INTO `sys_menu` VALUES (103, 'Departamentos', 1, 4, 'dept', 'system/dept/index', '', '', 1, 0, 'C', '0', '0', 'system:dept:list', 'tree', 'admin', '2026-03-27 13:52:39', '', NULL, 'Departamentos Menu');
INSERT INTO `sys_menu` VALUES (104, 'Cargos', 1, 5, 'post', 'system/post/index', '', '', 1, 0, 'C', '0', '0', 'system:post:list', 'post', 'admin', '2026-03-27 13:52:39', '', NULL, 'Cargos Menu');
INSERT INTO `sys_menu` VALUES (105, 'Dicionários', 1, 6, 'dict', 'system/dict/index', '', '', 1, 0, 'C', '0', '0', 'system:dict:list', 'dict', 'admin', '2026-03-27 13:52:39', '', NULL, 'Dicionários Menu');
INSERT INTO `sys_menu` VALUES (106, 'Parâmetros', 1, 7, 'config', 'system/config/index', '', '', 1, 0, 'C', '0', '0', 'system:config:list', 'edit', 'admin', '2026-03-27 13:52:39', '', NULL, 'Parâmetros Menu');
INSERT INTO `sys_menu` VALUES (107, 'Avisos', 1, 8, 'notice', 'system/notice/index', '', '', 1, 0, 'C', '0', '0', 'system:notice:list', 'message', 'admin', '2026-03-27 13:52:39', '', NULL, 'Avisos Menu');
INSERT INTO `sys_menu` VALUES (108, 'Logs', 1, 9, 'log', '', '', '', 1, 0, 'M', '0', '0', '', 'log', 'admin', '2026-03-27 13:52:39', '', NULL, 'Logs Menu');
INSERT INTO `sys_menu` VALUES (109, 'Usuários online', 2, 1, 'online', 'monitor/online/index', '', '', 1, 0, 'C', '0', '0', 'monitor:online:list', 'online', 'admin', '2026-03-27 13:52:39', '', NULL, 'Usuários online Menu');
INSERT INTO `sys_menu` VALUES (110, 'Tarefas agendadas', 2, 2, 'job', 'monitor/job/index', '', '', 1, 0, 'C', '0', '0', 'monitor:job:list', 'job', 'admin', '2026-03-27 13:52:39', '', NULL, 'Tarefas agendadas Menu');
INSERT INTO `sys_menu` VALUES (111, 'Console do Sentinel', 2, 3, 'http://localhost:8718', '', '', '', 0, 0, 'C', '0', '0', 'monitor:sentinel:list', 'sentinel', 'admin', '2026-03-27 13:52:39', '', NULL, 'Stream quantidade controle Menu');
INSERT INTO `sys_menu` VALUES (112, 'Console do Nacos', 2, 4, 'http://localhost:8848/nacos', '', '', '', 0, 0, 'C', '0', '0', 'monitor:nacos:list', 'nacos', 'admin', '2026-03-27 13:52:39', '', NULL, 'Serviço gestão trata Menu');
INSERT INTO `sys_menu` VALUES (113, 'Console do Admin', 2, 5, 'http://localhost:9100/login', '', '', '', 0, 0, 'C', '0', '0', 'monitor:server:list', 'server', 'admin', '2026-03-27 13:52:39', '', NULL, 'Serviço monitoramento Menu');
INSERT INTO `sys_menu` VALUES (114, 'Construtor de formulários', 3, 1, 'build', 'tool/build/index', '', '', 1, 0, 'C', '0', '0', 'tool:build:list', 'build', 'admin', '2026-03-27 13:52:39', '', NULL, 'Construtor de formulários Menu');
INSERT INTO `sys_menu` VALUES (115, 'Gerador de código', 3, 2, 'gen', 'tool/gen/index', '', '', 1, 0, 'C', '0', '0', 'tool:gen:list', 'code', 'admin', '2026-03-27 13:52:39', '', NULL, 'Gerador de código Menu');
INSERT INTO `sys_menu` VALUES (116, 'API do sistema', 3, 3, 'http://localhost:8080/swagger-ui/index.html', '', '', '', 0, 0, 'C', '0', '0', 'tool:swagger:list', 'swagger', 'admin', '2026-03-27 13:52:39', '', NULL, 'API do sistema Menu');
INSERT INTO `sys_menu` VALUES (500, 'Log de operações', 108, 1, 'operlog', 'system/operlog/index', '', '', 1, 0, 'C', '0', '0', 'system:operlog:list', 'form', 'admin', '2026-03-27 13:52:39', '', NULL, 'Log de operações Menu');
INSERT INTO `sys_menu` VALUES (501, 'Log de acessos', 108, 2, 'logininfor', 'system/logininfor/index', '', '', 1, 0, 'C', '0', '0', 'system:logininfor:list', 'logininfor', 'admin', '2026-03-27 13:52:39', '', NULL, 'Log de acessos Menu');
INSERT INTO `sys_menu` VALUES (1000, 'Consultar usuário', 100, 1, '', '', '', '', 1, 0, 'F', '0', '0', 'system:user:query', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1001, 'Criar usuário', 100, 2, '', '', '', '', 1, 0, 'F', '0', '0', 'system:user:add', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1002, 'Editar usuário', 100, 3, '', '', '', '', 1, 0, 'F', '0', '0', 'system:user:edit', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1003, 'Excluir usuário', 100, 4, '', '', '', '', 1, 0, 'F', '0', '0', 'system:user:remove', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1004, 'Exportar usuários', 100, 5, '', '', '', '', 1, 0, 'F', '0', '0', 'system:user:export', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1005, 'Importar usuários', 100, 6, '', '', '', '', 1, 0, 'F', '0', '0', 'system:user:import', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1006, 'Redefinir senha', 100, 7, '', '', '', '', 1, 0, 'F', '0', '0', 'system:user:resetPwd', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1007, 'Consultar perfil', 101, 1, '', '', '', '', 1, 0, 'F', '0', '0', 'system:role:query', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1008, 'Criar perfil', 101, 2, '', '', '', '', 1, 0, 'F', '0', '0', 'system:role:add', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1009, 'Editar perfil', 101, 3, '', '', '', '', 1, 0, 'F', '0', '0', 'system:role:edit', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1010, 'Excluir perfil', 101, 4, '', '', '', '', 1, 0, 'F', '0', '0', 'system:role:remove', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1011, 'Exportar perfis', 101, 5, '', '', '', '', 1, 0, 'F', '0', '0', 'system:role:export', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1012, 'Consultar menu', 102, 1, '', '', '', '', 1, 0, 'F', '0', '0', 'system:menu:query', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1013, 'Criar menu', 102, 2, '', '', '', '', 1, 0, 'F', '0', '0', 'system:menu:add', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1014, 'Editar menu', 102, 3, '', '', '', '', 1, 0, 'F', '0', '0', 'system:menu:edit', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1015, 'Excluir menu', 102, 4, '', '', '', '', 1, 0, 'F', '0', '0', 'system:menu:remove', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1016, 'Consultar departamento', 103, 1, '', '', '', '', 1, 0, 'F', '0', '0', 'system:dept:query', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1017, 'Criar departamento', 103, 2, '', '', '', '', 1, 0, 'F', '0', '0', 'system:dept:add', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1018, 'Editar departamento', 103, 3, '', '', '', '', 1, 0, 'F', '0', '0', 'system:dept:edit', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1019, 'Excluir departamento', 103, 4, '', '', '', '', 1, 0, 'F', '0', '0', 'system:dept:remove', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1020, 'Consultar cargo', 104, 1, '', '', '', '', 1, 0, 'F', '0', '0', 'system:post:query', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1021, 'Criar cargo', 104, 2, '', '', '', '', 1, 0, 'F', '0', '0', 'system:post:add', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1022, 'Editar cargo', 104, 3, '', '', '', '', 1, 0, 'F', '0', '0', 'system:post:edit', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1023, 'Excluir cargo', 104, 4, '', '', '', '', 1, 0, 'F', '0', '0', 'system:post:remove', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1024, 'Exportar cargos', 104, 5, '', '', '', '', 1, 0, 'F', '0', '0', 'system:post:export', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1025, 'Consultar dicionário', 105, 1, '#', '', '', '', 1, 0, 'F', '0', '0', 'system:dict:query', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1026, 'Criar dicionário', 105, 2, '#', '', '', '', 1, 0, 'F', '0', '0', 'system:dict:add', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1027, 'Editar dicionário', 105, 3, '#', '', '', '', 1, 0, 'F', '0', '0', 'system:dict:edit', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1028, 'Excluir dicionário', 105, 4, '#', '', '', '', 1, 0, 'F', '0', '0', 'system:dict:remove', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1029, 'Exportar dicionários', 105, 5, '#', '', '', '', 1, 0, 'F', '0', '0', 'system:dict:export', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1030, 'Consultar parâmetro', 106, 1, '#', '', '', '', 1, 0, 'F', '0', '0', 'system:config:query', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1031, 'Criar parâmetro', 106, 2, '#', '', '', '', 1, 0, 'F', '0', '0', 'system:config:add', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1032, 'Editar parâmetro', 106, 3, '#', '', '', '', 1, 0, 'F', '0', '0', 'system:config:edit', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1033, 'Excluir parâmetro', 106, 4, '#', '', '', '', 1, 0, 'F', '0', '0', 'system:config:remove', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1034, 'Exportar parâmetros', 106, 5, '#', '', '', '', 1, 0, 'F', '0', '0', 'system:config:export', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1035, 'Consultar aviso', 107, 1, '#', '', '', '', 1, 0, 'F', '0', '0', 'system:notice:query', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1036, 'Criar aviso', 107, 2, '#', '', '', '', 1, 0, 'F', '0', '0', 'system:notice:add', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1037, 'Editar aviso', 107, 3, '#', '', '', '', 1, 0, 'F', '0', '0', 'system:notice:edit', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1038, 'Excluir aviso', 107, 4, '#', '', '', '', 1, 0, 'F', '0', '0', 'system:notice:remove', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1039, 'Consultar operação', 500, 1, '#', '', '', '', 1, 0, 'F', '0', '0', 'system:operlog:query', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1040, 'Excluir operação', 500, 2, '#', '', '', '', 1, 0, 'F', '0', '0', 'system:operlog:remove', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1041, 'Exportar log', 500, 3, '#', '', '', '', 1, 0, 'F', '0', '0', 'system:operlog:export', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1042, 'Consultar acesso', 501, 1, '#', '', '', '', 1, 0, 'F', '0', '0', 'system:logininfor:query', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1043, 'Excluir acesso', 501, 2, '#', '', '', '', 1, 0, 'F', '0', '0', 'system:logininfor:remove', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1044, 'Exportar log', 501, 3, '#', '', '', '', 1, 0, 'F', '0', '0', 'system:logininfor:export', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1045, 'Desbloquear conta', 501, 4, '#', '', '', '', 1, 0, 'F', '0', '0', 'system:logininfor:unlock', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1046, 'Consultar sessão', 109, 1, '#', '', '', '', 1, 0, 'F', '0', '0', 'monitor:online:query', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1047, 'Desconectar em lote', 109, 2, '#', '', '', '', 1, 0, 'F', '0', '0', 'monitor:online:batchLogout', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1048, 'Desconectar sessão', 109, 3, '#', '', '', '', 1, 0, 'F', '0', '0', 'monitor:online:forceLogout', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1049, 'Consultar tarefa', 110, 1, '#', '', '', '', 1, 0, 'F', '0', '0', 'monitor:job:query', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1050, 'Criar tarefa', 110, 2, '#', '', '', '', 1, 0, 'F', '0', '0', 'monitor:job:add', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1051, 'Editar tarefa', 110, 3, '#', '', '', '', 1, 0, 'F', '0', '0', 'monitor:job:edit', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1052, 'Excluir tarefa', 110, 4, '#', '', '', '', 1, 0, 'F', '0', '0', 'monitor:job:remove', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1053, 'Alterar situação', 110, 5, '#', '', '', '', 1, 0, 'F', '0', '0', 'monitor:job:changeStatus', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1054, 'Exportar tarefas', 110, 6, '#', '', '', '', 1, 0, 'F', '0', '0', 'monitor:job:export', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1055, 'Consultar geração', 115, 1, '#', '', '', '', 1, 0, 'F', '0', '0', 'tool:gen:query', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1056, 'Editar geração', 115, 2, '#', '', '', '', 1, 0, 'F', '0', '0', 'tool:gen:edit', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1057, 'Excluir geração', 115, 3, '#', '', '', '', 1, 0, 'F', '0', '0', 'tool:gen:remove', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1058, 'Importar tabela', 115, 2, '#', '', '', '', 1, 0, 'F', '0', '0', 'tool:gen:import', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1059, 'Pré-visualizar código', 115, 4, '#', '', '', '', 1, 0, 'F', '0', '0', 'tool:gen:preview', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1060, 'Gerar código', 115, 5, '#', '', '', '', 1, 0, 'F', '0', '0', 'tool:gen:code', '#', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_menu` VALUES (2000, 'Dispositivos', 0, 4, 'device', 'qs/device/index', NULL, 'device', 1, 0, 'C', '0', '0', '', 'clipboard', 'admin', '2026-03-27 16:12:03', 'admin', '2026-04-27 13:26:53', '');
INSERT INTO `sys_menu` VALUES (2001, 'Servidores de mídia', 0, 10, 'mediaServer', 'zlm/mediaServer/index', NULL, 'mediaServer', 1, 0, 'C', '0', '0', '', 'clipboard', 'admin', '2026-04-10 15:42:29', 'admin', '2026-05-20 13:59:36', '');
INSERT INTO `sys_menu` VALUES (2002, 'Gravações em nuvem', 0, 9, 'cloudRecord', 'zlm/cloudRecord/index', NULL, 'cloudRecord', 1, 0, 'C', '0', '0', '', 'date-range', 'admin', '2026-04-10 22:23:15', 'admin', '2026-05-20 13:59:41', '');
INSERT INTO `sys_menu` VALUES (2003, 'Programação de gravação', 0, 8, 'recordPlan', 'zlm/recordPlan/index', NULL, 'recordPlan', 1, 0, 'C', '0', '0', '', 'client', 'admin', '2026-04-11 22:36:33', 'admin', '2026-05-20 13:59:46', '');
INSERT INTO `sys_menu` VALUES (2004, 'Organização', 0, 7, 'common', NULL, NULL, '', 1, 0, 'M', '0', '0', '', 'build', 'admin', '2026-04-14 14:21:47', 'admin', '2026-05-20 13:59:50', '');
INSERT INTO `sys_menu` VALUES (2005, 'Regiões', 2004, 1, 'region', 'qs/common/region', NULL, 'region', 1, 0, 'C', '0', '0', NULL, 'code', 'admin', '2026-04-14 14:22:27', '', NULL, '');
INSERT INTO `sys_menu` VALUES (2006, 'Grupos', 2004, 2, 'group', 'qs/common/group', NULL, 'group', 1, 0, 'C', '0', '0', NULL, 'dashboard', 'admin', '2026-04-14 14:23:34', '', NULL, '');
INSERT INTO `sys_menu` VALUES (2007, 'Mapa', 0, 3, 'map', 'qs/map/index', NULL, 'map', 1, 0, 'C', '0', '0', 'map', 'component', 'admin', '2026-04-15 00:45:20', 'admin', '2026-04-27 13:26:56', '');
INSERT INTO `sys_menu` VALUES (2008, 'Mosaico', 0, 1, 'live', 'qs/live/index', NULL, 'live', 1, 0, 'C', '0', '0', NULL, 'button', 'admin', '2026-04-15 14:47:32', '', NULL, '');
INSERT INTO `sys_menu` VALUES (2009, 'Reprodução', 0, 2, 'recordPlayback', 'zlm/recordPlayback/index', NULL, 'recordPlayback', 1, 0, 'C', '0', '0', NULL, 'education', 'admin', '2026-04-27 13:27:57', '', NULL, '');
INSERT INTO `sys_menu` VALUES (2010, 'Cascateamento GB28181', 0, 11, 'platform', 'qs/platform/index', NULL, 'platform', 1, 0, 'C', '0', '0', '', 'input', 'admin', '2026-05-13 17:59:33', 'admin', '2026-05-20 13:59:31', '');
INSERT INTO `sys_menu` VALUES (2011, 'Snapshots', 0, 5, 'snapshot', 'qs/snapshot/index', NULL, 'snapshot', 1, 0, 'C', '0', '0', NULL, 'shopping', 'admin', '2026-05-17 21:34:54', '', NULL, '');
INSERT INTO `sys_menu` VALUES (2012, 'Alarmes', 0, 6, 'alarm', 'qs/alarm/index', NULL, 'alarm', 1, 0, 'C', '0', '0', NULL, 'date', 'admin', '2026-05-20 14:00:49', '', NULL, '');

-- ----------------------------
-- Table structure for sys_notice
-- ----------------------------
DROP TABLE IF EXISTS `sys_notice`;
CREATE TABLE `sys_notice`  (
  `notice_id` int(4) NOT NULL AUTO_INCREMENT COMMENT 'Aviso ID',
  `notice_title` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'Título do aviso',
  `notice_type` char(1) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'Tipo de aviso （1 Notificação 2 Aviso ）',
  `notice_content` longblob NULL COMMENT 'Aviso Conteúdo',
  `status` char(1) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '0' COMMENT 'Aviso status (0 Ativo 1 Fechado ）',
  `create_by` varchar(64) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'Criado por',
  `create_time` datetime NULL DEFAULT NULL COMMENT 'Criado em',
  `update_by` varchar(64) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'quem atualizou',
  `update_time` datetime NULL DEFAULT NULL COMMENT 'Atualizado em',
  `remark` varchar(255) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Observação',
  PRIMARY KEY (`notice_id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2 CHARACTER SET = utf8 COLLATE = utf8_bin COMMENT = 'Avisos tabela' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of sys_notice
-- ----------------------------
INSERT INTO `sys_notice` VALUES (1, 'Boas-vindas ao QS NVR', '2', 0x3C703E53697374656D61206465206D6F6E69746F72616D656E746F20706F722076C3AD64656F205153204E565220E2809420706C617461666F726D61204E5652206261736561646120656D2052756F59692D436C6F75642C20636F6D207375706F727465206120525453502C2052544D502C204F4E5649462C2053444B2048696B766973696F6E2C20495355502048696B766973696F6E2C2053444B2044616875612C20474232383138312C204A543830382065204A54313037382E3C2F703E, '0', 'admin', '2026-05-14 12:58:04', '', NULL, NULL);

-- ----------------------------
-- Table structure for sys_notice_read
-- ----------------------------
DROP TABLE IF EXISTS `sys_notice_read`;
CREATE TABLE `sys_notice_read`  (
  `read_id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT 'já lê chave primária',
  `notice_id` int(4) NOT NULL COMMENT 'Aviso id',
  `user_id` bigint(20) NOT NULL COMMENT 'Usuário id',
  `read_time` datetime NOT NULL COMMENT 'Data da leitura',
  PRIMARY KEY (`read_id`) USING BTREE,
  UNIQUE INDEX `uk_user_notice`(`user_id`, `notice_id`) USING BTREE COMMENT 'igual 1 Usuário igual 1 Aviso apenas registra 1 vez'
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8 COLLATE = utf8_bin COMMENT = 'Aviso já lê registra tabela' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of sys_notice_read
-- ----------------------------

-- ----------------------------
-- Table structure for sys_oper_log
-- ----------------------------
DROP TABLE IF EXISTS `sys_oper_log`;
CREATE TABLE `sys_oper_log`  (
  `oper_id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT 'Log chave primária',
  `title` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'módulo Título',
  `business_type` int(2) NULL DEFAULT 0 COMMENT 'Tipo de operação （0 seu ele 1 Criar 2 Editar 3 Excluir ）',
  `method` varchar(200) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'método Nome',
  `request_method` varchar(10) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'Método HTTP',
  `operator_type` int(1) NULL DEFAULT 0 COMMENT 'Ações tipo outro （0 seu ele 1 depois plataforma Usuário 2 Telefone ponta Usuário ）',
  `oper_name` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'Operador',
  `dept_name` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'Nome do departamento',
  `oper_url` varchar(255) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'requisição URL',
  `oper_ip` varchar(128) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'Host Endereço',
  `oper_location` varchar(255) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'Ações local Ponto',
  `oper_param` varchar(2000) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'Parâmetros da requisição',
  `json_result` varchar(2000) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'Resposta',
  `status` int(1) NULL DEFAULT 0 COMMENT 'Status da operação （0 Ativo 1 Falha ）',
  `error_msg` varchar(2000) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'Erro Mensagem',
  `oper_time` datetime NULL DEFAULT NULL COMMENT 'Data da operação',
  `cost_time` bigint(20) NULL DEFAULT 0 COMMENT 'Duração',
  PRIMARY KEY (`oper_id`) USING BTREE,
  INDEX `idx_sys_oper_log_bt`(`business_type`) USING BTREE,
  INDEX `idx_sys_oper_log_s`(`status`) USING BTREE,
  INDEX `idx_sys_oper_log_ot`(`oper_time`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1578 CHARACTER SET = utf8 COLLATE = utf8_bin COMMENT = 'Log de operações registra' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of sys_oper_log
-- ----------------------------

-- ----------------------------
-- Table structure for sys_post
-- ----------------------------
DROP TABLE IF EXISTS `sys_post`;
CREATE TABLE `sys_post`  (
  `post_id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT 'Cargo ID',
  `post_code` varchar(64) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'Código do cargo',
  `post_name` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'Nome do cargo',
  `post_sort` int(4) NOT NULL COMMENT 'Ordem de exibição',
  `status` char(1) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'status (0 Ativo 1 inativo)',
  `create_by` varchar(64) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'Criado por',
  `create_time` datetime NULL DEFAULT NULL COMMENT 'Criado em',
  `update_by` varchar(64) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'quem atualizou',
  `update_time` datetime NULL DEFAULT NULL COMMENT 'Atualizado em',
  `remark` varchar(500) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Observação',
  PRIMARY KEY (`post_id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 5 CHARACTER SET = utf8 COLLATE = utf8_bin COMMENT = 'Cargo Informações tabela' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of sys_post
-- ----------------------------
INSERT INTO `sys_post` VALUES (1, 'ceo', 'Diretoria', 1, '0', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_post` VALUES (2, 'se', 'Gerente de projetos', 2, '0', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_post` VALUES (3, 'hr', 'Recursos Humanos', 3, '0', 'admin', '2026-03-27 13:52:39', '', NULL, '');
INSERT INTO `sys_post` VALUES (4, 'user', 'Colaborador', 4, '0', 'admin', '2026-03-27 13:52:39', '', NULL, '');

-- ----------------------------
-- Table structure for sys_role
-- ----------------------------
DROP TABLE IF EXISTS `sys_role`;
CREATE TABLE `sys_role`  (
  `role_id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT 'Perfil ID',
  `role_name` varchar(30) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'Nome do perfil',
  `role_key` varchar(100) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'permissões do perfil Texto',
  `role_sort` int(4) NOT NULL COMMENT 'Ordem de exibição',
  `data_scope` char(1) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '1' COMMENT 'dados faixa （1： Todos os dados 2： Escopo personalizado 3： Somente o departamento 4： Departamento e subordinados ）',
  `menu_check_strictly` tinyint(1) NULL DEFAULT 1 COMMENT 'Menu árvore Selecionar item(ns) define se Vincular Exibir',
  `dept_check_strictly` tinyint(1) NULL DEFAULT 1 COMMENT 'Departamento árvore Selecionar item(ns) define se Vincular Exibir',
  `status` char(1) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'Situação （0 Ativo 1 inativo)',
  `del_flag` char(1) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '0' COMMENT 'Sinalizador de exclusão （0 representa tabela existe 2 representa tabela Excluir ）',
  `create_by` varchar(64) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'Criado por',
  `create_time` datetime NULL DEFAULT NULL COMMENT 'Criado em',
  `update_by` varchar(64) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'quem atualizou',
  `update_time` datetime NULL DEFAULT NULL COMMENT 'Atualizado em',
  `remark` varchar(500) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Observação',
  PRIMARY KEY (`role_id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 3 CHARACTER SET = utf8 COLLATE = utf8_bin COMMENT = 'Dados do perfil tabela' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of sys_role
-- ----------------------------
INSERT INTO `sys_role` VALUES (1, 'Administrador geral', 'admin', 1, '1', 1, 1, '0', '0', 'admin', '2026-03-27 13:52:39', '', NULL, 'Administrador geral');
INSERT INTO `sys_role` VALUES (2, 'Perfil padrão', 'common', 2, '2', 1, 1, '0', '0', 'admin', '2026-03-27 13:52:39', 'admin', '2026-04-15 00:42:55', 'Perfil padrão');

-- ----------------------------
-- Table structure for sys_role_dept
-- ----------------------------
DROP TABLE IF EXISTS `sys_role_dept`;
CREATE TABLE `sys_role_dept`  (
  `role_id` bigint(20) NOT NULL COMMENT 'Perfil ID',
  `dept_id` bigint(20) NOT NULL COMMENT 'Departamento ID',
  PRIMARY KEY (`role_id`, `dept_id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8 COLLATE = utf8_bin COMMENT = 'Perfil e Departamento Vincular tabela' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of sys_role_dept
-- ----------------------------
INSERT INTO `sys_role_dept` VALUES (2, 100);
INSERT INTO `sys_role_dept` VALUES (2, 101);
INSERT INTO `sys_role_dept` VALUES (2, 105);

-- ----------------------------
-- Table structure for sys_role_menu
-- ----------------------------
DROP TABLE IF EXISTS `sys_role_menu`;
CREATE TABLE `sys_role_menu`  (
  `role_id` bigint(20) NOT NULL COMMENT 'Perfil ID',
  `menu_id` bigint(20) NOT NULL COMMENT 'Menu ID',
  PRIMARY KEY (`role_id`, `menu_id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8 COLLATE = utf8_bin COMMENT = 'Perfil e Menu Vincular tabela' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of sys_role_menu
-- ----------------------------

-- ----------------------------
-- Table structure for sys_user
-- ----------------------------
DROP TABLE IF EXISTS `sys_user`;
CREATE TABLE `sys_user`  (
  `user_id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT 'Usuário ID',
  `dept_id` bigint(20) NULL DEFAULT NULL COMMENT 'Departamento ID',
  `user_name` varchar(30) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'conta do usuário',
  `nick_name` varchar(30) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'Nome de exibição',
  `user_type` varchar(2) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '00' COMMENT 'Usuário tipo (00 Sistema Usuário ）',
  `email` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'E-mail',
  `phonenumber` varchar(11) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'Telefone',
  `sex` char(1) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '0' COMMENT 'Sexo do usuário （0 Masculino 1 Feminino 2 Desconhecido ）',
  `avatar` varchar(100) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'foto de perfil Endereço',
  `password` varchar(100) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'Senha',
  `status` char(1) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '0' COMMENT 'Conta status (0 Ativo 1 inativo)',
  `del_flag` char(1) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '0' COMMENT 'Sinalizador de exclusão （0 representa tabela existe 2 representa tabela Excluir ）',
  `login_ip` varchar(128) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'mais depois login IP',
  `login_date` datetime NULL DEFAULT NULL COMMENT 'mais depois Hora do login',
  `pwd_update_date` datetime NULL DEFAULT NULL COMMENT 'Senha mais depois Atualizado em',
  `create_by` varchar(64) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'Criado por',
  `create_time` datetime NULL DEFAULT NULL COMMENT 'Criado em',
  `update_by` varchar(64) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '' COMMENT 'quem atualizou',
  `update_time` datetime NULL DEFAULT NULL COMMENT 'Atualizado em',
  `remark` varchar(500) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Observação',
  PRIMARY KEY (`user_id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 3 CHARACTER SET = utf8 COLLATE = utf8_bin COMMENT = 'dados do usuário tabela' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of sys_user
-- ----------------------------
INSERT INTO `sys_user` VALUES (1, 103, 'admin', 'Administrador', '00', 'ry@163.com', '15888888888', '1', '', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '0', '0', '192.168.81.1', '2026-05-30 23:55:35', '2026-03-27 13:52:39', 'admin', '2026-03-27 13:52:39', '', NULL, 'gerenciamento pessoa');
INSERT INTO `sys_user` VALUES (2, 105, 'qsnvr', 'Usuário de teste', '00', 'ry@qq.com', '15666666666', '1', '', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '0', '0', '127.0.0.1', '2026-03-27 13:52:39', '2026-03-27 13:52:39', 'admin', '2026-03-27 13:52:39', '', NULL, 'Grupo de exemplo pessoa');

-- ----------------------------
-- Table structure for sys_user_post
-- ----------------------------
DROP TABLE IF EXISTS `sys_user_post`;
CREATE TABLE `sys_user_post`  (
  `user_id` bigint(20) NOT NULL COMMENT 'Usuário ID',
  `post_id` bigint(20) NOT NULL COMMENT 'Cargo ID',
  PRIMARY KEY (`user_id`, `post_id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8 COLLATE = utf8_bin COMMENT = 'Usuário e Cargo Vincular tabela' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of sys_user_post
-- ----------------------------
INSERT INTO `sys_user_post` VALUES (1, 1);
INSERT INTO `sys_user_post` VALUES (2, 2);

-- ----------------------------
-- Table structure for sys_user_role
-- ----------------------------
DROP TABLE IF EXISTS `sys_user_role`;
CREATE TABLE `sys_user_role`  (
  `user_id` bigint(20) NOT NULL COMMENT 'Usuário ID',
  `role_id` bigint(20) NOT NULL COMMENT 'Perfil ID',
  PRIMARY KEY (`user_id`, `role_id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8 COLLATE = utf8_bin COMMENT = 'Usuário e Perfil Vincular tabela' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of sys_user_role
-- ----------------------------
INSERT INTO `sys_user_role` VALUES (1, 1);
INSERT INTO `sys_user_role` VALUES (2, 2);

-- ----------------------------
-- Table structure for zlm_cloud_record
-- ----------------------------
DROP TABLE IF EXISTS `zlm_cloud_record`;
CREATE TABLE `zlm_cloud_record`  (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'chave primária',
  `app` varchar(255) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Nome do aplicativo',
  `stream` varchar(255) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Stream id',
  `call_id` varchar(255) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'íntegro ID',
  `start_time` bigint(20) NULL DEFAULT NULL COMMENT 'Início',
  `end_time` bigint(20) NULL DEFAULT NULL COMMENT 'Fim',
  `media_server_id` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'ZLM Id',
  `server_id` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'serviço a que pertence ID',
  `file_name` varchar(255) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Nome do arquivo',
  `folder` varchar(500) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Arquivo pasta',
  `file_path` varchar(500) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Caminho do arquivo',
  `collect` tinyint(1) NULL DEFAULT 0 COMMENT 'favoritos: arquivos favoritados não são removidos',
  `file_size` bigint(20) NULL DEFAULT NULL COMMENT 'Tamanho do arquivo',
  `time_len` double NULL DEFAULT NULL COMMENT 'Arquivo Duração',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Criado em',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Atualizado em',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `id`(`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 694 CHARACTER SET = utf8 COLLATE = utf8_bin COMMENT = 'Gravações em nuvem tabela' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of zlm_cloud_record
-- ----------------------------
INSERT INTO `zlm_cloud_record` VALUES (686, 'rtmp', 'rtmp_2037455934688763904', NULL, 1777266297000, 1777266322634, 'hxkj_zlm', '000000', '2026-04-26-20-04-57-0.mp4', 'C:/Users/29290/Desktop/zlm/zlm-pro/www/record/rtmp/rtmp_2037455934688763904/', 'C:/Users/29290/Desktop/zlm/zlm-pro/www/record/rtmp/rtmp_2037455934688763904/2026-04-26/2026-04-26-20-04-57-0.mp4', 0, 7271564, 25634.000778198242, '2026-04-27 13:05:12', '2026-04-27 13:05:11');
INSERT INTO `zlm_cloud_record` VALUES (687, 'rtmp', 'rtmp_2037455934688763904', NULL, 1777266616000, 1777266625366, 'hxkj_zlm', '000000', '2026-04-26-20-10-16-0.mp4', 'C:/Users/29290/Desktop/zlm/zlm-pro/www/record/rtmp/rtmp_2037455934688763904/', 'C:/Users/29290/Desktop/zlm/zlm-pro/www/record/rtmp/rtmp_2037455934688763904/2026-04-26/2026-04-26-20-10-16-0.mp4', 0, 3056546, 9366.999626159668, '2026-04-27 13:10:21', '2026-04-27 13:10:20');
INSERT INTO `zlm_cloud_record` VALUES (688, 'rtmp', 'rtmp_2037455934688763904', NULL, 1777294892000, 1777294920132, 'hxkj_zlm', '000000', '2026-04-27-04-01-32-0.mp4', 'C:/Users/29290/Desktop/zlm/zlm-pro/www/record/rtmp/rtmp_2037455934688763904/', 'C:/Users/29290/Desktop/zlm/zlm-pro/www/record/rtmp/rtmp_2037455934688763904/2026-04-27/2026-04-27-04-01-32-0.mp4', 0, 9179042, 28132.999420166016, '2026-04-27 21:01:53', '2026-04-27 21:01:53');
INSERT INTO `zlm_cloud_record` VALUES (689, 'rtmp', 'rtmp_2037455934688763904', NULL, 1777299515000, 1777299538232, 'hxkj_zlm', '000000', '2026-04-27-05-18-35-0.mp4', 'C:/Users/29290/Desktop/zlm/zlm-pro/www/record/rtmp/rtmp_2037455934688763904/', 'C:/Users/29290/Desktop/zlm/zlm-pro/www/record/rtmp/rtmp_2037455934688763904/2026-04-27/2026-04-27-05-18-35-0.mp4', 0, 7813312, 23232.999801635742, '2026-04-27 22:18:49', '2026-04-27 22:18:49');
INSERT INTO `zlm_cloud_record` VALUES (690, 'rtmp', 'rtmp_2037455934688763904', NULL, 1777299832000, 1777299843100, 'hxkj_zlm', '000000', '2026-04-27-05-23-52-0.mp4', 'C:/Users/29290/Desktop/zlm/zlm-pro/www/record/rtmp/rtmp_2037455934688763904/', 'C:/Users/29290/Desktop/zlm/zlm-pro/www/record/rtmp/rtmp_2037455934688763904/2026-04-27/2026-04-27-05-23-52-0.mp4', 0, 2338469, 11100.000381469727, '2026-04-27 22:23:57', '2026-04-27 22:23:57');
INSERT INTO `zlm_cloud_record` VALUES (691, 'rtmp', 'rtmp_2037455934688763904', NULL, 1778850090000, 1778850127132, 'hxkj_zlm', '000000', '2026-05-15-21-01-30-0.mp4', 'C:/Users/29290/Desktop/zlm/windows/Release/www/record/rtmp/rtmp_2037455934688763904/', 'C:/Users/29290/Desktop/zlm/windows/Release/www/record/rtmp/rtmp_2037455934688763904/2026-05-15/2026-05-15-21-01-30-0.mp4', 0, 11040421, 37132.999420166016, '2026-05-15 21:01:59', '2026-05-15 21:01:59');
INSERT INTO `zlm_cloud_record` VALUES (692, 'rtmp', 'rtmp_2037455934688763904', NULL, 1778854093000, 1778854311533, 'hxkj_zlm', '000000', '2026-05-15-22-08-13-0.mp4', 'C:/Users/29290/Desktop/zlm/windows/Release/www/record/rtmp/rtmp_2037455934688763904/', 'C:/Users/29290/Desktop/zlm/windows/Release/www/record/rtmp/rtmp_2037455934688763904/2026-05-15/2026-05-15-22-08-13-0.mp4', 0, 62118086, 218533.99658203125, '2026-05-15 22:11:43', '2026-05-15 22:11:43');
INSERT INTO `zlm_cloud_record` VALUES (693, 'rtsp', 'device_2054924581021421568', NULL, 1778907341000, 1778907506759, 'hxkj_zlm', '000000', '2026-05-16-12-55-41-0.mp4', 'C:/Users/29290/Desktop/zlm/windows/Release/www/record/rtsp/device_2054924581021421568/', 'C:/Users/29290/Desktop/zlm/windows/Release/www/record/rtsp/device_2054924581021421568/2026-05-16/2026-05-16-12-55-41-0.mp4', 0, 2544248, 165759.00268554688, '2026-05-16 12:58:27', '2026-05-16 12:58:27');

-- ----------------------------
-- Table structure for zlm_media_server
-- ----------------------------
DROP TABLE IF EXISTS `zlm_media_server`;
CREATE TABLE `zlm_media_server`  (
  `id` varchar(255) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'ID',
  `ip` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'IP',
  `hook_ip` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'hook usa IP（zlm acessa questão WVP usa IP）',
  `sdp_ip` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'SDP IP',
  `stream_ip` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Stream IP',
  `http_port` int(11) NULL DEFAULT NULL COMMENT 'HTTP Porta',
  `http_ssl_port` int(11) NULL DEFAULT NULL COMMENT 'HTTPS Porta',
  `rtmp_port` int(11) NULL DEFAULT NULL COMMENT 'RTMP Porta',
  `rtmp_ssl_port` int(11) NULL DEFAULT NULL COMMENT 'RTMPS Porta',
  `rtp_proxy_port` int(11) NULL DEFAULT NULL COMMENT 'RTP recebe Stream Porta （ Porta única modo tem usa ）',
  `rtsp_port` int(11) NULL DEFAULT NULL COMMENT 'RTSP Porta',
  `rtsp_ssl_port` int(11) NULL DEFAULT NULL COMMENT 'RTSPS Porta',
  `flv_port` int(11) NULL DEFAULT NULL COMMENT 'flv Porta',
  `flv_ssl_port` int(11) NULL DEFAULT NULL COMMENT 'https-flv Porta',
  `mp4_port` int(11) NULL DEFAULT NULL COMMENT 'mp4 Porta',
  `mp4_ssl_port` int(11) NULL DEFAULT NULL COMMENT 'mp4 Porta',
  `ws_flv_port` int(11) NULL DEFAULT NULL COMMENT 'ws-flv Porta',
  `ws_flv_ssl_port` int(11) NULL DEFAULT NULL COMMENT 'wss-flv Porta',
  `jtt_proxy_port` int(11) NULL DEFAULT NULL COMMENT '1078 recebe Stream Porta （ Porta única modo tem usa ）',
  `auto_config` tinyint(1) NULL DEFAULT 0 COMMENT 'está ativo Configuração automática ZLM',
  `secret` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Parâmetro de autenticação do ZLM',
  `type` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT 'zlm' COMMENT 'Tipo ： zlm/abl',
  `rtp_enable` tinyint(1) NULL DEFAULT 0 COMMENT 'define se usa Múltiplas portas modo',
  `rtp_port_range` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Múltiplas portas RTP Faixa de portas de recepção',
  `send_rtp_port_range` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'RTP envia Stream faixa de portas',
  `record_assist_port` int(11) NULL DEFAULT NULL COMMENT 'assist Serviço Porta',
  `default_server` tinyint(1) NULL DEFAULT 0 COMMENT 'define se é Padrão ZLM',
  `hook_alive_interval` int(11) NULL DEFAULT NULL COMMENT 'keepalive hook dispara intervalo separa,único posição s',
  `record_path` varchar(255) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Gravação Armazenamento caminho',
  `record_day` int(11) NULL DEFAULT 7 COMMENT 'Gravação Armazenamento Duração',
  `transcode_suffix` varchar(255) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'converte código Prefixo',
  `server_id` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Serviço Id',
  `status` varchar(20) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT 'ON' COMMENT 'Status(OFFLINE=Offline,ON=Online)',
  `create_time` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Criado em',
  `update_time` varchar(50) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT NULL COMMENT 'Atualizado em',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_media_server_unique_ip_http_port`(`ip`, `http_port`, `server_id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8 COLLATE = utf8_bin COMMENT = 'Stream mídia tabela' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of zlm_media_server
-- ----------------------------
INSERT INTO `zlm_media_server` VALUES ('hxkj_zlm', '192.168.31.12', '192.168.31.12', '192.168.31.12', '192.168.31.12', 8092, 443, 1935, 0, 10000, 554, 0, 0, 443, 0, NULL, 0, 443, 0, 1, 'hxkj_zlm', 'zlm', 1, '30500,40500', '30000,30500', 0, 1, 10, '', 3, '', '000000', 'ON', '2026-05-31 00:40:01.685', '2026-05-31 00:40:01.685');

-- ----------------------------
-- Table structure for zlm_record_plan
-- ----------------------------
DROP TABLE IF EXISTS `zlm_record_plan`;
CREATE TABLE `zlm_record_plan`  (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `snap` varchar(20) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '0' COMMENT 'Nome da programação',
  `name` varchar(255) CHARACTER SET utf8 COLLATE utf8_bin NOT NULL COMMENT 'Ativar Programado Snapshot(ENABLE/DEACTIVATE)',
  `status` varchar(20) CHARACTER SET utf8 COLLATE utf8_bin NULL DEFAULT '0' COMMENT 'Ativo(ENABLE/DEACTIVATE)',
  `create_time` datetime NULL DEFAULT NULL COMMENT 'Criado em',
  `update_time` datetime NULL DEFAULT NULL COMMENT 'Atualizado em',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `id`(`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2 CHARACTER SET = utf8 COLLATE = utf8_bin COMMENT = 'Programação de gravação tabela' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of zlm_record_plan
-- ----------------------------
INSERT INTO `zlm_record_plan` VALUES (1, 'ENABLE', 'Grupo de exemplo programação', 'ENABLE', '2026-04-27 13:14:47', '2026-05-07 09:49:08');

-- ----------------------------
-- Table structure for zlm_record_plan_item
-- ----------------------------
DROP TABLE IF EXISTS `zlm_record_plan_item`;
CREATE TABLE `zlm_record_plan_item`  (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `start` int(11) NULL DEFAULT NULL,
  `stop` int(11) NULL DEFAULT NULL,
  `week_day` int(11) NULL DEFAULT NULL,
  `plan_id` int(11) NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `id`(`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 3 CHARACTER SET = utf8 COLLATE = utf8_bin COMMENT = 'Programação de gravação gerenciamento Canal tabela' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of zlm_record_plan_item
-- ----------------------------
INSERT INTO `zlm_record_plan_item` VALUES (2, 0, 0, 1, 1);

SET FOREIGN_KEY_CHECKS = 1;
