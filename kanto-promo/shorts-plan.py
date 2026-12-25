"""Generate the proposed YouTube Studio schedule. No network access."""
import argparse
import csv
from datetime import datetime, timedelta
from pathlib import Path
from zoneinfo import ZoneInfo

episodes = [
    ("Run", "What if Kanto got a Gen 5 remake?", "From Pewter City to Cinnabar Island in one run. Which town should we show next?"),
    ("Shiny", "We gave Gengar a white shiny. Would you keep it?", "Original shiny palettes vs. our Kanto 5G versions. Take a look at Dragonite, too."),
    ("Starter", "Picking a Kanto starter in 3D", "I went with Charmander. What was your first pick in Pallet Town?"),
    ("Gyms", "All 8 Kanto Gym Leaders in Gen 5", "From Brock to Giovanni. Which badge was the hardest to get on your first playthrough?"),
    ("Arcade", "Remember the Celadon Game Corner?", "We brought back the slot machines and the prize counter. Yes, Porygon still costs 9,999 coins."),
    ("League", "The Kanto Elite Four, rebuilt in Gen 5", "Four rooms, then Blue. Which team would you bring to the Indigo Plateau?"),
]
parser = argparse.ArgumentParser()
parser.add_argument("start", type=datetime.fromisoformat, help="Local date and time in Paris")
args = parser.parse_args()
first = args.start.replace(tzinfo=ZoneInfo("Europe/Paris"))
dest = Path("out/shorts")
dest.mkdir(exist_ok=True, parents=True)
with (dest / "planning.csv").open("w", newline="", encoding="utf-8-sig") as file:
    writer = csv.writer(file)
    writer.writerow(["File", "Proposed publication (Europe/Paris)", "Title", "Description"])
    for i, (name, title, lead) in enumerate(episodes):
        date = first + timedelta(days=3*i)
        description = (f"{lead}\n\nPokémon Kanto 5G is a fan-made Kanto adventure built on the work of Project Holon. Target release: 2027."
                       "\nFull trailer: https://www.youtube.com/watch?v=_AeBc94_r1w"
                       "\nDiscord: https://discord.gg/JbwcPaezHH\n\n#Pokemon #Kanto #Shorts")
        writer.writerow([name + ".mp4", date.isoformat(timespec="minutes"), title, description])
