"""Build a self-contained Chaplin macOS app with PyInstaller.

This helper expects that you have already downloaded the Auto-AVSR checkpoints by
running ``./setup.sh``. It bundles models, configs, and the Python runtime into a
single ``Chaplin.app`` that can be distributed to users.
"""
from __future__ import annotations

import argparse
import os
import platform
import shutil
import subprocess
from pathlib import Path
from typing import List, Sequence, Tuple


def _path_arg(src: Path, dest: str) -> str:
    return f"{src.resolve()}{os.pathsep}{dest}"


def _collect_data_paths(bundle_models: bool) -> Tuple[List[str], List[str]]:
    data_args: List[str] = []
    missing: List[str] = []

    required_paths = {
        "configs": Path("configs"),
        "hydra_configs": Path("hydra_configs"),
    }

    model_paths = {
        "benchmarks/LRS3/language_models/lm_en_subword": Path(
            "benchmarks/LRS3/language_models/lm_en_subword"
        ),
        "benchmarks/LRS3/models/LRS3_V_WER19.1": Path(
            "benchmarks/LRS3/models/LRS3_V_WER19.1"
        ),
    }

    if bundle_models:
        required_paths.update(model_paths)

    for dest, path in required_paths.items():
        if path.exists():
            data_args.extend(["--add-data", _path_arg(path, dest)])
        else:
            missing.append(dest)

    return data_args, missing


def _pyinstaller_base_command() -> List[str]:
    return [
        "pyinstaller",
        "--noconfirm",
        "--windowed",
        "--clean",
        "--name",
        "Chaplin",
    ]


def build(bundle_models: bool = True) -> None:
    if platform.system() != "Darwin":
        raise SystemExit("This builder is intended to run on macOS.")

    if shutil.which("pyinstaller") is None:
        raise SystemExit("PyInstaller is not installed. Try `uv tool install pyinstaller`.")

    data_args, missing = _collect_data_paths(bundle_models)
    if missing:
        print("\nWarning: the following resources are missing and will not be bundled:")
        for item in missing:
            print(f" - {item}")
        print("\nRun ./setup.sh to download the model assets before building.\n")

    command: List[str] = [*_pyinstaller_base_command(), *data_args, "mac_app_launcher.py"]
    print("\nRunning:", " ".join(command), "\n")
    subprocess.run(command, check=True)

    print("\nBuild finished. The app bundle will be at `dist/Chaplin.app`.\n")


def parse_args(argv: Sequence[str]) -> argparse.Namespace:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--no-models",
        action="store_true",
        help="Skip bundling the downloaded Auto-AVSR checkpoints to reduce build size.",
    )
    return parser.parse_args(argv)


def main(argv: Sequence[str] | None = None) -> None:
    args = parse_args(argv or [])
    build(bundle_models=not args.no_models)


if __name__ == "__main__":
    main()
