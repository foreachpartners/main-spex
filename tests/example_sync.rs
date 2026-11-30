use std::collections::{BTreeMap, BTreeSet};
use std::fs;
use std::path::Path;
use std::process::Command;

use ignore::WalkBuilder;

const EXAMPLE_DIR: &str = "examples/shopping-notes";
const EXAMPLE_SPEX_PACKAGE: &str = "shopping-notes-spex";

fn tracked_files(root: &Path) -> BTreeMap<String, Vec<u8>> {
    WalkBuilder::new(root)
        .hidden(false)
        .require_git(false)
        .build()
        .map(|entry| entry.expect("walk example"))
        .filter(|entry| entry.file_type().is_some_and(|kind| kind.is_file()))
        .map(|entry| {
            let relative = entry.path().strip_prefix(root).expect("relative path");
            let content = fs::read(entry.path()).expect("read example file");
            (relative.to_string_lossy().into_owned(), content)
        })
        .collect()
}

fn write_files(root: &Path, files: &BTreeMap<String, Vec<u8>>) {
    for (relative, content) in files {
        let path = root.join(relative);
        fs::create_dir_all(path.parent().expect("parent dir")).expect("create dir");
        fs::write(path, content).expect("write file");
    }
}

#[test]
fn example_matches_what_spex_update_writes() {
    let example = Path::new(env!("CARGO_MANIFEST_DIR")).join(EXAMPLE_DIR);
    let before = tracked_files(&example);
    let temp_dir = tempfile::tempdir().expect("create temp dir");
    write_files(temp_dir.path(), &before);

    let output = Command::new(env!("CARGO_BIN_EXE_spex"))
        .arg("update")
        .current_dir(temp_dir.path().join(EXAMPLE_SPEX_PACKAGE))
        .output()
        .expect("run spex update");
    assert!(
        output.status.success(),
        "spex update failed: {}",
        String::from_utf8_lossy(&output.stderr)
    );

    let after = tracked_files(temp_dir.path());
    let paths: BTreeSet<&String> = before.keys().chain(after.keys()).collect();
    let changed: Vec<&String> = paths
        .into_iter()
        .filter(|path| before.get(*path) != after.get(*path))
        .collect();
    assert!(
        changed.is_empty(),
        "{EXAMPLE_DIR} is out of sync with templates, run `just sync-example`; changed: {changed:#?}"
    );
}
