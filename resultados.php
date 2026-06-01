<?php
/**
 * Centro Médico del Este y Especialidades SRL
 * API: Consulta de resultados por código de muestra
 *
 * GET /api/resultados.php?codigo=CSL-2024-0847
 * Responde JSON compatible con renderResults() en verificar.html
 */

header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *'); // Ajustar en producción

// ── CONFIG BD ────────────────────────────────────────────
define('DB_HOST', 'localhost');
define('DB_USER', 'root');       // Cambiar en producción
define('DB_PASS', '');           // Cambiar en producción
define('DB_NAME', 'clinica_soliman');

function responder(bool $ok, mixed $data, string $msg = ''): never {
    echo json_encode(['ok' => $ok, 'data' => $data, 'mensaje' => $msg], JSON_UNESCAPED_UNICODE);
    exit;
}

// ── VALIDAR INPUT ────────────────────────────────────────
$codigo = strtoupper(trim($_GET['codigo'] ?? ''));

if (!preg_match('/^CSL-\d{4}-\d{4}$/', $codigo)) {
    responder(false, null, 'Código inválido. Formato esperado: CSL-AAAA-NNNN');
}

// ── CONEXIÓN ─────────────────────────────────────────────
$pdo = new PDO(
    'mysql:host=' . DB_HOST . ';dbname=' . DB_NAME . ';charset=utf8mb4',
    DB_USER, DB_PASS,
    [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION, PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC]
);

// ── OBTENER MUESTRA ───────────────────────────────────────
$stmMuestra = $pdo->prepare("
    SELECT
        m.id AS muestra_id,
        m.codigo,
        m.fecha_muestra,
        m.fecha_resultado,
        m.laboratorista,
        m.estado,
        CONCAT(p.nombre, ' ', p.apellido) AS nombre_paciente,
        TIMESTAMPDIFF(YEAR, p.fecha_nac, CURDATE()) AS edad,
        p.sexo,
        CONCAT(me.nombre) AS medico
    FROM muestras m
    JOIN pacientes p ON m.paciente_id = p.id
    LEFT JOIN medicos me ON m.medico_id = me.id
    WHERE m.codigo = :codigo
      AND m.estado = 'completado'
    LIMIT 1
");
$stmMuestra->execute([':codigo' => $codigo]);
$muestra = $stmMuestra->fetch();

if (!$muestra) {
    responder(false, null, 'No encontramos resultados para el código ' . $codigo . '. Verifica que esté correcto o comunícate con el laboratorio.');
}

// ── OBTENER RESULTADOS AGRUPADOS ──────────────────────────
$stmRes = $pdo->prepare("
    SELECT
        ge.id   AS grupo_id,
        ge.nombre AS grupo_nombre,
        pr.nombre AS prueba_nombre,
        pr.unidad,
        CASE m.sexo
            WHEN 'M' THEN CONCAT(IFNULL(pr.rango_min_h,''), ' – ', IFNULL(pr.rango_max_h,''))
            WHEN 'F' THEN CONCAT(IFNULL(pr.rango_min_m,''), ' – ', IFNULL(pr.rango_max_m,''))
            ELSE IFNULL(pr.rango_texto,'—')
        END AS referencia,
        r.valor,
        r.flag,
        pr.orden
    FROM resultados r
    JOIN pruebas       pr ON r.prueba_id  = pr.id
    JOIN grupos_examen ge ON pr.grupo_id  = ge.id
    JOIN muestras       m ON r.muestra_id = m.id
    WHERE r.muestra_id = :muestra_id
    ORDER BY ge.id, pr.orden
");
$stmRes->execute([':muestra_id' => $muestra['muestra_id']]);
$filas = $stmRes->fetchAll();

// Agrupar por grupo
$grupos = [];
foreach ($filas as $fila) {
    $gid = $fila['grupo_id'];
    if (!isset($grupos[$gid])) {
        $grupos[$gid] = [
            'nombre'   => $fila['grupo_nombre'],
            'examenes' => [],
        ];
    }
    $grupos[$gid]['examenes'][] = [
        'nombre'     => $fila['prueba_nombre'],
        'valor'      => $fila['valor'],
        'unidad'     => $fila['unidad'] ?? '',
        'referencia' => trim($fila['referencia'], ' –'),
        'flag'       => $fila['flag'],
    ];
}

// ── RESPUESTA ─────────────────────────────────────────────
$respuesta = [
    'nombre'         => $muestra['nombre_paciente'],
    'edad'           => $muestra['edad'] . ' años',
    'doctor'         => $muestra['medico'] ?: '—',
    'fecha'          => date('d \d\e F Y', strtotime($muestra['fecha_muestra'])),
    'tipo'           => implode(' + ', array_column(array_values($grupos), 'nombre')),
    'laboratorista'  => $muestra['laboratorista'] ?: '—',
    'grupos'         => array_values($grupos),
];

responder(true, $respuesta);
