"""Keystone — Local AI Key for UniFi Protect."""

import os

# ONNX Runtime 1.32 uploads usage telemetry to Microsoft on every start unless this is set
# before it loads. Keystone runs locally, so it opts out; set the variable to 0 to opt in.
os.environ.setdefault("ORT_DISABLE_TELEMETRY", "1")

from .brand import APP_NAME, APP_SLUG, APP_VERSION  # noqa: E402

__all__ = ["APP_NAME", "APP_SLUG", "APP_VERSION", "__version__"]
__version__ = APP_VERSION
