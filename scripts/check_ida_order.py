"""Independent exhaustive finite oracle for order and joint dual constraints."""
from itertools import product

VALUES = tuple(range(5))
counts = dict(preorders=0, order_partial=0, order_compatible=0,
              point_tests=0, dual_structures=0, dual_partial=0,
              dual_compatible=0, joint_point_tests=0, joint_positive=0)


def agrees(h, d):
    return all(h[i] == a for i, a in d)


def compatible(r, d):
    return all(not r[i][j] or a <= b for i, a in d for j, b in d)


def saturate(t, d):
    return d + [(t[i], 4-a) for i, a in d]


def run(n):
    pts = range(n)
    off = [(i, j) for i in pts for j in pts if i != j]
    funcs = list(product(VALUES, repeat=n))
    partials = [[(i, a) for i, a in enumerate(row) if a is not None]
                for row in product((None, *VALUES), repeat=n)]
    for bits in product((False, True), repeat=len(off)):
        r = [[i == j for j in pts] for i in pts]
        for (i, j), b in zip(off, bits):
            r[i][j] = b
        if not all(not r[i][j] or not r[j][k] or r[i][k]
                   for i in pts for j in pts for k in pts):
            continue
        counts["preorders"] += 1
        mono = [h for h in funcs if all(not r[i][j] or h[i] <= h[j]
                                        for i in pts for j in pts)]
        for d in partials:
            ms = [h for h in mono if agrees(h, d)]
            hc = compatible(r, d)
            assert hc == bool(ms)
            counts["order_partial"] += 1
            counts["order_compatible"] += hc
            if hc:
                lo = tuple(max((a for i, a in d if r[i][x]), default=0)
                           for x in pts)
                assert lo in ms and all(all(a <= b for a,b in zip(lo,h)) for h in ms)
            for x in pts:
                for k in VALUES:
                    pred = hc and all((not r[i][x] or a <= k)
                                      and (not r[x][i] or k <= a) for i,a in d)
                    assert pred == any(h[x] == k for h in ms)
                    counts["point_tests"] += 1
        for t in product(pts, repeat=n):
            if not all(t[t[i]] == i and all(not r[i][j] or r[t[j]][t[i]]
                                            for j in pts) for i in pts):
                continue
            counts["dual_structures"] += 1
            eq = [h for h in mono if all(h[t[i]] == 4-h[i] for i in pts)]
            for d in partials:
                sat = saturate(t, d)
                ms = [h for h in eq if agrees(h, d)]
                hc = compatible(r, sat)
                assert hc == bool(ms)
                counts["dual_partial"] += 1
                counts["dual_compatible"] += hc
                if hc:
                    h = next(h for h in mono if agrees(h, sat))
                    mid = tuple(sorted((h[i], 4-h[t[i]], 2))[1] for i in pts)
                    assert mid in ms
                for x in pts:
                    for k in VALUES:
                        pred = compatible(r, saturate(t, [(x,k)] + d))
                        assert pred == any(h[x] == k for h in ms)
                        counts["joint_point_tests"] += 1
                        counts["joint_positive"] += pred


for n in range(4):
    run(n)
assert counts == dict(preorders=35, order_partial=6415, order_compatible=3315,
                      point_tests=95430, dual_structures=34, dual_partial=5839,
                      dual_compatible=475, joint_point_tests=86430, joint_positive=1530)
print(counts)
print("PASS: independent order/duality finite controls (not Lean kernel replay)")
