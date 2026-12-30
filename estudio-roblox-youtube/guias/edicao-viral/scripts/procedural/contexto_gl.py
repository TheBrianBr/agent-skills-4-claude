"""Abre o OpenGL sem tela. No Linux usa EGL (pacotes libegl1, libegl-mesa0 e libgl1-mesa-dri)."""
import sys
import moderngl


def criar():
    if sys.platform.startswith("linux"):
        try:
            return moderngl.create_standalone_context(backend="egl", libgl="libGL.so.1", libegl="libEGL.so.1")
        except Exception:
            pass
    return moderngl.create_standalone_context()
