"""Install the pinned Eclipse milestone into the isolated Neovim profile."""

import hashlib
from pathlib import Path
import subprocess
import sys
import tarfile
import tempfile


VERSION = "1.64.0"
ARCHIVE = "jdt-language-server-1.64.0-202612071418.tar.gz"
SHA256 = "3621cbc4649c676873676bfde8bcf07bf3ed08da19e04bd98ab8aff5debdf6fd"


def install(destination):
    if not hasattr(tarfile, "data_filter"):
        raise RuntimeError("JDTLS provisioning needs Python 3.12 or newer")
    launcher = destination / "bin/jdtls"
    if launcher.is_file():
        return
    destination.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix=".jdtls-", dir=destination.parent) as temporary:
        staging = Path(temporary)
        archive = staging / ARCHIVE
        url = f"https://download.eclipse.org/jdtls/milestones/{VERSION}/{ARCHIVE}"
        subprocess.run(["curl", "-fLsS", "--max-time", "120", "-o", str(archive), url], check=True)
        if hashlib.sha256(archive.read_bytes()).hexdigest() != SHA256:
            raise ValueError(f"Checksum mismatch for {ARCHIVE}")

        extracted = staging / "distribution"
        with tarfile.open(archive) as package:
            package.extractall(extracted, filter="data")
        if not (extracted / "bin/jdtls").is_file():
            raise ValueError("The Eclipse archive did not contain bin/jdtls")
        try:
            extracted.rename(destination)
        except OSError:
            if not launcher.is_file():
                raise


if __name__ == "__main__":
    install(Path(sys.argv[1]))
