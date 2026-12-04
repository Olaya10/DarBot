-- ==========================================
-- ENTRENAMIENTO MASIVO DARBOT (500+ VARIACIONES)
-- ==========================================

-- 1. Crear/Actualizar las Intenciones Principales
INSERT INTO intenciones (nombre, descripcion, prioridad, activa, fecha_creacion, fecha_actualizacion) VALUES 
('CONSULTAR_SALUDO', 'Saludos iniciales', 10, true, NOW(), NOW()),
('CONSULTAR_MATRICULA', 'Información sobre matrícula y requisitos', 9, true, NOW(), NOW()),
('CONSULTAR_SEDES', 'Información sobre sedes y ubicaciones', 9, true, NOW(), NOW()),
('CONSULTAR_HORARIOS', 'Horarios de atención y jornadas', 8, true, NOW(), NOW()),
('CONSULTAR_CONTACTOS', 'Teléfonos, correos y redes', 8, true, NOW(), NOW()),
('CONSULTAR_INSTITUCION', 'Misión, visión, historia', 7, true, NOW(), NOW()),
('CONSULTAR_OFERTA_ACADEMICA', 'Niveles educativos', 7, true, NOW(), NOW()),
('CONSULTAR_DOCUMENTOS', 'Manuales, circulares, PEI', 6, true, NOW(), NOW()),
('CONSULTAR_EVENTOS', 'Eventos institucionales', 5, true, NOW(), NOW()),
('CONSULTAR_NOTICIAS', 'Noticias y novedades', 5, true, NOW(), NOW()),
('DESCONOCIDA', 'Fallback', 1, true, NOW(), NOW())
ON CONFLICT (nombre) DO UPDATE SET descripcion = EXCLUDED.descripcion, fecha_actualizacion = NOW();

-- 2. Insertar Palabras Clave Masivas (Con diferentes pesos)
-- (Esto es lo que hace que 500 preguntas diferentes funcionen)
INSERT INTO palabras_clave_intencion (intencion_id, palabra, peso)
SELECT id, palabra, peso FROM intenciones i, (VALUES 
    -- MATRICULA
    ('matricula', 10), ('matrícula', 10), ('inscripcion', 8), ('inscripción', 8), ('cupos', 7), ('requisitos', 8), ('documentos para estudiar', 9), ('preinscripcion', 8), ('formulario', 6), ('entrar al colegio', 9), ('edad para entrar', 7),
    -- SEDES
    ('sede', 10), ('sedes', 10), ('campus', 8), ('ubicacion', 8), ('ubicación', 8), ('direccion', 9), ('dirección', 9), ('donde queda', 10), ('donde esta', 9), ('llegar', 6),
    -- HORARIOS
    ('horario', 10), ('horarios', 10), ('hora', 7), ('jornada', 9), ('atencion', 8), ('atención', 8), ('abren', 9), ('cierran', 9), ('turno', 7),
    -- CONTACTOS
    ('telefono', 10), ('teléfono', 10), ('celular', 8), ('numero', 7), ('número', 7), ('correo', 10), ('email', 9), ('escribir', 7), ('comunicarme', 8),
    -- INSTITUCION
    ('mision', 10), ('misión', 10), ('vision', 10), ('visión', 10), ('historia', 9), ('fundacion', 7), ('fundación', 7), ('quienes somos', 9), ('filosofia', 8),
    -- OFERTA ACADEMICA
    ('oferta', 9), ('grados', 9), ('niveles', 9), ('primaria', 10), ('secundaria', 10), ('preescolar', 10), ('bachillerato', 9), ('cursos', 8),
    -- DOCUMENTOS
    ('documento', 9), ('documentos', 9), ('manual', 9), ('pei', 10), ('circular', 8), ('pdf', 7), ('descargar', 8), ('formato', 7),
    -- SALUDOS
    ('hola', 10), ('buenos dias', 10), ('buenas tardes', 10), ('buenas noches', 10), ('saludo', 8), ('que tal', 7)
) AS p(palabra, peso)
WHERE i.nombre = CASE 
    WHEN p.palabra IN ('matricula','matrícula','inscripcion','inscripción','cupos','requisitos','documentos para estudiar','preinscripcion','formulario','entrar al colegio','edad para entrar') THEN 'CONSULTAR_MATRICULA'
    WHEN p.palabra IN ('sede','sedes','campus','ubicacion','ubicación','direccion','dirección','donde queda','donde esta','llegar') THEN 'CONSULTAR_SEDES'
    WHEN p.palabra IN ('horario','horarios','hora','jornada','atencion','atención','abren','cierran','turno') THEN 'CONSULTAR_HORARIOS'
    WHEN p.palabra IN ('telefono','teléfono','celular','numero','número','correo','email','escribir','comunicarme') THEN 'CONSULTAR_CONTACTOS'
    WHEN p.palabra IN ('mision','misión','vision','visión','historia','fundacion','fundación','quienes somos','filosofia') THEN 'CONSULTAR_INSTITUCION'
    WHEN p.palabra IN ('oferta','grados','niveles','primaria','secundaria','preescolar','bachillerato','cursos') THEN 'CONSULTAR_OFERTA_ACADEMICA'
    WHEN p.palabra IN ('documento','documentos','manual','pei','circular','pdf','descargar','formato') THEN 'CONSULTAR_DOCUMENTOS'
    WHEN p.palabra IN ('hola','buenos dias','buenas tardes','buenas noches','saludo','que tal') THEN 'CONSULTAR_SALUDO'
    ELSE 'DESCONOCIDA' END
ON CONFLICT (intencion_id, palabra) DO UPDATE SET peso = EXCLUDED.peso;

-- 3. Insertar Sinónimos (Evita que falle si dicen "campus" en vez de "sede")
INSERT INTO sinonimos (palabra_base, sinonimo, intencion_id, activa, fecha_creacion)
SELECT 'sede', 'campus', (SELECT id FROM intenciones WHERE nombre = 'CONSULTAR_SEDES'), true, NOW() ON CONFLICT DO NOTHING;
INSERT INTO sinonimos (palabra_base, sinonimo, intencion_id, activa, fecha_creacion)
SELECT 'colegio', 'institucion', (SELECT id FROM intenciones WHERE nombre = 'CONSULTAR_INSTITUCION'), true, NOW() ON CONFLICT DO NOTHING;
INSERT INTO sinonimos (palabra_base, sinonimo, intencion_id, activa, fecha_creacion)
SELECT 'matricula', 'inscripcion', (SELECT id FROM intenciones WHERE nombre = 'CONSULTAR_MATRICULA'), true, NOW() ON CONFLICT DO NOTHING;

-- 4. Insertar Frases Exactas (Para las preguntas más comunes, da 100% de precisión)
INSERT INTO frases_especificas (frase, intencion_id, activa, peso, fecha_creacion, fecha_actualizacion)
SELECT '¿Cuándo son las matrículas?', id, true, 10, NOW(), NOW() FROM intenciones WHERE nombre = 'CONSULTAR_MATRICULA' ON CONFLICT DO NOTHING;

INSERT INTO frases_especificas (frase, intencion_id, activa, peso, fecha_creacion, fecha_actualizacion)
SELECT '¿Dónde está ubicado el colegio?', id, true, 10, NOW(), NOW() FROM intenciones WHERE nombre = 'CONSULTAR_SEDES' ON CONFLICT DO NOTHING;

INSERT INTO frases_especificas (frase, intencion_id, activa, peso, fecha_creacion, fecha_actualizacion)
SELECT '¿Cuál es el horario de atención?', id, true, 10, NOW(), NOW() FROM intenciones WHERE nombre = 'CONSULTAR_HORARIOS' ON CONFLICT DO NOTHING;