"""Independent oracle: brute point functions vs branching and chain gaps."""
from itertools import product, combinations_with_replacement
from math import comb

VALUES = tuple(range(5))

def compatible(r, d):
    return all(not r[i][j] or a <= b for i, a in d for j, b in d)

def saturate(t, d):
    return d + [(t[i], 4-a) for i, a in d]

def search(r, remaining, d, t=None):
    if not compatible(r, d if t is None else saturate(t, d)):
        return 0
    if not remaining:
        return 1
    x, *xs = remaining
    return sum(search(r, xs, [(x, k)] + d, t) for k in VALUES)

def gaps(n, d, top=4):
    known = {}
    for i, v in d:
        if not 0 <= i < n or not 0 <= v <= top or (i in known and known[i] != v):
            return 0
        known[i] = v
    result, prev, lo = 1, -1, 0
    for i, hi in sorted(known.items()) + [(n, top)]:
        if hi < lo:
            return 0
        k = i-prev-1
        result *= comb(k+hi-lo, k)
        prev, lo = i, hi
    return result

def dual_chain(n, d):
    k = n//2
    first = []
    for i,v in d:
        if not 0 <= i < n or not 0 <= v <= 4:
            return 0
        if i < k:
            first.append((i,v))
        elif n%2 and i == k:
            if v != 2:
                return 0
        else:
            first.append((n-1-i,4-v))
    return gaps(k, first, 2)

counts = dict(preorders=0, order=0, dual_structures=0, joint=0, chain=0, duplicate=0)
for n in range(4):
    pts = list(range(n))
    off = [(i,j) for i in pts for j in pts if i!=j]
    funcs = list(product(VALUES, repeat=n))
    partials = [[(i,a) for i,a in enumerate(row) if a is not None]
                for row in product((None,*VALUES),repeat=n)]
    for bits in product((False,True),repeat=len(off)):
        r = [[i==j for j in pts] for i in pts]
        for (i,j),b in zip(off,bits): r[i][j]=b
        if not all(not r[i][j] or not r[j][k] or r[i][k] for i in pts for j in pts for k in pts): continue
        counts['preorders']+=1
        mono=[h for h in funcs if all(not r[i][j] or h[i]<=h[j] for i in pts for j in pts)]
        for d in partials:
            actual=sum(all(h[i]==a for i,a in d) for h in mono)
            assert search(r,pts,d)==actual
            counts['order']+=1
        for t in product(pts,repeat=n):
            if not all(t[t[i]]==i and all(not r[i][j] or r[t[j]][t[i]] for j in pts) for i in pts): continue
            counts['dual_structures']+=1
            eq=[h for h in mono if all(h[t[i]]==4-h[i] for i in pts)]
            for d in partials:
                actual=sum(all(h[i]==a for i,a in d) for h in eq)
                assert search(r,pts,d,t)==actual
                counts['joint']+=1
        if n:
            assert search(r,pts+[0],[])==len(mono)
            assert search(r,list(reversed(pts)),[])==len(mono)
            assert search(r,pts,[(0,0),(0,4)])==0
            counts['duplicate']+=3
for n in range(6):
    mono=list(combinations_with_replacement(VALUES,n))
    eq=[h for h in mono if all(h[n-1-i]==4-h[i] for i in range(n))]
    assert len(mono)==comb(n+4,4) and len(eq)==comb(n//2+2,2)
    for row in product((None,*VALUES),repeat=n):
        d=[(i,a) for i,a in enumerate(row) if a is not None]
        assert gaps(n,d)==sum(all(h[i]==a for i,a in d) for h in mono)
        assert dual_chain(n,d)==sum(all(h[i]==a for i,a in d) for h in eq)
        counts['chain']+=1
assert counts==dict(preorders=35,order=6415,dual_structures=34,joint=5839,chain=9331,duplicate=102),counts
print(counts)
print('PASS: exhaustive branching and chain gap controls (not Lean replay)')
