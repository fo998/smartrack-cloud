-- =============================================================================
--  SMART RACK - Base de datos (MariaDB)
--  La crea instalar_smartrack.sh. Se puede volver a ejecutar sin perder datos.
--  Node-RED inserta aquí lo que publica el ESP32; se consulta con phpMyAdmin.
-- =============================================================================
SET NAMES utf8mb4;
CREATE DATABASE IF NOT EXISTS smartrack
  DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE smartrack;

-- Una fila cada 10 s (o antes, si cambia la puerta o la alarma)
CREATE TABLE IF NOT EXISTS lecturas (
  id               BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  fecha            DATETIME(3)  NOT NULL COMMENT 'Hora del servidor (America/Lima)',
  temperatura      DECIMAL(4,1) NULL     COMMENT 'Grados Celsius (NULL si el DHT11 no respondió)',
  humedad          DECIMAL(4,1) NULL     COMMENT 'Porcentaje de humedad relativa',
  dht_valido       TINYINT(1)   NOT NULL COMMENT '1 = lectura correcta del DHT11',
  puerta           ENUM('ABIERTA','CERRADA') NOT NULL,
  temperatura_alta TINYINT(1)   NOT NULL COMMENT '1 = temperatura >= 30 °C',
  alarma           TINYINT(1)   NOT NULL COMMENT '1 = alarma sonando',
  led_rojo         TINYINT(1)   NOT NULL,
  led_verde        TINYINT(1)   NOT NULL,
  buzzer           TINYINT(1)   NOT NULL,
  boton            ENUM('PRESIONADO','LIBRE') NOT NULL,
  INDEX idx_lecturas_fecha (fecha)
) ENGINE=InnoDB COMMENT='Lecturas periódicas del ESP32';

-- Cambios importantes: puerta, alarma, conexión del ESP32, botón, sensor
CREATE TABLE IF NOT EXISTS eventos (
  id          BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  fecha       DATETIME(3)  NOT NULL,
  tipo        VARCHAR(20)  NOT NULL COMMENT 'puerta | alarma | conexion | sensor | boton',
  nivel       VARCHAR(10)  NOT NULL COMMENT 'ok | info | aviso | critico',
  descripcion VARCHAR(200) NOT NULL,
  INDEX idx_eventos_fecha (fecha),
  INDEX idx_eventos_tipo (tipo)
) ENGINE=InnoDB COMMENT='Eventos del rack';

-- Resumen por hora, útil para reportes y para mostrar en phpMyAdmin
CREATE OR REPLACE VIEW resumen_por_hora AS
SELECT DATE_FORMAT(fecha, '%Y-%m-%d %H:00') AS hora,
       COUNT(*)                            AS lecturas,
       ROUND(AVG(temperatura), 1)          AS temp_promedio,
       MIN(temperatura)                    AS temp_minima,
       MAX(temperatura)                    AS temp_maxima,
       ROUND(AVG(humedad), 1)              AS hum_promedio,
       SUM(alarma)                         AS lecturas_con_alarma,
       SUM(puerta = 'ABIERTA')             AS lecturas_puerta_abierta
FROM lecturas
GROUP BY DATE_FORMAT(fecha, '%Y-%m-%d %H:00');
