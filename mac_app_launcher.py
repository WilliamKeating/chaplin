"""Launcher for the macOS app bundle.

This entry point avoids the Hydra CLI and pins the default config path to the
bundled resources so users can start the app with a double click. It expects the
Auto-AVSR assets downloaded by ``setup.sh`` to live next to this file (or inside
``sys._MEIPASS`` when packaged by PyInstaller).
"""
from __future__ import annotations

import os
import sys
from pathlib import Path

import torch

from chaplin import Chaplin
from pipelines.pipeline import InferencePipeline


def _resource_root() -> Path:
    """Return the directory that holds bundled resources."""
    return Path(getattr(sys, "_MEIPASS", Path(__file__).resolve().parent))


def _config_path() -> Path:
    root = _resource_root()
    config = root / "configs" / "LRS3_V_WER19.1.ini"
    if not config.exists():
        raise FileNotFoundError(
            "Could not locate the bundled config file. Did you run setup.sh before packaging?"
        )
    return config


def _device(gpu_idx: int) -> torch.device:
    if torch.cuda.is_available() and gpu_idx >= 0:
        return torch.device(f"cuda:{gpu_idx}")
    return torch.device("cpu")


def main(detector: str = "mediapipe", gpu_idx: int = -1) -> None:
    """Start Chaplin with the default packaged assets."""
    resource_root = _resource_root()
    os.chdir(resource_root)

    chaplin = Chaplin()
    chaplin.vsr_model = InferencePipeline(
        str(_config_path()), device=_device(gpu_idx), detector=detector, face_track=True
    )

    print("\n\033[48;5;22m\033[97m\033[1m MODEL LOADED SUCCESSFULLY! \033[0m\n")
    chaplin.start_webcam()


if __name__ == "__main__":
    main()
