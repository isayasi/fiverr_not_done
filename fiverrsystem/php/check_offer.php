<?php
// check_offer.php
header('Content-Type: application/json');
require_once __DIR__ . '/db.php';

// Expect POST or GET params: proposal_id and client_id
$proposal_id = isset($_GET['proposal_id']) ? intval($_GET['proposal_id']) : null;
$client_id   = isset($_GET['client_id']) ? intval($_GET['client_id']) : null;

if (!$proposal_id || !$client_id) {
    echo json_encode(['success' => false, 'error' => 'Missing proposal_id or client_id']);
    exit;
}

$sql = "SELECT COUNT(*) as cnt FROM offers WHERE proposal_id = :proposal_id AND client_id = :client_id";
$stmt = $pdo->prepare($sql);
$stmt->execute(['proposal_id' => $proposal_id, 'client_id' => $client_id]);
$row = $stmt->fetch();

$already = ($row && $row['cnt'] > 0);

echo json_encode(['success' => true, 'already_submitted' => $already]);
