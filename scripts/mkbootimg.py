#!/usr/bin/env python3
import importlib.util
import os

root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
source = os.environ.get(
    "MKBOOTIMG_SOURCE",
    os.path.join(root, ".sources", "system_core", "mkbootimg", "mkbootimg.py"),
)
spec = importlib.util.spec_from_file_location("a20e_mkbootimg", source)
if spec is None or spec.loader is None:
    raise RuntimeError("Unable to load mkbootimg")
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)
module.get_number_of_pages = lambda image_size, page_size: (image_size + page_size - 1) // page_size
module.main()
