"""Drives watch() with fake touchpad events: corner tap = right, tap = left, tap then hold = drag."""
import importlib.util, os, sys, threading, time, pathlib
spec = importlib.util.spec_from_file_location("taps", sys.argv[1]); t = importlib.util.module_from_spec(spec); spec.loader.exec_module(t)
r, w = os.pipe(); os.set_blocking(r, False)
sent, real_open = [], os.open
t.os.open = lambda *a: r
t.send_click = lambda b, action=0xC0: sent.append((b, action))
t.native = lambda on: None
t.FLAG = pathlib.Path("/nonexistent/flag")
t.FLAG = type("F", (), {"unlink": lambda *a, **k: None, "parent": pathlib.Path("/nonexistent")})()
def ev(typ, code, val): os.write(w, t.EVENT.pack(0, 0, typ, code, val))
def down(x, y, n): ev(3, 0x2F, 0); ev(3, 0x39, n); ev(3, 0x35, x); ev(3, 0x36, y); ev(0, 0, 0)
def up(): ev(3, 0x39, -1); ev(0, 0, 0)
def script():
    time.sleep(0.2)
    down(1900, 1250, 1); time.sleep(0.05); up(); time.sleep(0.5)          # bottom-right tap
    down(500, 500, 2); time.sleep(0.05); up(); time.sleep(0.5)            # tap
    down(500, 500, 3); time.sleep(0.05); up(); time.sleep(0.05)           # tap, then hold
    down(500, 500, 4); time.sleep(0.6); up(); time.sleep(0.3)
    os.close(w)
threading.Thread(target=script).start()
t.watch("fake", "fake")
assert sent == [(1, 0xC0), (0, 0x40), (0, 0x80), (0, 0x40), (0, 0x80)], sent
print("ok")
