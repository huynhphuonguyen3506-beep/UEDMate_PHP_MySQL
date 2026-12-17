<?php
declare(strict_types=1);
require __DIR__ . '/../app/bootstrap.php';

/* Chỉ trả tuyến đã công bố. Mọi thao tác xét duyệt đều yêu cầu quyền admin. */
function astar_draft(): array
{
    $raw = file_get_contents(__DIR__ . '/../app/astar_graph.json');
    if ($raw === false) throw new RuntimeException('Thiếu dữ liệu sơ đồ.');
    $graph = json_decode($raw, true, 512, JSON_THROW_ON_ERROR);
    if (!is_array($graph) || !isset($graph['nodes'], $graph['edges']) ||
        !is_array($graph['nodes']) || !is_array($graph['edges']) ||
        count($graph['nodes']) < 1 || count($graph['edges']) < 1 || count($graph['edges']) > 5000) {
        throw new RuntimeException('Dữ liệu sơ đồ không hợp lệ.');
    }
    $nodeIds = [];
    foreach ($graph['nodes'] as $node) {
        if (!is_array($node) || !isset($node['id'], $node['x'], $node['y']) || !is_string($node['id']) ||
            $node['id'] === '' || isset($nodeIds[$node['id']]) || !is_numeric($node['x']) || !is_numeric($node['y']) ||
            !is_finite((float) $node['x']) || !is_finite((float) $node['y'])) {
            throw new RuntimeException('Điểm trên sơ đồ không hợp lệ.');
        }
        $nodeIds[$node['id']] = true;
    }
    $edgeIds = [];
    foreach ($graph['edges'] as $edge) {
        if (!is_array($edge) || !isset($edge['id'], $edge['from'], $edge['to'], $edge['weight']) ||
            !is_string($edge['id']) || !preg_match('/^[A-Za-z0-9_-]{1,64}$/D', $edge['id']) || isset($edgeIds[$edge['id']]) ||
            !is_string($edge['from']) || !is_string($edge['to']) ||
            !isset($nodeIds[$edge['from']], $nodeIds[$edge['to']]) ||
            !is_numeric($edge['weight']) || !is_finite((float) $edge['weight']) || (float) $edge['weight'] < 0) {
            throw new RuntimeException('Đoạn đường không hợp lệ.');
        }
        $edgeIds[$edge['id']] = true;
    }
    return [$graph, hash('sha256', $raw), $edgeIds];
}

function astar_reviews(PDO $pdo, string $hash, bool $lock = false): array
{
    $sql = 'SELECT edge_id, status FROM astar_reviews WHERE graph_hash = ?' . ($lock ? ' FOR UPDATE' : '');
    $stmt = $pdo->prepare($sql);
    $stmt->execute([$hash]);
    $result = [];
    foreach ($stmt->fetchAll() as $row) $result[$row['edge_id']] = $row['status'];
    return $result;
}

function astar_publication(PDO $pdo): ?array
{
    $stmt = $pdo->query('SELECT graph_hash, graph_json, published_at FROM astar_publication WHERE id = 1');
    $row = $stmt->fetch();
    return $row ?: null;
}

try {
    $method = $_SERVER['REQUEST_METHOD'] ?? 'GET';
    $action = $_GET['action'] ?? '';
    if ($method === 'GET' && $action === 'public') {
        $published = astar_publication(db());
        if (!$published) respond(['published' => false, 'graph' => null]);
        $graph = json_decode($published['graph_json'], true, 512, JSON_THROW_ON_ERROR);
        if (!is_array($graph) || !isset($graph['nodes'], $graph['edges'])) throw new RuntimeException('Tuyến công bố không hợp lệ.');
        respond(['published' => true, 'graph' => $graph, 'published_at' => $published['published_at']]);
    }
    if ($method === 'GET' && $action === 'admin') {
        require_admin();
        [$graph, $hash] = astar_draft();
        $pdo = db();
        $published = astar_publication($pdo);
        respond([
            'graph' => $graph, 'graph_hash' => $hash,
            'reviews' => (object) astar_reviews($pdo, $hash),
            'published' => $published !== null,
            'published_at' => $published['published_at'] ?? null,
            'published_graph_hash' => $published['graph_hash'] ?? null,
        ]);
    }
    if ($method !== 'POST') respond(null, 'Yêu cầu không hợp lệ.', 405, 'method_not_allowed');
    $admin = require_admin();
    verify_csrf();
    $input = input_json();
    $action = $input['action'] ?? '';
    if ($action === 'unpublish') {
        db()->exec('DELETE FROM astar_publication WHERE id = 1');
        respond(['published' => false]);
    }
    if (!in_array($action, ['review', 'publish'], true)) respond(null, 'Yêu cầu không hợp lệ.', 400, 'invalid_action');
    [$graph, $hash, $edgeIds] = astar_draft();
    $providedHash = $input['graph_hash'] ?? '';
    if (!is_string($providedHash) || !hash_equals($hash, $providedHash)) {
        respond(null, 'Sơ đồ đã thay đổi. Hãy tải lại trang trước khi tiếp tục.', 409, 'stale_graph');
    }
    $pdo = db();
    if ($action === 'review') {
        $edgeId = $input['edge_id'] ?? '';
        $status = $input['status'] ?? '';
        if (!is_string($edgeId) || !isset($edgeIds[$edgeId]) || !is_string($status) || !in_array($status, ['unknown', 'ok', 'blocked'], true)) {
            respond(null, 'Đoạn đường hoặc trạng thái không hợp lệ.', 422, 'invalid_review');
        }
        if ($status === 'unknown') {
            $stmt = $pdo->prepare('DELETE FROM astar_reviews WHERE graph_hash = ? AND edge_id = ?');
            $stmt->execute([$hash, $edgeId]);
        } else {
            $stmt = $pdo->prepare('INSERT INTO astar_reviews (graph_hash, edge_id, status, reviewed_by) VALUES (?, ?, ?, ?) ON DUPLICATE KEY UPDATE status = VALUES(status), reviewed_by = VALUES(reviewed_by), updated_at = CURRENT_TIMESTAMP');
            $stmt->execute([$hash, $edgeId, $status, $admin['id']]);
        }
        respond(['edge_id' => $edgeId, 'status' => $status]);
    }
    $pdo->beginTransaction();
    $reviews = astar_reviews($pdo, $hash, true);
    $approved = [];
    foreach ($graph['edges'] as $edge) {
        $status = $reviews[$edge['id']] ?? 'unknown';
        if (!in_array($status, ['ok', 'blocked'], true)) {
            $pdo->rollBack();
            respond(null, 'Cần kiểm tra tất cả các đoạn trước khi công bố.', 409, 'review_incomplete');
        }
        if ($status === 'ok') {
            $edge['confirmed'] = true;
            $approved[] = $edge;
        }
    }
    $graph['edges'] = $approved;
    $graph['status'] = 'published';
    $encoded = json_encode($graph, JSON_UNESCAPED_UNICODE | JSON_THROW_ON_ERROR);
    $stmt = $pdo->prepare('INSERT INTO astar_publication (id, graph_hash, graph_json, published_by, published_at) VALUES (1, ?, ?, ?, NOW()) ON DUPLICATE KEY UPDATE graph_hash = VALUES(graph_hash), graph_json = VALUES(graph_json), published_by = VALUES(published_by), published_at = VALUES(published_at)');
    $stmt->execute([$hash, $encoded, $admin['id']]);
    $pdo->commit();
    respond(['published' => true, 'approved_count' => count($approved)]);
} catch (Throwable $error) {
    if (isset($pdo) && $pdo instanceof PDO && $pdo->inTransaction()) $pdo->rollBack();
    error_log('UEDMate A* error: ' . $error->getMessage());
    if ($error instanceof PDOException && $error->getCode() === '42S02') {
        respond(null, 'Chưa cài dữ liệu duyệt tuyến. Cần nhập tệp cập nhật SQL của A*.', 503, 'route_storage_missing');
    }
    respond(null, 'Không thể tải hoặc cập nhật dữ liệu chỉ đường. Vui lòng kiểm tra cấu hình và thử lại.', 500, 'route_error');
}
