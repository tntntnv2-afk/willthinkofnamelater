import os, glob, sys
root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
parts = sorted(glob.glob(os.path.join(root, "src", "parts", "*.lua")))
out = "\n".join(open(p, encoding="utf-8").read().rstrip("\n") + "\n" for p in parts)
target = os.path.join(root, "src", "ui", "Library.lua")
open(target, "w", encoding="utf-8", newline="\n").write(out)
print("built", target, len(out.split("\n")), "lines from", len(parts), "parts")
