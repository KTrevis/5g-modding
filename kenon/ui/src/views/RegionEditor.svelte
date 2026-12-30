<script lang="ts">
  import { onMount } from "svelte";
  import { invoke } from "@tauri-apps/api/core";
  import SearchSelect from "morphe/SearchSelect.svelte";

  type Point = [number, number];
  type Position = Point | number;
  type Marker = { zone: number; at: Position; outdoor?: boolean };
  type Zone = { zone: number; name: string; doors: [number, number, number][] };
  type Arrival = { zone: number; building: number; name: string; bit: number };
  type Region = { id: string; start_zone?: number; markers: Marker[]; roads: Position[][]; arrivals: Arrival[] };

  let { onClose }: { onClose: () => void } = $props();
  let dialog: HTMLDialogElement;
  let canvas = $state<HTMLCanvasElement>();
  let map = $state<Region>();
  let zones = $state<Zone[]>([]);
  let original = "";
  let error = $state("");
  let saveError = $state("");
  let saving = $state(false);
  let mode = $state<"places" | "roads">("places");
  let zone = $state(0);
  let roadIndex = $state(0);
  let vertex = $state(0);
  let dragging = $state(false);
  let version = 0;
  const marker = $derived(map?.markers.find((m) => m.zone === zone));
  const arrival = $derived(map?.arrivals.find((a) => a.zone === zone));
  const selectedZone = $derived(zones.find((z) => z.zone === zone));
  const road = $derived(map?.roads[roadIndex]);
  const position = $derived(mode === "places" ? marker?.at : road?.[vertex]);
  const coords = $derived(position === undefined ? undefined : resolve(position));
  const label = (id: number) => id + " · " + (zones.find((z) => z.zone === id)?.name ?? "?");

  function resolve(p: Position): Point {
    const seen = new Set<number>();
    while (typeof p === "number") {
      if (seen.has(p)) return [0, 0];
      seen.add(p);
      p = map?.markers.find((m) => m.zone === p)?.at ?? [0, 0];
    }
    return p;
  }

  onMount(() => {
    dialog.showModal();
    invoke<[string, Zone[]]>("geography_open").then(([source, list]) => {
      original = source;
      zones = list.sort((a, b) => a.zone - b.zone);
      const data: Region = JSON.parse(source);
      zone = data.markers[0]?.zone ?? zones[0].zone;
      map = data;
    }).catch((e) => error = String(e));
  });

  // One line per marker keeps edits reviewable and preserves the decorative layers.
  function serialize(data: Region) {
    return "{\n" + Object.entries(data).map(([key, value]) => {
      const field = "  " + JSON.stringify(key) + ": ";
      return field + (Array.isArray(value)
        ? "[\n" + value.map((v) => "    " + JSON.stringify(v)).join(",\n") + "\n  ]"
        : JSON.stringify(value));
    }).join(",\n") + "\n}\n";
  }

  async function render(source: string, token: number, save = false) {
    try {
      const pixels = await invoke<ArrayBuffer>("geography_render", { source, previous: save ? original : null });
      if (save) return onClose();
      if (token !== version || !canvas) return;
      const image = new ImageData(new Uint8ClampedArray(pixels), 256, 168);
      canvas.getContext("2d")?.putImageData(image, 0, 0);
      error = "";
    } catch (e) {
      if (save) saveError = String(e);
      else if (token === version) error = String(e);
    } finally {
      if (save) saving = false;
    }
  }

  $effect(() => {
    if (!map || dragging || saving) return;
    const source = serialize(map);
    const token = ++version;
    const timeout = setTimeout(() => render(source, token), 140);
    return () => clearTimeout(timeout);
  });

  function move(p: Position) {
    if (mode === "places" && marker) marker.at = p;
    if (mode === "roads" && road) road[vertex] = p;
  }

  function pointer(e: MouseEvent) {
    if (!canvas) return;
    const r = canvas.getBoundingClientRect();
    const x = Math.max(0, Math.min(255, Math.round((e.clientX-r.left)*256/r.width)));
    const y = Math.max(0, Math.min(167, Math.round((e.clientY-r.top)*168/r.height)));
    if (mode === "places" && !marker) map?.markers.push({zone, at:[x,y]});
    else move([x,y]);
  }

  function start(e: PointerEvent, index: number) {
    if (mode === "places") zone = index;
    else vertex = index;
    const button = e.currentTarget as HTMLButtonElement;
    button.setPointerCapture(e.pointerId);
    dragging = true;
  }

  function addArrival() {
    if (!map || !selectedZone?.doors.length) return;
    let bit = 1;
    while (map.arrivals.some((a) => a.bit === bit)) bit *= 2;
    map.arrivals.push({zone, building: selectedZone.doors[0][0], name: selectedZone.name, bit});
  }

  function insertPoint() {
    if (!road || !coords) return;
    const next = road[vertex+1];
    const [x,y] = next === undefined ? [coords[0]+8, coords[1]] : resolve(next);
    road.splice(vertex+1, 0, [Math.round((coords[0]+x)/2), Math.round((coords[1]+y)/2)]);
    vertex++;
  }
</script>

<dialog bind:this={dialog} oncancel={(e) => { e.preventDefault(); if (!saving) onClose(); }}>
  <header>
    <h2>Regional map · {map?.id ?? ""}</h2>
    <button class="quiet" disabled={saving} onclick={onClose}>Cancel</button>
    <button disabled={saving || !map} onclick={() => {
      if (map) { saveError = ""; saving = true; render(serialize(map), ++version, true); }
    }}>Save region</button>
  </header>
  {#if saveError || error}<p class="bad">{saveError || error}</p>{/if}
  {#if map}
    <section inert={saving}>
      <div>
        <div class="surface">
          <canvas bind:this={canvas} width="256" height="168"></canvas>
          <button class="place" aria-label="Move selection here" onclick={pointer}></button>
          {#each (mode === "places" ? map.markers.filter((m) => typeof m.at !== "number" || m.zone === zone)
                    : (road ?? []).map((at, i) => ({zone:i, at}))) as m (m.zone)}
            {@const xy = resolve(m.at)}
            <button class="pin" class:current={m.zone === (mode === "places" ? zone : vertex)}
              title={mode === "places" ? label(m.zone) : "Vertex " + (m.zone+1)}
              style:left={xy[0]/256*100+"%"} style:top={xy[1]/168*100+"%"}
              onpointerdown={(e) => start(e,m.zone)}
              onpointermove={(e) => { if (dragging && (e.currentTarget as HTMLElement).hasPointerCapture(e.pointerId)) pointer(e); }}
              onlostpointercapture={() => dragging = false}
              onclick={() => { if (mode === "places") zone = m.zone; else vertex = m.zone; }}
            ></button>
          {/each}
        </div>
        <p class="muted">Drag a handle or click to place the selection. Moving a linked point detaches it from its zone.</p>
      </div>
      <aside>
        <div class="row">
          <button aria-pressed={mode === "places"} onclick={() => mode = "places"}>Places</button>
          <button aria-pressed={mode === "roads"} onclick={() => mode = "roads"}>Roads</button>
        </div>
        {#if mode === "places"}
          <SearchSelect label="Zone" value={zone}
            options={zones.map((z): [number,string] => [z.zone, label(z.zone)])} onchange={(id) => zone = id} />
          {#if !marker}<p class="muted">Click the map to add this zone.</p>{/if}
        {:else}
          <div class="row">
            <select aria-label="Road" value={roadIndex} onchange={(e) => { roadIndex = Number(e.currentTarget.value); vertex = 0; }}>
              {#each map.roads as _, i}<option value={i}>Road {i+1}</option>{/each}
            </select>
            <button onclick={() => { if (map) { roadIndex = map.roads.push([[110,80],[145,80]])-1; vertex = 0; } }}>New road</button>
          </div>
          {#if road}
            <div class="row">
              <select aria-label="Vertex" bind:value={vertex}>
                {#each road as _, i}<option value={i}>Vertex {i+1}</option>{/each}
              </select>
              <button onclick={insertPoint}>Insert after</button>
            </div>
            <button class="quiet" onclick={() => {
              if (road.length > 2) { road.splice(vertex, 1); vertex = Math.max(0,vertex-1); }
              else { map?.roads.splice(roadIndex, 1); roadIndex = vertex = 0; }
            }}>{road.length > 2 ? "Delete vertex" : "Delete road"}</button>
          {/if}
        {/if}
        {#if coords}
          <div class="row">
            <label>X <input type="number" min="0" max="255" value={coords[0]} onchange={(e) => move([e.currentTarget.valueAsNumber,coords[1]])} /></label>
            <label>Y <input type="number" min="0" max="167" value={coords[1]} onchange={(e) => move([coords[0],e.currentTarget.valueAsNumber])} /></label>
          </div>
          <label>Anchor
            <select value={typeof position === "number" ? position : -1}
              onchange={(e) => move(Number(e.currentTarget.value) < 0 ? [...coords] : Number(e.currentTarget.value))}>
              <option value={-1}>Fixed coordinates</option>
              {#each map.markers.filter((m) => (mode === "roads" || m.zone !== zone) && (typeof m.at !== "number" || m.zone === position)) as m}
                <option value={m.zone}>{label(m.zone)}</option>
              {/each}
            </select>
          </label>
        {/if}
        {#if mode === "places" && marker}
          <label><input type="checkbox" checked={!!arrival || !!marker.outdoor} disabled={!!arrival}
            onchange={(e) => marker.outdoor = e.currentTarget.checked} /> Allow Fly outdoors</label>
          {#if arrival}
            <label>Fly destination <input bind:value={arrival.name} /></label>
            <label>Arrival building
              <select bind:value={arrival.building}>
                {#each selectedZone?.doors ?? [] as [target,x,y]}<option value={target}>{label(target)} ({x}, {y})</option>{/each}
              </select>
            </label>
            <span class="muted">Visit bit {arrival.bit} · lands one tile south of the door</span>
            {#if zone === map.start_zone}
              <span class="muted">Starting town · always visited</span>
            {:else}
              <button class="quiet" onclick={() => { if (map) map.arrivals = map.arrivals.filter((a) => a.zone !== zone); }}>Remove destination</button>
            {/if}
          {:else}
            <button disabled={!selectedZone?.doors.length} onclick={addArrival}>Add Fly destination</button>
            <button class="quiet" onclick={() => { if (map) map.markers = map.markers.filter((m) => m.zone !== zone); }}>Remove marker</button>
          {/if}
        {/if}
      </aside>
    </section>
  {/if}
</dialog>

<style>
  dialog { width: min(96vw, 78rem); max-height: 94vh; padding: 1.2rem; color: inherit; background: var(--panel, #192735); border: 2px solid var(--outline); border-radius: var(--radius-s); }
  dialog::backdrop { background: #000a; }
  header, .row { display: flex; align-items: center; gap: .6rem; }
  h2 { margin: 0 auto 0 0; }
  section { display: grid; grid-template-columns: minmax(0,1fr) 19rem; gap: 1.2rem; margin-top: 1rem; }
  aside { display: flex; flex-direction: column; min-width: 0; gap: .8rem; }
  select, input:not([type="checkbox"]) { max-width: 100%; min-width: 0; padding: .35rem; }
  aside > label > select, aside > label > input:not([type="checkbox"]) { display:block; width:100%; margin-top:.3rem; }
  input[type="number"] { width:5rem; }
  [aria-pressed="true"] { border-color:var(--gold); }
  .surface { position:relative; touch-action:none; }
  canvas { width:100%; display:block; image-rendering:pixelated; }
  .place, .pin { position:absolute; border:0; background:transparent; padding:0; box-shadow:none; min-width:0; min-height:0; }
  .place { inset:0; width:100%; height:100%; cursor:crosshair; }
  .pin { width:12px; height:12px; margin:-6px; border:2px solid #fff; border-radius:50%; cursor:grab; box-shadow:0 0 0 1px #000; }
  .pin.current, .pin:hover { z-index:1; border-color:var(--gold); background:#18181890; outline:2px solid #222; }
</style>
