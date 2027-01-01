const workerURL = new URL("worker.js", document.currentScript.src);
const startButton = document.querySelector("#start");
// Count a running game, never the installer or an idle Play page.
function gamePresence() {
  let socket, retry, running = false, suspended = false;
  function connect() {
    if (!running || suspended || socket) return;
    try {
      socket = new WebSocket("wss://k5-dashboard.nikev.fr/presence");
      socket.onclose = () => {
        socket = null;
        retry = setTimeout(connect, 30000);
      };
    } catch {
      // Network restrictions must not interrupt offline play.
    }
  }
  function disconnect() {
    clearTimeout(retry);
    if (socket) {
      socket.onclose = null;
      socket.close();
      socket = null;
    }
  }
  addEventListener("pagehide", () => {
    suspended = true;
    disconnect();
  });
  addEventListener("pageshow", () => {
    suspended = false;
    connect();
  });
  return {
    start() {
      if (running || location.origin !== "https://k5-wiki.pages.dev") return;
      running = true;
      connect();
    },
    stop() {
      running = false;
      disconnect();
    },
  };
}

function startGame() {
  const presence = gamePresence();
  const worker = new Worker(workerURL),
    canvas = document.querySelector("canvas");
  const stats = document.querySelector("#stats");
  const storage = document.querySelector("#storage");
  const lines = [],
    keys = {
      KeyX: 27,
      KeyS: 22,
      KeyA: 4,
      KeyQ: 20,
      KeyE: 8,
      Tab: 43,
      Backspace: 42,
      KeyZ: 29,
      Enter: 40,
      ArrowRight: 79,
      ArrowLeft: 80,
      ArrowDown: 81,
      ArrowUp: 82,
    };
  let context,
    nextTime = 0;
  // A game input unlocks Web Audio. Eidos already applies the master gain.
  async function unlockAudio() {
    if (context?.state === "running") return;
    try {
      if (!context || context.state === "closed") {
        context = new AudioContext();
        nextTime = 0;
        context.onstatechange = () =>
          worker.postMessage({ playing: context.state === "running" });
      }
      await context.resume();
      worker.postMessage({ playing: context.state === "running" });
    } catch (e) {
      note(String(e));
    }
  }

  function play(samples, rate) {
    if (context?.state !== "running") return;
    const now = context.currentTime;
    if (nextTime > now + 0.2) return;
    const pcm = context.createBuffer(2, samples.length / 2, rate);
    for (let c = 0; c < 2; c++) {
      const channel = pcm.getChannelData(c);
      for (let i = 0; i < channel.length; i++)
        channel[i] = samples[2 * i + c] / 32768;
    }
    const source = context.createBufferSource();
    source.buffer = pcm;
    source.connect(context.destination);
    if (nextTime < now + 0.004) nextTime = now + 0.045;
    source.start(nextTime);
    nextTime += pcm.duration;
  }
  let typing = false;
  function note(s) {
    if (s === "Engine returned") presence.stop();
    if (startButton) {
      if (s === "Engine returned") {
        stats.textContent = "The game closed. Reload this page to play again.";
        stats.hidden = false;
      }
      return;
    }
    lines.push(s);
    if (lines.length > 300) lines.shift();
    if (/Error|WASI exit|Engine returned/.test(s))
      document.querySelector("details").open = true;
    document.querySelector("#log").textContent = lines.join("\n");
  }
  function stopped(message) {
    presence.stop();
    stats.hidden = false;
    stats.textContent = message;
    if (storage.textContent === "Opening browser storage…")
      storage.textContent = "";
    note(message);
  }
  worker.onerror = (e) => stopped(e.message);
  worker.onmessage = ({ data }) => {
    if (typeof data === "string") return note(data);
    if (data.fatal) return stopped(data.fatal);
    if (data.save) {
      if (data.failed) storage.setAttribute("data-failed", "");
      storage.textContent = startButton
        ? data.save
        : data.profile + " · " + data.save;
      return;
    }
    if (data.samples) return play(data.samples, data.sampleRate);
    const { pixels, w, h, frame, rate, input } = data;
    typing = data.textMode;
    if (canvas.width !== w || canvas.height !== h) {
      canvas.width = w;
      canvas.height = h;
    }
    if (data.bitmap) {
      canvas.getContext("2d").drawImage(data.bitmap, 0, 0);
      data.bitmap.close();
    } else
      canvas.getContext("2d").putImageData(new ImageData(pixels, w, h), 0, 0);
    if (startButton) {
      presence.start();
      if (!stats.hidden) stats.hidden = true;
      return;
    }
    stats.textContent = `${data.walking ? "Auto · " : ""}${data.scene} ${data.position} · ${data.label} · Frame ${frame} · ${w}×${h} · ${rate} presents/s · SDL keys ${input || "–"}`;
  };
  for (const type of ["keydown", "keyup"])
    addEventListener(type, (e) => {
      if (
        startButton &&
        (e.metaKey ||
          e.ctrlKey ||
          e.altKey ||
          e.code === "Tab" ||
          (e.target.closest?.("button, a") && e.key === "Enter"))
      )
        return;
      if (type === "keydown" && !e.repeat && (typing || keys[e.code]))
        unlockAudio();
      if (
        typing &&
        !e.ctrlKey &&
        !e.metaKey &&
        (e.key.length === 1 || e.key === "Enter" || e.key === "Backspace")
      ) {
        e.preventDefault();
        if (type === "keydown") worker.postMessage({ text: e.key });
        return;
      }
      if (keys[e.code]) {
        e.preventDefault();
        worker.postMessage([keys[e.code], type === "keydown"]);
      }
    });
  // Map CSS coordinates to the current renderer's pixels, including after
  // a resize. Capture each contact so releasing outside stops movement.
  const active = new Map();
  function point(e, kind) {
    const rect = canvas.getBoundingClientRect();
    // Match object-fit: contain during rotation and in the 4:3 software path.
    const scale = Math.min(
      rect.width / canvas.width,
      rect.height / canvas.height,
    );
    const x =
      (e.clientX - rect.left - rect.width / 2) / scale + canvas.width / 2;
    const y =
      (e.clientY - rect.top - rect.height / 2) / scale + canvas.height / 2;
    return {
      kind,
      x,
      y,
      width: canvas.width,
      height: canvas.height,
      id: e.pointerId,
      primary: e.isPrimary,
      button: e.pointerType !== "mouse" ? 0 : e.button === 2 ? 3 : 1,
    };
  }
  function pointer(p) {
    worker.postMessage({ pointer: p });
  }
  canvas.style.touchAction = "none";
  canvas.oncontextmenu = (e) => e.preventDefault();
  canvas.onpointerdown = (e) => {
    if (e.button !== 0 && e.button !== 2) return;
    e.preventDefault();
    canvas.focus({ preventScroll: true });
    unlockAudio();
    const p = point(e, 0);
    if (p.x < 0 || p.y < 0 || p.x >= canvas.width || p.y >= canvas.height)
      return;
    active.set(p.id, p);
    if (e.isTrusted) canvas.setPointerCapture(p.id);
    pointer(p);
  };
  canvas.onpointermove = (e) => {
    const p = point(e, 1),
      held = active.get(p.id);
    if (!held && e.pointerType !== "mouse") return;
    if (held) {
      p.button = held.button;
      active.set(p.id, p);
    }
    pointer(p);
  };
  function release(e) {
    const held = active.get(e.pointerId);
    if (!held) return;
    active.delete(e.pointerId);
    const p = e.type === "pointerup" ? point(e, 2) : held;
    pointer({ ...p, kind: 2, button: held.button });
  }
  canvas.onpointerup =
    canvas.onpointercancel =
    canvas.onlostpointercapture =
      release;
  canvas.onpointerleave = (e) => {
    if (!active.has(e.pointerId) && e.pointerType === "mouse")
      pointer({ ...point(e, 1), x: -1, y: -1 });
  };
  canvas.onwheel = (e) => {
    if (!e.deltaY) return;
    e.preventDefault();
    pointer({ ...point(e, 3), id: -Math.sign(e.deltaY) });
  };
  onblur = () => {
    for (const p of active.values()) pointer({ ...p, kind: 2 });
    active.clear();
    worker.postMessage([0, false]);
  };

  if (startButton) {
    const screen = canvas.parentElement;
    // Keep the 4:3 rendering budget on the short axis and cap GPU memory
    // on ultrawide displays. SDL uses these dimensions for camera and UI.
    const observer = new ResizeObserver(
      ([
        {
          contentRect: { width, height },
        },
      ]) => {
        if (!width || !height) return;
        const scale = Math.min(
          576 / Math.min(width, height),
          1280 / Math.max(width, height),
        );
        worker.postMessage({
          size: [Math.round(width * scale), Math.round(height * scale)],
        });
      },
    );
    observer.observe(screen);
  }
  worker.postMessage(location.search);
  if (startButton) {
    unlockAudio();
    canvas.focus({ preventScroll: true });
  }
}

if (startButton) {
  startButton.onclick = () => {
    startButton.hidden = true;
    const stats = document.querySelector("#stats");
    stats.hidden = false;
    try {
      startGame();
    } catch (error) {
      stats.textContent = String(error);
    }
  };
} else startGame();
