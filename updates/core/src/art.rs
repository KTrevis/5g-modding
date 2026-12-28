//! Decode original artwork for the sandbox. Never expose a filesystem to WASM.
use super::*;
use serde_json::Value;

pub(super) fn decode(name: &str, data: Vec<u8>) -> Result<Vec<u8>> {
    if name.ends_with(".png") {
        let mut decoder = png::Decoder::new(Cursor::new(data));
        decoder.set_transformations(png::Transformations::EXPAND | png::Transformations::STRIP_16);
        let mut reader = decoder.read_info()?;
        ensure!(reader.output_buffer_size() <= 16 << 20, "oversize PNG");
        let mut rgba = vec![0; reader.output_buffer_size()];
        let frame = reader.next_frame(&mut rgba)?;
        ensure!(frame.color_type == png::ColorType::Rgba, "expected RGBA");
        Ok(rgba)
    } else if name.ends_with(".glb") {
        mesh(&data)
    } else {
        Ok(data)
    }
}

fn num(v: &Value) -> Result<usize> {
    Ok(v.as_u64().context("missing GLB field")?.try_into()?)
}

fn offset(v: &Value) -> Result<usize> {
    if v.is_null() {
        Ok(0)
    } else {
        num(v)
    }
}

fn mesh(data: &[u8]) -> Result<Vec<u8>> {
    ensure!(data.len() >= 28 && &data[..4] == b"glTF", "invalid GLB");
    let len = models::number(&data[12..]);
    ensure!(len <= data.len() - 28, "truncated GLB");
    let model: Value = serde_json::from_slice(&data[20..20 + len])?;
    let bin = &data[28 + len..];
    let read = |id: &Value, kind: u32, stride: usize| -> Result<&[u8]> {
        let a = &model["accessors"][num(id)?];
        let view = &model["bufferViews"][num(&a["bufferView"])?];
        ensure!(
            a["componentType"] == kind
                && (view["byteStride"].is_null() || view["byteStride"] == stride),
            "unsupported GLB layout"
        );
        let start = offset(&view["byteOffset"])?
            .checked_add(offset(&a["byteOffset"])?)
            .context("GLB offset")?;
        let size = num(&a["count"])?.checked_mul(stride).context("GLB count")?;
        bin.get(start..)
            .and_then(|b| b.get(..size))
            .context("invalid GLB view")
    };
    let mut out = Vec::new();
    for part in model["meshes"][0]["primitives"]
        .as_array()
        .context("missing primitives")?
    {
        let pos = read(&part["attributes"]["POSITION"], 5126, 12)?;
        let rgb = read(&part["attributes"]["COLOR_0"], 5126, 12)?;
        let ids = read(&part["indices"], 5123, 2)?;
        ensure!(
            pos.len() == rgb.len() && out.len() + pos.len() * 2 + ids.len() + 12 <= 16 << 20,
            "invalid GLB primitive"
        );
        for value in [pos.len() / 12, ids.len() / 2, num(&part["material"])?] {
            out.extend(u32::try_from(value)?.to_le_bytes());
        }
        for (xyz, color) in pos.as_chunks::<12>().0.iter().zip(rgb.as_chunks::<12>().0) {
            out.extend(xyz);
            out.extend(color);
        }
        out.extend(ids);
    }
    Ok(out)
}
