// 계정: 회원가입, 로그인, 저장을 서버에 맡기기, 마스터의 용사 명단 (서버 쪽은 web/server.sql)
// 게임은 window.account로 만난다 (scripts/porter.gd)
window.Account = (cfg) => {
  const KEY = 'jjys', NAME = /^[가-힣]{2,6}$/, PIN = /^[0-9]{4}$/, page = crypto.getRandomValues(new Uint32Array(4)).join('-');
  const WHY = {
    name: '아이디는 한글 2~6글자로 만들어 주세요.', pin: '비밀번호는 숫자 4자리입니다.', taken: '이미 있는 아이디입니다. 다른 이름을 골라 주세요.',
    wrong: '아이디나 비밀번호가 맞지 않습니다.', locked: '여러 번 틀려서 잠시 잠겼습니다. 10분 뒤에 다시 해 주세요.', slow: '지금은 가입이 너무 많습니다. 잠시 뒤에 다시 해 주세요.', net: '서버에 닿지 못했습니다. 인터넷 연결을 확인하고 다시 눌러 주세요.',
  };
  const el = (t, p = {}, ...c) => { const n = Object.assign(document.createElement(t), p); n.append(...c.filter(x => x != null)); return n; };
  const mem = { get: k => { try { return JSON.parse(localStorage.getItem(KEY + k)); } catch { return null; } }, set: (k, v) => { try { localStorage.setItem(KEY + k, JSON.stringify(v)); return true; } catch { return false; } }, del: k => { try { localStorage.removeItem(KEY + k); } catch {} } };
  const call = async (fn, body, keepalive = false) => {
    const stop = new AbortController(), t = setTimeout(() => stop.abort(), 15000);
    try {
      const r = await fetch(`${cfg.url}/rest/v1/rpc/jjys_${fn}`, { method: 'POST', keepalive, signal: stop.signal, headers: { apikey: cfg.key, 'Content-Type': 'application/json' }, body: JSON.stringify(body) });
      if (!r.ok) throw new Error('서버 ' + r.status);
      return await r.json();
    } catch (e) { console.warn('계정', fn, e.message); return { ok: false, why: 'net' }; } finally { clearTimeout(t); }
  };
  // 게임으로 가는 키와 터치를 막는다
  const quiet = n => { for (const t of ['keydown', 'keyup', 'keypress', 'paste', 'touchstart', 'touchmove', 'touchend', 'mousedown', 'mouseup', 'pointerdown', 'pointerup', 'wheel']) n.addEventListener(t, e => e.stopPropagation()); return n; };
  const num = n => Number(n || 0).toLocaleString('ko-KR');

  let me = null, token = null, box = null; // box: 이 기기에 둔 마지막 저장 {rev, by, code, sum, dirty}
  const keep = () => mem.set('_save_' + me.id, box);

  // ---------- 저장 ----------
  let timer = 0, busy = false, dead = false, wait = 3000, shown = '';
  const status = t => { if (t === shown) return; shown = t; document.getElementById('net')?.remove(); if (t) document.body.append(el('div', { id: 'net', textContent: t })); };
  const push = async (last = false) => {
    clearTimeout(timer); timer = 0;
    if (!box?.dirty || dead || (busy && !last)) return;
    busy = true;
    const sent = box, body = { p_token: token, p_rev: sent.rev, p_by: sent.by, p_code: sent.code, p_sum: sent.sum };
    const r = await call('save', body, last && sent.code.length < 50000); // 떠나는 화면은 64KB까지만 끝까지 보내 준다
    busy = false;
    if (r.ok) {
      wait = 3000; status('');
      box.rev = Math.max(box.rev, r.rev); if (box === sent) box.dirty = false;
      keep();
    } else if (r.why === 'newer') { dead = true; halt('다른 곳에서 이어서 하고 있어요', '같은 아이디로 다른 기기나 창에서 더 나중에 저장했습니다. 새로 고치면 가장 최근 기록으로 이어집니다.'); return; }
    else if (r.why === 'out') { dead = true; mem.del('_me'); halt('다시 로그인해 주세요', '로그인이 끝났습니다. 지금까지의 기록은 이 기기에 남아 있고, 다시 로그인하면 이어집니다.'); return; }
    else { status('저장을 서버에 보내지 못했어요. 다시 시도하고 있어요'); wait = Math.min(60000, wait * 2); }
    if (box.dirty && !timer) timer = setTimeout(push, wait);
  };
  const halt = (h, p) => document.body.append(quiet(el('div', { id: 'box' }, el('div', {}, el('h2', { textContent: h }), el('p', { textContent: p }), el('div', { className: 'row' }, el('button', { className: 'main', textContent: '새로 고치기', onclick: () => location.reload() }))))));
  addEventListener('visibilitychange', () => { if (document.hidden) push(true); });
  addEventListener('pagehide', () => push(true));
  addEventListener('online', () => push());

  // ---------- 들어가기 ----------
  const enter = (r, was) => { // 서버의 기록과 이 기기의 기록 가운데 이어야 할 것을 고른다
    me = { id: r.id, name: r.name, admin: !!r.admin }; token = was;
    mem.set('_me', { ...me, token });
    const old = mem.get('_save_' + me.id), mine = old?.dirty && (old.rev === r.rev || old.by === r.by); // 미처 못 보낸 마지막 기록
    box = mine ? { ...old, rev: r.rev, by: page } : { rev: r.rev, by: page, code: r.code, sum: {}, dirty: false };
    keep(); if (mine) timer = setTimeout(push, 1500);
  };
  const resume = async () => {
    const old = mem.get('_me'); if (!old?.token) return false;
    for (;;) {
      const r = await call('load', { p_token: old.token });
      if (r.ok) { enter(r, old.token); return true; }
      if (r.why === 'out') { mem.del('_me'); return false; }
      const save = mem.get('_save_' + old.id), pick = await offline(!!save);
      if (pick === 'play') { me = old; token = old.token; box = { ...save }; return true; } // 잇따라 저장하면 연결됐을 때 보낸다
      if (pick === 'login') return false;
    }
  };
  const offline = can => new Promise(done => {
    const go = v => { b.remove(); done(v); };
    const b = quiet(el('div', { id: 'box' }, el('div', {}, el('h2', { textContent: '서버에 닿지 못했어요' }), el('p', { textContent: can ? '이 기기에 남은 기록으로 먼저 할 수 있습니다. 연결되면 자동으로 저장됩니다.' : '인터넷 연결을 확인해 주세요.' }),
      el('div', { className: 'row' }, el('button', { textContent: '다시 연결', onclick: () => go('again') }), can ? el('button', { className: 'main', textContent: '이 기기 기록으로', onclick: () => go('play') }) : el('button', { textContent: '다른 아이디', onclick: () => go('login') })))));
    document.body.append(b);
  });
  const ask = () => new Promise(done => {
    let join = false, busy = false;
    const say = el('p', { id: 'say', role: 'status' });
    const name = el('input', { id: 'nm', placeholder: '한글 2~6글자', autocomplete: 'username', maxLength: 12, spellcheck: false, autocapitalize: 'off' });
    const pin = el('input', { id: 'pw', type: 'password', inputMode: 'numeric', placeholder: '숫자 4자리', autocomplete: 'current-password', maxLength: 4 });
    const pin2 = el('input', { id: 'pw2', type: 'password', inputMode: 'numeric', placeholder: '한 번 더', autocomplete: 'new-password', maxLength: 4 });
    const again = el('label', {}, el('span', { textContent: '비밀번호 확인' }), pin2), hint = el('p', { id: 'hint' });
    const ok = el('button', { className: 'main', type: 'submit' }), tabs = [['로그인', false], ['회원가입', true]].map(([t, v]) => el('button', { type: 'button', textContent: t, onclick: () => turn(v) }));
    const turn = v => { join = v; say.textContent = ''; tabs.forEach((b, i) => { b.className = i == +v ? 'on' : ''; b.setAttribute('aria-pressed', i == +v); }); again.hidden = !v; pin.autocomplete = v ? 'new-password' : 'current-password'; ok.textContent = v ? '용사 등록' : '모험 떠나기';
      hint.textContent = v ? '비밀번호는 잊으면 찾을 수 없습니다. 은행 비밀번호처럼 중요한 숫자는 쓰지 마세요.' : '장비와 진행 상황이 아이디에 저장되어 어느 기기에서나 이어집니다.'; };
    for (const p of [pin, pin2]) p.addEventListener('input', () => { p.value = p.value.replace(/[０-９]/g, c => String.fromCharCode(c.charCodeAt(0) - 65248)).replace(/\D/g, ''); });
    const form = el('form', { noValidate: true }, el('div', { className: 'tabs' }, ...tabs), el('label', {}, el('span', { textContent: '아이디' }), name), el('label', {}, el('span', { textContent: '비밀번호' }), pin), again, say, ok, hint);
    form.onsubmit = async e => {
      e.preventDefault(); if (busy) return;
      const n = name.value.normalize('NFC').trim(), bad = (t, f) => { say.textContent = t; f?.focus(); };
      if (!NAME.test(n)) return bad(WHY.name, name);
      if (!PIN.test(pin.value)) return bad(WHY.pin, pin);
      if (join && pin.value !== pin2.value) return bad('비밀번호 두 칸이 서로 다릅니다.', pin2);
      busy = ok.disabled = true; say.textContent = '확인하는 중…';
      const r = await call(join ? 'join' : 'login', { p_name: n, p_pin: pin.value });
      busy = ok.disabled = false;
      if (!r.ok) return bad(WHY[r.why] || WHY.net, r.why === 'wrong' || r.why === 'pin' ? pin : name);
      enter(r, r.token); document.activeElement?.blur(); w.remove(); done();
    };
    const w = quiet(el('div', { id: 'gate' }, form)); turn(!mem.get('_last')); document.getElementById('load').append(w); // 처음 온 사람에게는 회원가입부터
  });

  // ---------- 첫 화면의 이름표 ----------
  const chip = on => {
    document.getElementById('chip')?.remove(); if (!on || !me) return;
    document.body.append(quiet(el('div', { id: 'chip' }, el('b', { textContent: me.name }), me.admin ? el('button', { textContent: '용사 명단', onclick: list }) : null, el('button', { textContent: '로그아웃', onclick: leave }))));
  };
  const leave = async e => {
    e.target.disabled = true; e.target.textContent = '저장하는 중';
    if (box?.dirty) { while (busy) await new Promise(r => setTimeout(r, 100)); await push(); }
    if (dead) return;
    if (box?.dirty && !confirm('아직 서버에 보내지 못한 기록이 있습니다. 이 기기에는 남겨 둡니다. 그래도 로그아웃할까요?')) return chip(true);
    dead = true; await call('logout', { p_token: token }); mem.del('_me'); location.reload();
  };

  // ---------- 마스터: 용사 명단 ----------
  const RC = ['#bbafb2', '#76ca85', '#69aaf5', '#b080f7', '#f7a450', '#f370c8', '#f35e5a', '#38bbd4', '#b0b6ff', '#ddb038'];
  const ago = (t, now) => { if (!t) return '아직 없음'; const s = Math.max(0, (now - new Date(t)) / 1000); return s < 90 ? '방금' : s < 5400 ? Math.round(s / 60) + '분 전' : s < 129600 ? Math.round(s / 3600) + '시간 전' : Math.round(s / 86400) + '일 전'; };
  const day = t => new Date(t).toLocaleDateString('ko-KR', { year: 'numeric', month: 'long', day: 'numeric' });
  const arr = x => Array.isArray(x) ? x : [];
  const list = async () => {
    document.getElementById('roll')?.remove();
    const body = el('div', { className: 'body' }, el('p', { textContent: '불러오는 중…' })), close = el('button', { textContent: '닫기', onclick: () => { w.remove(); document.getElementById('canvas').focus(); } });
    const head = el('h2', { textContent: '용사 명단' }), w = quiet(el('div', { id: 'roll' }, el('header', {}, head, el('button', { textContent: '새로 고침', onclick: list }), close), body)); document.body.append(w);
    const r = await call('players', { p_token: token });
    if (!r.ok) { body.replaceChildren(el('p', { textContent: r.why === 'net' ? WHY.net : '마스터 계정으로 다시 로그인해 주세요.' })); return; }
    const now = new Date(r.now), all = r.list.map(x => ({ ...x, sum: x.sum && typeof x.sum === 'object' ? x.sum : {} })); head.textContent = `용사 명단 ${all.length}명`;
    const find = el('input', { placeholder: '아이디 찾기', spellcheck: false }), by = el('select', {}, ...[['seen', '최근 접속'], ['tier', '난이도'], ['power', '전투력'], ['lv', '레벨']].map(([v, t]) => el('option', { value: v, textContent: t })));
    const rows = el('div', { className: 'rows' }), side = el('div', { className: 'side' }, el('p', { textContent: '이름을 누르면 자세히 볼 수 있습니다.' }));
    const draw = () => {
      const l = all.filter(x => x.name.includes(find.value.trim())).sort((a, b) => by.value === 'seen' ? new Date(b.seen) - new Date(a.seen) : (+b.sum[by.value] || 0) - (+a.sum[by.value] || 0));
      rows.replaceChildren(...l.map(x => { const b = el('button', { onclick: () => { rows.querySelector('.on')?.classList.remove('on'); b.classList.add('on'); show(x); } }, el('b', { textContent: x.name }), el('span', { textContent: x.saved ? `레벨 ${num(x.sum.lv)} · 난이도 ${num(x.sum.tier)} · 전투력 ${num(x.sum.power)}` : '아직 시작 안 함' }), el('i', { textContent: ago(x.seen, now) })); return b; }));
      if (!l.length) rows.append(el('p', { textContent: '그런 용사가 없습니다.' }));
    };
    const show = x => {
      const s = x.sum, sec = (t, ...c) => el('section', {}, el('h3', { textContent: t }), ...c), dl = l => el('dl', {}, ...arr(l).flatMap(([k, v]) => [el('dt', { textContent: k }), el('dd', { textContent: typeof v === 'number' ? num(v) : String(v) })]));
      side.replaceChildren(el('button', { className: 'back', textContent: '← 명단으로', onclick: () => body.classList.remove('deep') }), el('h2', { textContent: x.name }),
        el('p', { textContent: `가입 ${day(x.made)} · 접속 ${ago(x.seen, now)} · 저장 ${ago(x.saved, now)}` }));
      if (x.saved) side.append(sec('지금', dl(s.now)), sec('입은 장비', el('ul', {}, ...arr(s.gear).map(g => { const c = el('b', { textContent: `${g.n}${g.plus ? ' +' + g.plus : ''}` }); c.style.color = RC[g.r] || RC[0]; return el('li', {}, el('span', { textContent: g.slot }), c, el('i', { textContent: g.rank })); }))), sec('능력치', dl(s.stats)), sec('모험 기록', dl(s.log)), sec('펫', el('p', { textContent: arr(s.pets).join(', ') || '아직 없음' })));
      else side.append(el('p', { textContent: '가입만 하고 아직 모험을 시작하지 않았습니다.' }));
      body.classList.add('deep'); side.scrollTop = 0;
    };
    find.oninput = by.onchange = draw; draw();
    body.replaceChildren(el('div', { className: 'left' }, el('div', { className: 'row' }, find, by), rows), side);
  };

  return {
    start: async () => { if (!await resume()) await ask(); mem.set('_last', 1); },
    // ---------- 게임이 부르는 것 ----------
    id: () => me.id, who: () => me.name || '', code: () => box.code || '',
    save: (code, sum) => { if (dead) return; box = { rev: box.rev, by: page, code, sum: JSON.parse(sum), dirty: true }; keep(); if (!timer) timer = setTimeout(push, wait); },
    title: on => chip(!!on),
    broken: () => { dead = true; halt('저장을 읽지 못했어요', '기록은 서버에 그대로 있습니다. 게임이 새로워졌을 수 있으니 새로 고쳐 주세요.'); },
  };
};
