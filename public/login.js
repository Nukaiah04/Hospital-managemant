const tokenKey = 'careflow_token';
const form = document.getElementById('login-form');
const message = document.getElementById('login-message');

if (localStorage.getItem(tokenKey)) window.location.replace('/dashboard.html');

form.addEventListener('submit', async (event) => {
  event.preventDefault();
  message.textContent = '';
  try {
    const response = await fetch('/api/auth/login', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(Object.fromEntries(new FormData(form)))
    });
    const data = await response.json();
    if (!response.ok) throw new Error(data.message || 'Unable to sign in.');
    localStorage.setItem(tokenKey, data.token);
    window.location.replace('/dashboard.html');
  } catch (error) {
    message.textContent = error.message;
  }
});
