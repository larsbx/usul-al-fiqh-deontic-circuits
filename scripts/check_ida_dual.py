"""Independent finite oracle for paired and fixed involution orbits."""
from itertools import product

CARRIER = tuple(range(5))


def run(pairs, fixed):
    n = 2 * pairs + fixed
    models = [h for h in product(CARRIER, repeat=n)
              if all(h[2*i + 1] == 4 - h[2*i] for i in range(pairs))
              and all(h[i] == 2 for i in range(2*pairs, n))]
    partials = compatible = incidences = 0
    for labels in product((None, *CARRIER), repeat=n):
        free = 0
        consistent = True
        for i in range(pairs):
            a, b = labels[2*i:2*i+2]
            free += a is None and b is None
            if a is not None and b is not None and a != 4-b:
                consistent = False
        if any(v is not None and v != 2 for v in labels[2*pairs:]):
            consistent = False
        predicted = 5**free if consistent else 0
        actual = sum(all(v is None or h[i] == v for i, v in enumerate(labels))
                     for h in models)
        assert actual == predicted, (labels, actual, predicted)
        partials += 1
        compatible += actual > 0
        incidences += actual
    return partials, compatible, incidences, len(models)


expected = {
    (0, 0): (1, 1, 1, 1),
    (0, 1): (6, 2, 2, 1),
    (1, 0): (36, 16, 20, 5),
    (1, 1): (216, 32, 40, 5),
    (2, 1): (7776, 512, 800, 25),
}
for shape, result in expected.items():
    actual = run(*shape)
    assert actual == result
    print(shape, actual)
print("PASS: dual orbit finite controls (not Lean kernel replay)")
