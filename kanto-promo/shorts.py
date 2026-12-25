"""Build vertical editions from the local game captures and the approved mix."""
import subprocess as sp
from pathlib import Path
from PIL import Image
from assets import glyph, out
titles=["Pokémon Kanto 5G","Squirtle!","Blue picks...","Which shiny wins?","Your first battle","Who did you pick?","Charmander!","Eight Gyms.","One League.","Feeling lucky?","Three sevens!","The prize?","Porygon!","The Elite Four","Ready for Blue?","Full trailer on YouTube","Join our Discord","The Game Corner","Which Gym was hardest?","Choose your starter","Kanto in Gen V","Back to Pallet Town","Team Kanto 5G"]
for n,s in enumerate(titles):
    im=Image.new("RGBA",(512,16))
    x=0
    for ch in s:
        g,y=glyph(ch)
        im.paste(g,(x,y))
        x+=g.width+1
    im.crop((0,0,x,16)).save(out/f"s{n}.png")
shots=[("Run",27.2,12.8),("Shiny",55,10),("Starter",14,11),("Gyms",42,11),("Arcade",65,9),("League",86,15)]
folder=Path('out/shorts')
folder.mkdir(exist_ok=True,parents=True)
for name,start,length in shots:
    audio=out/f"short{name}.wav"
    sp.run(["ffmpeg","-v","error","-y","-ss",str(start),"-t",str(length),"-i","out/Kanto-5G-v13.mp4","-vn","-af",f"afade=t=in:d=0.07,afade=t=out:st={length-.35}:d=0.35",str(audio)],check=True)
