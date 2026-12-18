"""Independent circular buffer vs deque; software tests only."""
from collections import deque
from random import Random
DEPTH=8
def run():
    rng=Random(42)
    q=deque();mem=[0]*DEPTH;rp=wp=count=0
    covered=set();n=0
    ops=[(0,1,0),(1,0,1)] + [(1,0,i) for i in range(12)] + [(1,1,i) for i in range(12)] + [(0,1,0)]*12 + [(1,1,255)]
    ops += [(rng.randrange(2),rng.randrange(2),rng.randrange(256)) for _ in range(10000)]
    for w,r,d in ops:
        size=len(q)
        pop=r and size>0
        push=w and (size<DEPTH or pop)
        mpop=r and count!=0
        mpush=w and (count!=DEPTH or mpop)
        assert (bool(pop),bool(push))==(bool(mpop),bool(mpush))
        if pop:
            assert q.popleft()==mem[rp]
            rp=(rp+1)%DEPTH
        if push:
            q.append(d);mem[wp]=d;wp=(wp+1)%DEPTH
        count+=int(bool(mpush))-int(bool(mpop))
        assert count==len(q)
        assert list(q)==[mem[(rp+i)%DEPTH] for i in range(count)]
        covered.add((w,r,0 if size==0 else 2 if size==DEPTH else 1))
        n+=1
    assert len(covered)==12
    print(f"PASS: {n} operations, all 12 operation x occupancy categories exercised.")
    print("Reference-model checks only; RTL/UVM simulation pending.")
if __name__=="__main__":run()
