document.getElementById('btn-login')?.addEventListener('click', () => {
  document.getElementById('status').textContent = 'Hazır: ' + new Date().toLocaleTimeString();
});
