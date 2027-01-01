type Player = { name: string; zone: number | null };
type Lobby = { id: number; uptime: number; players: Player[] };
type Place = { x: number; y: number; name: string; area?: string };

const byId = (id: string) => document.getElementById(id)!;
const root = byId('lobbies');
const places: Record<number, Place> = JSON.parse(root.dataset.locations!);
const rows = byId('lobby-rows');
const detail = byId('lobby-detail');
const pins = byId('lobby-pins');
const list = byId('lobby-players');
const message = byId('lobby-message');
const buttons = new Map<number, HTMLButtonElement>();
let selected: number | undefined;
let lastPlayers = '';
let lobbies: Lobby[] = [];
let received = 0;

function span(text: string) {
  const node = document.createElement('span');
  node.textContent = text;
  return node;
}

function showPlayers(players: Player[]) {
  const key = JSON.stringify(players);
  if (key === lastPlayers) return;
  lastPlayers = key;
  pins.replaceChildren();
  list.replaceChildren();
  const groups = new Map<string, HTMLElement>();
  for (const { name, zone } of players) {
    const place = zone === null ? undefined : places[zone];
    const row = document.createElement('li');
    const badge = span('–');
    badge.className = 'pin';
    const label = document.createElement('small');
    label.textContent = zone === null ? 'Waiting for position' : 'Outside the Kanto map';
    if (place) {
      const { x, y, area } = place;
      label.textContent = area ? place.name + ' · ' + area : place.name;
      const point = x + ',' + y;
      let pin = groups.get(point);
      if (!pin) {
        pin = span(String(groups.size + 1));
        pin.className = 'pin';
        pin.style.left = (100 * x) / 256 + '%';
        pin.style.top = (100 * y) / 168 + '%';
        groups.set(point, pin);
        pins.append(pin);
      }
      pin.title += (pin.title ? '\n' : '') + name + ' · ' + place.name;
      badge.textContent = pin.textContent;
      row.onpointerenter = () => pin.classList.add('active');
      row.onpointerleave = () => pin.classList.remove('active');
    }
    row.append(badge, span(name), label);
    list.append(row);
  }
}

function tick() {
  const elapsed = Math.floor((performance.now() - received) / 1000);
  for (const { id, uptime } of lobbies) {
    const seconds = uptime + elapsed;
    buttons.get(id)!.lastElementChild!.textContent = [
      Math.floor(seconds / 3600),
      Math.floor(seconds / 60) % 60,
      seconds % 60,
    ]
      .map((n) => String(n).padStart(2, '0'))
      .join(':');
  }
}

function render() {
  const ids = new Set(lobbies.map((l) => l.id));
  for (const [id, button] of buttons) {
    if (!ids.has(id)) {
      button.remove();
      buttons.delete(id);
    }
  }
  if (selected !== undefined && !ids.has(selected)) selected = undefined;
  detail.hidden = selected === undefined;
  if (detail.hidden) showPlayers([]);
  for (const { id, players } of lobbies) {
    let button = buttons.get(id);
    if (!button) {
      button = document.createElement('button');
      button.className = 'columns';
      button.setAttribute('aria-controls', detail.id);
      button.append(span('#' + String(id).padStart(3, '0')), span(''), span(''));
      button.onclick = () => {
        selected = selected === id ? undefined : id;
        render();
      };
      rows.append(button);
      buttons.set(id, button);
    }
    button.children[1].textContent = String(players.length);
    button.setAttribute('aria-expanded', String(selected === id));
    if (selected === id) {
      if (button.nextElementSibling !== detail) button.after(detail);
      showPlayers(players);
    }
  }
  tick();
}

async function refreshLobbies() {
  try {
    const response = await fetch('https://k5-dashboard.nikev.fr/stats/lobbies', {
      cache: 'no-store',
      credentials: 'omit',
      signal: AbortSignal.timeout(8000),
    });
    if (!response.ok) throw Error(String(response.status));
    lobbies = await response.json();
    received = performance.now();
    byId('lobby-count').textContent = lobbies.length + (lobbies.length === 1 ? ' lobby' : ' lobbies');
    message.hidden = lobbies.length > 0;
    message.textContent = 'No active lobbies';
  } catch {
    lobbies = [];
    byId('lobby-count').textContent = '';
    message.hidden = false;
    message.textContent = 'Lobbies unavailable · Retrying…';
  }
  render();
  setTimeout(refreshLobbies, 3000);
}
setInterval(tick, 1000);
refreshLobbies();
