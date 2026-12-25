import sys
from pathlib import Path

sys.path.insert(0, "../aletheia/tools/assets")
import sdat
import sseqsynth

data = sdat.Sdat(
    (
        Path.home()
        / "Library/Application Support/eidos/extract/data/wb_sound_data.sdat"
    ).read_bytes()
)
for n in [4, 7, 9, 74, 115, 137, 144, 146, 150, 1352, 1356]:
    pcm, info = sseqsynth.render_seq(
        data, 1 if n < 1000 else n, bank_override=n if n < 1000 else None
    )
    print(n, info["duration_seconds"], info["peak_amplitude"])
    sseqsynth.write_wav(f"public/local/fx{n}.wav", pcm)
