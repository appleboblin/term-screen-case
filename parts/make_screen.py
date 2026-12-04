# Writes waveshare-1.69-touch-approx.step. Run: freecadcmd make_screen.py
# Glass outline, standoff positions and depth match the Prospector case; the board size is from Waveshare's
# drawing. Glass thickness, layer heights and the connector are approximate.
# Origin: centre of the screen, standoff ends at z = 0, glass facing +z.
import os, Part
from FreeCAD import Vector as V
import math
# Prospector's outline: rounded corners and slightly curved short sides. r sets the size.
CX, CY, SX = 13.219, 9.598, 108.202
def slab(r, z0, z1):
    ux, uy = (CX + SX)/121.8, CY/121.8
    a0, a1 = math.atan2(uy, ux), math.pi/2
    am = (a0 + a1)/2
    def pt(a, sx, sy): return V(sx*(CX + r*math.cos(a)), sy*(CY + r*math.sin(a)), z0)
    e = []
    for sx, sy in ((1,1), (1,-1), (-1,1), (-1,-1)):
        e.append(Part.Arc(pt(a0,sx,sy), pt(am,sx,sy), pt(a1,sx,sy)).toShape())
    for s in (1, -1):
        e.append(Part.Arc(pt(a0,s,1), V(s*(121.8 - SX + r),0,z0), pt(a0,s,-1)).toShape())
        e.append(Part.makeLine(pt(a1,1,s), pt(a1,-1,s)))
    return Part.Face(Part.Wire(Part.__sortEdges__(e))).extrude(V(0,0,z1-z0))
STACK = 7.7   # standoff end to glass underside; V1/V2 boards differ
glass = slab(6.967, STACK, STACK + 1.8)
glass = glass.makeChamfer(0.8, [e for e in glass.Edges if e.BoundBox.ZMin > STACK + 1.79])
board = Part.makeBox(37.13, 29.77, 1.6, V(-37.13/2, -29.77/2, 3))
board = board.makeFillet(5, [e for e in board.Edges if e.BoundBox.ZLength > 1])
parts = [glass, slab(5.697, 4.6, STACK), board]
for x in (-15.008, 14.922):
    for y in (-11.285, 11.285):
        p = V(x, y, 0)
        parts.append(Part.makeCylinder(1.8, 3, p).cut(Part.makeCylinder(0.8, 3, p)))
parts.append(Part.makeBox(4.5, 20.6, 4.5, V(-12.2, -10.3, -1.5)))   # cable connector with plug
here = os.path.dirname(os.path.abspath(__file__))
c = Part.makeCompound(parts)
c.exportStep(os.path.join(here, "waveshare-1.69-touch-approx.step"))
b = c.BoundBox
print("screen", len(c.Solids), "solids, valid", c.isValid(), round(b.XLength,2), round(b.YLength,2), round(b.ZLength,2))
