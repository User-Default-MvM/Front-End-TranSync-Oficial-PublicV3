-- =====================================================
-- TRANSYNC - SCRIPT COMPLETO DE BASE DE DATOS
-- Incluye: Esquema base + Chatbot Inteligente + Datos de ejemplo
-- =====================================================

-- Se elimina la base de datos si ya existe para asegurar una instalación limpia.
DROP DATABASE IF EXISTS transync;

-- Creación de la base de datos transync.
CREATE DATABASE transync CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- Sentencia para usar la base de datos recién creada.
USE transync;

-- =====================================================
-- TABLAS PRINCIPALES DEL SISTEMA
-- =====================================================

-- -----------------------------------------------------
-- Tabla: Roles
-- -----------------------------------------------------
CREATE TABLE Roles (
    idRol INT AUTO_INCREMENT NOT NULL PRIMARY KEY,
    nomRol VARCHAR(50) NOT NULL UNIQUE
);

-- -----------------------------------------------------
-- Tabla: Empresas
-- -----------------------------------------------------
CREATE TABLE Empresas (
    idEmpresa INT AUTO_INCREMENT NOT NULL PRIMARY KEY,
    nomEmpresa VARCHAR(100) NOT NULL,
    nitEmpresa VARCHAR(20) NOT NULL UNIQUE,
    dirEmpresa VARCHAR(100) NOT NULL,
    emaEmpresa VARCHAR(80) NOT NULL,
    telEmpresa VARCHAR(15) NOT NULL UNIQUE,
    fecRegEmpresa TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- -----------------------------------------------------
-- Tabla: Usuarios
-- -----------------------------------------------------
CREATE TABLE Usuarios (
    idUsuario INT AUTO_INCREMENT NOT NULL PRIMARY KEY,
    email VARCHAR(80) NOT NULL UNIQUE,
    nomUsuario VARCHAR(80) NOT NULL,
    apeUsuario VARCHAR(80) NOT NULL,
    numDocUsuario VARCHAR(10) NOT NULL,
    telUsuario VARCHAR(15) NOT NULL,
    passwordHash VARCHAR(255) NOT NULL,
    idRol INT NOT NULL,
    idEmpresa INT NOT NULL,
    estActivo BOOLEAN DEFAULT FALSE,
    fecCreUsuario TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecUltModUsuario TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE(idEmpresa, email),
    UNIQUE(idEmpresa, numDocUsuario),
    CONSTRAINT Fk_Usuarios_Roles FOREIGN KEY (idRol) REFERENCES Roles(idRol),
    CONSTRAINT Fk_Usuarios_Empresas FOREIGN KEY (idEmpresa) REFERENCES Empresas(idEmpresa) ON DELETE CASCADE
);

-- -----------------------------------------------------
-- Tabla: Gestores
-- -----------------------------------------------------
CREATE TABLE Gestores(
    idGestor INT AUTO_INCREMENT NOT NULL PRIMARY KEY,
    idUsuario INT NOT NULL UNIQUE,
    idEmpresa INT NOT NULL,
    fecCreGestor TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(idEmpresa, idUsuario),
    CONSTRAINT Fk_Gestores_Empresas FOREIGN KEY (idEmpresa) REFERENCES Empresas(idEmpresa) ON DELETE CASCADE,
    CONSTRAINT Fk_Gestores_Usuarios FOREIGN KEY (idUsuario) REFERENCES Usuarios(idUsuario) ON DELETE CASCADE
);

-- -----------------------------------------------------
-- Tabla: Conductores
-- -----------------------------------------------------
CREATE TABLE Conductores (
    idConductor INT AUTO_INCREMENT NOT NULL PRIMARY KEY,
    idUsuario INT NULL UNIQUE,
    tipLicConductor ENUM('B1', 'B2', 'B3', 'C1', 'C2', 'C3') NOT NULL,
    fecVenLicConductor DATE NOT NULL,
    estConductor ENUM('ACTIVO', 'INACTIVO', 'DIA_DESCANSO', 'INCAPACITADO', 'DE_VACACIONES') NOT NULL DEFAULT 'INACTIVO',
    idEmpresa INT NOT NULL,
    fecCreConductor TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecUltModConductor TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE(idEmpresa, idUsuario),
    CONSTRAINT Fk_Conductores_Empresas FOREIGN KEY (idEmpresa) REFERENCES Empresas(idEmpresa) ON DELETE CASCADE,
    CONSTRAINT Fk_Conductores_Usuarios FOREIGN KEY (idUsuario) REFERENCES Usuarios(idUsuario) ON DELETE SET NULL
);

-- -----------------------------------------------------
-- Tabla: Vehiculos
-- -----------------------------------------------------
CREATE TABLE Vehiculos (
    idVehiculo INT AUTO_INCREMENT NOT NULL PRIMARY KEY,
    numVehiculo VARCHAR(10) NOT NULL,
    plaVehiculo VARCHAR(10) NOT NULL UNIQUE,
    marVehiculo VARCHAR(50) NOT NULL,
    modVehiculo VARCHAR(50) NOT NULL,
    anioVehiculo YEAR NOT NULL,
    fecVenSOAT DATE NOT NULL,
    fecVenTec DATE NOT NULL,
    estVehiculo ENUM('DISPONIBLE', 'EN_RUTA', 'EN_MANTENIMIENTO', 'FUERA_DE_SERVICIO') NOT NULL DEFAULT 'DISPONIBLE',
    idEmpresa INT NOT NULL,
    idConductorAsignado INT NULL,
    fecCreVehiculo TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecUltModVehiculo TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE(idEmpresa, numVehiculo),
    CONSTRAINT Fk_Vehiculos_Empresas FOREIGN KEY (idEmpresa) REFERENCES Empresas(idEmpresa) ON DELETE CASCADE,
    CONSTRAINT Fk_Vehiculos_Conductor_Asignado FOREIGN KEY (idConductorAsignado) REFERENCES Conductores(idConductor) ON DELETE SET NULL
);

-- -----------------------------------------------------
-- Tabla: Rutas
-- -----------------------------------------------------
CREATE TABLE Rutas (
    idRuta INT AUTO_INCREMENT NOT NULL PRIMARY KEY,
    nomRuta VARCHAR(100) NOT NULL,
    oriRuta VARCHAR(100) NOT NULL,
    desRuta VARCHAR(100) NOT NULL,
    idEmpresa INT NOT NULL,
    UNIQUE(idEmpresa, nomRuta),
    CONSTRAINT Fk_Rutas_Empresas FOREIGN KEY (idEmpresa) REFERENCES Empresas(idEmpresa) ON DELETE CASCADE
);

-- -----------------------------------------------------
-- Tabla: Viajes
-- -----------------------------------------------------
CREATE TABLE Viajes (
    idViaje INT AUTO_INCREMENT NOT NULL PRIMARY KEY,
    idVehiculo INT NOT NULL,
    idConductor INT NOT NULL,
    idRuta INT NOT NULL,
    fecHorSalViaje DATETIME NOT NULL,
    fecHorLleViaje DATETIME NULL,
    estViaje ENUM('PROGRAMADO', 'EN_CURSO', 'FINALIZADO', 'CANCELADO') NOT NULL DEFAULT 'PROGRAMADO',
    obsViaje TEXT,
    CONSTRAINT Fk_Viajes_Vehiculos FOREIGN KEY (idVehiculo) REFERENCES Vehiculos(idVehiculo),
    CONSTRAINT Fk_Viajes_Conductores FOREIGN KEY (idConductor) REFERENCES Conductores(idConductor),
    CONSTRAINT Fk_Viajes_Rutas FOREIGN KEY (idRuta) REFERENCES Rutas(idRuta)
);

-- =====================================================
-- TABLAS DEL SISTEMA DE CHATBOT
-- =====================================================

-- -----------------------------------------------------
-- Tabla: InteraccionesChatbot
-- -----------------------------------------------------
CREATE TABLE InteraccionesChatbot (
    idInteraccion INT AUTO_INCREMENT NOT NULL PRIMARY KEY,
    mensaje TEXT NOT NULL,
    respuesta TEXT NOT NULL,
    intencion VARCHAR(50) NULL,
    idEmpresa INT NOT NULL,
    idUsuario INT NULL,
    tiempoRespuesta INT NULL,
    exitosa BOOLEAN DEFAULT TRUE,
    valoracion TINYINT NULL CHECK (valoracion >= 1 AND valoracion <= 5),
    comentario TEXT NULL,
    ipUsuario VARCHAR(45) NULL,
    userAgent TEXT NULL,
    fechaInteraccion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fechaModificacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_empresa (idEmpresa),
    INDEX idx_usuario (idUsuario),
    INDEX idx_fecha (fechaInteraccion),
    INDEX idx_intencion (intencion),
    INDEX idx_exitosa (exitosa),
    CONSTRAINT Fk_InteraccionesChatbot_Empresas
        FOREIGN KEY (idEmpresa) REFERENCES Empresas(idEmpresa) ON DELETE CASCADE,
    CONSTRAINT Fk_InteraccionesChatbot_Usuarios
        FOREIGN KEY (idUsuario) REFERENCES Usuarios(idUsuario) ON DELETE SET NULL
);

-- -----------------------------------------------------
-- Tabla: ConfiguracionChatbot
-- -----------------------------------------------------
CREATE TABLE ConfiguracionChatbot (
    idConfiguracion INT AUTO_INCREMENT NOT NULL PRIMARY KEY,
    idEmpresa INT NOT NULL UNIQUE,
    nombreChatbot VARCHAR(100) NOT NULL DEFAULT 'Asistente TransSync',
    mensajeBienvenida TEXT NOT NULL,
    mensajeNoComprendido TEXT NOT NULL,
    mensajeDespedida TEXT NOT NULL,
    avatar VARCHAR(255) DEFAULT '🤖',
    colorPrimario VARCHAR(7) DEFAULT '#1a237e',
    colorSecundario VARCHAR(7) DEFAULT '#3949ab',
    activo BOOLEAN DEFAULT TRUE,
    registroDetallado BOOLEAN DEFAULT TRUE,
    tiempoMaximoRespuesta INT DEFAULT 30,
    fechaCreacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fechaModificacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT Fk_ConfiguracionChatbot_Empresas
        FOREIGN KEY (idEmpresa) REFERENCES Empresas(idEmpresa) ON DELETE CASCADE
);

-- -----------------------------------------------------
-- Tabla: RespuestasPredefinidas
-- -----------------------------------------------------
CREATE TABLE RespuestasPredefinidas (
    idRespuesta INT AUTO_INCREMENT NOT NULL PRIMARY KEY,
    idEmpresa INT NOT NULL,
    palabrasClave TEXT NOT NULL,
    categoria ENUM('saludo', 'conductores', 'vehiculos', 'rutas', 'horarios', 'reportes', 'ayuda', 'despedida', 'personalizada') NOT NULL,
    respuesta TEXT NOT NULL,
    prioridad INT DEFAULT 1,
    activa BOOLEAN DEFAULT TRUE,
    vecesUtilizada INT DEFAULT 0,
    fechaCreacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fechaModificacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_empresa (idEmpresa),
    INDEX idx_categoria (categoria),
    INDEX idx_activa (activa),
    INDEX idx_prioridad (prioridad),
    CONSTRAINT Fk_RespuestasPredefinidas_Empresas
        FOREIGN KEY (idEmpresa) REFERENCES Empresas(idEmpresa) ON DELETE CASCADE
);

-- =====================================================
-- MEJORAS PARA EL CHATBOT INTELIGENTE
-- =====================================================

-- Agregar campos de analytics a InteraccionesChatbot
ALTER TABLE InteraccionesChatbot
ADD COLUMN tiempoProcesamiento INT NULL COMMENT 'Tiempo de procesamiento en ms',
ADD COLUMN consultaSQL TEXT NULL COMMENT 'Consulta SQL generada',
ADD COLUMN parametrosConsulta JSON NULL COMMENT 'Parámetros de la consulta',
ADD COLUMN entidadesDetectadas JSON NULL COMMENT 'Entidades extraídas del mensaje',
ADD COLUMN contextoConversacion JSON NULL COMMENT 'Contexto de la conversación',
ADD COLUMN calidadRespuesta DECIMAL(3,2) NULL COMMENT 'Calidad de la respuesta (0-1)';

-- Agregar índices para mejor rendimiento
CREATE INDEX idx_interacciones_empresa_fecha ON InteraccionesChatbot(idEmpresa, fechaInteraccion);
CREATE INDEX idx_interacciones_intencion ON InteraccionesChatbot(intencion);
CREATE INDEX idx_interacciones_exitosa ON InteraccionesChatbot(exitosa);
CREATE INDEX idx_configuracion_empresa ON ConfiguracionChatbot(idEmpresa);

-- =====================================================
-- VISTAS OPTIMIZADAS PARA EL CHATBOT
-- =====================================================

-- Vista para resumen operacional
CREATE VIEW ResumenOperacional AS
SELECT
    e.idEmpresa,
    e.nomEmpresa,
    COUNT(DISTINCT c.idConductor) as totalConductores,
    SUM(CASE WHEN c.estConductor = 'ACTIVO' THEN 1 ELSE 0 END) as conductoresActivos,
    COUNT(DISTINCT v.idVehiculo) as totalVehiculos,
    SUM(CASE WHEN v.estVehiculo = 'DISPONIBLE' THEN 1 ELSE 0 END) as vehiculosDisponibles,
    SUM(CASE WHEN v.estVehiculo = 'EN_RUTA' THEN 1 ELSE 0 END) as vehiculosEnRuta,
    COUNT(DISTINCT r.idRuta) as totalRutas,
    COUNT(DISTINCT vi.idViaje) as totalViajes,
    SUM(CASE WHEN vi.estViaje = 'EN_CURSO' THEN 1 ELSE 0 END) as viajesEnCurso,
    SUM(CASE WHEN vi.estViaje = 'PROGRAMADO' THEN 1 ELSE 0 END) as viajesProgramados
FROM Empresas e
LEFT JOIN Conductores c ON e.idEmpresa = c.idEmpresa
LEFT JOIN Vehiculos v ON e.idEmpresa = v.idEmpresa
LEFT JOIN Rutas r ON e.idEmpresa = r.idEmpresa
LEFT JOIN Viajes vi ON v.idVehiculo = vi.idVehiculo
GROUP BY e.idEmpresa, e.nomEmpresa;

-- Vista para alertas de vencimientos
CREATE VIEW AlertasVencimientos AS
SELECT
    e.idEmpresa,
    e.nomEmpresa,
    'LICENCIA' as tipoDocumento,
    CONCAT(c.idConductor, ' - Conductor') as titular,
    c.fecVenLicConductor as fechaVencimiento,
    DATEDIFF(c.fecVenLicConductor, CURDATE()) as diasParaVencer,
    CASE
        WHEN DATEDIFF(c.fecVenLicConductor, CURDATE()) < 0 THEN 'VENCIDO'
        WHEN DATEDIFF(c.fecVenLicConductor, CURDATE()) <= 30 THEN 'CRÍTICO'
        WHEN DATEDIFF(c.fecVenLicConductor, CURDATE()) <= 60 THEN 'ADVERTENCIA'
        ELSE 'NORMAL'
    END as estado
FROM Empresas e
JOIN Conductores c ON e.idEmpresa = c.idEmpresa

UNION ALL

SELECT
    e.idEmpresa,
    e.nomEmpresa,
    'SOAT' as tipoDocumento,
    CONCAT('Vehículo: ', v.plaVehiculo) as titular,
    v.fecVenSOAT as fechaVencimiento,
    DATEDIFF(v.fecVenSOAT, CURDATE()) as diasParaVencer,
    CASE
        WHEN DATEDIFF(v.fecVenSOAT, CURDATE()) < 0 THEN 'VENCIDO'
        WHEN DATEDIFF(v.fecVenSOAT, CURDATE()) <= 30 THEN 'CRÍTICO'
        WHEN DATEDIFF(v.fecVenSOAT, CURDATE()) <= 60 THEN 'ADVERTENCIA'
        ELSE 'NORMAL'
    END as estado
FROM Empresas e
JOIN Vehiculos v ON e.idEmpresa = v.idEmpresa

UNION ALL

SELECT
    e.idEmpresa,
    e.nomEmpresa,
    'TECNOMECANICA' as tipoDocumento,
    CONCAT('Vehículo: ', v.plaVehiculo) as titular,
    v.fecVenTec as fechaVencimiento,
    DATEDIFF(v.fecVenTec, CURDATE()) as diasParaVencer,
    CASE
        WHEN DATEDIFF(v.fecVenTec, CURDATE()) < 0 THEN 'VENCIDO'
        WHEN DATEDIFF(v.fecVenTec, CURDATE()) <= 30 THEN 'CRÍTICO'
        WHEN DATEDIFF(v.fecVenTec, CURDATE()) <= 60 THEN 'ADVERTENCIA'
        ELSE 'NORMAL'
    END as estado
FROM Empresas e
JOIN Vehiculos v ON e.idEmpresa = v.idEmpresa

ORDER BY diasParaVencer ASC;

-- =====================================================
-- INSERCIÓN DE DATOS INICIALES
-- =====================================================

-- Insertar roles básicos del sistema
INSERT INTO Roles (nomRol) VALUES
('SUPERADMIN'),
('ADMINISTRADOR'),
('GESTOR'),
('CONDUCTOR');

-- Insertar empresas de ejemplo
INSERT INTO Empresas (nomEmpresa, nitEmpresa, dirEmpresa, emaEmpresa, telEmpresa) VALUES
('TransSync Demo', '900123456-1', 'Calle 123 #45-67, Bogotá', 'demo@transync.com', '3001234567'),
('Transportes El Rápido S.A.S', '901234567-2', 'Avenida 80 #25-30, Medellín', 'info@elrapido.com', '3009876543');

-- Crear usuarios con credenciales de ejemplo
INSERT INTO Usuarios (email, passwordHash, nomUsuario, apeUsuario, numDocUsuario, telUsuario, idRol, idEmpresa, estActivo) VALUES
('admin@transync.com', '$2a$10$N9qo8uLOickgx2ZMRZoMyeIrsKR8lGhcnDbPvN/d9YbKrOTGO0xGq', 'Admin', 'TransSync', '1073155317', '3001234567', 1, 1, TRUE),
('conductor@transync.com', '$2a$10$8K1p5Uj3N2B4F7D8G1H5JuO9LmNqPrStUvWxYzAbCdEfGhIjKlMnO', 'Carlos', 'González', '98765432', '3156789012', 4, 1, TRUE);

-- Insertar gestores
INSERT INTO Gestores (idUsuario, idEmpresa) VALUES
(1, 1);

-- Insertar conductores de ejemplo
INSERT INTO Conductores (idUsuario, tipLicConductor, fecVenLicConductor, estConductor, idEmpresa) VALUES
(2, 'C2', '2025-12-31', 'ACTIVO', 1),
(NULL, 'C1', '2026-06-15', 'INACTIVO', 1);

-- Insertar vehículos de ejemplo
INSERT INTO Vehiculos (numVehiculo, plaVehiculo, marVehiculo, modVehiculo, anioVehiculo, fecVenSOAT, fecVenTec, estVehiculo, idEmpresa, idConductorAsignado) VALUES
('BUS001', 'ABC123', 'Mercedes-Benz', 'OH 1626', 2020, '2025-08-30', '2025-12-15', 'DISPONIBLE', 1, NULL),
('VAN002', 'DEF456', 'Chevrolet', 'NPR', 2019, '2025-09-15', '2026-01-20', 'EN_RUTA', 1, 1);

-- Insertar rutas de ejemplo
INSERT INTO Rutas (nomRuta, oriRuta, desRuta, idEmpresa) VALUES
('Ruta Norte-Centro', 'Terminal Norte Bogotá', 'Centro Internacional Bogotá', 1),
('Expreso Medellín-Rionegro', 'Terminal Sur Medellín', 'Aeropuerto José María Córdova', 2);

-- Insertar viajes de ejemplo
INSERT INTO Viajes (idVehiculo, idConductor, idRuta, fecHorSalViaje, estViaje) VALUES
(1, 1, 1, '2025-01-20 08:00:00', 'PROGRAMADO'),
(2, 2, 1, '2025-01-20 14:30:00', 'EN_CURSO');

-- Configuración inicial del chatbot
INSERT INTO ConfiguracionChatbot (idEmpresa, nombreChatbot, mensajeBienvenida, mensajeNoComprendido, mensajeDespedida) VALUES
(1, 'Asistente TransSync Demo',
 'Hola! Soy el asistente virtual de TransSync Demo. Tengo acceso a datos reales del sistema y puedo ayudarte con información sobre conductores, vehículos, rutas y más. ¿En qué puedo ayudarte hoy?',
 'Lo siento, no entendí tu consulta. ¿Podrías ser más específico?',
 'Hasta pronto! No dudes en contactarme cuando necesites ayuda con TransSync Demo.');

-- Insertar respuestas predefinidas para el chatbot
INSERT INTO RespuestasPredefinidas (idEmpresa, palabrasClave, categoria, respuesta, prioridad) VALUES
(1, 'hola,buenos dias,buenas tardes,saludos', 'saludo', 'Hola! Soy el asistente virtual de TransSync Demo. Tengo acceso a datos reales del sistema y puedo ayudarte con información sobre conductores, vehículos, rutas y más. ¿En qué puedo ayudarte hoy?', 5),
(1, 'gracias,thanks,muchas gracias', 'despedida', 'De nada! Ha sido un placer ayudarte. Recuerda que siempre estoy aquí para consultar información actualizada del sistema TransSync.', 5),
(1, 'ayuda,help,que puedes hacer,opciones', 'ayuda', 'Puedo ayudarte consultando datos reales del sistema sobre:\n• Estado de conductores y disponibilidad\n• Información de vehículos y flota\n• Rutas y recorridos registrados\n• Horarios y programación de viajes\n• Reportes y estadísticas\n• Alertas de vencimientos\n\nSolo pregúntame lo que necesites saber!', 5),
(1, 'conductores,conductor,chofer,chofer', 'conductores', 'Puedo consultar información sobre conductores como: estado actual, licencias, vencimientos, asignaciones de vehículos y disponibilidad. ¿Qué específicamente necesitas saber?', 4),
(1, 'vehiculos,vehiculo,buses,bus,flota,auto,carro', 'vehiculos', 'Tengo acceso a toda la información de la flota: estado de vehículos, mantenimientos, vencimientos de SOAT y revisión técnica, asignaciones y disponibilidad. ¿Qué consulta necesitas hacer?', 4),
(1, 'rutas,ruta,destinos,origen', 'rutas', 'Puedo brindarte información sobre todas las rutas registradas, orígenes, destinos y programación. ¿Sobre qué ruta necesitas información?', 4);

-- =====================================================
-- VERIFICACIÓN FINAL DE INSTALACIÓN
-- =====================================================

SELECT '=== BASE DE DATOS TRANSYNC CREADA EXITOSAMENTE ===' as Resultado;
SELECT '✅ Todas las tablas principales creadas' as Estado;
SELECT '✅ Sistema de chatbot inteligente configurado' as Estado;
SELECT '✅ Vistas optimizadas implementadas' as Estado;
SELECT '✅ Datos de ejemplo insertados' as Estado;

-- Verificar tablas creadas
SELECT 'Tablas creadas:' as Info;
SELECT TABLE_NAME, TABLE_ROWS
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'transync'
ORDER BY TABLE_NAME;

-- Verificar vistas creadas
SELECT 'Vistas del chatbot:' as Info;
SELECT TABLE_NAME as Vista, 'Creada exitosamente' as Estado
FROM information_schema.VIEWS
WHERE TABLE_SCHEMA = 'transync'
    AND TABLE_NAME IN ('ResumenOperacional', 'AlertasVencimientos')
ORDER BY TABLE_NAME;

-- Verificar datos en las vistas
SELECT '=== DATOS EN VISTAS ===' as Info;
SELECT 'Resumen operacional:' as Consulta;
SELECT * FROM ResumenOperacional LIMIT 5;

SELECT 'Alertas de vencimiento:' as Consulta;
SELECT COUNT(*) as totalAlertas FROM AlertasVencimientos;
SELECT * FROM AlertasVencimientos WHERE estado IN ('VENCIDO', 'CRÍTICO') LIMIT 5;

-- =====================================================
-- RESULTADO FINAL
-- =====================================================

SELECT '🎉 ¡TRANSYNC CON CHATBOT INTELIGENTE LISTO!' as Celebracion;
SELECT '🚀 El chatbot puede responder consultas como:' as Capacidades;
SELECT '• "¿Cuántos conductores están activos?"' as Ejemplo;
SELECT '• "¿Qué vehículos están disponibles?"' as Ejemplo;
SELECT '• "¿Hay documentos próximos a vencer?"' as Ejemplo;
SELECT '• "Muestra el estado general del sistema"' as Ejemplo;