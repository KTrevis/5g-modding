// Adapt the existing wasm32 OpenGL imports to the WebGL 2 object API.
// All scene logic, passes and shader bodies stay in engine/platform.
function webGL(module, canvas, debug) {
  const gl = canvas.getContext("webgl2", {
    alpha: false,
    antialias: false,
    depth: true,
    stencil: true,
  });
  if (!gl || !gl.getExtension("EXT_color_buffer_float")) return null;
  const indexed = gl.getExtension("OES_draw_buffers_indexed");
  if (!indexed) return null;
  gl.getExtension("OES_texture_float_linear");
  gl.getExtension("EXT_float_blend");
  const objects = [null],
    free = [],
    locations = new Map();
  function add(obj) {
    if (!obj) return 0;
    const id = free.pop() ?? objects.length;
    objects[id] = obj;
    return id;
  }
  function release(id) {
    if (!objects[id]) return;
    objects[id] = null;
    free.push(id);
  }
  function info(msg, n, len, p) {
    const bytes = enc.encode(msg || "").subarray(0, Math.max(n - 1, 0));
    if (n) {
      mem.set(bytes, p);
      mem[p + bytes.length] = 0;
    }
    if (len) put(len, bytes.length);
  }
  const floats = (p, n) => new Float32Array(buffer, p, n);
  const uints = (p, n) => new Uint32Array(buffer, p, n);
  const bound = new Map(),
    sizes = new Map();
  let mapped,
    lit = false,
    errors = 0;
  // WebGL requires a floating-point read for HD-2D color attachments.
  // Eidos expects packed RGBA8 for both DS capture and the 2D compositor.
  let rgbaFloat = new Float32Array(0),
    rgbaBytes = new Uint8ClampedArray(0);
  function floatSource() {
    if (!gl.getParameter(gl.READ_FRAMEBUFFER_BINDING)) return false;
    const attachment = gl.getParameter(gl.READ_BUFFER);
    return (
      attachment !== gl.NONE &&
      gl.getFramebufferAttachmentParameter(
        gl.READ_FRAMEBUFFER,
        attachment,
        gl.FRAMEBUFFER_ATTACHMENT_COMPONENT_TYPE,
      ) === gl.FLOAT
    );
  }
  const programs = new Set();
  const pendingErrors = new Set();
  const api = {
    glGetError() {
      const [err] = pendingErrors;
      if (!err) return gl.getError();
      pendingErrors.delete(err);
      return err;
    },
    SDL_GL_CreateContext: () => 1,
    SDL_GL_MakeCurrent: () => 1,
    SDL_GL_SetAttribute: () => 1,
    SDL_GL_GetSwapInterval: (p) => {
      put(p, 0);
      return 1;
    },
    SDL_GL_SetSwapInterval: () => 1,
    SDL_GL_DestroyContext: () => {},
    glCreateShader: (type) => add(gl.createShader(type)),
    glShaderSource(id, n, ptr, lens) {
      let src = "";
      for (let i = 0; i < n; i++) {
        const len = lens ? read(lens + i * 4) | 0 : -1;
        src += str(read(ptr + i * 4), len < 0 ? undefined : len);
      }
      gl.shaderSource(
        objects[id],
        src.replace(
          /^#version 330 core\n/,
          `#version 300 es
precision highp float;
precision highp int;
precision highp sampler2D;
precision highp sampler2DShadow;
precision highp usampler2D;
precision highp isampler2D;
`,
        ),
      );
    },
    glCompileShader: (id) => gl.compileShader(objects[id]),
    glGetShaderiv: (id, k, p) =>
      put(
        p,
        k === 0x8b84
          ? (gl.getShaderInfoLog(objects[id]) || "").length + 1
          : gl.getShaderParameter(objects[id], k),
      ),
    glGetShaderInfoLog: (id, ...a) =>
      info(gl.getShaderInfoLog(objects[id]), ...a),
    glDeleteShader(id) {
      gl.deleteShader(objects[id]);
      release(id);
    },
    glCreateProgram: () => add(gl.createProgram()),
    glAttachShader: (id, s) => gl.attachShader(objects[id], objects[s]),
    glLinkProgram: (id) => gl.linkProgram(objects[id]),
    glGetProgramiv: (id, k, p) =>
      put(
        p,
        k === 0x8b84
          ? (gl.getProgramInfoLog(objects[id]) || "").length + 1
          : gl.getProgramParameter(objects[id], k),
      ),
    glGetProgramInfoLog: (id, ...a) =>
      info(gl.getProgramInfoLog(objects[id]), ...a),
    glUseProgram(id) {
      gl.useProgram(objects[id]);
      if (programs.has(id)) lit = true;
    },
    glDeleteProgram(id) {
      gl.deleteProgram(objects[id]);
      locations.get(id)?.forEach(release);
      locations.delete(id);
      programs.delete(id);
      release(id);
    },
    glGetUniformLocation(id, p) {
      const name = str(p);
      if (!locations.has(id)) locations.set(id, new Map());
      const table = locations.get(id);
      if (!table.has(name))
        table.set(name, add(gl.getUniformLocation(objects[id], name)) || -1);
      const loc = table.get(name);
      // Only the native HD-2D final pass has this uniform.
      if (loc !== -1 && name === "u_plain") programs.add(id);
      return loc;
    },
    glGetUniformfv(id, loc, p) {
      const v = gl.getUniform(objects[id], objects[loc]);
      if (v == null) return;
      floats(p, v.length || 1).set(typeof v === "number" ? [v] : v);
    },
    glGetIntegerv(k, p) {
      if (k === 0x9110 || k === 0x9126) return put(p, 0);
      const v = gl.getParameter(k);
      if (k === gl.DRAW_FRAMEBUFFER_BINDING) return put(p, objects.indexOf(v));
      if (ArrayBuffer.isView(v)) uints(p, v.length).set(v);
      else put(p, v);
    },
    glBindBuffer(t, id) {
      bound.set(t, id);
      gl.bindBuffer(t, objects[id]);
    },
    glBufferData(t, n, p, usage) {
      sizes.set(bound.get(t), n);
      gl.bufferData(t, p ? mem.subarray(p, p + n) : n, usage);
    },
    glBufferSubData: (t, offset, n, p) =>
      gl.bufferSubData(t, offset, mem.subarray(p, p + n)),
    glMapBuffer(t, access) {
      const n = sizes.get(bound.get(t)),
        p = game.__wrap_malloc(n);
      refresh();
      if (!p) return 0;
      if (access === glReadOnly)
        gl.getBufferSubData(t, 0, mem.subarray(p, p + n));
      mapped = { p, n, access };
      return p;
    },
    glUnmapBuffer(t) {
      const { p, n, access } = mapped;
      if (access !== glReadOnly) gl.bufferSubData(t, 0, mem.subarray(p, p + n));
      game.__wrap_free(p);
      mapped = null;
      return 1;
    },
    glFramebufferTexture2D: (t, a, b, id, l) =>
      gl.framebufferTexture2D(t, a, b, objects[id], l),
    glFramebufferRenderbuffer: (t, a, b, id) =>
      gl.framebufferRenderbuffer(t, a, b, objects[id]),
    glTexImage2D: (t, l, f, w, h, b, fmt, type, p) =>
      gl.texImage2D(t, l, f, w, h, b, fmt, type, p ? mem.subarray(p) : null),
    glTexSubImage2D: (t, l, x, y, w, h, fmt, type, p) =>
      gl.texSubImage2D(t, l, x, y, w, h, fmt, type, mem.subarray(p)),
    glReadPixels(x, y, w, h, fmt, type, p) {
      const pack = bound.get(gl.PIXEL_PACK_BUFFER);
      if (fmt !== gl.RGBA || type !== gl.UNSIGNED_BYTE || !floatSource())
        return gl.readPixels(x, y, w, h, fmt, type, pack ? p : mem.subarray(p));

      const n = w * h * 4;
      if (rgbaFloat.length < n) rgbaFloat = new Float32Array(n);
      if (pack && rgbaBytes.length < n) rgbaBytes = new Uint8ClampedArray(n);
      const out = pack ? rgbaBytes : new Uint8ClampedArray(buffer, p, n);
      if (pack) gl.bindBuffer(gl.PIXEL_PACK_BUFFER, null);
      try {
        gl.readPixels(x, y, w, h, fmt, gl.FLOAT, rgbaFloat);
      } finally {
        if (pack) gl.bindBuffer(gl.PIXEL_PACK_BUFFER, objects[pack]);
      }
      for (let i = 0; i < n; i++) out[i] = rgbaFloat[i] * 255;
      if (pack) gl.bufferSubData(gl.PIXEL_PACK_BUFFER, p, out.subarray(0, n));
      if (debug) log("HDR readback " + w + "x" + h + (pack ? " PBO" : " RAM"));
    },
    glColorMaski: (...a) => indexed.colorMaskiOES(...a),
    glDrawBuffers: (n, p) => gl.drawBuffers(uints(p, n)),
    glClearBufferfv: (t, i, p) =>
      gl.clearBufferfv(t, i, floats(p, t === gl.COLOR ? 4 : 1)),
    glClearBufferuiv: (t, i, p) => gl.clearBufferuiv(t, i, uints(p, 4)),
    glGetQueryObjectuiv: (id, k, p) =>
      put(p, gl.getQueryParameter(objects[id], k)),
    glBeginQuery: (t, id) => gl.beginQuery(t, objects[id]),
  };
  const glReadOnly = 0x88b8;
  for (const kind of [
    "Texture",
    "Framebuffer",
    "Renderbuffer",
    "Buffer",
    "VertexArray",
    "Query",
  ]) {
    const plural = kind === "Query" ? "Queries" : kind + "s";
    api["glGen" + plural] = (n, p) => {
      for (let i = 0; i < n; i++) put(p + i * 4, add(gl["create" + kind]()));
    };
    api["glDelete" + plural] = (n, p) => {
      for (const id of uints(p, n)) {
        if (!id) continue;
        gl["delete" + kind](objects[id]);
        if (kind === "Buffer") sizes.delete(id);
        release(id);
      }
    };
    if (kind === "VertexArray")
      api.glBindVertexArray = (id) => gl.bindVertexArray(objects[id]);
    else if (kind !== "Buffer" && kind !== "Query")
      api["glBind" + kind] = (t, id) => gl["bind" + kind](t, objects[id]);
  }
  for (const { name } of WebAssembly.Module.imports(module)) {
    if (!name.startsWith("gl")) continue;
    const method = name[2].toLowerCase() + name.slice(3);
    if (method.startsWith("uniform")) {
      const vector = method.endsWith("v");
      api[name] = (loc, ...args) => {
        if (loc === -1) return;
        if (!vector) return gl[method](objects[loc], ...args);
        const [n, p] = args;
        const Type = method.endsWith("iv") ? Int32Array : Float32Array;
        gl[method](objects[loc], new Type(buffer, p, n * Number(method[7])));
      };
    }
    if (!api[name] && typeof gl[method] === "function")
      api[name] = gl[method].bind(gl);
    if (!api[name]) throw Error("Missing WebGL adapter: " + name);
    if (debug && name !== "glGetError") {
      const fn = api[name];
      api[name] = (...a) => {
        const result = fn(...a);
        const err = gl.getError();
        if (err) pendingErrors.add(err);
        if (err && errors++ < 12) log("GL error " + err + " " + name + " " + a);
        return result;
      };
    }
  }
  return {
    api,
    get width() {
      return canvas.width;
    },
    get height() {
      return canvas.height;
    },
    resize(w, h) {
      if (canvas.width !== w) canvas.width = w;
      if (canvas.height !== h) canvas.height = h;
    },
    frame() {
      if (gl.isContextLost()) return null;
      let bitmap;
      try {
        bitmap = canvas.transferToImageBitmap();
      } catch (error) {
        if (gl.isContextLost()) return null;
        throw error;
      }
      const label = lit ? "HD-2D" : "WebGL 2";
      lit = false;
      return { bitmap, label };
    },
  };
}
