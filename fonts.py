#!/usr/bin/env python3

import os
import pathlib
import re

family = "DevIcon"

script_path = pathlib.Path(os.path.dirname(os.path.abspath(__file__)))
css_path = script_path / "assets" / "fonts" / "DevIcon.css"
with open(css_path, encoding="utf-8") as f:
    css = f.read()

pat = r'\.devicon-([\w-]+):before\s*\{\s*content:\s*["\']\\([a-fA-F0-9]+)["\']'
icons = {}


# not exactly
def snake_to_camel(s):
    first, *rest = s.split("-")
    return first + "".join(word.capitalize() for word in rest)


found = re.findall(pat, css)
for name, codepoint in found:
    name = snake_to_camel(name)
    code = int(codepoint, 16)
    print(
        f"static const {name} = IconData(0x{code:04x}, fontFamily: '{family}');"
    )
