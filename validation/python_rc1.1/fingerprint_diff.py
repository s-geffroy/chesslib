import sys
def load(f):
    d={}
    for l in open(f):
        if l.startswith('FP '):
            _,n,k,t,v,nt,nv,m=l.split()
            d[n]=dict(k=k,t=t,v=v,nt=nt,nv=nv,m=m)
    return d
a,b=load(sys.argv[1]),load(sys.argv[2])
rem=sorted(set(a)-set(b)); add=sorted(set(b)-set(a)); common=set(a)&set(b)
def ch(key): return sorted(n for n in common if a[n][key]!=b[n][key])
print(f"communs={len(common)} supprimés={len(rem)} ajoutés={len(add)}")
for key,lab in [('t','type brut'),('v','valeur brute'),('nt','TYPE NORMALISÉ'),('nv','VALEUR NORMALISÉE'),('m','module')]:
    l=ch(key); print(f"  {lab} différent : {len(l)}"); [print('   ',n,a[n]['k']) for n in l]
show=sys.argv[3:] and sys.argv[3]=='-v'
for lab,l,d in [('SUPPRIMÉ',rem,a),('AJOUTÉ',add,b)]:
    print(f"{lab} ({len(l)}) : kinds={sorted(set(d[n]['k'] for n in l))}")
    if show: [print('   ',n) for n in l]
# Instances supprimées : leur empreinte normalisée existe-t-elle parmi les ajoutées ?
addn={b[n]['nv'] for n in add}
print("supprimés dont la valeur normalisée est retrouvée dans un ajouté :", sum(a[n]['nv'] in addn for n in rem), "/", len(rem))
[print('   non retrouvé :',n) for n in rem if a[n]['nv'] not in addn]
