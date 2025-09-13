<?php
// get_offers_for_proposal.php
header('Content-Type: application/json');
require_once __DIR__ . '/db.php';

$proposal_id = isset($_GET['proposal_id']) ? intval($_GET['proposal_id']) : null;
if (!$proposal_id) {
    echo json_encode(['success' => false, 'error' => 'Missing proposal_id']);
    exit;
}

$sql = "SELECT o.*, u.username as client_username
        FROM offers o
        LEFT JOIN users u ON u.id = o.client_id
        WHERE o.proposal_id = :proposal_id
        ORDER BY o.created_at DESC";
$stmt = $pdo->prepare($sql);
$stmt->execute(['proposal_id' => $proposal_id]);
$offers = $stmt->fetchAll();

echo json_encode(['success' => true, 'offers' => $offers]);
