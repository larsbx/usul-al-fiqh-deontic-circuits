"""Independent exhaustive controls for reachable-domain interpretation counts."""
from itertools import product


def extensions(encoder, carrier, known):
    # Enumerate functions on actual cases, not on the feature codomain.
    return [values for values in product(carrier, repeat=len(encoder))
            if all(encoder[i] != encoder[j] or values[i] == values[j]
                   for i in range(len(encoder)) for j in range(len(encoder)))
            and all(values[i] == v for i, v in known)]


def check(encoder, carrier, known, expected):
    actual = extensions(encoder, carrier, known)
    fixed = {}
    conflict = False
    for i, value in known:
        feature = encoder[i]
        conflict |= feature in fixed and fixed[feature] != value
        fixed[feature] = value
    free = set(encoder) - fixed.keys()
    predicted = 0 if conflict else len(carrier) ** len(free)
    assert len(actual) == predicted == expected, (encoder, known, actual, predicted)
    if not conflict:
        reps = [encoder.index(f) for f in sorted(free)]
        images = [tuple(h[i] for i in reps) for h in actual]
        assert len(images) == len(set(images))
        assert set(images) == set(product(carrier, repeat=len(reps)))
    return len(actual)


def main():
    carrier = tuple(range(5))
    cases = incidences = 0
    for mask in range(8):
        fixed = [i for i in range(3) if mask & (1 << i)]
        for labels in product(carrier, repeat=len(fixed)):
            incidences += check((0, 1, 2), carrier, list(zip(fixed, labels)),
                                5 ** (3 - len(fixed)))
            cases += 1
    assert (cases, incidences) == (216, 1000)
    conflicts = 0
    for a, b in product(carrier, repeat=2):
        if a != b:
            check((0, 0, 2), carrier, [(0, a), (1, b)], 0)
            conflicts += 1
    controls = [
        ((0, 0, 2), carrier, [(0, 1), (0, 1), (1, 1)], 5),
        ((0, 0, 2), carrier, [], 25),  # feature 1 is unreachable
        ((0, 0, 2), carrier, [(0, 1), (2, 3)], 1),
        ((), carrier, [], 1),
        ((0,), carrier, [], 5),
        ((0,), carrier, [(0, 2)], 1),
        ((0, 1, 2), (0,), [], 1),  # singleton answer carrier
    ]
    for args in controls:
        check(*args)
    print(f"PASS: {cases} partial assignments, {incidences} incidences, "
          f"{conflicts} conflicting labels, {len(controls)} edge controls")


if __name__ == "__main__":
    main()
