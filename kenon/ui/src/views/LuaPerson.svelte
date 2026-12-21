<script module lang="ts">
  export interface LuaPerson {
    id: string;
    zone: number;
    x: number;
    z: number;
    dir: number;
    sprite: number;
    behavior: string;
    radius: number;
    text?: string;
    name?: string;
    class?: number;
    range?: number;
    before?: string;
    defeat?: string;
    after?: string;
    party?: number[][];
  }
</script>

<script lang="ts">
  import { onMount } from "svelte";
  import SearchSelect from "morphe/SearchSelect.svelte";
  import { FACING } from "../lib/fieldnames";
  import { enumValues } from "../lib/tables";
  import { speciesIcon, trainerClassIcon } from "../lib/icons.svelte";

  let { initial, isNew, spriteOf, codes, onSave, onClose }: {
    initial: LuaPerson;
    isNew: boolean;
    spriteOf: (code: number, dir?: number) => string | null;
    codes: number[];
    onSave: (value: LuaPerson | null) => Promise<void>;
    onClose: () => void;
  } = $props();

  const newMember = () => [16, 5, 51, 33, 0, 0, 0];
  const draft = (p: LuaPerson) => ({
    ...p, trainer: !!p.party, text: p.text ?? "", name: p.name ?? "", class: p.class ?? 2,
    range: p.range ?? 3, before: p.before ?? "", defeat: p.defeat ?? "", after: p.after ?? "",
    party: p.party?.map((row) => row.slice()) ?? [newMember()],
  });
  // svelte-ignore state_referenced_locally
  let person = $state(draft(initial));
  let dialog: HTMLDialogElement;
  let saving = $state(false);
  let picking = $state(false);
  let removing = $state(false);
  let error = $state("");
  type Options = [number, string][];
  let species = $state<Options>([]);
  let abilities = $state<Options>([]);
  let moves = $state<Options>([]);
  let classes = $state<Options>([]);
  const options = (names: string[], max: number): Options =>
    names.slice(0, max + 1).map((name, i) => [i, name || `#${i}`] as [number, string]).slice(1);
  onMount(() => {
    dialog.showModal();
    enumValues("species").then((names) => (species = options(names, 649)));
    enumValues("ability").then((names) => (abilities = options(names, 164)));
    enumValues("move").then((names) => (moves = options(names, 559)));
    // Boss and rival classes require dedicated introductions and party sizes.
    enumValues("trainerClass").then((names) => (classes = options(names, 104)
      .filter(([id]) => ![11, 19, 20, 21, 22, 23, 54, 78, 79, 80, 81, 103, 104].includes(id))));
  });
  const optionalMoves = $derived<Options>([[0, "None"], ...moves]);

  async function save(remove = false) {
    if (saving) return;
    if (!remove) {
      for (const input of dialog.querySelectorAll("input")) {
        if (!input.reportValidity()) return;
      }
    }
    saving = true;
    error = "";
    try {
      const { id, zone, x, z, dir, sprite, behavior, radius, trainer, text, name, range, before, defeat, after, party } = person;
      const base = { id, zone, x, z, dir, sprite, radius };
      const next = trainer
        ? { ...base, behavior: "still", name, class: person.class, range, before, defeat, after, party }
        : { ...base, behavior, text };
      await onSave(remove ? null : next);
      dialog.close();
    } catch (e) {
      error = String(e);
    } finally {
      saving = false;
    }
  }
</script>

<dialog class="window" bind:this={dialog} onclose={onClose} oncancel={(e) => { if (saving) e.preventDefault(); }} aria-label="Lua person">
  <header>
    <h2>{isNew ? "Add" : "Edit"} Lua person</h2>
    <span class="muted">Map {person.zone} · {person.x}, {person.z}</span>
  </header>
  <div class="body">
    <div class="row">
      <button class="look" aria-expanded={picking} onclick={() => (picking = !picking)}>
        {#if spriteOf(person.sprite, person.dir)}
          <img src={spriteOf(person.sprite, person.dir)} alt="" />
        {/if}
        Character {person.sprite}
      </button>
      <label>Facing<select bind:value={person.dir}>
        {#each FACING as d, i}<option value={i}>{d}</option>{/each}
      </select></label>
      <label>Role<select bind:value={person.trainer}>
        <option value={false}>Resident</option><option value={true}>Trainer</option>
      </select></label>
    </div>
    {#if picking}
      <div class="sprites">
        {#each codes as code}
          {#if spriteOf(code)}
            <button title="Character {code}" class:primary={person.sprite === code} onclick={() => { person.sprite = code; picking = false; }}>
              <img src={spriteOf(code)} alt="Character {code}" loading="lazy" />
            </button>
          {/if}
        {/each}
      </div>
    {/if}
    {#if !person.trainer}
      <div class="row">
        <label>Movement<select bind:value={person.behavior}>
          <option value="still">Stand still</option><option value="turn">Turn in place</option>
          <option value="horizontal">Walk left and right</option><option value="vertical">Walk up and down</option>
          <option value="wander">Wander</option>
        </select></label>
        {#if !["still","turn"].includes(person.behavior)}
          <label>Radius (tiles)<input required type="number" min="1" max="4" bind:value={person.radius} /></label>
        {/if}
      </div>
      <label>Dialogue<textarea rows="4" bind:value={person.text}></textarea></label>
    {:else}
      <div class="row">
        <label>Name<input required maxlength="15" bind:value={person.name} /></label>
        <div>Class<SearchSelect label="Trainer class" options={classes} icon={trainerClassIcon} bind:value={person.class} /></div>
        <label>Sight (0 = talk only)<input required type="number" min="0" max="255" bind:value={person.range} /></label>
      </div>
      <label>Before battle<textarea rows="2" bind:value={person.before}></textarea></label>
      <label>On defeat<textarea rows="2" maxlength="127" bind:value={person.defeat}></textarea></label>
      <label>When spoken to later<textarea rows="2" bind:value={person.after}></textarea></label>
      <h3>Party · {person.party.length} / 6</h3>
      {#each person.party as mon, i}
        <section>
          <div class="row">
            <div>Pokémon {i + 1}<SearchSelect label="Species {i + 1}" icon={speciesIcon} options={species} bind:value={mon[0]} /></div>
            <label>Level<input required type="number" min="1" max="100" bind:value={mon[1]} /></label>
            <div>Ability<SearchSelect label="Ability {i + 1}" options={abilities} bind:value={mon[2]} /></div>
            <button disabled={person.party.length === 1} onclick={() => person.party.splice(i, 1)}>Remove</button>
          </div>
          <div class="attacks">
            {#each [3,4,5,6] as slot}
              <SearchSelect label="Move {slot - 2} of Pokémon {i + 1}" options={slot === 3 ? moves : optionalMoves} bind:value={mon[slot]} />
            {/each}
          </div>
        </section>
      {/each}
      <button disabled={person.party.length >= 6} onclick={() => person.party.push(newMember())}>Add Pokémon</button>
    {/if}
    <small class="muted">{person.id} · kenon_npcs.lua</small>
  </div>
  {#if error}<p class="bad" role="alert">{error}</p>{/if}
  <footer>
    {#if removing}
      <span>Delete this person?</span>
      <button onclick={() => (removing = false)}>Keep</button>
      <button disabled={saving} onclick={() => save(true)}>Delete</button>
    {:else}
      {#if !isNew}<button disabled={saving} onclick={() => (removing = true)}>Delete…</button>{/if}
      <div class="spacer"></div>
      <button disabled={saving} onclick={() => dialog.close()}>Cancel</button>
      <button class="primary" disabled={saving} onclick={() => save()}>Save</button>
    {/if}
  </footer>
</dialog>

<style>
  dialog[open] { display: flex; flex-direction: column; width: min(42rem, 92vw); max-height: 88vh; gap: .8rem; padding: 1rem; }
  header, footer, .row, .look { display: flex; gap: .75rem; align-items: center; }
  header { justify-content: space-between; }
  footer { justify-content: flex-end; }
  h2, h3, p { margin: 0; }
  .body { display: grid; gap: .75rem; overflow-y: auto; padding: .3rem; }
  .row { align-items: end; flex-wrap: wrap; }
  label, .row > div { display: grid; gap: .25rem; flex: 1; min-width: 7rem; }
  input, textarea { min-width: 0; }
  textarea { resize: vertical; }
  .sprites, .attacks { display: grid; gap: .4rem; grid-template-columns: repeat(auto-fill, minmax(3rem, 1fr)); }
  .sprites { overflow-y: auto; max-height: 12rem; }
  .sprites button { padding: .25rem; }
  img { image-rendering: pixelated; width: 32px; height: 32px; }
  section { border-top: 1px solid var(--outline); padding-top: .6rem; }
  .attacks { grid-template-columns: repeat(2, minmax(0, 1fr)); margin-top: .6rem; }
  .spacer { flex: 1; }
</style>
