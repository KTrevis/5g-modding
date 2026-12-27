import species from '../scripts/species.txt?raw';

const side = document.querySelector<HTMLElement>('#side')!;
const all = document.querySelector<HTMLDetailsElement>('#all')!;
const toggle = document.querySelector<HTMLButtonElement>('.mobile')!;
const close = side.querySelector<HTMLButtonElement>('button')!;
const dialog = document.querySelector('dialog')!;
const input = dialog.querySelector('input')!;
const hits = document.querySelector<HTMLElement>('#hits')!;
const mobile = matchMedia('(max-width:760px)');
const active = side.querySelector<HTMLAnchorElement>('a.active:not(.sideLink)');
const groups = side.querySelectorAll('details');

try {
  const saved = JSON.parse(sessionStorage.getItem('guide-groups') || '[]');
  for (const group of groups) {
    const key = group.querySelector('summary')!.textContent;
    if (saved.includes(key)) group.open = true;
    group.addEventListener('toggle', () => {
      sessionStorage.setItem(
        'guide-groups',
        JSON.stringify(
          Array.from(groups)
            .filter((d) => d.open)
            .map((d) => d.querySelector('summary')!.textContent),
        ),
      );
    });
  }
} catch {
  /* Navigation still works without storage. */
}
if (active) {
  for (const group of groups) if (group.contains(active)) group.open = true;
  if (active.offsetTop > side.clientHeight - 70) side.scrollTop = active.offsetTop - 180;
}

function menu(open: boolean) {
  document.body.classList.toggle('open', open);
  toggle.setAttribute('aria-expanded', String(open));
  for (const el of document.querySelectorAll<HTMLElement>('header, main, .quick')) el.inert = open;
  if (open) close.focus();
  else if (mobile.matches) toggle.focus();
}
toggle.onclick = () => menu(true);
close.onclick = () => menu(false);
document.querySelector<HTMLElement>('.drawer')!.onclick = () => menu(false);
mobile.onchange = () => menu(false);

const names = species.trim().split(/\r?\n/);
const locations = Array.from(all.querySelectorAll<HTMLAnchorElement>('a[data-location]'));
const pin = all.querySelector('summary svg')!;
const normalize = (s: string) =>
  s
    .toLowerCase()
    .normalize('NFD')
    .replace(/[^a-z0-9♂♀]/g, '');
let selected: HTMLAnchorElement | null = null;
function selectResult(link: HTMLAnchorElement | null) {
  selected?.setAttribute('aria-selected', 'false');
  selected = link;
  if (link) {
    link.setAttribute('aria-selected', 'true');
    input.setAttribute('aria-activedescendant', link.id);
  } else {
    input.removeAttribute('aria-activedescendant');
  }
}

function search(places = false) {
  input.value = '';
  input.placeholder = places ? 'Find a location' : 'Find a Pokémon or location';
  const results = () => {
    const query = normalize(input.value);
    const list = document.createDocumentFragment();
    if (!places && query)
      names.forEach((name, i) => {
        const id = i + 1,
          num = String(id).padStart(3, '0');
        if (!normalize(name).includes(query) && !num.startsWith(query) && String(id) !== query) return;
        const link = document.createElement('a');
        link.href = '/pokedex/' + id + '/';
        const img = new Image();
        img.src = '/sprites/' + id + '.png';
        img.alt = '';
        const number = document.createElement('small');
        number.textContent = '#' + num;
        link.append(img, name, number);
        list.append(link);
      });
    for (const location of locations) {
      const name = location.dataset.location!;
      if (!normalize(name).includes(query)) continue;
      const link = document.createElement('a');
      link.href = location.href;
      link.append(pin.cloneNode(true), name);
      list.append(link);
    }
    const options = list.querySelectorAll('a');
    options.forEach((link, index) => {
      link.id = 'hit-' + index;
      link.tabIndex = -1;
      link.setAttribute('role', 'option');
      link.setAttribute('aria-selected', 'false');
    });
    if (!options.length) {
      const empty = document.createElement('p');
      empty.textContent = 'No results';
      list.append(empty);
    }
    hits.replaceChildren(list);
    hits.scrollTop = 0;
    selectResult(options.item(0));
  };
  input.oninput = results;
  results();
  dialog.showModal();
  input.focus();
}
document.querySelector<HTMLButtonElement>('.find')!.onclick = () => search();
dialog.querySelector('button')!.onclick = () => dialog.close();
dialog.onclick = (e) => {
  if (e.target === dialog) dialog.close();
};
hits.onmousemove = (e) => {
  const link = (e.target as Element).closest('a');
  if (link && link !== selected) selectResult(link);
};
input.onkeydown = (e) => {
  if (e.isComposing) return;
  if (e.key === 'Escape') {
    e.preventDefault();
    dialog.close();
    return;
  }
  if (!selected) return;
  if (e.key === 'Enter') {
    e.preventDefault();
    selected.click();
  } else if (e.key === 'ArrowDown' || e.key === 'ArrowUp') {
    e.preventDefault();
    const next = e.key === 'ArrowDown'
      ? selected.nextElementSibling ?? hits.firstElementChild
      : selected.previousElementSibling ?? hits.lastElementChild;
    selectResult(next as HTMLAnchorElement);
    next?.scrollIntoView({ block: 'nearest' });
  }
};
document.addEventListener('keydown', (e) => {
  if (e.key === 'Escape' && document.body.classList.contains('open')) menu(false);
  if (
    e.key === '/' &&
    !dialog.open &&
    !document.body.classList.contains('open') &&
    !(e.target instanceof HTMLInputElement)
  ) {
    e.preventDefault();
    search();
  }
});
for (const link of document.querySelectorAll<HTMLAnchorElement>(
  '.sideLink[href="/"], .crumb a[href="/"]',
)) {
  link.onclick = (e) => {
    if (e.metaKey || e.ctrlKey || e.shiftKey) return;
    e.preventDefault();
    if (!mobile.matches) return search(true);
    menu(true);
    all.open = true;
    side.scrollTop = all.offsetTop - 48;
  };
}
