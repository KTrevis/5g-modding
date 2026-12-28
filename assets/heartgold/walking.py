"""Reproduce the cells Kenon reads from nonstandard trainer sheets."""
import numpy as np

# Image size, column and row boundaries, and source frame numbers in sheet order.
LAYOUTS = {
    "brock-hgss": ((238, 228), (0, 34, 64, 91), (0, 46, 82, 117, 153),
                   (9, 11, 10, 0, 7, 8, 4, 5, 6, 2, 1, 3)),
    "misty": ((263, 193), (0, 29, 55, 85), (0, 44, 78, 112, 149),
              (9, 10, 11, 0, 7, 8, 4, 6, 5, 2, 1, 3)),
    "rival-blue": ((191, 254), (0, 24, 48, 72), (0, 34, 68, 102, 136),
                   (9, 10, 11, 0, 8, 7, 4, 5, 6, 2, 1, 3)),
}
OAK = (9, 11, 10, 2, 1, 3, 4, 5, 6, 0, 8, 7)


def crop(frame):
    y, x = np.where(frame[:, :, 3])
    return frame[y.min():y.max()+1, x.min():x.max()+1]


def layout(name, frames):
    if name == "prof-oak":
        sheet = np.zeros((128, 128, 4), dtype=np.uint8)
        for i, index in enumerate(OAK):
            row, col = divmod(i, 3)
            pose = crop(frames[index])
            y = row * 32 + 30 + int(col != 0) - len(pose)
            x = (0, 32, 96)[col] + (32 - pose.shape[1]) // 2
            sheet[y:y+len(pose), x:x+pose.shape[1]] = pose
        return sheet.repeat(2, axis=0).repeat(2, axis=1)
    if name not in LAYOUTS:
        return frames.reshape(3, 4, 32, 32, 4).transpose(1, 2, 0, 3, 4).reshape(128, 96, 4)
    (w, h), xs, ys, order = LAYOUTS[name]
    sheet = np.zeros((h, w, 4), dtype=np.uint8)
    for i, index in enumerate(order):
        row, col = divmod(i, 3)
        pose = crop(frames[index]).copy()
        # Two green pixels on the supplied Misty sheet are absent in IPKJ.
        if name == "misty" and index in (10, 11):
            pose[19, 14 if index == 10 else 4] = (0, 128, 0, 255)
        x, y = xs[col], ys[row]
        sheet[y:y+len(pose), x:x+pose.shape[1]] = pose
    return sheet


def visible(name, rgba):
    rgba[rgba[:, :, 3] == 0] = 0
    if name == "prof-oak":
        return tuple(rgba[y:y+62:2, x:x+64:2].tobytes()
                     for y in range(0, 256, 64) for x in (0, 64, 192))
    if name in LAYOUTS:
        size, xs, ys, _ = LAYOUTS[name]
        if rgba.shape[:2] != size[::-1]:
            raise ValueError(f"Unexpected sheet size for {name}")
        rgba[np.all(rgba[:, :, :3] == 255, axis=2)] = 0
        poses = [crop(rgba[y:v, x:u]) for y, v in zip(ys, ys[1:]) for x, u in zip(xs, xs[1:])]
        return tuple((pose.shape, pose.tobytes()) for pose in poses)
    return rgba.shape, rgba.tobytes()
