fn main() {
    println!("cargo:rerun-if-changed=icons");
    let python = if cfg!(windows) { "python" } else { "python3" };
    for path in [
        "../build-heartgold.py",
        "../../../scenario/heartgold",
        "../../../scenario/models/hgss/cycling/bridge.py",
        "../../../scenario/models/hgss/cycling/extract.py",
        "../../../scenario/music/import_hgss.py",
        "../../../scenario/casino/import_hg.py",
        "../../../aletheia/tools/assets/lz11.py",
        "../../../aletheia/tools/assets/narc.py",
        "../../../kenon/core/src",
        "../../../kenon/Cargo.lock",
        "../../../maps/plans",
        "../../../maps/badges.py",
    ] {
        println!("cargo:rerun-if-changed={path}");
    }
    let status = std::process::Command::new(python)
        .arg("../build-heartgold.py")
        .status()
        .expect("Building the HeartGold converter requires Python 3.10+");
    assert!(status.success(), "Failed to build the HeartGold converter");
    tauri_build::build()
}
