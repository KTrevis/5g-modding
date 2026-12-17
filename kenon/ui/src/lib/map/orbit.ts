import * as T from "three";
import { OrbitControls } from "three/addons/controls/OrbitControls.js";
type Mesh = {
  ground: boolean;
  texture: number | null;
  repeat: boolean[];
  flip: boolean[];
  alpha: number;
  points: number[][];
};
export type View = { focus?: [number, number] | null; meshes: Mesh[]; textures: [number, number, string][] };
type Rect = { x: number; z: number; w: number; h: number };

export function viewport(
  canvas: HTMLCanvasElement,
  data: View,
  width: number,
  height: number,
  onZoom: (zoom: number) => void,
) {
  const renderer = new T.WebGLRenderer({ canvas, antialias: true, alpha: true });
  renderer.setPixelRatio(Math.min(window.devicePixelRatio, 2));
  const scene = new T.Scene();
  const camera = new T.PerspectiveCamera(42, 1, 0.1, 4096);
  const stage = canvas.parentElement!;
  const controls = new OrbitControls(camera, stage);
  controls.mouseButtons = { LEFT: null, MIDDLE: T.MOUSE.PAN, RIGHT: null };
  controls.enableRotate = false;
  controls.minDistance = 1;
  const focus = data.focus;
  controls.enablePan = !focus;
  if (focus) controls.maxPolarAngle = Math.PI / 2 - 0.02;
  const offset = new T.Vector3();
  const angles = new T.Spherical();
  let drag: { id: number; x: number; y: number } | null = null;
  function beginLook(e: PointerEvent) {
    if (e.button !== 2) return;
    stage.setPointerCapture(e.pointerId);
    drag = { id: e.pointerId, x: e.clientX, y: e.clientY };
  }
  function look(e: PointerEvent) {
    if (!drag || drag.id !== e.pointerId) return;
    if (!(e.buttons & 2)) return endLook();
    const radians = Math.PI / Math.max(1, canvas.clientHeight);
    angles.setFromVector3(offset.subVectors(camera.position, controls.target));
    angles.theta -= (e.clientX - drag.x) * radians;
    angles.phi = T.MathUtils.clamp(angles.phi - (e.clientY - drag.y) * radians, 0.01, Math.PI - 0.01);
    drag.x = e.clientX;
    drag.y = e.clientY;
    if (focus) camera.position.copy(controls.target).add(offset.setFromSpherical(angles));
    else controls.target.copy(camera.position).sub(offset.setFromSpherical(angles));
    controls.update();
  }
  function endLook() {
    drag = null;
  }
  const listeners = new AbortController();
  const options = { signal: listeners.signal };
  stage.addEventListener("pointerdown", beginLook, options);
  stage.addEventListener("pointermove", look, options);
  stage.addEventListener("pointerup", endLook, options);
  stage.addEventListener("lostpointercapture", endLook, options);
  window.addEventListener("blur", endLook, options);
  const draw = () => renderer.render(scene, camera);
  const ground = new T.Group(),
    objects = new T.Group();
  scene.add(ground, objects);
  const selection = new T.Vector4();
  const grid = { value: true };
  const paint = new T.DataTexture(new Uint8Array(width * height * 4), width, height);
  const materials: T.MeshBasicMaterial[] = [];
  const accent = new T.Color(getComputedStyle(canvas).getPropertyValue("--accent").trim());
  function material(mesh: Mesh) {
    let map = null;
    if (mesh.texture !== null) {
      const [w, h, bytes] = data.textures[mesh.texture];
      map = new T.DataTexture(
        Uint8Array.from(atob(bytes), (c) => c.charCodeAt(0)),
        w,
        h,
      );
      const wrap = (axis: number) =>
        !mesh.repeat[axis] ? T.ClampToEdgeWrapping : mesh.flip[axis] ? T.MirroredRepeatWrapping : T.RepeatWrapping;
      map.wrapS = wrap(0);
      map.wrapT = wrap(1);
      map.colorSpace = T.SRGBColorSpace;
      map.needsUpdate = true;
    }
    const alpha = mesh.alpha / 31;
    const mat = new T.MeshBasicMaterial({
      map,
      vertexColors: true,
      side: T.DoubleSide,
      opacity: alpha,
      transparent: alpha < 1,
      alphaTest: 0.02,
    });
    if (mesh.ground)
      mat.onBeforeCompile = (shader) => {
        shader.uniforms.selection = { value: selection };
        shader.uniforms.accent = { value: accent };
        shader.uniforms.gridEnabled = grid;
        shader.uniforms.paint = { value: paint };
        shader.vertexShader =
          "varying vec2 tile;\n" +
          shader.vertexShader.replace("#include <begin_vertex>", "#include <begin_vertex>\n tile = position.xz;");
        shader.fragmentShader =
          "varying vec2 tile; uniform vec4 selection; uniform vec3 accent; uniform bool gridEnabled; uniform sampler2D paint;\n" +
          shader.fragmentShader.replace(
            "#include <opaque_fragment>",
            `
          vec2 d = abs(fract(tile - 0.5) - 0.5) / max(fwidth(tile), vec2(0.0001));
          vec4 tint = texture2D(paint,tile / vec2(${width}.0,${height}.0));
          outgoingLight = mix(outgoingLight,tint.rgb,tint.a);
          if(gridEnabled && min(d.x,d.y)<0.6) outgoingLight *= 0.58;
          if(all(greaterThanEqual(tile,selection.xy)) && all(lessThan(tile,selection.zw)))
            outgoingLight=mix(outgoingLight,accent,0.45);
          #include <opaque_fragment>`,
          );
      };
    materials.push(mat);
    return mat;
  }
  const color = new T.Color();
  for (const mesh of data.meshes) {
    const mat = material(mesh);
    const geo = new T.BufferGeometry();
    const { width: w, height: h } = mat.map?.image ?? { width: 1, height: 1 };
    const positions: number[] = [],
      uv: number[] = [],
      colors: number[] = [];
    for (const [x, y, z, u, v, r, g, b] of mesh.points) {
      positions.push(x, y, z);
      uv.push(u / w, v / h);
      color.setRGB(r, g, b, T.SRGBColorSpace);
      colors.push(color.r, color.g, color.b);
    }
    geo.setAttribute("position", new T.Float32BufferAttribute(positions, 3));
    geo.setAttribute("uv", new T.Float32BufferAttribute(uv, 2));
    geo.setAttribute("color", new T.Float32BufferAttribute(colors, 3));
    (mesh.ground ? ground : objects).add(new T.Mesh(geo, mat));
  }
  function clear(group: T.Group) {
    group.children.forEach((o) => (o as T.Mesh).geometry.dispose());
    group.clear();
  }
  // Translate the orbit pivot with the camera. Forward follows the current
  // heading on the ground, independently of the camera's pitch.
  const held = new Set<string>();
  const motion = new T.Vector3();
  let animation = 0;
  let previous = 0;

  function move(now: number) {
    const elapsed = Math.min(0.05, Math.max(0, now - previous) / 1000);
    previous = now;
    const down = (...keys: string[]) => Number(keys.some((key) => held.has(key)));
    const right = down("d", "arrowright") - down("a", "arrowleft");
    const back = down("s", "arrowdown") - down("w", "arrowup");
    const up = down("q", "pageup") - down("e", "pagedown");
    const speed = T.MathUtils.clamp(controls.getDistance() * 0.4, 3, 60);
    if (focus) {
      angles.setFromVector3(offset.subVectors(camera.position, controls.target));
      angles.theta += right * elapsed;
      angles.phi = T.MathUtils.clamp(angles.phi - up * elapsed, 0.01, controls.maxPolarAngle);
      angles.radius = Math.max(controls.minDistance, angles.radius + speed * back * elapsed);
      camera.position.copy(controls.target).add(offset.setFromSpherical(angles));
    } else {
      motion.set(right, up, back).normalize().applyAxisAngle(camera.up, controls.getAzimuthalAngle());
      motion.multiplyScalar(speed * elapsed);
      camera.position.add(motion);
      controls.target.add(motion);
    }
    controls.update();
    animation = requestAnimationFrame(move);
  }

  function stop() {
    held.clear();
    cancelAnimationFrame(animation);
    animation = 0;
  }

  function key(e: KeyboardEvent) {
    const k = e.key.toLowerCase();
    if (e.type === "keyup") {
      held.delete(k);
      if (!held.size) stop();
      return false;
    }
    if (e.ctrlKey || e.metaKey || e.altKey || e.isComposing || e.defaultPrevented) return false;
    if (!["w", "a", "s", "d", "q", "e", "arrowup", "arrowdown", "arrowleft", "arrowright", "pageup", "pagedown"].includes(k)) return false;
    e.preventDefault();
    held.add(k);
    if (!animation) {
      const now = performance.now();
      previous = now - 1000 / 60;
      move(now);
    }
    return true;
  }

  let initialDistance = 1;
  function frame() {
    stop();
    initialDistance = Math.max(height, width / camera.aspect) * 1.6;
    if (focus) controls.target.set(focus[0], 9, focus[1]);
    else controls.target.set(width / 2, 0, height / 2);
    camera.position.copy(controls.target).add(new T.Vector3(...(focus ? [0.45, 0.75, 1] : [0, 1, 0.85])).normalize().multiplyScalar(initialDistance));
    controls.update();
  }
  function resize() {
    const w = canvas.clientWidth,
      h = canvas.clientHeight;
    if (!w || !h) return;
    renderer.setSize(w, h, false);
    camera.aspect = w / h;
    camera.updateProjectionMatrix();
    draw();
  }
  const observer = new ResizeObserver(resize);
  observer.observe(canvas);
  controls.addEventListener("change", () => {
    onZoom(Math.round((100 * initialDistance) / controls.getDistance()));
    draw();
  });
  resize();
  frame();
  const ray = new T.Raycaster();
  return {
    frame,
    pose: () => ({ eye: camera.position.clone(), target: controls.target.clone() }),
    restore(pose: { eye: T.Vector3; target: T.Vector3 }) {
      if (focus && !controls.target.equals(pose.target)) return;
      camera.position.copy(pose.eye);
      controls.target.copy(pose.target);
      controls.update();
      draw();
    },
    key,
    stop,
    zoom(factor: number) {
      camera.position.sub(controls.target).divideScalar(factor).add(controls.target);
      controls.update();
    },
    pick(e: MouseEvent) {
      const box = canvas.getBoundingClientRect();
      ray.setFromCamera(
        new T.Vector2(((e.clientX - box.left) * 2) / box.width - 1, 1 - ((e.clientY - box.top) * 2) / box.height),
        camera,
      );
      const p = ray.intersectObjects(ground.children, false)[0]?.point;
      return p ? { x: Math.floor(p.x), z: Math.floor(p.z) } : null;
    },
    display(showGrid: boolean, props: boolean, rect: Rect | null) {
      grid.value = showGrid;
      objects.visible = props;
      if (rect) selection.set(rect.x, rect.z, rect.x + rect.w, rect.z + rect.h);
      else selection.set(0, 0, 0, 0);
      draw();
    },
    overlay(pixels: Uint8Array) {
      paint.image.data.set(pixels);
      paint.needsUpdate = true;
      draw();
    },
    dispose() {
      stop();
      observer.disconnect();
      listeners.abort();
      controls.dispose();
      clear(ground);
      clear(objects);
      materials.forEach((m) => {
        m.map?.dispose();
        m.dispose();
      });
      paint.dispose();
      renderer.dispose();
    },
  };
}
