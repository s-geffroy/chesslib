import itertools,json

def interval(a,b): return set(range(min(a,b),max(a,b)+1))
def attack(a,x,occ): return a!=x and not ((interval(a,x)-{a,x})&occ)
counts=dict(cases=0,corridors_clear=0,initial_and_final_safe=0,retained_safe=0,removed_safe=0,disagreements=0,raw_disagreements=0)
examples=[]
for k,r in itertools.permutations(range(8),2):
    g,t=(6,5) if r>k else (2,3)
    path=interval(k,g)-{g}
    for a in set(range(8))-{k,r}:
        others=sorted(set(range(8))-{k,r,a})
        for bits in range(1<<len(others)):
            blockers={p for i,p in enumerate(others) if bits>>i&1}
            occ=blockers|{a,k,r}
            counts['cases']+=1
            if (interval(k,g)|interval(r,t))&(occ-{k,r}): continue
            counts['corridors_clear']+=1
            retained=not any(attack(a,x,occ-{k}) for x in path)
            removed=not any(attack(a,x,occ-{k,r}) for x in path)
            if retained!=removed:
                counts['raw_disagreements']+=1
                if len(examples)<5: examples.append(dict(k=k,r=r,a=a,blockers=sorted(blockers),g=g,t=t,initial_safe=not attack(a,k,occ),final_safe=not attack(a,g,(occ-{k,r})|{g,t})))
            if attack(a,k,occ) or attack(a,g,(occ-{k,r})|{g,t}): continue
            counts['initial_and_final_safe']+=1
            counts['retained_safe']+=retained
            counts['removed_safe']+=removed
            counts['disagreements']+=retained!=removed
assert counts['disagreements']==0
print(json.dumps(dict(counts=counts,raw_examples=examples),indent=2))
