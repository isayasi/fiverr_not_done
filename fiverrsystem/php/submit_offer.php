<?php
// submit_offer.php
session_start();
require_once '../config/db.php';

// Check if user is logged in and is a client
if (!isset($_SESSION['user_id']) || $_SESSION['role'] != 'client') {
    header("Location: login.html");
    exit();
}

if ($_SERVER['REQUEST_METHOD'] == 'POST') {
    $database = new Database();
    $db = $database->getConnection();
    
    $proposal_id = $_POST['proposal_id'];
    $amount = $_POST['amount'];
    $delivery_days = $_POST['delivery'];
    $message = $_POST['message'];
    $client_id = $_SESSION['user_id'];
    
    $errors = [];
    
    // Validate inputs
    if (empty($proposal_id) || !is_numeric($proposal_id)) {
        $errors[] = "Invalid proposal.";
    }
    
    if (empty($amount) || $amount < 5) {
        $errors[] = "Amount must be at least $5.";
    }
    
    if (empty($delivery_days) || !is_numeric($delivery_days)) {
        $errors[] = "Please select a valid delivery time.";
    }
    
    if (empty($errors)) {
        try {
            // Check if user already made an offer for this proposal
            $check_query = "SELECT id FROM offers WHERE proposal_id = :proposal_id AND client_id = :client_id";
            $check_stmt = $db->prepare($check_query);
            $check_stmt->bindParam(':proposal_id', $proposal_id);
            $check_stmt->bindParam(':client_id', $client_id);
            $check_stmt->execute();
            
            if ($check_stmt->rowCount() > 0) {
                $errors[] = "You have already submitted an offer for this proposal.";
            } else {
                // Insert the offer
                $query = "INSERT INTO offers (proposal_id, client_id, amount, delivery_days, message) 
                          VALUES (:proposal_id, :client_id, :amount, :delivery_days, :message)";
                $stmt = $db->prepare($query);
                
                $stmt->bindParam(':proposal_id', $proposal_id);
                $stmt->bindParam(':client_id', $client_id);
                $stmt->bindParam(':amount', $amount);
                $stmt->bindParam(':delivery_days', $delivery_days);
                $stmt->bindParam(':message', $message);
                
                if ($stmt->execute()) {
                    $_SESSION['success'] = "Offer submitted successfully!";
                    header("Location: client_offers.php");
                    exit();
                } else {
                    $errors[] = "Failed to submit offer. Please try again.";
                }
            }
        } catch (PDOException $e) {
            $errors[] = "Database error: " . $e->getMessage();
        }
    }
    
    // If there are errors, pass them back to the form
    if (!empty($errors)) {
        $_SESSION['errors'] = $errors;
        header("Location: submit_offer.html?proposal_id=" . $proposal_id);
        exit();
    }
} else {
    header("Location: client_dashboard.php");
    exit();
}
?>