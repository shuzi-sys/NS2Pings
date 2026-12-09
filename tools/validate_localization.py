#!/usr/bin/env python3
"""Validate NS2Pings localization dictionaries.

Usage:
    python tools/validate_localization.py

The script loads each dictionary with the game's Lua 5.1 DLL, so it uses the
same parser the mod uses. It checks:

  * every language has the same keys as enUS;
  * placeholders (%{name}) and their type specifiers match enUS;
  * no empty values;
  * no stray '%' in strings that contain placeholders;
  * option labels referenced by PingConfigDefs exist in enUS;
  * files are UTF-8 without a BOM.

All 20 language files are required by default. Pass --allow-missing while a new
language is being added. Exit code is non-zero on errors. Length and
untranslated values are warnings.
"""

from __future__ import annotations

import ctypes
import os
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LOCALIZATION_DIR = ROOT / "source" / "lua" / "NS2Pings" / "Localization"
CONFIG_DEFS = ROOT / "source" / "lua" / "NS2Pings" / "PingConfigDefs.lua"

DEFAULT_DLL = Path(
    r"C:\Program Files (x86)\Steam\steamapps\common\Natural Selection 2\x64\lua51.dll"
)

LANGUAGES = [
    "enUS", "bgBG", "hrHR", "zhCN", "csCS", "daDK", "nlNL", "fiFI", "frFR",
    "deDE", "itIT", "jaJA", "koKR", "noNO", "plPL", "ptBR", "roRO", "ruRU",
    "rsRS", "esES",
]

PLACEHOLDER_RE = re.compile(r"%\{(\w+)\}([dsf]?)")

WARN_LENGTH_FACTOR = 1.3

# Terms that are intentionally identical to English in some languages.
ALLOWED_IDENTICAL = {
    "category_pings",
    "choice_deuteranopia",
    "choice_protanopia",
    "choice_tritanopia",
    "section_audio",
    "section_general",
}

# A ping description must explain what the ping does; it must not simply repeat
# the ping name. This catches the old provisional "We've been spotted" text.
PING_TYPES = [
    "caution", "push", "on_my_way", "lets_fight", "help", "scan_vision",
    "enemy_missing", "spotted", "marker",
]


def load_lua_dll() -> ctypes.CDLL:
    path = os.environ.get("NS2_LUA_DLL") or str(DEFAULT_DLL)
    if not Path(path).exists():
        raise SystemExit(f"lua51.dll not found: {path}\nSet NS2_LUA_DLL to the game's x64/lua51.dll")
    lua = ctypes.CDLL(path)
    lua.luaL_newstate.restype = ctypes.c_void_p
    lua.luaL_newstate.argtypes = []
    lua.luaL_openlibs.argtypes = [ctypes.c_void_p]
    lua.luaL_loadfile.restype = ctypes.c_int
    lua.luaL_loadfile.argtypes = [ctypes.c_void_p, ctypes.c_char_p]
    lua.luaL_loadstring.restype = ctypes.c_int
    lua.luaL_loadstring.argtypes = [ctypes.c_void_p, ctypes.c_char_p]
    lua.lua_pcall.restype = ctypes.c_int
    lua.lua_pcall.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_int, ctypes.c_int]
    lua.lua_tolstring.restype = ctypes.c_char_p
    lua.lua_tolstring.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.POINTER(ctypes.c_size_t)]
    lua.lua_getfield.restype = ctypes.c_int
    lua.lua_getfield.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_char_p]
    lua.lua_pushnil.argtypes = [ctypes.c_void_p]
    lua.lua_next.restype = ctypes.c_int
    lua.lua_next.argtypes = [ctypes.c_void_p, ctypes.c_int]
    lua.lua_type.restype = ctypes.c_int
    lua.lua_type.argtypes = [ctypes.c_void_p, ctypes.c_int]
    lua.lua_settop.argtypes = [ctypes.c_void_p, ctypes.c_int]
    lua.lua_close.argtypes = [ctypes.c_void_p]
    return lua


HARNESS = b"""
NS2PingsLocale = {}
function NS2PingsLocale.Register(namespace, code, dictionary)
    if type(code) == "table" then
        dictionary = code
    end
    __dict = dictionary
end
"""


def lua_string(lua, state, index: int) -> str:
    size = ctypes.c_size_t()
    ptr = lua.lua_tolstring(state, index, ctypes.byref(size))
    if not ptr:
        return ""
    return ptr.decode("utf-8", "replace")


def load_dictionary(lua, lua_state, path: Path) -> dict[str, str]:
    if lua.luaL_loadstring(lua_state, HARNESS) != 0:
        raise RuntimeError("could not load validator harness")
    if lua.lua_pcall(lua_state, 0, -1, 0) != 0:
        raise RuntimeError("could not run validator harness")
    if lua.luaL_loadfile(lua_state, str(path).encode()) != 0:
        raise RuntimeError(f"could not load {path}")
    if lua.lua_pcall(lua_state, 0, -1, 0) != 0:
        raise RuntimeError(f"could not run {path}")

    lua.lua_getfield(lua_state, -10002, b"__dict")
    result: dict[str, str] = {}
    if lua.lua_type(lua_state, -1) != 5:  # LUA_TTABLE
        lua.lua_settop(lua_state, -2)
        return result

    lua.lua_pushnil(lua_state)
    while lua.lua_next(lua_state, -2) != 0:
        key = lua_string(lua, lua_state, -2)
        value = lua_string(lua, lua_state, -1)
        if key:
            result[key] = value
        lua.lua_settop(lua_state, -2)
    lua.lua_settop(lua_state, -2)
    return result


def read_text(path: Path) -> tuple[str, list[str]]:
    data = path.read_bytes()
    errors: list[str] = []
    if data.startswith(b"\xef\xbb\xbf"):
        errors.append("file starts with a UTF-8 BOM")
    try:
        text = data.decode("utf-8")
    except UnicodeDecodeError as exc:
        errors.append(f"not valid UTF-8: {exc}")
        text = data.decode("utf-8", "replace")
    return text, errors


def placeholders(value: str) -> dict[str, str]:
    return {name: spec for name, spec in PLACEHOLDER_RE.findall(value)}


def stray_percent(value: str) -> bool:
    if "%{" not in value:
        return False
    # StringReformat uses %% for a literal percent sign.
    probe = value.replace("%%", "")
    return bool(re.search(r"%(?!\{)", probe))


def option_keys() -> set[str]:
    text = CONFIG_DEFS.read_text(encoding="utf-8")
    keys = set(re.findall(r'key\s*=\s*"([^"]+)"', text))
    return {
        key for key in keys
        if not key.startswith("pings_quick_")
        and not key.startswith("pings_wheelSlot")
        and key != "pings_wheelCenter"
    }


def main() -> int:
    if not LOCALIZATION_DIR.is_dir():
        raise SystemExit(f"localization directory not found: {LOCALIZATION_DIR}")

    require_all = "--allow-missing" not in sys.argv[1:]

    lua = load_lua_dll()
    dictionaries: dict[str, dict[str, str]] = {}
    errors: list[str] = []
    warnings: list[str] = []

    for code in LANGUAGES:
        path = LOCALIZATION_DIR / f"{code}.lua"
        if not path.exists():
            message = f"[{code}] missing file: {path.name}"
            if require_all:
                errors.append(message)
            else:
                warnings.append(message + " (not created yet)")
            continue
        _, encoding_errors = read_text(path)
        errors.extend(f"[{code}] {message}" for message in encoding_errors)
        state = lua.luaL_newstate()
        lua.luaL_openlibs(state)
        try:
            dictionaries[code] = load_dictionary(lua, state, path)
        except Exception as exc:
            errors.append(f"[{code}] {exc}")
        finally:
            lua.lua_close(state)

    if "enUS" not in dictionaries:
        errors.append("[enUS] base dictionary could not be loaded")
        print_report(errors, warnings)
        return 1

    base = dictionaries["enUS"]

    # Chat templates use "|" to split the ping-colored text from the white
    # health/location suffix. The location must stay in the suffix.
    for code, dictionary in dictionaries.items():
        for key, value in dictionary.items():
            if key.startswith("chat_") and "%{location}" in value:
                if value.count("|") != 1:
                    errors.append(f"[{code}] chat separator count: {key}")
                else:
                    _, suffix = value.split("|", 1)
                    if "%{location}" not in suffix:
                        errors.append(
                            f"[{code}] location is not in the white suffix: {key}"
                        )

    # The base language is skipped by the per-language loop below, so check its
    # descriptions separately as well.
    for ping_type in PING_TYPES:
        name = base.get(ping_type)
        description = base.get(ping_type + "_desc")
        if name and description and name == description:
            errors.append(f"[enUS] {ping_type}_desc duplicates {ping_type}")

    for code, dictionary in dictionaries.items():
        if code == "enUS":
            continue
        missing = sorted(set(base) - set(dictionary))
        extra = sorted(set(dictionary) - set(base))
        for key in missing:
            errors.append(f"[{code}] missing key: {key}")
        for key in extra:
            errors.append(f"[{code}] extra key: {key}")

        for key in sorted(set(base) & set(dictionary)):
            base_value = base[key]
            value = dictionary[key]
            if value == "":
                errors.append(f"[{code}] empty value: {key}")
                continue
            base_ph = placeholders(base_value)
            value_ph = placeholders(value)
            if base_ph != value_ph:
                errors.append(
                    f"[{code}] placeholder mismatch: {key} "
                    f"(expected {base_ph}, got {value_ph})"
                )
            if stray_percent(value):
                errors.append(f"[{code}] stray % in: {key}")
            if value == base_value and len(value) > 3 and key not in ALLOWED_IDENTICAL:
                warnings.append(f"[{code}] untranslated value: {key}")
            if base_value and len(value) > len(base_value) * WARN_LENGTH_FACTOR:
                warnings.append(
                    f"[{code}] long value: {key} ({len(value)} vs {len(base_value)})"
                )

        for ping_type in PING_TYPES:
            name = dictionary.get(ping_type)
            description = dictionary.get(ping_type + "_desc")
            if name and description and name == description:
                errors.append(
                    f"[{code}] {ping_type}_desc duplicates {ping_type}"
                )

    # Every fixed option referenced by PingConfigDefs must have a label.
    for key in sorted(option_keys()):
        label_key = f"opt_{key}"
        if label_key not in base:
            errors.append(f"[enUS] missing option label key: {label_key}")

    for key in ("quick_ping", "wheel_slot", "wheel_center"):
        if key not in base:
            errors.append(f"[enUS] missing dynamic label template: {key}")

    for code, dictionary in dictionaries.items():
        for section_key in sorted(k for k in dictionary if k.startswith("section_")):
            if section_key not in base:
                errors.append(f"[{code}] unknown section key: {section_key}")
        for choice_key in sorted(k for k in dictionary if k.startswith("choice_")):
            if choice_key not in base:
                errors.append(f"[{code}] unknown choice key: {choice_key}")

    print_report(errors, warnings)
    return 1 if errors else 0


def print_report(errors: list[str], warnings: list[str]) -> None:
    if errors:
        print("ERRORS")
        for message in errors:
            print(f"  - {message}")
    if warnings:
        print("WARNINGS")
        for message in warnings:
            print(f"  - {message}")
    if not errors and not warnings:
        print("LOCALIZATION_VALIDATION_OK")
    elif not errors:
        print("LOCALIZATION_VALIDATION_OK (with warnings)")


if __name__ == "__main__":
    sys.exit(main())
