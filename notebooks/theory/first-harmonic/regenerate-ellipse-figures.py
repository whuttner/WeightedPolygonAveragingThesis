"""Exact fixed-frame R = H^{-1}(A/lambda_1)H; no mode freezing."""
from pathlib import Path
import json
import numpy as np
from reportlab.pdfgen import canvas
from reportlab.lib.colors import HexColor, black

N, ALPHA = 24, 0.35
ROOT = next((p for p in Path(__file__).resolve().parents if (p / 'thesis.tex').exists()),
            Path(__file__).resolve().parent / 'thesis')
OUT = ROOT / 'figures'
OUT.mkdir(parents=True, exist_ok=True)
j = np.arange(N)
F = np.exp(2j * np.pi * np.outer(j, j) / N) / np.sqrt(N)
lam = (1-ALPHA) + ALPHA*np.exp(2j*np.pi*j/N)

def coefficients(irregular=False):
    c = np.zeros(N, complex)
    c[1] = 2.4*np.exp(.55j)
    c[-1] = .9*np.exp(-1.05j)
    if irregular:
        for k in range(2, N-1):
            c[k] = 1.4*(1+.25*np.cos(.71*k))*np.exp(1j*(.37*k*k+.19*k))
    else:
        for k, size, phase in [(2,.55,1.2),(3,.35,-.75),(4,.2,.95),(22,.15,-1.3)]:
            c[k] = size*np.exp(1j*phase)
    return c

def build(irregular=False):
    c = coefficients(irregular)
    p = F@c
    xi = np.exp(.5j*(np.angle(c[1])+np.angle(c[-1])))
    r = (abs(c[1])+abs(c[-1]))/(abs(c[1])-abs(c[-1]))
    def H(z):
        w = np.conj(xi)*z
        return w.real+1j*r*w.imag
    def inverse(z):
        return xi*(z.real+1j*z.imag/r)
    def step(z):
        w = H(z)
        return inverse(((1-ALPHA)*w+ALPHA*np.roll(w,-1))/lam[1])
    def at(m):
        return inverse(F@((lam/lam[1])**m * (F.conj().T@H(p))))
    pair = c.copy(); pair[2:-1] = 0
    target = F@pair
    theta = np.linspace(0,2*np.pi,601)
    oval = (c[1]*np.exp(1j*theta)+c[-1]*np.exp(-1j*theta))/np.sqrt(N)
    # Independent dense real representation and repeated direct corner updates.
    eye = np.eye(2*N)
    real_matrix = np.column_stack([np.r_[step(v[:N]+1j*v[N:]).real,
                                         step(v[:N]+1j*v[N:]).imag] for v in eye])
    assert np.linalg.norm(step(target)-target) < 1e-12
    assert np.linalg.norm(H(target)-(F@np.r_[0, (abs(c[1])+abs(c[-1]))*
                 np.exp(.5j*(np.angle(c[1])-np.angle(c[-1]))), np.zeros(N-2)])) < 1e-12
    snapshots = [0,10,40,240] if irregular else [0,10,30,80]
    direct = p.copy()
    diagnostics = []
    q = max(abs(lam[2:-1]))/abs(lam[1])
    for m in range(max(snapshots)+1):
        if m in snapshots:
            closed = at(m)
            assert np.linalg.norm(closed-direct) < 2e-11
            dense = np.linalg.matrix_power(real_matrix,m) @ np.r_[p.real,p.imag]
            assert np.linalg.norm(closed-(dense[:N]+1j*dense[N:])) < 2e-11
            aligned_error = np.linalg.norm(H(closed-target))
            assert aligned_error <= q**m*np.linalg.norm(H(p-target))+1e-12
            diagnostics.append({'m':m,'relative_error':float(np.linalg.norm(closed-target)/np.linalg.norm(target)),
                                'aligned_error':float(aligned_error)})
        direct = step(direct)
    return p,target,oval,snapshots,at,diagnostics,q

report = {}
for irregular in [False,True]:
    p,target,oval,times,at,diagnostics,q = build(irregular)
    width,height = (460,480)
    cols,rows = (2,2)
    margin,gap,bottom,top = 8,14,26,22
    side = min((width-2*margin-(cols-1)*gap)/cols,(height-bottom-top-(rows-1)*30)/rows)
    clouds = np.concatenate([oval]+[at(m) for m in times])
    cx = .5*(clouds.real.max()+clouds.real.min())
    cy = .5*(clouds.imag.max()+clouds.imag.min())
    half = .57*max(np.ptp(clouds.real),np.ptp(clouds.imag))
    name='ellipse-limit-irregular-sequence' if irregular else 'ellipse-limit-sequence'
    c=canvas.Canvas(str(OUT/f'{name}.pdf'),pagesize=(width,height))
    c.setTitle('Exact pair-aligned rescaled dynamics'+(' - irregular initial polygon' if irregular else ''))
    def line(points,x,y,color,weight):
        path=c.beginPath()
        for idx,z in enumerate(points):
            xx=x+(z.real-cx+half)*side/(2*half)
            yy=y+(z.imag-cy+half)*side/(2*half)
            if idx==0:path.moveTo(xx,yy)
            else:path.lineTo(xx,yy)
        c.setStrokeColor(color);c.setLineWidth(weight);c.drawPath(path)
    for idx,m in enumerate(times):
        row,col=divmod(idx,cols)
        x=margin+col*(side+gap)
        y=height-top-side-row*(side+30)
        c.setStrokeColor(black);c.setLineWidth(.5);c.rect(x,y,side,side)
        c.setFillColor(black);c.setFont('Times-Bold',12)
        c.drawCentredString(x+side/2,y+side+8,f'm = {m}')
        z=at(m)
        line(np.r_[z,z[0]],x,y,black,.85)
        for zz in z:
            xx=x+(zz.real-cx+half)*side/(2*half);yy=y+(zz.imag-cy+half)*side/(2*half)
            c.circle(xx,yy,1.4,stroke=0,fill=1)
        line(oval,x,y,HexColor('#c62828'),1.2)
    c.setFont('Times-Roman',10);c.setFillColor(black)
    c.drawCentredString(width/2,9,'Black: polygon at the stated step     Red: predicted limiting ellipse')
    c.save()
    report[name]={'n':N,'alpha':ALPHA,'q':float(q),
        'first_harmonic_energy_fraction':float(np.linalg.norm(target)**2/np.linalg.norm(p)**2),
        'snapshots':diagnostics}
Path(__file__).with_name('ellipse-verification.json').write_text(json.dumps(report,indent=2))
print(json.dumps(report,indent=2))
