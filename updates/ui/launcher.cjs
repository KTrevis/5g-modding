// Build the setup screen offline. Run ./scripts/assets/game-assets prepare first.
const fs = require('node:fs')
const { Resvg } = require('@resvg/resvg-js')
const z = require('node:zlib')
const [sequel, out] = process.argv.slice(2)
fs.mkdirSync(out, { recursive: true })
function render(name, content, width = 1080, height = 640) {
  const svg = '<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="'+width+'" height="'+height+'">'+content+'</svg>'
  fs.writeFileSync(out + '/' + name + '.png', new Resvg(svg).render().asPng())
}
// Render only the required labels from the local standard font (NARC member 0).
const archive = fs.readFileSync(__dirname + '/../../extract/black/raw/a/0/2/3')
const names = 16 + archive.readUInt32LE(20)
const nftr = archive.subarray(names + archive.readUInt32LE(names + 4) + 8)
const glyphs = nftr.readUInt32LE(nftr.readUInt16LE(12) + 16) + 8
// The same offline WASM build toolchain as the player converters.
const {execFileSync} = require('node:child_process')
const path = require('node:path')
function program(name) {
  const wasm = execFileSync('python3',['-c',`from updates.generators import *
import sys
with tempfile.TemporaryDirectory() as tmp:
    sys.stdout.buffer.write(compile_module(HERE/'${name}.c', Path(tmp)/'launcher.wasm'))`],
    {cwd:path.resolve(__dirname,'../..')})
  return new WebAssembly.Instance(new WebAssembly.Module(wasm)).exports
}
const font = program("launcher")
const titles = program("title_logo")
font.memory.grow(1)
function caption(text, x, y, color, scale=2) {
  const {memory,generate,__heap_base}=font
  const pos=Number(__heap_base), bytes=Buffer.from(memory.buffer)
  let at=pos
  for (const data of [nftr.subarray(glyphs,glyphs+95*48),Buffer.from(text)]) {
    bytes.writeUInt32LE(data.length,at)
    data.copy(bytes,at+4)
    at+=4+((data.length+3)&~3)
  }
  const width=generate(pos,at-pos,at,540*15)
  if (!width) throw Error(text)
  let pixels=''
  for(let i=0;i<540*15;i++) if(bytes[at+i]) pixels+='M'+(i%540)+' '+Math.floor(i/540)+'h1v1h-1z'
  return `<path transform="translate(${Math.round(x-scale*width/2)} ${y}) scale(${scale})" fill="${color}" d="${pixels}"/>`
}
titles.memory.grow(8)
function logo(parts) {
  const {memory,generate,__heap_base}=titles
  const pos=Number(__heap_base), bytes=Buffer.from(memory.buffer)
  let at=pos
  for(const data of parts){
    bytes.writeUInt32LE(data.length,at)
    data.copy(bytes,at+4)
    at+=4+((data.length+3)&~3)
  }
  const len=generate(pos,at-pos,at,256*192*4)
  if(!len) throw Error('Unsupported title screen')
  function chunk(name,data){
    const block=Buffer.alloc(12+data.length)
    block.writeUInt32BE(data.length);block.write(name,4);data.copy(block,8)
    block.writeUInt32BE(z.crc32(block.subarray(4,-4)),block.length-4)
    return block
  }
  const img=Buffer.alloc(192*1025)
  for(let y=0;y<192;y++)bytes.copy(img,y*1025+1,at+1024*y,at+1024*(y+1))
  return Buffer.concat([Buffer.from('89504e470d0a1a0a','hex'),chunk('IHDR',Buffer.from('00000100000000c00806000000','hex')),chunk('IDAT',z.deflateSync(img)),chunk('IEND',Buffer.alloc(0))])
}
// NitroFS file 373 is a/0/2/6 in the reference Black 2 cartridge.
function sequelArchive(rom) {
  const fd=fs.openSync(rom,'r')
  function read(at,n) {
    const data=Buffer.alloc(n)
    if (fs.readSync(fd,data,0,n,at)!==n) throw Error('Truncated Black 2 cartridge')
    return data
  }
  try {
    const header=read(0,512)
    if (header.toString('ascii',12,16)!=='IREO') throw Error('Use Black 2 (IREO) for the launcher artwork')
    const entry=read(header.readUInt32LE(72)+8*373,8)
    const start=entry.readUInt32LE(0), size=entry.readUInt32LE(4)-start
    if (size<=0 || size>1024*1024) throw Error('Invalid title archive')
    return read(start,size)
  } finally { fs.closeSync(fd) }
}
function member(bank,i) {
  const names=16+bank.readUInt32LE(20)
  const data=names+bank.readUInt32LE(names+4)+8
  const raw=bank.subarray(data+bank.readUInt32LE(28+8*i),data+bank.readUInt32LE(32+8*i))
  if(raw[0]!==16) return raw
  const size=raw.readUIntLE(1,3)
  if(size>65536) throw Error('Oversized title layer')
  const result=Buffer.alloc(size)
  let src=4,dst=0
  while(dst<size) {
    const flags=raw.readUInt8(src++)
    for(let bit=128;bit && dst<size;bit>>=1) {
      if(!(flags&bit)) { result[dst++]=raw.readUInt8(src++);continue }
      const code=raw.readUInt16BE(src);src+=2
      const back=(code&4095)+1
      if(back>dst) throw Error('Invalid title compression')
      for(let j=0;j<(code>>12)+3 && dst<size;j++,dst++) result[dst]=result[dst-back]
    }
  }
  return result
}
function title(bank,ids,x,dy) {
  const data=logo(ids.map(id=>member(bank,id)))
  return `<image x="${x-128}" y="${dy}" width="256" height="192" xlink:href="data:image/png;base64,${data.toString('base64')}"/>`
}
const white='#f4f7fc', muted='#a5b2c5', bg='#101620'
const { slots, rows: states } = require('./setup.cjs')(fs.readFileSync(__dirname + '/setup.def', 'utf8'))
const logos = sequel==='-' ? '' :
  title(fs.readFileSync(__dirname+'/../../extract/black/raw/a/0/2/6'),[0,1,2],196,135)+
  title(fs.readFileSync(__dirname+'/../../extract/heartgold/raw/a/0/4/6'),[3,0,4],540,125)+
  title(sequelArchive(sequel),[0,1,2],876,135)
render(logos?'setup-pairs':'setup',`<rect width="1080" height="640" fill="${bg}"/>
  ${caption('Choose one game from each pair',540,54,white,3)}
  <path d="M368 153V556M712 153V556" stroke="#293341" stroke-width="2"/>
  ${logos}
  ${slots.map(({title,region,x})=>caption(title,x+135,logos?341:253,white)+caption(region,x+135,logos?389:311,muted)).join('')}
  ${caption('Nintendo DS   /   .nds',540,585,muted)}`)
const folder = '<path d="M45 25h10l4 4h12v17H45z" fill="none" stroke="currentColor" stroke-width="2.6" stroke-linejoin="round"/>'
const check = '<path d="M47 35l8 8 15-17" stroke="currentColor" stroke-width="3.5" fill="none"/>'
const play = '<path d="M88 23v24l20-12z" fill="currentColor"/>'
const pick=[white,folder,'Select ROM']
const rows=[]
for (const slot of slots) rows[slot.pick]=pick
rows[states.IMPORTED]=['#203934',check,'Imported']
rows[3]=['#293341',check,'Selected']
rows[4]=['#ffcf61',play,'Play']
rows[states.IMPORTING]=['#293341','','Importing...']
rows[states.CHECKING]=['#293341','','Checking...']
rows[7]=['#293341','','Updating...']
rows[8]=['#293341','','Loading...']
render('buttons',rows.map(([color,icon,text],i)=>{
  const fg=i===states.IMPORTED?'#9aeac4':icon?bg:white
  return `<g transform="translate(0 ${i*76})" color="${fg}">
    <rect width="270" height="70" rx="10" fill="${color}"/>${icon}
    ${caption(text,icon?152:135,20,fg)}</g>`
}).join(''),270,76*rows.length)
