// ═══════════════════════════════════════════════
// Firebase config
// ═══════════════════════════════════════════════
const FIREBASE_CONFIG = {
  apiKey: "AIzaSyDCWvgpVVU3GE7VJSWrguEGcEQ9nzPmoSg",
  authDomain: "laane-5aaae.firebaseapp.com",
  projectId: "laane-5aaae",
  messagingSenderId: "795136637236",
};


firebase.initializeApp(FIREBASE_CONFIG);
const auth = firebase.auth();
const db = firebase.firestore();

// pdf.js worker
pdfjsLib.GlobalWorkerOptions.workerSrc =
  'https://cdnjs.cloudflare.com/ajax/libs/pdf.js/3.11.174/pdf.worker.min.js';

// ═══════════════════════════════════════════════
// Auth
// ═══════════════════════════════════════════════
auth.onAuthStateChanged(async (user) => {
  if (user) {
    const role = await getUserRole(user.email);
    if (!role) {
      await auth.signOut();
      showError('login-error', 'Accès refusé. Vous n\'êtes pas administrateur.');
      showPage('login');
      return;
    }
    document.getElementById('admin-email-display').textContent = user.email;
    showPage('app');
    initActiveTab();
    loadDashboard();
  } else {
    showPage('login');
  }
});

async function getUserRole(email) {
  const adminDoc = await db.collection('admins').doc(email).get();
  if (adminDoc.exists) return 'admin';
  const modDoc = await db.collection('moderators').doc(email).get();
  if (modDoc.exists) return 'moderator';
  return null;
}

document.getElementById('login-form').addEventListener('submit', async (e) => {
  e.preventDefault();
  const email = document.getElementById('login-email').value.trim();
  const pass = document.getElementById('login-password').value;
  const btn = document.getElementById('login-btn');
  btn.disabled = true;
  btn.textContent = 'Connexion…';
  hideEl('login-error');
  try {
    await auth.signInWithEmailAndPassword(email, pass);
  } catch (err) {
    showError('login-error', 'Email ou mot de passe incorrect.');
    btn.disabled = false;
    btn.textContent = 'Se connecter';
  }
});

document.getElementById('logout-btn').addEventListener('click', () => auth.signOut());

// ═══════════════════════════════════════════════
// Navigation
// ═══════════════════════════════════════════════
function showPage(page) {
  document.getElementById('login-page').classList.toggle('hidden', page !== 'login');
  document.getElementById('app-page').classList.toggle('hidden', page !== 'app');
}

document.querySelectorAll('.nav-item').forEach(item => {
  item.addEventListener('click', (e) => {
    e.preventDefault();
    const tab = item.dataset.tab;
    switchTab(tab);
  });
});

function switchTab(tab) {
  document.querySelectorAll('.nav-item').forEach(i => i.classList.remove('active'));
  document.querySelector(`[data-tab="${tab}"]`).classList.add('active');
  document.querySelectorAll('.tab-section').forEach(s => s.classList.add('hidden'));
  document.getElementById(`tab-${tab}`).classList.remove('hidden');
  if (tab === 'students') loadStudents();
  if (tab === 'stats') loadStats();
  if (tab === 'moderators') loadModerators();
}

function initActiveTab() {
  const active = document.querySelector('.nav-item.active');
  if (active) switchTab(active.dataset.tab);
}

// ═══════════════════════════════════════════════
// Dashboard
// ═══════════════════════════════════════════════
async function loadDashboard() {
  try {
    const usersSnap = await db.collection('users').get();
    const total = usersSnap.size;
    document.getElementById('stat-total').textContent = total;

    const now = new Date();
    const todayStart = new Date(now.getFullYear(), now.getMonth(), now.getDate()).getTime();
    const weekStart = todayStart - 6 * 86400000;

    let activeToday = 0, activeWeek = 0;
    usersSnap.forEach(doc => {
      const la = doc.data().lastActive;
      if (la) {
        if (la >= todayStart) activeToday++;
        if (la >= weekStart) activeWeek++;
      }
    });
    document.getElementById('stat-today').textContent = activeToday;
    document.getElementById('stat-week').textContent = activeWeek;

    const quizSnap = await db.collection('quiz_sessions')
      .where('completed', '==', true).get();
    document.getElementById('stat-quizzes').textContent = quizSnap.size;

    // Recent users
    const recent = [];
    usersSnap.forEach(doc => recent.push({ id: doc.id, ...doc.data() }));
    recent.sort((a, b) => (b.createdAt || 0) - (a.createdAt || 0));
    const tbody = document.getElementById('recent-users-body');
    tbody.innerHTML = recent.slice(0, 10).map(u => `
      <tr>
        <td>${u.firstName || ''} ${u.lastName || ''}</td>
        <td>${u.email || '—'}</td>
        <td>${u.classId || '—'}</td>
        <td>${u.createdAt ? formatDate(u.createdAt) : '—'}</td>
      </tr>`).join('') || '<tr><td colspan="4" class="loading-cell">Aucun utilisateur</td></tr>';
  } catch (err) {
    console.error('Dashboard error:', err);
  }
}

// ═══════════════════════════════════════════════
// Students
// ═══════════════════════════════════════════════
let allStudents = [];
let filteredStudents = [];
let currentPage = 1;
const PAGE_SIZE = 20;

async function loadStudents() {
  document.getElementById('students-body').innerHTML =
    '<tr><td colspan="7" class="loading-cell">Chargement…</td></tr>';
  try {
    const snap = await db.collection('users').get();
    allStudents = [];
    snap.forEach(doc => allStudents.push({ id: doc.id, ...doc.data() }));
    allStudents.sort((a, b) => (b.createdAt || 0) - (a.createdAt || 0));
    filteredStudents = [...allStudents];
    renderStudents();
  } catch (err) {
    document.getElementById('students-body').innerHTML =
      '<tr><td colspan="7" class="loading-cell">Erreur de chargement.</td></tr>';
  }
}

document.getElementById('student-search').addEventListener('input', (e) => {
  const q = e.target.value.toLowerCase();
  filteredStudents = allStudents.filter(s =>
    `${s.firstName} ${s.lastName}`.toLowerCase().includes(q) ||
    (s.email || '').toLowerCase().includes(q) ||
    (s.phone || '').includes(q)
  );
  currentPage = 1;
  renderStudents();
});

function renderStudents() {
  const start = (currentPage - 1) * PAGE_SIZE;
  const page = filteredStudents.slice(start, start + PAGE_SIZE);
  const tbody = document.getElementById('students-body');

  if (page.length === 0) {
    tbody.innerHTML = '<tr><td colspan="7" class="loading-cell">Aucun élève trouvé.</td></tr>';
    document.getElementById('students-pagination').innerHTML = '';
    return;
  }

  tbody.innerHTML = page.map(s => `
    <tr>
      <td>${s.firstName || ''} ${s.lastName || ''}</td>
      <td>${s.email || '—'}</td>
      <td>${s.phone || '—'}</td>
      <td>${s.classId || '—'}</td>
      <td>${s.createdAt ? formatDate(s.createdAt) : '—'}</td>
      <td>${s.isBlocked
        ? '<span class="badge badge-blocked">Bloqué</span>'
        : '<span class="badge badge-active">Actif</span>'}</td>
      <td>
        ${s.isBlocked
          ? `<button class="action-btn btn-unblock" onclick="unblockStudent('${s.id}')">Débloquer</button>`
          : `<button class="action-btn btn-block" onclick="blockStudent('${s.id}')">Bloquer</button>`}
        <button class="action-btn btn-delete" onclick="deleteStudent('${s.id}', '${s.email}')">Supprimer</button>
      </td>
    </tr>`).join('');

  renderPagination();
}

function renderPagination() {
  const total = Math.ceil(filteredStudents.length / PAGE_SIZE);
  const pag = document.getElementById('students-pagination');
  if (total <= 1) { pag.innerHTML = ''; return; }
  let html = '';
  for (let i = 1; i <= total; i++) {
    html += `<button class="page-btn ${i === currentPage ? 'active' : ''}" onclick="goPage(${i})">${i}</button>`;
  }
  pag.innerHTML = html;
}

function goPage(p) { currentPage = p; renderStudents(); }

async function blockStudent(uid) {
  await db.collection('users').doc(uid).update({ isBlocked: true });
  const s = allStudents.find(s => s.id === uid);
  if (s) s.isBlocked = true;
  renderStudents();
}

async function unblockStudent(uid) {
  await db.collection('users').doc(uid).update({ isBlocked: false, isRegistered: true });
  const s = allStudents.find(s => s.id === uid);
  if (s) { s.isBlocked = false; s.isRegistered = true; }
  renderStudents();
}

function deleteStudent(uid, email) {
  showConfirm(`Supprimer définitivement l'élève ${email} ?`, async () => {
    await db.collection('users').doc(uid).delete();
    allStudents = allStudents.filter(s => s.id !== uid);
    filteredStudents = filteredStudents.filter(s => s.id !== uid);
    renderStudents();
  });
}

// ═══════════════════════════════════════════════
// Content — PDF upload
// ═══════════════════════════════════════════════
document.getElementById('upload-btn').addEventListener('click', uploadContent);

async function uploadContent() {
  const classId = document.getElementById('content-class').value;
  const subjectId = document.getElementById('content-subject').value;
  const chapterId = document.getElementById('content-chapter-id').value.trim();
  const chapterTitle = document.getElementById('content-chapter-title').value.trim();
  const file = document.getElementById('content-pdf').files[0];

  if (!classId || !subjectId || !chapterId || !chapterTitle || !file) {
    showUploadResult('Tous les champs sont obligatoires.', 'error');
    return;
  }

  const btn = document.getElementById('upload-btn');
  btn.disabled = true;
  showEl('upload-progress');
  hideEl('upload-result');
  setProgress(5);
  setStep('step-extract', 'active');

  try {
    // 1. Extract raw text from PDF
    setStep('step-extract', 'active');
    const pdfText = await extractPdfText(file);
    setStep('step-extract', 'done');
    setProgress(50);
    setStep('step-save', 'active');

    // 2. Save raw text to Firestore subcollection
    await db.collection('classes').doc(classId)
      .collection('matieres').doc(subjectId)
      .collection('chapitres').doc(chapterId)
      .set({
        titre: chapterTitle,
        contenu: pdfText,
        actif: true,
        dateAjout: Date.now(),
      }, { merge: true });

    setStep('step-save', 'done');
    setProgress(100);
    showUploadResult(`✓ Cours "${chapterTitle}" importé avec succès`, 'success');
  } catch (err) {
    showUploadResult('Erreur : ' + err.message, 'error');
  } finally {
    btn.disabled = false;
  }
}

async function extractPdfText(file) {
  const arrayBuffer = await file.arrayBuffer();
  const pdf = await pdfjsLib.getDocument({ data: arrayBuffer }).promise;
  let text = '';
  for (let i = 1; i <= pdf.numPages; i++) {
    const page = await pdf.getPage(i);
    const content = await page.getTextContent();
    text += content.items.map(item => item.str).join(' ') + '\n';
  }
  return text;
}


function setProgress(pct) {
  document.getElementById('progress-fill').style.width = pct + '%';
}
function setStep(id, cls) {
  const el = document.getElementById(id);
  el.className = 'step ' + cls;
}
function showUploadResult(msg, type) {
  const el = document.getElementById('upload-result');
  el.className = `upload-result ${type}`;
  el.textContent = msg;
  showEl('upload-result');
}

// ── Chapter toggle ──
document.getElementById('toggle-load-btn').addEventListener('click', loadChapterToggles);

async function loadChapterToggles() {
  const classId = document.getElementById('toggle-class').value;
  const subjectId = document.getElementById('toggle-subject').value;
  if (!classId || !subjectId) return;

  const container = document.getElementById('chapters-toggle-list');
  container.innerHTML = '<div class="loading-cell">Chargement…</div>';

  const snap = await db.collection('classes').doc(classId)
    .collection('matieres').doc(subjectId)
    .collection('chapitres').get();

  if (snap.empty) {
    container.innerHTML = '<div class="loading-cell">Aucun chapitre trouvé pour cette classe/matière.</div>';
    return;
  }

  const docs = [];
  snap.forEach(d => docs.push({ id: d.id, ...d.data() }));
  docs.sort((a, b) => (a.id > b.id ? 1 : -1));

  container.innerHTML = docs.map(d => `
    <div class="chapter-toggle-row">
      <span>Chapitre ${d.id} — ${d.titre || '(sans titre)'}</span>
      <label class="toggle-switch">
        <input type="checkbox" ${d.actif ? 'checked' : ''}
          onchange="toggleChapter('${classId}', '${subjectId}', '${d.id}', this.checked)">
        <span class="toggle-slider"></span>
      </label>
    </div>`).join('');
}

async function toggleChapter(classId, subjectId, chapterId, enabled) {
  await db.collection('classes').doc(classId)
    .collection('matieres').doc(subjectId)
    .collection('chapitres').doc(chapterId)
    .update({ actif: enabled });
}

// ═══════════════════════════════════════════════
// Statistics
// ═══════════════════════════════════════════════
async function loadStats() {
  document.getElementById('top-chapters-body').innerHTML =
    '<tr><td colspan="5" class="loading-cell">Chargement…</td></tr>';
  document.getElementById('avg-scores-body').innerHTML =
    '<tr><td colspan="3" class="loading-cell">Chargement…</td></tr>';

  try {
    const snap = await db.collection('quiz_sessions')
      .where('completed', '==', true)
      .limit(500).get();

    // Aggregate by chapter
    const chapterMap = {};
    const subjectMap = {};

    snap.forEach(doc => {
      const d = doc.data();
      const key = `${d.classId}|${d.subjectId}|${d.chapterId}`;
      if (!chapterMap[key]) chapterMap[key] = { count: 0, total: 0, classId: d.classId, subjectId: d.subjectId, chapterId: d.chapterId };
      chapterMap[key].count++;
      chapterMap[key].total += (d.score || 0);

      if (!subjectMap[d.subjectId]) subjectMap[d.subjectId] = { count: 0, total: 0 };
      subjectMap[d.subjectId].count++;
      subjectMap[d.subjectId].total += (d.score || 0);
    });

    // Top chapters
    const chapters = Object.values(chapterMap)
      .sort((a, b) => b.count - a.count).slice(0, 20);
    document.getElementById('top-chapters-body').innerHTML = chapters.map(c => `
      <tr>
        <td>${c.classId}</td>
        <td>${c.subjectId}</td>
        <td>${c.chapterId}</td>
        <td>${c.count}</td>
        <td>${c.count ? (c.total / c.count).toFixed(1) + '/15' : '—'}</td>
      </tr>`).join('') || '<tr><td colspan="5" class="loading-cell">Aucune donnée</td></tr>';

    // Average by subject
    const subjects = Object.entries(subjectMap)
      .sort((a, b) => b[1].count - a[1].count);
    document.getElementById('avg-scores-body').innerHTML = subjects.map(([subj, d]) => `
      <tr>
        <td>${subj}</td>
        <td>${d.count}</td>
        <td>${(d.total / d.count).toFixed(2)}/15</td>
      </tr>`).join('') || '<tr><td colspan="3" class="loading-cell">Aucune donnée</td></tr>';
  } catch (err) {
    console.error('Stats error:', err);
  }
}

// ═══════════════════════════════════════════════
// Moderators
// ═══════════════════════════════════════════════
async function loadModerators() {
  const container = document.getElementById('moderators-list');
  container.innerHTML = '<div class="loading-cell">Chargement…</div>';
  try {
    const snap = await db.collection('moderators').get();
    if (snap.empty) {
      container.innerHTML = '<div class="loading-cell">Aucun modérateur.</div>';
      return;
    }
    let html = '';
    snap.forEach(doc => {
      html += `
        <div class="mod-item">
          <span class="mod-email">${doc.id}</span>
          <button class="action-btn btn-delete" onclick="removeModerator('${doc.id}')">Retirer</button>
        </div>`;
    });
    container.innerHTML = html;
  } catch (err) {
    container.innerHTML = '<div class="loading-cell">Erreur de chargement.</div>';
  }
}

document.getElementById('add-mod-btn').addEventListener('click', async () => {
  const email = document.getElementById('mod-email-input').value.trim().toLowerCase();
  const msgEl = document.getElementById('mod-msg');
  if (!email) return;
  try {
    await db.collection('moderators').doc(email).set({
      email,
      addedAt: Date.now(),
    });
    msgEl.className = 'msg success';
    msgEl.textContent = `✓ ${email} ajouté comme modérateur.`;
    showEl('mod-msg');
    document.getElementById('mod-email-input').value = '';
    loadModerators();
  } catch (err) {
    msgEl.className = 'msg error';
    msgEl.textContent = 'Erreur : ' + err.message;
    showEl('mod-msg');
  }
});

async function removeModerator(email) {
  showConfirm(`Retirer ${email} des modérateurs ?`, async () => {
    await db.collection('moderators').doc(email).delete();
    loadModerators();
  });
}

// ═══════════════════════════════════════════════
// Confirm dialog
// ═══════════════════════════════════════════════
let confirmCallback = null;

function showConfirm(msg, cb) {
  document.getElementById('confirm-msg').textContent = msg;
  confirmCallback = cb;
  showEl('confirm-overlay');
}

document.getElementById('confirm-yes').addEventListener('click', () => {
  hideEl('confirm-overlay');
  if (confirmCallback) confirmCallback();
  confirmCallback = null;
});
document.getElementById('confirm-no').addEventListener('click', () => {
  hideEl('confirm-overlay');
  confirmCallback = null;
});

// ═══════════════════════════════════════════════
// Helpers
// ═══════════════════════════════════════════════
function showEl(id) { document.getElementById(id).classList.remove('hidden'); }
function hideEl(id) { document.getElementById(id).classList.add('hidden'); }
function showError(id, msg) {
  const el = document.getElementById(id);
  el.textContent = msg;
  el.classList.remove('hidden');
}
function formatDate(ts) {
  return new Date(ts).toLocaleDateString('fr-FR', { day: '2-digit', month: '2-digit', year: 'numeric' });
}
