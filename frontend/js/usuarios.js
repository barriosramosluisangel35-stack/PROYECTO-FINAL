const userColumns = [
  ['nombre_completo', 'Nombre'],
  ['usuario', 'Usuario'],
  ['correo', 'Correo'],
  ['rol', 'Rol'],
  ['estado', 'Estado']
];

function renderUsers(users) {
  const head = document.getElementById('usuariosThead');
  const body = document.getElementById('usuariosTbody');
  head.innerHTML = `<tr>${userColumns.map(([, label]) => `<th>${label}</th>`).join('')}</tr>`;
  if (!users.length) {
    body.innerHTML = '<tr><td colspan="5" class="text-center text-secondary">No hay usuarios registrados.</td></tr>';
    return;
  }
  body.innerHTML = users.map(user => `
    <tr>${userColumns.map(([key]) => `<td>${escapeHtml(user[key] || '—')}</td>`).join('')}</tr>
  `).join('');
}

document.addEventListener('DOMContentLoaded', async () => {
  const form = document.getElementById('usuarioForm');
  const alertContainer = document.getElementById('alerta');
  const button = document.getElementById('crearUsuario');

  async function loadUsers() {
    renderUsers(await apiRequest('/users'));
  }

  try {
    await loadUsers();
  } catch (error) {
    showAlert('No se pudieron cargar los usuarios: ' + error.message, 'danger');
  }

  form.addEventListener('submit', async event => {
    event.preventDefault();
    alertContainer.replaceChildren();
    if (!form.reportValidity()) return;

    button.disabled = true;
    try {
      const result = await apiRequest('/users', {
        method: 'POST',
        body: JSON.stringify({
          nombre_completo: document.getElementById('nombre_completo').value,
          usuario: document.getElementById('usuario').value,
          correo: document.getElementById('correo').value,
          password: document.getElementById('password').value,
          rol: document.getElementById('rol').value
        })
      });
      showAlert(result.mensaje || 'Usuario creado correctamente.');
      form.reset();
      await loadUsers();
    } catch (error) {
      showAlert(error.message, 'danger');
    } finally {
      button.disabled = false;
    }
  });
});
