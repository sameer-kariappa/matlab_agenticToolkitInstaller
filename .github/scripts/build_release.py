#!/usr/bin/env python3
"""Build the two files of a release: agenticMATLAB.zip and release.json.

    python3 .github/scripts/build_release.py v0.5.0 <output folder> [<commit>]

The ZIP has the files of the commit (default HEAD) without those marked export-ignore in
.gitattributes, plus +agentSetup/release.json: the version, the commit, and the SHA-256 of
every file. agenticMATLAB_selfUpdate uses that list to know which files belong to a version.
The release.json next to the ZIP has the version, the oldest MATLAB release that can run it,
and the SHA-256 of the ZIP.

Version numbers: the first three match the MathWorks Agentic Toolkit Installer (v0.5.0);
later releases of these scripts for the same installer add a fourth (v0.5.0.1).
"""
import hashlib
import io
import json
import pathlib
import re
import subprocess
import sys
import zipfile

MINIMUM_MATLAB = "R2023a"
MANIFEST = "+agentSetup/release.json"


def git(*args):
    return subprocess.run(["git", *args], check=True, capture_output=True).stdout


def sha256(data):
    return hashlib.sha256(data).hexdigest()


def main():
    if len(sys.argv) not in (3, 4):
        sys.exit(__doc__)
    version, out = sys.argv[1], pathlib.Path(sys.argv[2])
    if not re.fullmatch(r"v\d+\.\d+\.\d+(\.\d+)?", version):
        sys.exit(f"Not a version number like v0.5.0 or v0.5.0.1: {version}")
    commit = git("rev-parse", (sys.argv[3] if len(sys.argv) == 4 else "HEAD") + "^{commit}").decode().strip()
    out.mkdir(parents=True, exist_ok=True)

    source = zipfile.ZipFile(io.BytesIO(git("archive", "--format=zip", commit)))
    entries = [e for e in source.infolist() if not e.is_dir()]
    if any(e.filename == MANIFEST for e in entries):
        sys.exit(f"{MANIFEST} is made here: remove it from the repository.")
    files = [{"path": e.filename, "sha256": sha256(source.read(e))} for e in entries]
    manifest = {"version": version, "commit": commit, "files": files}

    zip_file = out / "agenticMATLAB.zip"
    with zipfile.ZipFile(zip_file, "w", zipfile.ZIP_DEFLATED) as target:
        for e in entries:
            target.writestr(e, source.read(e), zipfile.ZIP_DEFLATED)
        info = zipfile.ZipInfo(MANIFEST, entries[0].date_time)
        info.external_attr = 0o644 << 16
        target.writestr(info, json.dumps(manifest, indent=1), zipfile.ZIP_DEFLATED)

    release = {"version": version, "commit": commit, "minimumMatlab": MINIMUM_MATLAB,
               "sha256": sha256(zip_file.read_bytes())}
    (out / "release.json").write_text(json.dumps(release, indent=1) + "\n")
    print(f"{version} ({commit[:7]}): {len(files)} files, {zip_file.stat().st_size / 1e3:.0f} kB in {out}")


if __name__ == "__main__":
    main()
