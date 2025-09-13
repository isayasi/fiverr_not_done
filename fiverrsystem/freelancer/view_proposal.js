// freelancer/freelancer_view_proposals.js
const proposalId = 1;

async function loadOffers() {
  try {
    const res = await fetch(`/php/get_offers_for_proposal.php?proposal_id=${proposalId}`);
    const j = await res.json();
    if (j.success) {
      if (j.offers.length === 0) {
        document.getElementById('offersList').innerHTML = '<p>No offers yet.</p>';
        return;
      }
      let html = '<table><thead><tr><th>Client</th><th>Amount</th><th>Message</th><th>Submitted At</th></tr></thead><tbody>';
      for (const o of j.offers) {
        html += `<tr><td>${o.client_username || ('Client #' + o.client_id)}</td><td>${o.amount}</td><td>${o.message}</td><td>${o.created_at}</td></tr>`;
      }
      html += '</tbody></table>';
      document.getElementById('offersList').innerHTML = html;
    } else {
      document.getElementById('offersList').innerHTML = '<p>Error loading offers.</p>';
    }
  } catch (err) {
    console.error(err);
    document.getElementById('offersList').innerHTML = '<p>Network error loading offers.</p>';
  }
}

loadOffers();
