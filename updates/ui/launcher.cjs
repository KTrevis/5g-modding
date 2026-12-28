// Build-time only. Inputs are local gameplay screenshots and Barlow TTFs.
const fs = require('node:fs')
const { Resvg } = require('@resvg/resvg-js')
const [black, gold, landscape, fonts, out] = process.argv.slice(2)
fs.mkdirSync(out, { recursive: true })
const font = { fontFiles: [500, 600, 700, 800, 900].map(w => fonts + '/barlow' + w + '.ttf'), loadSystemFonts: false }
function render(name, content, width = 1080, height = 640) {
  const svg = '<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="'+width+'" height="'+height+'">'+content+'</svg>'
  fs.writeFileSync(out + '/' + name + '.png', new Resvg(svg, { font }).render().asPng())
}
function label(x,y,size,weight,value,color='white',spacing=0,anchor='middle') {
  return `<text x="${x}" y="${y}" text-anchor="${anchor}" font-family="Barlow" font-size="${size}" font-weight="${weight}" letter-spacing="${spacing}" fill="${color}">${value}</text>`
}
function photo(path,x,y,w,h) {
  // The repository ships a neutral theme for builds without private captures.
  if (path === '-') {
    const id = 'sky' + x + '_' + w
    const [top, bottom] = x ? ['#d58a45','#522f4d'] : ['#22548a','#091630']
    const ridges = [0,1,2].map(i => {
      const points = Array.from({length: 29}, (_, j) =>
        (x + j*w/28) + ',' + (y + h*(.47+.12*i+.075*Math.cos(j*.55+i)+.03*Math.sin(j*1.6))))
      return `<polygon points="${x},${y+h} ${points.join(' ')} ${x+w},${y+h}" fill="#071325" opacity=".35"/>`
    }).join('')
    return `<linearGradient id="${id}" x2="0" y2="1"><stop stop-color="${top}"/><stop offset="1" stop-color="${bottom}"/></linearGradient><rect x="${x}" y="${y}" width="${w}" height="${h}" fill="url(#${id})"/><circle cx="${x+w*.53}" cy="${y+h*.43}" r="${h*.17}" fill="#fff" opacity=".22"/>${ridges}`
  }
  return `<image x="${x}" y="${y}" width="${w}" height="${h}" preserveAspectRatio="xMidYMid slice" xlink:href="data:image/png;base64,${fs.readFileSync(path).toString('base64')}"/>`
}
function shade(start,end) {
  return `<linearGradient id="shade" x2="0" y2="1"><stop stop-color="#081226" stop-opacity=".58"/><stop offset=".22" stop-color="#000" stop-opacity="0"/><stop offset="${start}" stop-color="#07111d" stop-opacity="0"/><stop offset="${end}" stop-color="#081222" stop-opacity="1"/><stop offset="1" stop-color="#060c18"/></linearGradient><rect width="1080" height="640" fill="url(#shade)"/>`
}
const blue='#80e1ff', yellow='#ffcf61'
render('setup', `<rect width="1080" height="640" fill="#060c18"/>
  ${photo(black,0,0,610,458)}
  <clipPath id="right"><path d="M602 0H1080V640H478Z"/></clipPath>
  <g clip-path="url(#right)">${photo(gold,484,-36,700,525)}</g>
  ${shade(.37,.55)}
  <path d="M602 0L478 640" stroke="white" stroke-width="3" opacity=".8"/>
  <g transform="translate(540 320) rotate(11)"><circle r="26" fill="#091321" stroke="white" stroke-width="3"/><path d="M-19 -3A19 19 0 0 1 19 -3M-19 3A19 19 0 0 0 19 3" fill="white"/><circle r="10" fill="white" stroke="#091321" stroke-width="5"/></g>
  ${label(254,404,40,800,'Pokémon Black')}${label(810,404,40,800,'Pokémon HeartGold')}
  ${label(254,439,20,600,'USA/Europe - IRBO',blue)}
  ${label(810,439,20,600,'Japan - IPKJ',yellow)}`)
render('home', photo(landscape,0,0,1080,640)+shade(.49,1)+
  '<g transform="translate(45 579) skewX(-11)">'+label(0,0,105,900,'KANTO','white',-3,'start')+'</g>')
const folder = '<path d="M45 25h10l4 4h12v17H45z" fill="none" stroke="currentColor" stroke-width="2.6" stroke-linejoin="round"/>'
const check = '<path d="M47 35l8 8 15-17" stroke="currentColor" stroke-width="3.5" fill="none"/>'
const play = '<path d="M88 23v24l20-12z" fill="currentColor"/>'
const rows = [
  [blue,folder,'Select ROM'], [yellow,folder,'Select ROM'],
  ['#24394a',check,'Imported'], ['#24394a',check,'Selected'],
  [yellow,play,'Play'], ['#24394a','','Importing…'], ['#24394a','','Checking…'],
  ['#505866','','Updating...']
]
render('buttons', rows.map(([bg,icon,title],i)=>{
  const fg = !icon || bg === '#24394a' ? '#e5f7ff' : '#081222'
  return `<g transform="translate(0 ${i*76})" color="${fg}">
    <rect y="4" width="270" height="70" rx="15" fill="${bg}" opacity=".45"/>
    <rect width="270" height="70" rx="15" fill="${bg}"/>${icon}
    ${label(icon ? 155 : 135,44,i===4?30:24,800,title,fg)}</g>`
}).join(''),270,76*rows.length)
