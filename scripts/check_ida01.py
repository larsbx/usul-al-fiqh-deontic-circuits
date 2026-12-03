#!/usr/bin/env python3
"""Independent finite controls: enumerate case functions, not feature functions."""
from collections import Counter
from itertools import product


def count_extensions(encoder, known, labels):
    """Independent oracle: all case functions, reject disagreements and fibers."""
    return sum(
        all(h[i] == h[j] for i in range(len(encoder)) for j in range(len(encoder))
            if encoder[i] == encoder[j])
        and all(h[i] == v for i, v in known)
        for h in product(labels, repeat=len(encoder))
    )


def formula(encoder, known, labels):
    forced = {}
    for i, label in known:
        f = encoder[i]
        if f in forced and forced[f] != label:
            return 0
        forced[f] = label
    return len(labels) ** len(set(encoder) - forced.keys())


def check(encoder, known, labels, expected=None):
    actual = count_extensions(encoder, known, labels)
    assert actual == formula(encoder, known, labels), (encoder, known, labels, actual)
    if expected is not None:
        assert actual == expected
    return actual


labels = tuple(range(5))
counts = Counter()
for row in product((None, *labels), repeat=3):
    known = [(i, v) for i, v in enumerate(row) if v is not None]
    actual = check((0, 1, 2), known, labels)
    counts[len(known), actual] += 1
assert sum(counts.values()) == 216
assert sum(k[1] * v for k, v in counts.items()) == 1000
for (a, count), assignments in sorted(counts.items()):
    print(f"attested={a} partials={assignments} per_partial={count} incidences={count*assignments}")

conflicts = 0
for a, b in product(labels, repeat=2):
    if a != b:
        check((0, 0, 1), [(0, a), (1, b)], labels, 0)
        check((0, 1), [(0, a), (0, b)], labels, 0)
        conflicts += 1
assert conflicts == 20
print(f"conflicting label pairs={conflicts}; same-case and same-feature controls={2*conflicts}")

cases = [
    ('duplicate', (0, 1), [(0, 4), (0, 4)], labels, 5),
    ('duplicate removed', (0, 1), [(0, 4)], labels, 5),
    ('same-feature duplicate', (0, 0, 1), [(0, 4), (1, 4)], labels, 5),
    ('unreachable ambient values', (10, 99), [(0, 4)], labels, 5),
    ('all attested', (0, 0, 1), [(0, 1), (2, 3)], labels, 1),
    ('empty reachable', (), [], labels, 1),
    ('empty known', (0, 0, 1), [], labels, 25),
    ('singleton carrier', (0, 0, 1), [], (0,), 1),
    ('empty carrier, empty domain', (), [], (), 1),
    ('empty carrier, nonempty domain', (0,), [], (), 0),
]
for name, encoder, known, carrier, expected in cases:
    print(f"{name}: {check(encoder, known, carrier, expected)}")

# Additional exhaustive non-injective encoders and known lists, including repetitions.
additional = 0
for n in range(4):
    for encoder in product(range(3), repeat=n):
        for carrier in ((), (0,), (0, 1), labels):
            rows = list(product(range(n), carrier))
            for k in range(3):
                for known in product(rows, repeat=k):
                    check(encoder, known, carrier)
                    additional += 1
print(f"additional exhaustive encoder/list/carrier controls={additional}")
print('PASS: independent finite controls (not Lean kernel replay)')
