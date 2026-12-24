from pathlib import Path
import numpy as np
import math, json
rng=np.random.default_rng(20261101)
# Check actual polygon geometry independently of the spectral certificate.
def geometry(z):
 e=np.roll(z,-1)-z
 turns=np.angle(np.roll(e,-1)/e)
 sc=bool((np.all(turns>0) and abs(turns.sum()-2*np.pi)<1e-7) or (np.all(turns<0) and abs(turns.sum()+2*np.pi)<1e-7))
 # Strict circular ordering: positive principal-forward gaps total one turn,
 # or the same property after reversing orientation.
 z=z-z.mean()
 ratios=np.roll(z,-1)/z
 forward=np.mod(np.angle(ratios),2*np.pi)
 backward=np.mod(-np.angle(ratios),2*np.pi)
 src=bool(np.min(abs(z))>1e-12 and ((np.all(forward>1e-12) and abs(forward.sum()-2*np.pi)<1e-7) or (np.all(backward>1e-12) and abs(backward.sum()-2*np.pi)<1e-7)))
 return sc,src
checks=0; max_spectral_defect=0.; rows=[]
for n in [4,5,8,16,32,64,100]:
 j=np.arange(n); ell=np.minimum(j,n-j); w=ell[2:-1]**2
 raw=np.abs(rng.standard_normal((2000,n)))*np.exp(2j*np.pi*rng.random((2000,n)))
 coeff=np.fft.fft(raw,axis=1)/np.sqrt(n)
 gap=np.abs(np.abs(coeff[:,1])-np.abs(coeff[:,-1]))
 for alpha in [.15,.35,.5,.8]:
  eig=(1-alpha)+alpha*np.exp(2j*np.pi*j/n)
  rho=abs(eig[1]); ratios=abs(eig[2:-1])/rho
  eta=alpha*(1-alpha)
  # Nonasymptotic spectral inequality used in the proof.
  upper=np.exp(-4*eta*(ell[2:-1]**2-1)/n**2)
  max_spectral_defect=max(max_spectral_defect,float(np.max(ratios-upper)))
  logs=np.log(np.maximum(ratios,np.finfo(float).tiny))
  cert=[]
  for r in range(40):
   c=coeff[r]
   def W(m):return float(np.dot(w*np.abs(c[2:-1]),np.exp(m*logs)))
   lo=-1; hi=1
   while W(hi)>=gap[r]/4:hi*=2
   while hi-lo>1:
    mid=(lo+hi)//2
    if W(mid)<gap[r]/4:hi=mid
    else:lo=mid
   cert.append(hi)
   for m in [hi,hi+1,hi+10]:
    # Remove only the common shrinking scale for numerical stability.
    evolved=c*(eig/rho)**m;evolved[0]=0
    z=np.fft.ifft(evolved)*np.sqrt(n)
    assert all(geometry(z)),(n,alpha,r,m,geometry(z),W(m),gap[r])
    checks+=1
  rows.append(dict(n=n,alpha=alpha,replications=40,mean_certified_time=float(np.mean(cert)),scaled_mean=float(eta*np.mean(cert)/n**2),max_certified_time=max(cert)))
 print('n',n,'mean log+ inverse gap',float(np.maximum(0,-np.log(gap)).mean()))
assert max_spectral_defect<1e-12
# Conditional covariance identity for the Gaussian representation.
for n in [4,7,24,100]:
 t=2*np.pi*np.arange(n)/n
 theta=2*np.pi*rng.random((20000,n))
 a=np.stack([np.cos(theta-t),np.sin(theta-t),np.cos(theta+t),np.sin(theta+t)],axis=2)/np.sqrt(n)
 Q=np.einsum('bni,bnj->bij',a,a)
 assert np.max(abs(Q.mean(axis=0)-.5*np.eye(4)))<.025
report=dict(seed=20261101,certified_geometry_checks=checks,largest_spectral_bound_defect=max_spectral_defect,certified_time_experiments=rows)
Path(__file__).with_name('verification.json').write_text(json.dumps(report,indent=2))
print('Verified',checks,'certified polygon states; spectral and covariance checks passed.')
for row in rows:
 if row['alpha']==.35:print(row)

# Additional geometric-stability stress checks.
rng=np.random.default_rng(51007)
checks=0
for n in [4,5,8,16,32,64,100]:
 j=np.arange(n);ell=np.minimum(j,n-j);Dn=float(np.sqrt(np.sum(ell[1:]**4)))
 assert Dn<=n**2.5/4
 for aa,bb in [(1,.2),(.2,1),(1,.999),(1,0)]:
  a=aa*np.exp(.73j);b=bb*np.exp(-.19j)
  norm=np.sqrt(abs(a)**2+abs(b)**2);a/=norm;b/=norm
  chi=abs(abs(a)-abs(b));eps=chi/(4*Dn)
  base=np.zeros(n,complex);base[1]=a;base[-1]=b
  for rep in range(10):
   d=(rng.standard_normal(n)+1j*rng.standard_normal(n));d[0]=0
   d*=.99*eps/np.linalg.norm(d)
   z=np.fft.ifft(base+d)*np.sqrt(n)
   assert all(geometry(z)),(n,aa,bb,rep,eps,geometry(z))
   checks+=1
print('Dimension-dependent stability checks passed:',checks)
p=Path(__file__).with_name('verification.json')
report=json.loads(p.read_text());report['additional_stability_checks']=checks
p.write_text(json.dumps(report,indent=2))
