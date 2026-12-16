document.addEventListener('DOMContentLoaded', async () => {
  const form = document.getElementById('loginForm');
  const button = document.getElementById('loginButton');
  const alertContainer = document.getElementById('alerta');

  try {
    const response = await fetch(`${API_BASE}/auth/session`, { credentials: 'include' });
    if (response.ok) {
      window.location.replace('dashboard/index.html');
      return;
    }
  } catch (error) {
    alertContainer.innerHTML = '<div class="alert alert-warning">No se pudo conectar con el servidor. Inténtalo cuando el sistema esté iniciado.</div>';
  }

  form.addEventListener('submit', async event => {
    event.preventDefault();
    alertContainer.replaceChildren();
    button.disabled = true;
    button.textContent = 'Verificando…';
    try {
      await apiRequest('/auth/login', {
        method: 'POST',
        body: JSON.stringify({
          login: document.getElementById('login').value,
          password: document.getElementById('password').value
        })
      });
      window.location.assign('dashboard/index.html');
    } catch (error) {
      const alert = document.createElement('div');
      alert.className = 'alert alert-danger';
      alert.setAttribute('role', 'alert');
      alert.textContent = error.message;
      alertContainer.append(alert);
    } finally {
      button.disabled = false;
      button.textContent = 'Ingresar';
    }
  });
});
