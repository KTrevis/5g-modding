import johto from '../scripts/johto.json';
import species from '../scripts/species.txt?raw';

const side = document.querySelector<HTMLElement>('#side')!;
const toggle = document.querySelector<HTMLButtonElement>('.mobile')!;
const close = side.querySelector<HTMLButtonElement>('button')!;
const dialog = document.querySelector('dialog')!;
const input = dialog.querySelector('input')!;
const hits = document.querySelector<HTMLElement>('#hits')!;
const mobile = matchMedia('(max-width:760px)');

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
for (const [id, name] of Object.entries(johto)) names[Number(id) - 1] = name;
const locations: [string, string][] = JSON.parse(dialog.dataset.locations || '[]');
const docs: [string, string, string?][] = JSON.parse(dialog.dataset.docs || '[]');
const pin = side.querySelector('a[href="/"] svg')!;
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

function search() {
  input.value = '';
  input.placeholder = docs.length ? 'Find a Lua function, event or guide' : 'Find a Pokémon or location';
  const results = () => {
    const query = normalize(input.value);
    const list = document.createDocumentFragment();
    for (const [label, href, section] of docs) {
      if (section && !query) continue;
      if (!normalize(label).includes(query)) continue;
      const link = document.createElement('a');
      link.href = href;
      link.textContent = label;
      if (section) {
        const small = document.createElement('small');
        small.textContent = section;
        link.append(small);
      }
      list.append(link);
    }
    if (query && !docs.length)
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
    for (const [name, slug] of locations) {
      if (!normalize(name).includes(query)) continue;
      const link = document.createElement('a');
      link.href = '/locations/' + slug + '/';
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

const currentPage = side.querySelector<HTMLElement>('.api-children [aria-current]');
if (currentPage) {
  const parent = currentPage.parentElement!;
  parent.scrollTop = currentPage.offsetTop - parent.clientHeight / 2;
}

const index = document.querySelector<HTMLElement>('.api-index');
if (index) {
  const filter = index.querySelector('input')!;
  const entries = index.querySelectorAll('a');
  filter.oninput = () => {
    const query = normalize(filter.value);
    let count = 0;
    for (const link of entries) {
      link.hidden = !normalize(link.textContent ?? '').includes(query);
      if (!link.hidden) count++;
    }
    index.querySelector('p')!.hidden = count > 0;
  };
  // Resolve bookmarks from the former single-page reference.
  function followBookmark() {
    const target = document.getElementById(location.hash.slice(1));
    if (target instanceof HTMLAnchorElement && index?.contains(target)) location.replace(target.href);
  }
  followBookmark();
  window.addEventListener('hashchange', followBookmark);
}
