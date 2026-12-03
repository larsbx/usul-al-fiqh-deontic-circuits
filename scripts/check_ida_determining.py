"""Independent exhaustive oracle for determining sets on finite preorders."""
from itertools import product
V = range(5)
counts = dict(posets=0, models=0, subsets=0, unique=0, preorders=0,
              preorder_models=0, preorder_subsets=0, dual_models=0, dual_subsets=0)
for n in range(4):
    p = range(n)
    off = [(i,j) for i in p for j in p if i!=j]
    masks = list(product((False,True),repeat=n))
    for bits in product((False,True),repeat=len(off)):
        r = [[i==j for j in p] for i in p]
        for (i,j),b in zip(off,bits):
            r[i][j] = b
        if not all(not r[i][j] or not r[j][k] or r[i][k]
                   for i in p for j in p for k in p):
            continue
        counts['preorders'] += 1
        models = [h for h in product(V,repeat=n)
                  if all(not r[i][j] or h[i]<=h[j] for i in p for j in p)]
        anti = all(not (r[i][j] and r[j][i]) for i,j in off)
        counts['posets'] += anti
        for h in models:
            critical = {i for i in p if
                        (h[i]>0 and not any(j!=i and r[j][i] and h[j]==h[i] for j in p))
                        or (h[i]<4 and not any(j!=i and r[i][j] and h[j]==h[i] for j in p))}
            counts['preorder_models'] += 1
            counts['models'] += anti
            for mask in masks:
                d = [i for i in p if mask[i]]
                unique = sum(all(g[i]==h[i] for i in d) for g in models)==1
                lower = all(h[x]==0 or any(r[y][x] and h[y]==h[x] for y in d) for x in p)
                upper = all(h[x]==4 or any(r[x][y] and h[y]==h[x] for y in d) for x in p)
                assert unique==(lower and upper)
                counts['preorder_subsets'] += 1
                if anti:
                    assert unique==critical.issubset(d)
                    counts['subsets'] += 1
                    counts['unique'] += unique
        for t in product(p,repeat=n):
            if not all(t[t[i]]==i and all(not r[i][j] or r[t[j]][t[i]] for j in p) for i in p):
                continue
            dual = [h for h in models if all(h[t[i]]==4-h[i] for i in p)]
            for h in dual:
                counts['dual_models'] += 1
                for mask in masks:
                    d = [(i,h[i]) for i in p if mask[i]]
                    actual = sum(all(g[i]==v for i,v in d) for g in dual)==1
                    def feasible(x,k):
                        a = d+[(x,k)]
                        a += [(t[i],4-v) for i,v in a]
                        return all(not r[i][j] or v<=w for i,v in a for j,w in a)
                    pred = all(not feasible(x,k) for x in p for k in V if k!=h[x])
                    assert actual==pred
                    counts['dual_subsets'] += 1
assert counts == dict(posets=24,models=1176,subsets=9151,unique=1414,
                      preorders=35,preorder_models=1351,preorder_subsets=10531,
                      dual_models=78,dual_subsets=555), counts
print(counts)
print("PASS: determining-set independent oracle (not Lean replay)")
