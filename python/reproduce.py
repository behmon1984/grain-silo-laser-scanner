"""Re-run the 2017 volume calculations from the original MATLAB .mat files.

Usage:
    pip install -r python/requirements.txt
    python python/reproduce.py            # prints the tables
    python python/reproduce.py --figures  # also writes PNGs to media/figures/
    python python/reproduce.py --csv      # also exports every scan to data/csv/

Two volume methods are compared:

* ``hull``: what the 2017 MATLAB code did (viewANDvolume_org.m). Points are shifted so the
  wall-edge point sits at z=0, a 3-D convex hull of the surface is taken, and a cylinder
  up to the wall-edge height is added underneath.
* ``surface``: integrate the height field directly. Triangulate in (x, y), and sum
  triangle area x mean height (the same idea as stlVolume2.m). This follows a crater
  instead of bridging over it, which is what a convex hull does.

All lengths are metres. The silo is R = 9.165 m; bulk density is taken as 0.85 t/m3,
as in the original code.
"""

from __future__ import annotations

import argparse
import csv
from pathlib import Path

import numpy as np
import scipy.io as sio
from scipy.spatial import ConvexHull, Delaunay

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "data"
R_SILO = 9.165  # m
DENSITY = 0.85  # t/m3, value used in run_70deg.m
REMOVED_T = 29.3  # t, weighbridge figure for the removal test


def _flat(*arrays):
    return [np.ravel(a).astype(float) for a in arrays]


def volumes(x, y, z, dia_count: int) -> dict:
    """Return hull and surface volumes (m3) for one scan."""
    x, y, z = _flat(x, y, z)
    z_edge = z[dia_count - 1]  # last point of the first ray = wall
    pts = np.c_[x, y, z - z_edge]
    cylinder = np.pi * R_SILO**2 * z_edge

    hull = ConvexHull(pts).volume + cylinder

    tri = Delaunay(np.c_[x, y]).simplices
    a, b, c = pts[tri[:, 0]], pts[tri[:, 1]], pts[tri[:, 2]]
    area_z = np.cross(b - a, c - b)[:, 2] / 2  # signed projected area
    mean_h = (a[:, 2] + b[:, 2] + c[:, 2]) / 3
    surface = abs(mean_h @ area_z) + cylinder

    return {"z_edge": z_edge, "hull": hull, "surface": surface, "n": len(x)}


def removal_test() -> list[dict]:
    rows = []
    for name in ["70Deg.mat", "Edited70Deg.mat"]:
        d = sio.loadmat(DATA / "removal-test" / name)
        before = volumes(d["Xs"], d["Ys"], d["Zs"], int(d["dia_countS"].item()))
        after = volumes(d["Xr"], d["Yr"], d["Zr"], int(d["dia_countR"].item()))
        for method in ("hull", "surface"):
            dv = before[method] - after[method]
            t = dv * DENSITY
            rows.append({
                "file": name,
                "method": method,
                "before_m3": before[method],
                "after_m3": after[method],
                "removed_t": t,
                "error_pct": (t - REMOVED_T) / REMOVED_T * 100,
            })
    return rows


def raw_scans() -> list[dict]:
    rows = []
    for f in sorted((DATA / "raw-scans").glob("*.mat")):
        d = sio.loadmat(f)
        if "dia_count" not in d:
            continue
        v = volumes(d["X"], d["Y"], d["Z"], int(d["dia_count"].item()))
        rows.append({
            "file": f.name,
            "points": v["n"],
            "rings": int(d["dia_count"].item()),
            "hull_t": v["hull"] * DENSITY,
            "surface_t": v["surface"] * DENSITY,
        })
    return rows


def export_csv() -> None:
    out = DATA / "csv"
    out.mkdir(exist_ok=True)
    for f in sorted(DATA.rglob("*.mat")):
        d = sio.loadmat(f)
        for suffix, keys in [("", ("X", "Y", "Z")), ("_before", ("Xs", "Ys", "Zs")), ("_after", ("Xr", "Yr", "Zr"))]:
            if all(k in d for k in keys):
                x, y, z = _flat(*(d[k] for k in keys))
                name = f"{f.parent.name}__{f.stem}{suffix}.csv".replace(" ", "_")
                with open(out / name, "w", newline="") as fh:
                    w = csv.writer(fh)
                    w.writerow(["x_m", "y_m", "z_m"])
                    w.writerows(np.c_[x, y, z].round(4).tolist())
    print(f"CSV files written to {out}")


def figures(rows: list[dict]) -> None:
    import matplotlib

    matplotlib.use("Agg")
    import matplotlib.pyplot as plt

    out = ROOT / "media" / "figures"
    d = sio.loadmat(DATA / "removal-test" / "70Deg.mat")

    fig = plt.figure(figsize=(13, 5.5))
    for i, (label, k) in enumerate([("Before removal", "s"), ("After removing 29.3 t", "r")]):
        x, y, z = _flat(d["X" + k], d["Y" + k], d["Z" + k])
        ax = fig.add_subplot(1, 2, i + 1, projection="3d")
        tri = Delaunay(np.c_[x, y]).simplices
        ax.plot_trisurf(x, y, z, triangles=tri, cmap="YlOrBr_r", linewidth=0.1, edgecolor="k", alpha=0.95)
        ax.scatter(x, y, z, s=2, c="k")
        ax.set_title(f"{label}\n{len(x)} measured points", fontsize=12)
        ax.set_xlabel("x (m)")
        ax.set_ylabel("y (m)")
        ax.set_zlabel("height (m)")
        ax.set_zlim(11, 16.5)
        ax.view_init(elev=28, azim=-60)
    fig.tight_layout()
    fig.savefig(out / "removal-test-surfaces.png", dpi=130)
    plt.close(fig)

    fig, ax = plt.subplots(figsize=(8, 4.2))
    labels = [f"{r['method']}\n{'edited' if r['file'].startswith('Edited') else 'raw'} data" for r in rows]
    vals = [r["removed_t"] for r in rows]
    colors = ["#2a6f97" if r["method"] == "hull" else "#e07a1f" for r in rows]
    ax.bar(labels, vals, color=colors)
    ax.axhline(REMOVED_T, color="k", ls="--", lw=1)
    ax.text(3.45, REMOVED_T + 0.6, "weighbridge: 29.3 t", ha="right", fontsize=9)
    for i, (v, r) in enumerate(zip(vals, rows)):
        ax.text(i, v + 0.5, f"{v:.1f} t\n({r['error_pct']:+.1f}%)", ha="center", fontsize=9)
    ax.set_ylabel("estimated removed wheat (t)")
    ax.set_ylim(0, max(vals) * 1.25)
    ax.set_title("Same two scans, four answers: the method matters")
    ax.spines[["top", "right"]].set_visible(False)
    fig.tight_layout()
    fig.savefig(out / "removal-test-sensitivity.png", dpi=130)
    plt.close(fig)

    # scan geometry: rays from the roof-centre sensor at 5 degree tilt steps
    fig, ax = plt.subplots(figsize=(7, 4.6))
    H, z0 = 16.81, 11.83
    roof_x = np.array([0, R_SILO])
    ax.plot([-R_SILO, -R_SILO, R_SILO, R_SILO], [0, z0, z0, 0], "k", lw=1.5)
    ax.plot([-R_SILO, 0, R_SILO], [z0, H, z0], "k", lw=1.5)
    xs = np.linspace(-R_SILO, R_SILO, 200)
    surf = 11.9 + 3.0 * np.exp(-(xs / 3.5) ** 2)  # illustrative pile, not measured
    ax.fill_between(xs, 0, surf, color="#e9c46a", alpha=0.8)
    for fi in range(0, 70, 5):
        dx = np.sin(np.radians(fi))
        dz = -np.cos(np.radians(fi))
        t = np.linspace(0, 20, 400)
        px, pz = t * dx, H + t * dz
        hit = np.argmax(pz <= np.interp(px, xs, surf))
        ax.plot(px[: hit + 1], pz[: hit + 1], color="#c1121f", lw=0.6)
        ax.plot(px[hit], pz[hit], "o", ms=2.5, color="#c1121f")
    ax.plot(0, H, "s", color="k", ms=7)
    ax.annotate("pan-tilt laser head\n(72 pan steps x 5 deg)", (0, H), (-8.5, 18.2), fontsize=9,
                arrowprops=dict(arrowstyle="->"))
    ax.set_aspect("equal")
    ax.set_xlim(-11, 11)
    ax.set_ylim(0, 19.5)
    ax.set_xlabel("m")
    ax.set_ylabel("m")
    ax.set_title("Scan geometry (illustrative): tilt 0-65 deg in 5 deg steps,\nrepeated every 5 deg of pan", fontsize=10)
    ax.spines[["top", "right"]].set_visible(False)
    fig.tight_layout()
    fig.savefig(out / "scan-geometry.png", dpi=130)
    plt.close(fig)
    print(f"Figures written to {out}")


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--figures", action="store_true")
    ap.add_argument("--csv", action="store_true")
    args = ap.parse_args()

    rows = removal_test()
    print("Removal test (29.3 t weighed out), density 0.85 t/m3")
    print(f"{'file':18} {'method':8} {'before m3':>10} {'after m3':>10} {'removed t':>10} {'error':>8}")
    for r in rows:
        print(f"{r['file']:18} {r['method']:8} {r['before_m3']:10.2f} {r['after_m3']:10.2f} "
              f"{r['removed_t']:10.2f} {r['error_pct']:+7.1f}%")

    print("\nRaw scans of 1396-04-31 (2017-07-22): total inventory estimate")
    print(f"{'file':34} {'points':>6} {'rings':>5} {'hull t':>8} {'surface t':>9}")
    for r in raw_scans():
        print(f"{r['file']:34} {r['points']:6d} {r['rings']:5d} {r['hull_t']:8.0f} {r['surface_t']:9.0f}")

    if args.csv:
        export_csv()
    if args.figures:
        figures(rows)


if __name__ == "__main__":
    main()
