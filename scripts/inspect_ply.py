
#!/usr/bin/env python3
"""Inspect Gaussian PLY representation statistics."""

import argparse
import json
from pathlib import Path


def inspect_ply(path):
    path = Path(path)
    vertex_count = None

    with path.open("rb") as f:
        if f.readline().strip() != b"ply":
            raise ValueError(f"Invalid PLY file: {path}")

        while True:
            line = f.readline()

            if not line:
                raise ValueError("Incomplete PLY header")

            line = line.decode("ascii").strip()

            if line.startswith("element vertex "):
                vertex_count = int(line.split()[-1])

            if line == "end_header":
                break

    if vertex_count is None:
        raise ValueError("PLY vertex count not found")

    size = path.stat().st_size

    return {
        "file": str(path),
        "vertex_count": vertex_count,
        "size_bytes": size,
        "size_MB": round(size / 1e6, 4),
        "size_MiB": round(size / 2**20, 4),
    }


def main():
    parser = argparse.ArgumentParser(
        description="Inspect Gaussian PLY statistics."
    )

    parser.add_argument("ply", type=Path)
    parser.add_argument("--reference", type=Path)
    args = parser.parse_args()

    result = inspect_ply(args.ply)

    if args.reference:
        reference = inspect_ply(args.reference)

        result["reference"] = reference

        if reference["vertex_count"] > 0:
            result["vertex_count_reduction_percent"] = (
                round(
                    100 * (
                        1 - result["vertex_count"]
                        / reference["vertex_count"]
                    ),
                    4,
                )
            )

        if reference["size_bytes"] > 0:
            result["file_size_reduction_percent"] = (
                round(
                    100 * (
                        1 - result["size_bytes"]
                        / reference["size_bytes"]
                    ),
                    4,
                )
            )

    print(json.dumps(result, indent=2))


if __name__ == "__main__":
    main()
