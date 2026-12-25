"""Initialize persistent directories and the signing key without replacing data."""

import os
from pathlib import Path
import secrets

def initialize(root: Path) -> None:
    for name in ("data", "media", "consume", "export", "broker"):
        directory = root / name
        directory.mkdir(mode=0o750, parents=True, exist_ok=True)
        os.chown(directory, 1000, 1000)

    key = root / "data" / "secret-key"
    try:
        descriptor = os.open(key, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
    except FileExistsError:
        if not key.is_file() or key.stat().st_size < 64:
            raise RuntimeError("Existing Paperless signing key is invalid; restore it from backup")
    else:
        with os.fdopen(descriptor, "w") as stream:
            stream.write(secrets.token_urlsafe(64))
            stream.flush()
            os.fsync(stream.fileno())

    os.chown(key, 1000, 1000)
    os.chmod(key, 0o600)


if __name__ == "__main__":
    initialize(Path("/persistent"))
