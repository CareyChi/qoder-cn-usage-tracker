"""Windows command dispatcher; the data layer remains shared with Unix."""

import os
import runpy
import sys
from pathlib import Path


def main():
    scripts = Path(os.environ.get("QCUT_SCRIPTS") or Path(__file__).parent)
    if not scripts.is_dir():
        print("qcut: no scripts directory found", file=sys.stderr)
        return 1
    command = sys.argv[1] if len(sys.argv) > 1 else "tui"
    if command in ("", "tui", "sync"):
        script = "qcut-sync.py" if command == "sync" else "qcut-tui.py"
        args = sys.argv[2:]
    else:
        script, args = "qcut-stats.py", sys.argv[1:]
    target = scripts / script
    if not target.is_file():
        print(f"qcut: missing entry point: {target}", file=sys.stderr)
        return 1
    sys.argv = [str(target), *args]
    runpy.run_path(str(target), run_name="__main__")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
