"""Rebuild Kanto slot art and sounds from a supplied Japanese HeartGold ROM.

Usage: python3 assets/casino/import_hg.py path/to/HeartGold.nds [output-mod]
Requires ndspy and numpy. No ROM or executable code is distributed.
"""
from collections import Counter
from pathlib import Path
import struct
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "heartgold"))
import source
import ndspy.narc
import ndspy.lz10
import ndspy.soundArchive
import ndspy.soundSequence as sq
import ndspy.soundBank
import ndspy.soundWaveArchive
import numpy as np


def export_casino(rom, MOD, update_manifest=True):
    if rom.idCode not in (b"IPKJ", b"IPGJ"):
        raise SystemExit("Expected Japanese HeartGold or SoulSilver")
    archive = ndspy.narc.NARC(rom.getFileByName("a/1/2/7"))
    fs = [ndspy.lz10.decompress(bytes(x)) if x[0]==16 else bytes(x) for x in archive.files]
    assert len(fs)==25


    def pal(i):
        c = np.frombuffer(fs[i][40:40+int.from_bytes(fs[i][32:36],"little")], "<u2").astype(int)
        return np.uint8(np.array([(c>>shift & 31)*255//31 for shift in (0,5,10)]).T)


    def tiles(i):
        data = np.frombuffer(fs[i][48:48+(len(fs[i])-48)//32*32], dtype="u1")
        return np.stack([data & 15, data >> 4], 1).reshape(-1,8,8)


    def raster(a, width):
        return a.reshape(-1,width,8,8).transpose(0,2,1,3).reshape(-1,width*8)


    def sheet(i,j):
        t = np.frombuffer(fs[j][36:], "<u2")
        w = int.from_bytes(fs[j][24:26], "little")//8
        a = tiles(i)[t & 1023]
        a[t & 1024 != 0] = a[t & 1024 != 0,:,::-1]
        a[t & 2048 != 0] = a[t & 2048 != 0,::-1,:]
        return raster(a + np.uint8((t>>12)*16)[:,None,None],w)


    # NCER frames use extended bounds and 1D tile mapping.
    def cell(i,k):
        b = fs[i+1]
        num,typ,off,mapping = struct.unpack_from('<HHII',b,24)
        assert typ == 1
        start = 24+off
        n,_,a = struct.unpack_from('<HHI',b,start+16*k)
        data = start+16*num+a
        result = []
        sizes = (((8,8),(16,16),(32,32),(64,64)),
                 ((16,8),(32,8),(32,16),(64,32)),
                 ((8,16),(8,32),(16,32),(32,64)))
        for j in range(n):
            v,u,t = struct.unpack_from('<HHH',b,data+6*j)
            w,h = sizes[v>>14][u>>14]
            x,y = ((u+256)%512)-256, ((v+128)%256)-128
            index = (t&1023)<<mapping
            a = raster(tiles(i)[index:index+w*h//64],w//8)
            if u&4096: a = a[:,::-1]
            if u&8192: a = a[::-1,:]
            result.append((x,y,a+16*(t>>12)))
        x0 = min(x for x,y,a in result)
        y0 = min(y for x,y,a in result)
        out = np.zeros((max(y+len(a) for x,y,a in result)-y0,
                        max(x+a.shape[1] for x,y,a in result)-x0), dtype='u1')
        for x,y,a in reversed(result):
            v = out[y-y0:y-y0+len(a),x-x0:x-x0+a.shape[1]]
            v[a%16!=0] = a[a%16!=0]
        return out


    # Reserve UI colours. Assign frequent art colours to printable Lua bytes.
    colors = ['000000','151324','292939','ffdc69','ffffff','9ce6da','ea5440',
              '413651','251e34','b8aaca','72d597','79c8ff','ffe6b4','292929']
    images = {}
    def add(name, a, p, transparent=False):
        rgb = pal(p)[a].astype(int)
        pixels = rgb @ np.array([65536,256,1])
        if transparent: pixels[a%16==0] = -1
        images[name] = pixels


    # Expand the reel window from 32x72 to 48x108. Keep both numeric LCDs
    # pixel-perfect and take the extra width from the outer lamp columns.
    board = sheet(21,22)
    left = np.r_[0:8,28+np.arange(30)*40//30]
    cols = np.r_[left,68+np.arange(180)*2//3,255-left[::-1]]
    rows = np.r_[16:48,48+np.arange(108)*2//3,120:141]
    cabinet = np.vstack([board[rows][:,cols],board[141:171]])
    add("panel",cabinet,20)
    add("edge",sheet(21,23)[48:120,72:104],20,True)
    add("digits",sheet(21,24)[:16,:96],20)
    for k,y in enumerate((20,50,86,122,152)):
        for side,x in enumerate((8,224)):
            a = cabinet[y-10:y+10,x:x+24].copy()
            a[a//16!=0] = 2
            add(f"lamp{k}_{side}",a,20)

    monitor = sheet(9,10)
    add("rim",monitor[:24,np.r_[0:64,192:256]],8,True)
    for i,(x,y) in enumerate([(168,168),(88,168),(168,152),(88,152),(8,168),(8,152)]):
        add(f"line{i}",monitor[y:y+16,x:x+48],8)
    for i in range(34):
        add(f"tile{i}",cell(5,i),4)
    for i in range(11):
        a = cell(1,i)
        if i < 3: a = a+32
        add(f"actor{i}",a,0,True)
    for i in range(3):
        a = sheet(14,16)[:64,:32]%16
        if i == 0:
            a = np.where(a<10, 165+a%2, a+16)
        else:
            a = a+16*(i*2)
        add(f"paint{i}",a,13)
    freq = Counter(int(i) for a in images.values() for i in a.flat if i>=0)
    palette = bytearray(768)
    palette[:3*len(colors)] = bytes.fromhex(''.join(colors))
    indices = {-1:126}
    for index,(color,_) in zip([i for i in range(32,256) if i not in (34,92,126)],freq.most_common()):
        palette[3*index:3*index+3] = color.to_bytes(3,'big')
        indices[color] = index
    assert len(indices)==len(freq)+1


    def quoted(row):
        return '"' + ''.join(chr(i) if 32<=i<127 and i not in (34,92)
                             else f'\\{i:03d}' for i in row) + '"'


    def save(filename, names, header=""):
        # The launcher verifies the published SHA-256 of each Lua file, including this header.
        lines = ["-- Generated by scenario/casino/import_hg.py from HeartGold JP.", "return {",header]
        for name in names:
            rows = [quoted([indices[c] for c in row]) for row in images[name]]
            lines += [name+" = {",*(r+',' for r in rows),"},"]
        data = '\n'.join(lines+['}', ''])
        assert len(data)<65536, (filename,len(data))
        (MOD / filename).write_bytes(data.encode())


    # Overlay 77 contains three 21-entry symbol tables followed by the bonus strips.
    overlay = (rom.getFileByName("overlay77.bin") if isinstance(rom, source.Extracted)
               else rom.loadArm9Overlays([77])[77].data)
    def strips(offset):
        values = struct.unpack_from("<63I",overlay,offset)
        return '{'+','.join('{'+','.join(map(str,values[i:i+21]))+'}' for i in (0,21,42))+'}'
    save('slot_panel.lua',['panel','digits'],'palette = '+quoted(palette)+',')
    save('slot_tiles.lua',['edge']+[k for k in images if k.startswith('tile')],
         'normal = '+strips(0x54ec)+',\nbonus = '+strips(0x55e8)+',')
    save('slot_painter.lua',[k for k in images if k.startswith(('actor','paint','rim','line','lamp'))])

    # Keep the original SSEQ bytes and patch numbers. Pack only the instruments
    # they use and remap their PCM references to one local wave archive per bank.
    sdat = ndspy.soundArchive.SDAT(rom.getFileByName('data/sound/gs_sound_data.sdat'))
    dest = MOD / "wb_sound_data.sdat"
    def write(sound, name):
        (dest / name).write_bytes(sound.save()[0])

    # Source sequence, local name, Eidos player. The flute keeps ID 2104.
    cues = [
        (1500, "select", 4), (2347, "cash", 2), (1517, "start", 3),
        (1573, "brake", 1), (1580, "slide", 3), (1518, "open", 3),
        (2346, "coin", 2), (2344, "pay", 2),
        (1069, "game", 0), (1162, "bonus", 0),
        *[(2360+i, f"slot{i+1}", 4 if i<4 else 3) for i in range(5)],
    ]
    names = {700:"slots", 702:"game", 750:"reels"}
    used = {bank:set() for bank in names}
    lines = []
    for number,name,player in cues:
        _name,seq = sdat.sequences[number]
        filename = f"johto-{name}.sseq"
        write(seq, filename)
        bank = names[seq.bankID].upper()
        # Leave headroom for the coin chime over the jackpot melody.
        volume = round(seq.volume * (0.90 if player==0 else 0.88))
        lines.append(f"seq GS_{name.upper()} = {filename} bank=JOHTO_{bank}_BANK volume={volume} player={player}")
        seq.parse()
        used[seq.bankID].update(e.instrumentID for e in seq.events if isinstance(e,sq.InstrumentSwitchSequenceEvent))

    banks = []
    for bank_id,patches in used.items():
        bank = sdat.banks[bank_id][1]
        name = names[bank_id]
        waves,indices = [],{}
        instruments = [None]*(max(patches)+1)
        for k in sorted(patches):
            instrument = bank.instruments[k]
            instruments[k] = instrument
            if instrument.type==17:
                notes = [region.noteDefinition for region in instrument.regions]
            elif instrument.type==16:
                notes = instrument.noteDefinitions
            else:
                notes = [instrument.noteDefinition]
            for note in notes:
                if note.type!=1: continue
                archive_id = bank.waveArchiveIDs[note.waveArchiveIDID]
                key = (archive_id,note.waveID)
                if key not in indices:
                    indices[key] = len(waves)
                    waves.append(sdat.waveArchives[archive_id][1].waves[note.waveID])
                note.waveID = indices[key]
                note.waveArchiveIDID = 0
        write(ndspy.soundWaveArchive.SWAR.fromWaves(waves), f"johto-{name}.swar")
        write(ndspy.soundBank.SBNK.fromInstruments(instruments), f"johto-{name}.sbnk")
        key = "JOHTO_"+name.upper()
        banks += [f"wavarc {key}_WAV = johto-{name}.swar",
                  f"bank {key}_BANK = johto-{name}.sbnk wavarc={key}_WAV"]

    if not update_manifest:
        return

    manifest = dest / "sdat.txt"
    prefix,marker,tail = manifest.read_text().partition("# Game Corner")
    assert marker and prefix.count("\nseq ")==18
    flute = tail[tail.index("# 2104"):tail.index("# 2105")].strip()
    suffix = tail.partition("# End HeartGold slots")[2]
    parts = ["# Game Corner (assets/casino/import_hg.py)", *banks, *lines[:10],
             "", flute, "", "# 2105..2109", *lines[10:], "# End HeartGold slots"]
    manifest.write_text(prefix+"\n".join(parts)+(suffix or "\n"))


if __name__ == "__main__":
    MOD = Path(sys.argv[2]) if len(sys.argv) > 2 else Path(__file__).resolve().parents[2] / "mods/kanto"
    export_casino(source.load(sys.argv[1]), MOD)
