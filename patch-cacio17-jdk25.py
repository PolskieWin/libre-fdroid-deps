#!/usr/bin/env python3
"""Patch copied caciocavallo17 Java sources for JDK 25 compatibility.

Usage: patch-cacio17-jdk25.py <src_root>

Idempotent: safe to re-run on an already-patched tree.
Fails loudly if any expected patch anchor is missing and not already patched.
"""

from __future__ import annotations

import sys
from pathlib import Path


def replace_once(path: Path, text: str, old: str, new: str, label: str) -> str:
    if old in text:
        count = text.count(old)
        if count != 1:
            raise RuntimeError(f"{path}: anchor '{label}' matched {count} times (expected 1)")
        return text.replace(old, new, 1)
    if new in text:
        return text
    raise RuntimeError(f"{path}: missing expected anchor '{label}' (and patch not yet applied)")


def remove_line_once(path: Path, text: str, line: str, label: str) -> str:
    needle = line + "\n"
    if needle in text:
        count = text.count(needle)
        if count != 1:
            raise RuntimeError(f"{path}: line '{label}' matched {count} times (expected 1)")
        return text.replace(needle, "", 1)
    return text


def apply_patch(src_root: Path) -> None:
    # 1. FullScreenWindowFactory.java
    p = src_root / "com/github/caciocavallosilano/cacio/peer/managed/FullScreenWindowFactory.java"
    if not p.is_file():
        raise FileNotFoundError(f"Missing {p}")
    t = p.read_text(encoding="utf-8")
    t = remove_line_once(p, t, "import java.security.AccessController;", "AccessController import")
    t = remove_line_once(p, t, "import sun.security.action.GetPropertyAction;", "GetPropertyAction import")
    t = replace_once(
        p,
        t,
        '        String size = AccessController.doPrivileged(\n'
        '                new GetPropertyAction("cacio.managed.screensize", "1024x768"));',
        '        String size = System.getProperty("cacio.managed.screensize", "1024x768");',
        "FullScreenWindowFactory getProperty",
    )
    if "AccessController" in t or "sun.security.action" in t:
        raise RuntimeError(f"{p}: stale AccessController/sun.security.action reference remains")
    p.write_text(t, encoding="utf-8")

    # 2. FocusManager.java
    p = src_root / "com/github/caciocavallosilano/cacio/peer/managed/FocusManager.java"
    if not p.is_file():
        raise FileNotFoundError(f"Missing {p}")
    t = p.read_text(encoding="utf-8")
    t = remove_line_once(p, t, "import java.security.AccessController;", "AccessController import")
    t = remove_line_once(p, t, "import sun.security.action.GetPropertyAction;", "GetPropertyAction import")
    t = replace_once(
        p,
        t,
        '\tString focusMgrClsName = AccessController.doPrivileged(new GetPropertyAction("cacio.focusmgr"));',
        '\tString focusMgrClsName = System.getProperty("cacio.focusmgr");',
        "FocusManager getProperty",
    )
    if "AccessController" in t or "sun.security.action" in t:
        raise RuntimeError(f"{p}: stale AccessController/sun.security.action reference remains")
    p.write_text(t, encoding="utf-8")

    # 3. CTCPreloadAgent.java
    p = src_root / "com/github/caciocavallosilano/cacio/ctc/CTCPreloadAgent.java"
    if not p.is_file():
        raise FileNotFoundError(f"Missing {p}")
    t = p.read_text(encoding="utf-8")
    t = replace_once(
        p,
        t,
        '            Class<?> smfCls = Class.forName("sun.java2d.SurfaceManagerFactory");\n'
        '            Field smf = smfCls.getDeclaredField("instance");\n'
        '            smf.setAccessible(true);\n'
        '            smf.set(null, null);',
        '            try {\n'
        '                Class<?> smfCls = Class.forName("sun.java2d.SurfaceManagerFactory");\n'
        '                Field smf = smfCls.getDeclaredField("instance");\n'
        '                smf.setAccessible(true);\n'
        '                smf.set(null, null);\n'
        '            } catch (ClassNotFoundException | NoSuchFieldException ignored) {\n'
        '                // JDK 25+: SurfaceManagerFactory removed\n'
        '            }',
        "CTCPreloadAgent SurfaceManagerFactory guard",
    )
    p.write_text(t, encoding="utf-8")

    # 4. CTCGraphicsEnvironment.java
    p = src_root / "com/github/caciocavallosilano/cacio/ctc/CTCGraphicsEnvironment.java"
    if not p.is_file():
        raise FileNotFoundError(f"Missing {p}")
    t = p.read_text(encoding="utf-8")
    t = remove_line_once(p, t, "import sun.java2d.SurfaceManagerFactory;", "SurfaceManagerFactory import")
    t = replace_once(
        p,
        t,
        '        SurfaceManagerFactory.setInstance(new CTCSurfaceManagerFactory());',
        '        try {\n'
        '            Class<?> smfCls = Class.forName("sun.java2d.SurfaceManagerFactory");\n'
        '            Object ctcSmf = Class.forName("com.github.caciocavallosilano.cacio.ctc.CTCSurfaceManagerFactory")\n'
        '                    .getDeclaredConstructor().newInstance();\n'
        '            smfCls.getMethod("setInstance", smfCls).invoke(null, ctcSmf);\n'
        '        } catch (ClassNotFoundException ignored) {\n'
        '            // JDK 25+: SurfaceManagerFactory removed; SunVolatileImage falls back to BufImgVolatileSurfaceManager\n'
        '        } catch (ReflectiveOperationException e) {\n'
        '            throw new RuntimeException(e);\n'
        '        }',
        "CTCGraphicsEnvironment reflective SurfaceManagerFactory",
    )
    if "import sun.java2d.SurfaceManagerFactory;" in t or "SurfaceManagerFactory.setInstance" in t:
        raise RuntimeError(f"{p}: direct SurfaceManagerFactory reference remains")
    p.write_text(t, encoding="utf-8")

    # 5. CacioWindowPeer.java
    p = src_root / "com/github/caciocavallosilano/cacio/peer/CacioWindowPeer.java"
    if not p.is_file():
        raise FileNotFoundError(f"Missing {p}")
    t = p.read_text(encoding="utf-8")
    t = replace_once(
        p,
        t,
        'import java.awt.Graphics2D;\n'
        'import java.awt.Insets;',
        'import java.awt.Graphics2D;\n'
        'import java.awt.GraphicsConfiguration;\n'
        'import java.awt.Insets;',
        "CacioWindowPeer GraphicsConfiguration import",
    )
    t = replace_once(
        p,
        t,
        '    @Override\n'
        '    public void repositionSecurityWarning() {\n'
        '        throw new UnsupportedOperationException("Not supported yet.");\n'
        '    }',
        '    public void repositionSecurityWarning() {\n'
        '        throw new UnsupportedOperationException("Not supported yet.");\n'
        '    }\n'
        '\n'
        '    public GraphicsConfiguration getAppropriateGraphicsConfiguration(GraphicsConfiguration gc) {\n'
        '        return gc;\n'
        '    }',
        "CacioWindowPeer repositionSecurityWarning + getAppropriateGraphicsConfiguration",
    )
    if "import java.awt.GraphicsConfiguration;" not in t:
        raise RuntimeError(f"{p}: missing java.awt.GraphicsConfiguration import")
    p.write_text(t, encoding="utf-8")

    # 6. ProxyWindowPeer.java
    p = src_root / "com/github/caciocavallosilano/cacio/peer/ProxyWindowPeer.java"
    if not p.is_file():
        raise FileNotFoundError(f"Missing {p}")
    t = p.read_text(encoding="utf-8")
    if "import java.awt.GraphicsConfiguration;" not in t:
        raise RuntimeError(f"{p}: missing java.awt.GraphicsConfiguration import")
    t = replace_once(
        p,
        t,
        '    @Override\n'
        '    public void repositionSecurityWarning() {\n'
        '        throw new UnsupportedOperationException("Not supported yet.");\n'
        '    }',
        '    public void repositionSecurityWarning() {\n'
        '        throw new UnsupportedOperationException("Not supported yet.");\n'
        '    }\n'
        '\n'
        '    public GraphicsConfiguration getAppropriateGraphicsConfiguration(GraphicsConfiguration gc) {\n'
        '        return gc;\n'
        '    }',
        "ProxyWindowPeer repositionSecurityWarning + getAppropriateGraphicsConfiguration",
    )
    p.write_text(t, encoding="utf-8")

    # 7. FontManagerUtil.java
    p = src_root / "com/github/caciocavallosilano/cacio/ctc/FontManagerUtil.java"
    if not p.is_file():
        raise FileNotFoundError(f"Missing {p}")
    t = p.read_text(encoding="utf-8")
    t = remove_line_once(p, t, "import java.security.AccessController;", "AccessController import")
    t = remove_line_once(p, t, "import java.security.PrivilegedAction;", "PrivilegedAction import")
    t = replace_once(
        p,
        t,
        '    static void setFontManager(final String fmClassName) {\n'
        '        AccessController.doPrivileged(new PrivilegedAction<Object>() {\n'
        '\n'
        '                public Object run() {\n'
        '                    try {\n'
        '                        System.setProperty("sun.font.fontmanager", fmClassName);\n'
        '\n'
        '                        Class<?> fmClass = Class.forName(fmClassName);\n'
        '                        FontManager instance = (FontManager) fmClass.getDeclaredConstructor().newInstance();\n'
        '\n'
        '                        Field fmInstanceField = FontManagerFactory.class.getDeclaredField("instance");\n'
        '                        fmInstanceField.setAccessible(true);\n'
        '                        fmInstanceField.set(null, instance);\n'
        '\n'
        '                        String currName = FontManagerFactory.getInstance().getClass().getName();\n'
        '                        if (!currName.equals(fmClassName)) {\n'
        '                            System.err.println("Could not change font manager to " + fmClassName + ", current was " + currName);\n'
        '                        }\n'
        '                    } catch (ReflectiveOperationException ex) {\n'
        '                        ex.printStackTrace();\n'
        '                        throw new InternalError(ex);\n'
        '                    }\n'
        '                    return null;\n'
        '                }\n'
        '            });\n'
        '    }',
        '    static void setFontManager(final String fmClassName) {\n'
        '        try {\n'
        '            System.setProperty("sun.font.fontmanager", fmClassName);\n'
        '\n'
        '            Class<?> fmClass = Class.forName(fmClassName);\n'
        '            FontManager instance = (FontManager) fmClass.getDeclaredConstructor().newInstance();\n'
        '\n'
        '            Field fmInstanceField = FontManagerFactory.class.getDeclaredField("instance");\n'
        '            fmInstanceField.setAccessible(true);\n'
        '            fmInstanceField.set(null, instance);\n'
        '\n'
        '            String currName = FontManagerFactory.getInstance().getClass().getName();\n'
        '            if (!currName.equals(fmClassName)) {\n'
        '                System.err.println("Could not change font manager to " + fmClassName + ", current was " + currName);\n'
        '            }\n'
        '        } catch (ReflectiveOperationException ex) {\n'
        '            ex.printStackTrace();\n'
        '            throw new InternalError(ex);\n'
        '        }\n'
        '    }',
        "FontManagerUtil.setFontManager remove AccessController",
    )
    t = replace_once(
        p,
        t,
        '    static void setFontScaler(final String fsClassName) {\n'
        '        AccessController.doPrivileged(new PrivilegedAction<Object>() {\n'
        '\n'
        '                public Object run() {\n'
        '                    try {\n'
        '                        // FontScaler instance = (FontManager) fmClass.getDeclaredConstructor().newInstance();\n'
        '\n'
        '                        Field fmInstanceField = FontScaler.class.getDeclaredField("scalerConstructor");\n'
        '                        fmInstanceField.setAccessible(true);\n'
        '                        fmInstanceField.set(null, Class.forName(fsClassName).getConstructor(Font2D.class, int.class, boolean.class, int.class));\n'
        '                    } catch (Throwable ex) {\n'
        '                        ex.printStackTrace();\n'
        '                        throw new InternalError(ex);\n'
        '                    }\n'
        '                    return null;\n'
        '                }\n'
        '            });\n'
        '    }',
        '    static void setFontScaler(final String fsClassName) {\n'
        '        try {\n'
        '            // FontScaler instance = (FontManager) fmClass.getDeclaredConstructor().newInstance();\n'
        '\n'
        '            Field fmInstanceField = FontScaler.class.getDeclaredField("scalerConstructor");\n'
        '            fmInstanceField.setAccessible(true);\n'
        '            fmInstanceField.set(null, Class.forName(fsClassName).getConstructor(Font2D.class, int.class, boolean.class, int.class));\n'
        '        } catch (Throwable ex) {\n'
        '            ex.printStackTrace();\n'
        '            throw new InternalError(ex);\n'
        '        }\n'
        '    }',
        "FontManagerUtil.setFontScaler remove AccessController",
    )
    if "AccessController" in t or "PrivilegedAction" in t:
        raise RuntimeError(f"{p}: stale AccessController/PrivilegedAction reference remains")
    p.write_text(t, encoding="utf-8")


def main() -> int:
    if len(sys.argv) != 2:
        print(f"Usage: {sys.argv[0]} <src_root>", file=sys.stderr)
        return 2
    src_root = Path(sys.argv[1]).resolve()
    if not src_root.is_dir():
        print(f"Error: source root is not a directory: {src_root}", file=sys.stderr)
        return 2
    apply_patch(src_root)
    print(f"OK: patched caciocavallo17 JDK 25 sources in {src_root}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
