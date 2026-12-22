const $ = selector => document.querySelector(selector)
const main = $('main'), world = $('#world'), nav = $('nav')
const narrow = matchMedia('(max-width:850px)')
const tiles = new Map()
const pointers = new Map()
let id, map, width, height, scale, fitScale, left, panY

function sidebar(show) {
  nav.hidden = !show
  $('#menu').setAttribute('aria-expanded', show)
}
sidebar(!narrow.matches)
narrow.onchange = () => sidebar(!narrow.matches)
$('#menu').onclick = () => sidebar(nav.hidden)

function fit() {
  fitScale = Math.min(8, (main.clientWidth - 24) / width, (main.clientHeight - (rooms ? 140 : 100)) / height)
  scale = Math.max(0.001, fitScale)
  left = (main.clientWidth - width * scale) / 2
  panY = (main.clientHeight - (rooms ? 10 : 60) - height * scale) / 2
  draw()
}

function draw() {
  left = Math.max(40 - width * scale, Math.min(main.clientWidth - 40, left))
  panY = Math.max(40 - height * scale, Math.min(main.clientHeight - 40, panY))
  world.style.transform = `translate(${left}px,${panY}px) scale(${scale})`
  world.style.imageRendering = scale > 1 ? 'pixelated' : 'auto'
  $('output').value = Math.round(scale * 100) + '%'
  drawMarkers()
  const size = map.side * scale
  const rowHeight = (map.tileHeight ?? map.side) * scale
  const visible = new Set()
  // Keep the overview behind the full-resolution tiles during navigation.
  if (room || size * devicePixelRatio > 1920 / Math.max(map.cols, map.rows)) {
    for (const pos of map.positions) {
      const x = pos % map.cols, y = Math.floor(pos / map.cols)
      if (left + x * size > main.clientWidth || left + (x+1) * size < 0 ||
          panY + y * rowHeight > main.clientHeight || panY + (y+1) * rowHeight < 0) continue
      visible.add(pos)
      if (tiles.has(pos)) continue
      const img = new Image()
      img.alt = ''
      img.style.left = x * map.side + 'px'
      img.style.top = y * (map.tileHeight ?? map.side) + 'px'
      img.onerror = () => { if (img.isConnected) $('#error').hidden = false }
      img.src = `atlas/${directory}/${x}-${y}.webp`
      tiles.set(pos, img)
      $('#details').append(img)
    }
  }
  for (const [pos, img] of tiles) {
    if (visible.has(pos)) continue
    img.remove()
    tiles.delete(pos)
  }
}

const building = $('#building'), floor = $('#floor')
let rooms, room, directory, outsideView

function enter(key, level) {
  if (!room && key) outsideView = {scale, left, panY, fitScale}
  room = rooms?.[key]
  building.value = key
  $('#outside').hidden = !room
  $('#places label').hidden = Boolean(room)
  $('#preview').hidden = Boolean(room)
  floor.replaceChildren()
  if (room) {
    for (const [value, plan] of Object.entries(room.levels)) {
      floor.add(new Option(plan.label, value))
    }
    floor.value = level || floor.options[0].value
  }
  floor.hidden = floor.length < 2
  map = room ? room.levels[floor.value] : window.atlas[id]
  directory = room ? id + '/interiors/' + key + '/' + floor.value : id
  width = map.width ?? map.cols * map.side
  height = map.height ?? map.rows * map.side
  world.style.width = width + 'px'
  world.style.height = height + 'px'
  world.style.background = room ? 'transparent' : regions[id][2] || 'transparent'
  world.style.backgroundSize = map.side / 2 + 'px'
  $('#details').replaceChildren()
  tiles.clear()
  if (!room && outsideView) {
    ;({scale, left, panY, fitScale} = outsideView)
    outsideView = null
    draw()
  } else fit()
}

function drawMarkers() {
  const markers = $('#markers')
  markers.replaceChildren()
  if (!rooms || room || !$('#pins').checked) return
  const groups = []
  for (const [key, place] of Object.entries(rooms)) {
    const x = left + place.x * map.side * scale
    const y = panY + place.y * map.side * scale
    if (x < 0 || y < 0 || x > main.clientWidth || y > main.clientHeight) continue
    const near = groups.find(g => Math.hypot(g.x-x, g.y-y) < 27)
    if (near) near.keys.push(key)
    else groups.push({keys:[key], x, y})
  }
  for (const {keys, x, y} of groups) {
    const pin = document.createElement('button')
    const single = keys.length === 1
    pin.style.left = x + 'px'
    pin.style.top = y + 'px'
    pin.textContent = single ? '↗' : keys.length
    pin.setAttribute('aria-label', single ? rooms[keys[0]].label : keys.length + ' entrances')
    pin.onclick = () => {
      if (single) return enter(keys[0])
      const first = rooms[keys[0]]
      if (scale >= 8 || keys.every(k => rooms[k].x === first.x && rooms[k].y === first.y)) {
        const choices = $('#choices div')
        choices.replaceChildren()
        for (const key of keys) {
          const option = document.createElement('button')
          option.textContent = rooms[key].label
          option.onclick = () => {
            $('#choices').close()
            enter(key)
          }
          choices.append(option)
        }
        $('#choices').showModal()
        return
      }
      left += main.clientWidth / 2 - x
      panY += main.clientHeight / 2 - y
      zoom(3)
    }
    markers.append(pin)
  }
}

building.onchange = () => enter(building.value)
floor.onchange = () => enter(building.value, floor.value)
$('#outside').onclick = () => enter('')
$('#pins').onchange = drawMarkers
window.addEventListener('keydown', e => {
  if (e.key === 'Escape' && room) enter('')
})

function select() {
  $('#choices').close()
  id = location.hash.slice(1)
  if (!Object.hasOwn(regions, id)) id = 'gen5-unova'
  map = window.atlas?.[id]
  $('#error').hidden = Boolean(map)
  if (!map) return
  const [name, game] = regions[id]
  $('#current').textContent = name + ' · ' + game
  nav.querySelector('[aria-current]')?.removeAttribute('aria-current')
  const active = document.getElementById(id)
  active.setAttribute('aria-current', 'page')
  active.scrollIntoView({block:'nearest'})
  rooms = window.interiors?.[id]
  outsideView = null
  $('#places').hidden = !rooms
  building.replaceChildren()
  if (rooms) {
    building.add(new Option('Interiors (' + Object.keys(rooms).length + ')', ''))
    for (const [key, place] of Object.entries(rooms).sort((a,b) => a[1].label.localeCompare(b[1].label))) {
      building.add(new Option(place.label, key))
    }
  }
  $('#preview').src = `atlas/${id}/preview.webp`
  enter('')
}

let generation
for (const [key, [name, game]] of Object.entries(regions)) {
  if (generation !== key[3]) {
    generation = key[3]
    const heading = document.createElement('h2')
    heading.textContent = 'Generation ' + generation
    nav.append(heading)
  }
  const button = document.createElement('button')
  button.id = key
  button.innerHTML = `<img alt="" src="atlas/${key}/preview.webp"><div>${name}<span>${game}</span></div>`
  button.onclick = () => {
    if (narrow.matches) sidebar(false)
    if (key === id) room ? enter('') : fit()
    else location.hash = key
    main.focus()
  }
  nav.append(button)
}
$('#preview').onerror = () => { $('#error').hidden = false }
window.onhashchange = select
select()
new ResizeObserver(() => { if (map) { outsideView = null; fit() } }).observe(main)

function zoom(factor, x = main.clientWidth / 2, y = main.clientHeight / 2) {
  const next = Math.min(8, Math.max(fitScale, scale * factor))
  left = x - (x - left) * next / scale
  panY = y - (y - panY) * next / scale
  scale = next
  draw()
}
$('#fit').onclick = fit
$('#minus').onclick = () => zoom(1 / 1.2)
$('#plus').onclick = () => zoom(1.2)
main.onwheel = e => {
  if (e.target.closest('dialog, select')) return
  e.preventDefault()
  zoom(1.1 ** -Math.sign(e.deltaY), e.clientX - main.offsetLeft, e.clientY - main.offsetTop)
}
main.onpointerdown = e => {
  if (e.target.closest('#controls, #places, #markers button, dialog') || e.button !== 0) return
  main.setPointerCapture(e.pointerId)
  pointers.set(e.pointerId, e)
}
main.onlostpointercapture = e => pointers.delete(e.pointerId)
main.onpointermove = e => {
  const prev = pointers.get(e.pointerId)
  if (!prev) return
  pointers.set(e.pointerId, e)
  const other = [...pointers.values()].find(p => p.pointerId !== e.pointerId)
  const divisor = other ? 2 : 1
  left += (e.clientX - prev.clientX) / divisor
  panY += (e.clientY - prev.clientY) / divisor
  if (!other) return draw()
  const distance = p => Math.hypot(p.clientX - other.clientX, p.clientY - other.clientY)
  zoom(distance(e) / Math.max(1, distance(prev)),
    (e.clientX + other.clientX) / 2 - main.offsetLeft,
    (e.clientY + other.clientY) / 2 - main.offsetTop)
}
