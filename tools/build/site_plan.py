from kit import Site
from architecture import admin,bridge
from freight import warehouse
from yard import yard
from furnish import furnish

def create(seed=4803):
    s=Site(seed)
    admin(s)
    bridge(s)
    warehouse(s)
    yard(s)
    furnish(s)
    from field_detail import dress
    dress(s,seed)
    return s

if __name__=='__main__':
    s=create()
    print(s.counts)
    print('materials',sorted(set(q.material for q in s.quads if not q.material.startswith('label'))|{t[1] for t in s.tris}))
    print(len(s.quads),len(s.tris),len(s.colliders),len(s.props),len(s.lights),len(s.markers),len(s.decals),len(s.pools))
    print('surface area',sum(float((q.u@q.u*q.v@q.v)**.5) for q in s.quads if q.density))
