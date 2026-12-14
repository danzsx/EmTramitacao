"""Fetch just the Windows release member from the official Godot ZIP using HTTP ranges."""
import io
import pathlib
import subprocess
import zipfile

URL = "https://github.com/godotengine/godot-builds/releases/download/4.7.2-stable/Godot_v4.7.2-stable_export_templates.tpz"
def fetch(offset, end):
    return subprocess.check_output(["curl.exe", "-fsSL", "--retry", "2", "--range", f"{offset}-{end}", URL])

class Remote(io.RawIOBase):
    def __init__(self):
        self.size = 1281349702
        self.pos = 0
        self.cache = fetch(self.size - 131072, self.size - 1)
        if len(self.cache) != 131072:
            raise RuntimeError("Server did not return expected ZIP tail")
    def tell(self):
        return self.pos
    def seek(self, offset, whence=0):
        self.pos = [0, self.pos, self.size][whence] + offset
        return self.pos
    def seekable(self):
        return True
    def read(self, n=-1):
        end = self.size if n < 0 else min(self.pos + n, self.size)
        start = self.pos
        self.pos = end
        if start >= self.size - len(self.cache):
            return self.cache[start-self.size+len(self.cache):end-self.size+len(self.cache)]
        return fetch(start, end-1)

with zipfile.ZipFile(Remote()) as archive:
    data = archive.read('templates/windows_release_x86_64.exe')
    pathlib.Path("build").mkdir(exist_ok=True)
    pathlib.Path("build/windows_release_x86_64.exe").write_bytes(data)
    print("Godot 4.7.2 Windows release template", len(data), "bytes")
