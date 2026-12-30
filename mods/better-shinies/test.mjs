// Exercise the compiled module against synthetic NCLR members, without game files.
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";

function palette(id) {
    const bytes = Buffer.alloc(72);
    bytes.write("RLCN");
    bytes.write("TTLP", 16);
    bytes.writeUInt32LE(32, 32);
    bytes.writeUInt32LE(16, 36);
    for (let i = 0; i < 16; ++i) bytes.writeUInt16LE(id * 16 + i, 40 + i * 2);
    return bytes;
}

function run(path, error) {
    const reads = new Set(), writes = new Map(), logs = [];
    const memory = () => Buffer.from(instance.exports.memory.buffer);
    function species(ptr, member) {
        assert.equal(memory().toString("ascii", ptr, ptr + 8), "a/0/0/4\0");
        assert.equal(member % 20, 19);
        return (member - 19) / 20;
    }
    const instance = new WebAssembly.Instance(new WebAssembly.Module(readFileSync(path)), {
        eidos: {
            vfs_member_get(ptr, member, out, size) {
                const id = species(ptr, member);
                assert.equal(writes.size, 0);
                assert(!reads.has(id));
                reads.add(id);
                assert.equal(size, 72);
                palette(id).copy(memory(), out);
                if (error === "read" && id === 5) memory()[out] = 0;
                return size;
            },
            vfs_member_set(ptr, member, data, size) {
                const id = species(ptr, member);
                if (error === "write" && id === 5) return -1;
                writes.set(id, Buffer.from(memory().subarray(data, data + size)));
                return 0;
            },
            vfs_member_clear(ptr, member) {
                return Number(writes.delete(species(ptr, member)));
            },
            log(ptr, size) { logs.push(memory().toString("utf8", ptr, ptr + size)); },
        },
    });
    assert.equal(instance.exports.eidos_mod_start(), error ? -1 : 0);
    if (error) {
        assert.equal(writes.size, 0);
        assert.match(logs[0], /005/);
    }
    return writes;
}

const [, , release, full] = process.argv;
const actual = run(release);
const official = new Set([6, 10, 11, 12, 38, 129, 130, 131, 132, 151, 213, 222, 224, 225, 233, 241, 250, 251,
    258, 259, 260, 263, 264, 283, 325, 331, 332, 333, 334, 335, 369, 370, 374, 375, 376, 384]);
const ids = Array.from({length: 386}, (_, i) => i + 1);
assert.deepEqual([...actual.keys()].filter(id => id <= 386), ids.filter(id => !official.has(id)));
// Masquerain borrows Surskit’s official shiny. Surskit itself stays untouched.
const masquerain = palette(284);
for (const [slot, source] of [2, 3, 4, 5, 6, 7, 8, 3, 2, 12, 9, 10, 11].entries()) {
    masquerain.writeUInt16LE(283 * 16 + source, 42 + slot * 2);
}
assert.deepEqual(actual.get(284), masquerain);
const vulpix = palette(37);
for (const [slot, source] of [10, 11, null, 12, 13, 14, 10, 11, 6, 14, 10, 11, 12, 14].entries()) {
    if (source !== null) vulpix.writeUInt16LE(38 * 16 + source, 40 + (slot + 2) * 2);
}
assert.deepEqual(actual.get(37), vulpix);
assert.notEqual(actual.get(26).readUInt16LE(44), actual.get(26).readUInt16LE(48));
for (const [id, slot] of [[32, 11], [33, 11], [34, 12]]) {
    const blue = actual.get(id).readUInt16LE(40 + slot * 2);
    assert.equal(blue >> 10, 31);
    assert.ok((blue & 31) < 5);
}
for (const [id, start] of [[4, 6], [5, 4]]) {
    const expected = palette(id);
    [7, 8, 9, 1].forEach((slot, i) => expected.writeUInt16LE(6 * 16 + slot, 40 + 2 * (start + i)));
    assert.deepEqual(actual.get(id), expected);
}
run(release, "read");
run(release, "write");
const all = run(full);
assert.equal(all.size, 649);
for (let id = 1; id <= 649; ++id) {
    const expected = palette(id);
    expected.writeUInt16LE((id % 649 + 1) * 16 + 1, 42);
    expected.writeUInt16LE(31 + (16 << 5), 70);
    assert.deepEqual(all.get(id), expected);
}
