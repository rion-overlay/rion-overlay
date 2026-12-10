#!/usr/bin/env python3
"""Generate thin Manifests for the December 2026 Psi/MatterLeast update."""
import hashlib
from pathlib import Path
import subprocess
import tarfile
import tempfile

DISTFILES = [
  [
    "app-crypt/qca",
    "qca-3.5.0.tar.gz",
    "https://github.com/psi-im/qca/archive/refs/tags/v3.5.0.tar.gz"
  ],
  [
    "net-libs/iris",
    "iris-1.6.6.tar.gz",
    "https://github.com/psi-im/iris/archive/refs/tags/v1.6.6.tar.gz"
  ],
  [
    "net-libs/jdns",
    "jdns-3.1.4.tar.gz",
    "https://github.com/psi-im/jdns/archive/refs/tags/v3.1.4.tar.gz"
  ],
  [
    "net-im/matterleast",
    "matterleast-3.0.tar.gz",
    "https://github.com/Ri0n/matterleast/archive/refs/tags/v3.0.tar.gz"
  ],
  [
    "net-im/matterleast",
    "qite-86a64536279f9463961e43129a57c4f7fa5c76ea.tar.gz",
    "https://codeload.github.com/Ri0n/qite/tar.gz/86a64536279f9463961e43129a57c4f7fa5c76ea"
  ],
  [
    "net-im/psi",
    "psi-1.6_rc1-all-in-one.tar.xz",
    "https://github.com/psi-im/psi/releases/download/1.6_rc1/psi-1.6_rc1-all-in-one.tar.xz"
  ],
  [
    "net-im/psi",
    "psi-resources-73c63cedb8ce88cbad3fd094ec21ca8945dc7f80.tar.gz",
    "https://codeload.github.com/psi-im/resources/tar.gz/73c63cedb8ce88cbad3fd094ec21ca8945dc7f80"
  ],
  [
    "net-im/psimedia",
    "psimedia-1.2.3.tar.gz",
    "https://github.com/psi-im/psimedia/archive/refs/tags/v1.2.3.tar.gz"
  ],
  [
    "net-im/psi-attention",
    "psi-plugins-1.6.3.tar.gz",
    "https://github.com/psi-im/plugins/archive/refs/tags/1.6.3.tar.gz"
  ],
  [
    "net-im/psi-autoreply",
    "psi-plugins-1.6.3.tar.gz",
    "https://github.com/psi-im/plugins/archive/refs/tags/1.6.3.tar.gz"
  ],
  [
    "net-im/psi-battleshipgame",
    "psi-plugins-1.6.3.tar.gz",
    "https://github.com/psi-im/plugins/archive/refs/tags/1.6.3.tar.gz"
  ],
  [
    "net-im/psi-birthdayreminder",
    "psi-plugins-1.6.3.tar.gz",
    "https://github.com/psi-im/plugins/archive/refs/tags/1.6.3.tar.gz"
  ],
  [
    "net-im/psi-chess",
    "psi-plugins-1.6.3.tar.gz",
    "https://github.com/psi-im/plugins/archive/refs/tags/1.6.3.tar.gz"
  ],
  [
    "net-im/psi-cleaner",
    "psi-plugins-1.6.3.tar.gz",
    "https://github.com/psi-im/plugins/archive/refs/tags/1.6.3.tar.gz"
  ],
  [
    "net-im/psi-clientswitcher",
    "psi-plugins-1.6.3.tar.gz",
    "https://github.com/psi-im/plugins/archive/refs/tags/1.6.3.tar.gz"
  ],
  [
    "net-im/psi-conferencelogger",
    "psi-plugins-1.6.3.tar.gz",
    "https://github.com/psi-im/plugins/archive/refs/tags/1.6.3.tar.gz"
  ],
  [
    "net-im/psi-contentdownloader",
    "psi-plugins-1.6.3.tar.gz",
    "https://github.com/psi-im/plugins/archive/refs/tags/1.6.3.tar.gz"
  ],
  [
    "net-im/psi-enummessages",
    "psi-plugins-1.6.3.tar.gz",
    "https://github.com/psi-im/plugins/archive/refs/tags/1.6.3.tar.gz"
  ],
  [
    "net-im/psi-extendedmenu",
    "psi-plugins-1.6.3.tar.gz",
    "https://github.com/psi-im/plugins/archive/refs/tags/1.6.3.tar.gz"
  ],
  [
    "net-im/psi-extendedoptions",
    "psi-plugins-1.6.3.tar.gz",
    "https://github.com/psi-im/plugins/archive/refs/tags/1.6.3.tar.gz"
  ],
  [
    "net-im/psi-gomokugame",
    "psi-plugins-1.6.3.tar.gz",
    "https://github.com/psi-im/plugins/archive/refs/tags/1.6.3.tar.gz"
  ],
  [
    "net-im/psi-historykeeper",
    "psi-plugins-1.6.3.tar.gz",
    "https://github.com/psi-im/plugins/archive/refs/tags/1.6.3.tar.gz"
  ],
  [
    "net-im/psi-image",
    "psi-plugins-1.6.3.tar.gz",
    "https://github.com/psi-im/plugins/archive/refs/tags/1.6.3.tar.gz"
  ],
  [
    "net-im/psi-imagepreview",
    "psi-plugins-1.6.3.tar.gz",
    "https://github.com/psi-im/plugins/archive/refs/tags/1.6.3.tar.gz"
  ],
  [
    "net-im/psi-jabberdisk",
    "psi-plugins-1.6.3.tar.gz",
    "https://github.com/psi-im/plugins/archive/refs/tags/1.6.3.tar.gz"
  ],
  [
    "net-im/psi-messagefilter",
    "psi-plugins-1.6.3.tar.gz",
    "https://github.com/psi-im/plugins/archive/refs/tags/1.6.3.tar.gz"
  ],
  [
    "net-im/psi-openpgp",
    "psi-plugins-1.6.3.tar.gz",
    "https://github.com/psi-im/plugins/archive/refs/tags/1.6.3.tar.gz"
  ],
  [
    "net-im/psi-otr",
    "psi-plugins-1.6.3.tar.gz",
    "https://github.com/psi-im/plugins/archive/refs/tags/1.6.3.tar.gz"
  ],
  [
    "net-im/psi-pepchangenotify",
    "psi-plugins-1.6.3.tar.gz",
    "https://github.com/psi-im/plugins/archive/refs/tags/1.6.3.tar.gz"
  ],
  [
    "net-im/psi-qipxstatuses",
    "psi-plugins-1.6.3.tar.gz",
    "https://github.com/psi-im/plugins/archive/refs/tags/1.6.3.tar.gz"
  ],
  [
    "net-im/psi-skins",
    "psi-plugins-1.6.3.tar.gz",
    "https://github.com/psi-im/plugins/archive/refs/tags/1.6.3.tar.gz"
  ],
  [
    "net-im/psi-stopspam",
    "psi-plugins-1.6.3.tar.gz",
    "https://github.com/psi-im/plugins/archive/refs/tags/1.6.3.tar.gz"
  ],
  [
    "net-im/psi-storagenotes",
    "psi-plugins-1.6.3.tar.gz",
    "https://github.com/psi-im/plugins/archive/refs/tags/1.6.3.tar.gz"
  ],
  [
    "net-im/psi-translate",
    "psi-plugins-1.6.3.tar.gz",
    "https://github.com/psi-im/plugins/archive/refs/tags/1.6.3.tar.gz"
  ],
  [
    "net-im/psi-videostatus",
    "psi-plugins-1.6.3.tar.gz",
    "https://github.com/psi-im/plugins/archive/refs/tags/1.6.3.tar.gz"
  ],
  [
    "net-im/psi-watcher",
    "psi-plugins-1.6.3.tar.gz",
    "https://github.com/psi-im/plugins/archive/refs/tags/1.6.3.tar.gz"
  ]
]
def main():
    root = Path(__file__).resolve().parents[1]
    hashes = {}
    with tempfile.TemporaryDirectory() as temp:
        for package, name, url in DISTFILES:
            if name in hashes:
                continue
            archive = Path(temp) / name
            subprocess.run(["curl", "--fail", "--location", "--retry", "3",
                            "--silent", "--show-error", "--output", str(archive), url],
                           check=True)
            with tarfile.open(archive, "r:*") as tar:
                first = tar.next()
                if first is None:
                    raise RuntimeError(f"Empty source archive: {name}")
                print(f"{name}: root {first.name}", flush=True)
            blake, sha = hashlib.blake2b(), hashlib.sha512()
            with archive.open("rb") as stream:
                for chunk in iter(lambda: stream.read(1024 * 1024), b""):
                    blake.update(chunk)
                    sha.update(chunk)
            hashes[name] = f"DIST {name} {archive.stat().st_size} BLAKE2B {blake.hexdigest()} SHA512 {sha.hexdigest()}"
        for package in sorted({item[0] for item in DISTFILES}):
            manifest = root / package / "Manifest"
            lines = manifest.read_text().splitlines() if manifest.exists() else []
            records = {line.split()[1]: line for line in lines if line.startswith("DIST ")}
            if package == "net-im/matterleast":
                records.pop("qite-a63234b6d3cd67235920554ad173fbc1a4f53956.tar.gz", None)
            for target, name, _ in DISTFILES:
                if target == package:
                    records[name] = hashes[name]
            manifest.write_text("\n".join(records[name] for name in sorted(records)) + "\n")
if __name__ == "__main__":
    main()
