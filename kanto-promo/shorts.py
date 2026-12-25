"""Export labels and preview audio for the six V13 Shorts."""
import json
import subprocess as sp
from pathlib import Path
from ds_font import label

out = Path("public/local")
out.mkdir(exist_ok=True, parents=True)
titles = [
    "Pokémon Kanto 5G",
    "Squirtle!",
    "Blue picks...",
    "Which shiny wins?",
    "Your first battle",
    "Who did you pick?",
    "Charmander!",
    "Eight Gyms.",
    "One League.",
    "Feeling lucky?",
    "Three sevens!",
    "The prize?",
    "Porygon!",
    "The Elite Four",
    "Ready for Blue?",
    "Full trailer on YouTube",
    "Join our Discord",
    "The Game Corner",
    "Which Gym was hardest?",
    "Choose your starter",
    "Kanto in Gen V",
    "Back to Pallet Town",
    "Team Kanto 5G",
]
for n, s in enumerate(titles):
    label(s).save(out / f"s{n}.png")
# Shared with the Remotion helper. Values are seconds in the approved master.
cuts = json.loads(Path(__file__).with_name("shorts-v13.json").read_text())
for name, (start, length) in cuts.items():
    audio = out / f"short{name}.wav"
    sp.run([
        "ffmpeg", "-v", "error", "-y", "-ss", str(start), "-t", str(length),
        "-i", "out/Kanto-5G-v13.mp4", "-vn", "-af",
        f"afade=t=in:d=0.07,afade=t=out:st={length-.35}:d=0.35", str(audio),
    ], check=True)
