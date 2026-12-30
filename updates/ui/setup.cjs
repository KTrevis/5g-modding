// Read the same slot list that kanto_ui.c includes at compile time.
module.exports = function parseSetup(source) {
  const slots = []
  const rows = {}
  for (const line of source.split(/\r?\n/)) {
    if (!line || line.startsWith('//')) continue
    const row = /^K5_ROW\((\w+), (\d+)\)$/.exec(line)
    if (row) {
      rows[row[1]] = Number(row[2])
      continue
    }
    const slot = /^K5_SLOT\((.*)\)$/.exec(line)
    if (!slot) throw Error('Invalid launcher definition: ' + line)
    const [id, title, region, x, y, pick] = JSON.parse('[' + slot[1] + ']')
    slots.push({ id, title, region, x, y, pick })
  }
  return { slots, rows }
}
