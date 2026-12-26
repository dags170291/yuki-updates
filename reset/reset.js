/* Where the link in a password email leads. The new password goes straight to Yuki's own database and is kept nowhere. */
(() => {
  'use strict'
  const AT = 'https://gipdhksyszhagtkfxbdc.supabase.co', KEY = 'sb_publishable_7h2rahFQsc8Jo6JpfcXfJQ_521Ye5eJ', box = document.getElementById('box')
  if (window.top !== window.self) { box.textContent = 'Open this page in its own window.'; return }
  const el = (tag, props = {}, ...kids) => { const e = Object.assign(document.createElement(tag), props); e.append(...kids); return e }
  const show = (title, ...kids) => { const h = el('h1', { textContent: title, tabIndex: -1 }); box.replaceChildren(el('img', { src: '../site/icon.svg', alt: '', width: 64, height: 64 }), h, ...kids); document.title = title; h.focus({ preventScroll: true }) }
  const p = (t) => el('p', { textContent: t }), lost = 'Yuki could not be reached. Check your connection and try again.'
  const q = new URLSearchParams(location.hash.slice(1)), key = q.get('type') === 'recovery' ? q.get('access_token') : ''; history.replaceState(null, '', location.pathname)
  if (!key) return show('This link no longer works', p('A link can be used once, and only for a while. In Yuki, open Settings, then Account and sync, and press Forgot password to get a new one.'))
  const call = async (path, method, body) => { const r = await fetch(AT + path, { method, headers: { apikey: KEY, 'Content-Type': 'application/json', Authorization: 'Bearer ' + key }, body: JSON.stringify(body), credentials: 'omit', cache: 'no-store' }); return { ok: r.ok, status: r.status, x: await r.json().catch(() => ({})) } }
  const say = el('p', { className: 'bad' }), now = el('input', { type: 'password', placeholder: 'New password', autocomplete: 'new-password', required: true, minLength: 8, ariaLabel: 'New password' }), twice = el('input', { type: 'password', placeholder: 'The same again', autocomplete: 'new-password', required: true, ariaLabel: 'New password again' }), go = el('button', { className: 'main', textContent: 'Save password' }); say.setAttribute('role', 'alert')
  const why = (r) => { const c = r.x.error_code || r.x.code || ''; return c === 'same_password' ? 'That is the password you had. Choose another one.' : c === 'weak_password' ? 'Choose a longer password, with letters and numbers.' : r.status === 401 || r.status === 403 ? 'This link is too old. Ask for a new one in Yuki.' : r.status === 429 ? 'Too many tries. Wait a minute.' : 'That did not work. Try again in a minute.' }
  show('Choose a new password', p('Use at least 8 characters. Your devices sign out, and nothing on them is lost.'), say, el('form', { onsubmit: async (e) => {
    e.preventDefault(); say.textContent = ''; if (now.value.length < 8) { say.textContent = 'Use at least 8 characters.'; return } if (now.value !== twice.value) { say.textContent = 'The two are not the same.'; return } go.disabled = true
    try { const r = await call('/auth/v1/user', 'PUT', { password: now.value }); if (!r.ok) { say.textContent = why(r); go.disabled = false; return } now.value = twice.value = ''; await call('/auth/v1/logout?scope=global', 'POST', {}).catch(() => {}); show('Your password is changed', p('Go back to Yuki and sign in with it. You can close this page.')) } catch { say.textContent = lost; go.disabled = false }
  } }, now, twice, go))
})()
