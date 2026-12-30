/* ============================================================
   Traffic Department AI Chatbot Widget
   Drop this <script> at the bottom of:
     - views/header.jsp  (Admin / Manager / Officer)
     - views/user-dashboard.jsp  (Driver / Vehicle Owner)
   ============================================================ */

(function () {

  /* ── 1. Inject styles ── */
  var style = document.createElement('style');
  style.textContent = `
    #td-chat-fab {
      position: fixed; bottom: 28px; right: 28px; z-index: 9999;
      width: 60px; height: 60px; border-radius: 50%;
      background: linear-gradient(135deg, #2563eb, #7c3aed);
      border: none; cursor: pointer; box-shadow: 0 8px 24px rgba(37,99,235,.45);
      display: flex; align-items: center; justify-content: center;
      font-size: 26px; transition: transform .2s, box-shadow .2s;
    }
    #td-chat-fab:hover { transform: scale(1.1); box-shadow: 0 12px 32px rgba(37,99,235,.55); }
    #td-chat-fab .fab-badge {
      position: absolute; top: -4px; right: -4px;
      background: #ef4444; color: white; border-radius: 999px;
      font-size: 10px; font-weight: 700; padding: 2px 6px;
      font-family: sans-serif;
    }

    #td-chat-box {
      position: fixed; bottom: 100px; right: 28px; z-index: 9999;
      width: 380px; max-width: calc(100vw - 40px);
      background: white; border-radius: 20px;
      box-shadow: 0 20px 60px rgba(15,23,42,.18);
      display: none; flex-direction: column;
      overflow: hidden; font-family: 'Poppins', sans-serif;
      border: 1px solid #e2e8f0;
      animation: tdSlideUp .25s ease;
    }
    @keyframes tdSlideUp {
      from { opacity: 0; transform: translateY(20px); }
      to   { opacity: 1; transform: translateY(0); }
    }
    #td-chat-box.open { display: flex; }

    .td-chat-header {
      background: linear-gradient(135deg, #1e3a8a, #4f46e5);
      padding: 16px 18px; display: flex; align-items: center; gap: 12px;
    }
    .td-chat-header-icon {
      width: 40px; height: 40px; border-radius: 12px;
      background: rgba(255,255,255,.15);
      display: flex; align-items: center; justify-content: center; font-size: 20px;
      flex-shrink: 0;
    }
    .td-chat-header-text { flex: 1; }
    .td-chat-header-text h3 { color: white; font-size: 14px; font-weight: 700; margin: 0; }
    .td-chat-header-text p  { color: #bfdbfe; font-size: 11px; margin: 2px 0 0; }
    .td-chat-close {
      background: none; border: none; color: rgba(255,255,255,.7);
      font-size: 20px; cursor: pointer; padding: 4px; line-height: 1;
    }
    .td-chat-close:hover { color: white; }

    .td-chat-role-bar {
      background: #eff6ff; border-bottom: 1px solid #dbeafe;
      padding: 8px 16px; font-size: 11px; font-weight: 700;
      color: #2563eb; text-transform: uppercase; letter-spacing: .06em;
      display: flex; align-items: center; gap: 6px;
    }

    .td-chat-messages {
      flex: 1; overflow-y: auto; padding: 16px;
      max-height: 340px; min-height: 200px;
      display: flex; flex-direction: column; gap: 10px;
    }

    .td-msg {
      display: flex; gap: 8px; align-items: flex-start;
    }
    .td-msg.user { flex-direction: row-reverse; }

    .td-msg-avatar {
      width: 30px; height: 30px; border-radius: 10px;
      background: linear-gradient(135deg, #2563eb, #7c3aed);
      display: flex; align-items: center; justify-content: center;
      font-size: 14px; flex-shrink: 0;
    }
    .td-msg.user .td-msg-avatar {
      background: linear-gradient(135deg, #0891b2, #06b6d4);
    }

    .td-msg-bubble {
      background: #f8fafc; border: 1px solid #e2e8f0;
      border-radius: 14px 14px 14px 4px;
      padding: 10px 14px; font-size: 13px; line-height: 1.6;
      color: #0f172a; max-width: 82%;
    }
    .td-msg.user .td-msg-bubble {
      background: linear-gradient(135deg, #2563eb, #4f46e5);
      color: white; border-color: transparent;
      border-radius: 14px 14px 4px 14px;
    }
    .td-msg-bubble.typing { color: #94a3b8; font-style: italic; }

    .td-chat-suggestions {
      padding: 0 16px 10px; display: flex; flex-wrap: wrap; gap: 6px;
    }
    .td-suggestion {
      background: #eff6ff; border: 1px solid #bfdbfe;
      color: #1d4ed8; border-radius: 999px;
      font-size: 11px; font-weight: 600; padding: 5px 12px;
      cursor: pointer; transition: background .15s;
      font-family: 'Poppins', sans-serif;
    }
    .td-suggestion:hover { background: #dbeafe; }

    .td-chat-input-row {
      border-top: 1px solid #e2e8f0; padding: 12px 14px;
      display: flex; gap: 8px; align-items: flex-end;
    }
    #td-chat-input {
      flex: 1; border: 1px solid #e2e8f0; border-radius: 12px;
      padding: 10px 14px; font-size: 13px; font-family: 'Poppins', sans-serif;
      resize: none; outline: none; max-height: 100px;
      line-height: 1.5; color: #0f172a;
    }
    #td-chat-input:focus { border-color: #2563eb; }
    #td-chat-send {
      width: 40px; height: 40px; border-radius: 12px;
      background: linear-gradient(135deg, #2563eb, #7c3aed);
      border: none; color: white; cursor: pointer; font-size: 16px;
      display: flex; align-items: center; justify-content: center;
      flex-shrink: 0; transition: opacity .2s;
    }
    #td-chat-send:disabled { opacity: .45; cursor: default; }
  `;
  document.head.appendChild(style);

  /* ── 2. Read session context from meta tags injected by JSP ── */
  function getMeta(name) {
    var el = document.querySelector('meta[name="td-' + name + '"]');
    return el ? el.getAttribute('content') || '' : '';
  }

  var userRole = getMeta('role');     // ADMIN | MANAGER | OFFICER | DRIVER | VEHICLE_OWNER
  var userName = getMeta('user');
  var driverId = getMeta('driver-id');

  /* ── 3. Role-specific config ── */
  var roleConfig = {
    ADMIN: {
      label: '🛡️ Admin',
      greeting: 'Hello ' + userName + '! I can help you manage users, review system reports, analyse fine collection trends, and answer any operational questions.',
      suggestions: [
        'Summarise today\'s fine collection',
        'Which violation type is most common?',
        'How do I add a new officer account?',
        'Show enforcement order statistics'
      ],
      systemPrompt: 'You are an AI assistant embedded in the Traffic Department Management System. The logged-in user is an ADMIN named "' + userName + '". You help with: user account management (roles: ADMIN, MANAGER, OFFICER, DRIVER), system reports, fine collection statistics, violation trends, enforcement orders, and system navigation. The app has modules: Drivers, Vehicles, Violations, Fines, Reports, Users. Fines have a 50% discount if paid within 32 days; after that, an Enforcement Order can be issued. Be concise, professional, and refer to South African traffic law context (RTMC, NaTIS, AARTO). Never make up specific database values — guide the user to the relevant module instead.'
    },
    MANAGER: {
      label: '📊 Manager',
      greeting: 'Hi ' + userName + '! I can help you with reports, performance metrics, fine collection analysis, and officer activity overviews.',
      suggestions: [
        'How do I generate a violation report?',
        'What is the fine payment rate?',
        'Explain the 50% discount policy',
        'How do I export a driver summary?'
      ],
      systemPrompt: 'You are an AI assistant in the Traffic Department Management System. The logged-in user is a MANAGER named "' + userName + '". You help with: reading reports and dashboards, understanding fine collection metrics, violation trends, officer performance, discount/enforcement policies. The app has modules: Drivers, Vehicles, Violations, Fines, Reports. Fines have a 50% early-payment discount within 32 days; after that, an Enforcement Order is triggered. Be analytical, concise, and helpful. Refer to South African RTMC/AARTO context where relevant.'
    },
    OFFICER: {
      label: '👮 Officer',
      greeting: 'Hi ' + userName + '! I can help you record violations, look up drivers, manage fines, and understand traffic regulations.',
      suggestions: [
        'How do I record a new violation?',
        'How do I add a fine to a driver?',
        'What details are needed for a violation?',
        'How do I search for a driver?'
      ],
      systemPrompt: 'You are an AI assistant in the Traffic Department Management System. The logged-in user is a TRAFFIC OFFICER named "' + userName + '". You help with: recording violations (type, date, driver ID, officer name), issuing fines, searching drivers and vehicles, understanding violation categories, and navigating the system. Fine policy: 50% discount if paid within 32 days of issue; after 32 days the full amount is due and an Enforcement Order may follow. Be practical and step-by-step in your guidance. Refer to South African road traffic rules where relevant.'
    },
    DRIVER: {
      label: '🪪 Driver',
      greeting: 'Hello ' + userName + '! I can help you understand your fines, violations, payment options, and how to appeal. Your Driver ID is ' + (driverId || 'on file') + '.',
      suggestions: [
        'How do I pay my fine?',
        'How do I appeal a fine?',
        'What is the 50% discount?',
        'How do I check my licence status?'
      ],
      systemPrompt: 'You are a friendly AI assistant in the Traffic Department Driver Self-Service Portal. The logged-in driver is named "' + userName + '" (Driver ID: ' + driverId + '). You help with: understanding fines and their statuses (PAID, UNPAID, PENDING, ENFORCEMENT), the 50% early-payment discount (available within 32 days of fine issue), how to pay fines online, how to submit an appeal (appealFine.jsp), understanding Enforcement Orders, licence status (Valid/Expired/Suspended), and contacting RTMC support (0861 400 800 / onlinesupport@rtmc.co.za). Be warm, clear, and empathetic. Do not make up specific fine amounts or dates — refer the driver to their dashboard.'
    },
    VEHICLE_OWNER: {
      label: '🚗 Vehicle Owner',
      greeting: 'Hello ' + userName + '! I can help you understand fines linked to your vehicles, payment options, and how to appeal.',
      suggestions: [
        'How do I pay my fine?',
        'How do I appeal a fine?',
        'What is the 50% early payment discount?',
        'Who do I contact for support?'
      ],
      systemPrompt: 'You are a friendly AI assistant in the Traffic Department Driver Self-Service Portal. The logged-in user is a VEHICLE OWNER named "' + userName + '" (Driver ID: ' + driverId + '). You help with: understanding fines linked to registered vehicles, the 50% early-payment discount (within 32 days), how to pay fines online, submitting appeals, Enforcement Orders, and RTMC support contacts (0861 400 800). Be warm, clear, and non-technical. Do not invent specific data — guide the user to their dashboard.'
    }
  };

  var config = roleConfig[userRole] || roleConfig['DRIVER'];

  /* ── 4. Build HTML ── */
  var fab = document.createElement('button');
  fab.id = 'td-chat-fab';
  fab.innerHTML = '🤖<span class="fab-badge">AI</span>';
  fab.title = 'AI Assistant';
  document.body.appendChild(fab);

  var box = document.createElement('div');
  box.id = 'td-chat-box';
  box.innerHTML = `
    <div class="td-chat-header">
      <div class="td-chat-header-icon">🤖</div>
      <div class="td-chat-header-text">
        <h3>Traffic Dept AI Assistant</h3>
        <p>Powered by Traffic Department · Always available</p>
      </div>
      <button class="td-chat-close" id="td-chat-close-btn">✕</button>
    </div>
    <div class="td-chat-role-bar">` + config.label + ` · Session</div>
    <div class="td-chat-messages" id="td-chat-msgs"></div>
    <div class="td-chat-suggestions" id="td-chat-sugg"></div>
    <div class="td-chat-input-row">
      <textarea id="td-chat-input" rows="1" placeholder="Ask anything…"></textarea>
      <button id="td-chat-send">➤</button>
    </div>
  `;
  document.body.appendChild(box);

  /* ── 5. Populate suggestions ── */
  var suggContainer = document.getElementById('td-chat-sugg');
  config.suggestions.forEach(function (s) {
    var btn = document.createElement('button');
    btn.className = 'td-suggestion';
    btn.textContent = s;
    btn.onclick = function () { sendMessage(s); };
    suggContainer.appendChild(btn);
  });

  /* ── 6. Conversation history ── */
  var history = [];

  function addMessage(role, text, isTyping) {
    var msgs = document.getElementById('td-chat-msgs');
    var div = document.createElement('div');
    div.className = 'td-msg ' + (role === 'user' ? 'user' : 'assistant');
    var avatar = role === 'user' ? '👤' : '🤖';
    div.innerHTML = `
      <div class="td-msg-avatar">${avatar}</div>
      <div class="td-msg-bubble${isTyping ? ' typing' : ''}">${text.replace(/\n/g, '<br>')}</div>
    `;
    msgs.appendChild(div);
    msgs.scrollTop = msgs.scrollHeight;
    return div;
  }

  /* ── 7. Show greeting on open ── */
  var greeted = false;
  function showGreeting() {
    if (greeted) return;
    greeted = true;
    addMessage('assistant', config.greeting);
  }

  /* ── 8. Toggle open/close ── */
  fab.onclick = function () {
    box.classList.toggle('open');
    if (box.classList.contains('open')) showGreeting();
  };
  document.getElementById('td-chat-close-btn').onclick = function () {
    box.classList.remove('open');
  };

  /* ── 9. Send message ── */
  var sending = false;

  function sendMessage(text) {
    text = (text || document.getElementById('td-chat-input').value).trim();
    if (!text || sending) return;

    document.getElementById('td-chat-input').value = '';
    document.getElementById('td-chat-sugg').style.display = 'none';
    addMessage('user', text);

    history.push({ role: 'user', content: text });

    var typingDiv = addMessage('assistant', '● ● ●', true);
    sending = true;
    document.getElementById('td-chat-send').disabled = true;

    var proxyUrl = (window.TD_CTX || '') + '/ai/chat';

    fetch(proxyUrl, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        max_tokens: 512,
        system: config.systemPrompt,
        messages: history
      })
    })
    .then(function (r) {
      /* ── FIX: handle non-JSON error responses from the server ── */
      if (r.status === 401) {
        throw new Error('Session expired. Please refresh the page and log in again.');
      }
      if (r.status === 403) {
        throw new Error('Access denied. You do not have permission to use the AI assistant.');
      }
      if (r.status === 503) {
        throw new Error('AI service is currently unavailable. Please try again later.');
      }
      if (!r.ok) {
        throw new Error('Server error (' + r.status + '). Please try again.');
      }
      return r.json();
    })
    .then(function (data) {
      var reply = (data.content && data.content[0] && data.content[0].text)
        ? data.content[0].text
        : 'Sorry, I could not get a response. Please try again.';
      typingDiv.querySelector('.td-msg-bubble').textContent = reply;
      typingDiv.querySelector('.td-msg-bubble').classList.remove('typing');
      document.getElementById('td-chat-msgs').scrollTop = 9999;
      history.push({ role: 'assistant', content: reply });
    })
    .catch(function (err) {
      /* ── FIX: show the actual error message instead of generic "Network error" ── */
      var msg = (err && err.message) ? err.message : 'Network error. Please check your connection and try again.';
      typingDiv.querySelector('.td-msg-bubble').textContent = '⚠️ ' + msg;
      typingDiv.querySelector('.td-msg-bubble').classList.remove('typing');
    })
    .finally(function () {
      sending = false;
      document.getElementById('td-chat-send').disabled = false;
    });
  }

  document.getElementById('td-chat-send').onclick = function () { sendMessage(); };
  document.getElementById('td-chat-input').addEventListener('keydown', function (e) {
    if (e.key === 'Enter' && !e.shiftKey) { e.preventDefault(); sendMessage(); }
  });

})();