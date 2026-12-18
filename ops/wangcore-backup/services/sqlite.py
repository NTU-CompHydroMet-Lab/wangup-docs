import pathlib
import sqlite3
import sys
import time

stage = pathlib.Path(sys.argv[1])
root = pathlib.Path("/home/user/docker")
started = time.monotonic()


def progress(*_):
    if time.monotonic() - started > 600:
        raise TimeoutError("SQLite backup exceeded 10 minutes")


for relative in ("authelia/config/db.sqlite3", "stac-authz-poc/authelia/config/db.sqlite3",
                 "monitoring/data/grafana/grafana.db", "postgresql/pgadmin/pgadmin4.db"):
    source = root / relative
    target = stage / "sqlite" / relative
    target.parent.mkdir(parents=True)
    with sqlite3.connect(source.as_uri() + "?mode=ro", uri=True) as src, sqlite3.connect(target) as dst:
        src.backup(dst, pages=256, progress=progress)
        if dst.execute("PRAGMA quick_check").fetchall() != [("ok",)]:
            raise ValueError(relative)
    src.close()
    dst.close()
