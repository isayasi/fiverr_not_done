// client/client_submit_offer.js
// NOTE: in a real app you would get these values from session/auth
const proposalId = 1; // example proposal id to offer to
const clientId = 2;   // example logged-in client id

const submitBtn = document.getElementById('submitBtn');
const amountInput = document.getElementById('amount');
const messageInput = document.getElementById('message');
const errorMsg = document.getElementById('errorMsg');
const successMsg = document.getElementById('successMsg');

function showError(text) {
  errorMsg.style.display = 'block';
  errorMsg.textContent = text;
  successMsg.style.display = 'none';
}

function showSuccess(text) {
  successMsg.style.display = 'block';
  successMsg.textContent = text;
  errorMsg.style.display = 'none';
}

function disableUI() {
  submitBtn.disabled = true;
  amountInput.disabled = true;
  messageInput.disabled = true;
}

// initial check: did client already submit?
async function initialCheck() {
  try {
    const res = await fetch(`/php/check_offer.php?proposal_id=${proposalId}&client_id=${clientId}`);
    const j = await res.json();
    if (j.success && j.already_submitted) {
      showError('You have already submitted an offer for this proposal.');
      disableUI();
    }
  } catch (err) {
    console.error(err);
    // non-blocking
  }
}

submitBtn.addEventListener('click', async () => {
  const amount = amountInput.value.trim();
  const message = messageInput.value.trim();

  if (!amount || Number(amount) <= 0) {
    showError('Please enter a valid amount.');
    return;
  }

  submitBtn.disabled = true; // prevent double click immediately
  submitBtn.textContent = 'Submitting...';

  try {
    const res = await fetch('/php/submit_offer.php', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        proposal_id: proposalId,
        client_id: clientId,
        amount: amount,
        message: message
      })
    });

    const j = await res.json();
    if (res.ok && j.success) {
      showSuccess(j.message || 'Offer submitted.');
      disableUI();
    } else {
      // show server errors (e.g., already submitted)
      showError(j.error || 'Failed to submit offer.');
      // if duplicate, ensure UI disabled for safety
      if (res.status === 409) {
        disableUI();
      } else {
        submitBtn.disabled = false;
        submitBtn.textContent = 'Submit Offer';
      }
    }
  } catch (err) {
    console.error(err);
    showError('Network error — try again later.');
    submitBtn.disabled = false;
    submitBtn.textContent = 'Submit Offer';
  }
});

// run initial check on load
initialCheck();
