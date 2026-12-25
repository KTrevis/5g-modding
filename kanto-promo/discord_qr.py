"""Generate the Discord invitation code with a four-module quiet zone."""
from pathlib import Path

import cv2

url = "https://discord.gg/JbwcPaezHH"
settings = cv2.QRCodeEncoder_Params()
settings.correction_level = cv2.QRCodeEncoder_CORRECT_LEVEL_M
matrix = cv2.QRCodeEncoder_create(settings).encode(url)
x, y, w, h = cv2.boundingRect(255 - matrix)
matrix = cv2.copyMakeBorder(matrix[y:y+h, x:x+w], 4, 4, 4, 4, cv2.BORDER_CONSTANT, value=255)
code = cv2.resize(matrix, None, fx=9, fy=9, interpolation=cv2.INTER_NEAREST)
assert cv2.QRCodeDetector().detectAndDecode(code)[0] == url
path = Path("public/local/discord-qr.png")
if not cv2.imwrite(str(path), code):
    raise OSError(path)
print(code.shape)
