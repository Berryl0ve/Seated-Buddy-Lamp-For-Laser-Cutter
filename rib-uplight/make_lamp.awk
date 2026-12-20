# Generates Glowforge cut files for the "Rib Uplight" table lamp. Units: inches.
# Run from this folder:  awk -f make_lamp.awk
function f(v) { v = sprintf("%.4f", v); sub(/0+$/, "", v); sub(/\.$/, "", v); return (v == "-0" ? "0" : v) }
function max(a, b) { return a > b ? a : b }
function W(z,   i, h, t, t2, t3) {          # rib width at height z (cubic Hermite through PZ/PW)
  for (i = 0; i < NP - 1; i++) if (z <= PZ[i+1] || i == NP - 2) {
    h = PZ[i+1] - PZ[i]; t = (z - PZ[i]) / h; t2 = t*t; t3 = t2*t
    return (2*t3 - 3*t2 + 1)*PW[i] + (t3 - 2*t2 + t)*h*MT[i] + (-2*t3 + 3*t2)*PW[i+1] + (t3 - t2)*h*MT[i+1]
  }
}
function save(path, w, h, body) {
  printf "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"%sin\" height=\"%sin\" viewBox=\"0 0 %s %s\">\n%s</svg>\n", f(w), f(h), f(w), f(h), body > path
  close(path)
}
# rib outline in local coords (u = r - RIN, z); builds arrays RU, RZ, count NR
function ribPoints(s,   k, j, z0, d) {
  NR = 0; RU[NR] = 0; RZ[NR++] = 0
  for (k = 0; k <= 200; k++) { z0 = H * k / 200; RU[NR] = W(z0); RZ[NR++] = z0 }
  RU[NR] = 0; RZ[NR++] = H
  for (j = NRING - 1; j >= 0; j--) {        # notches on the inner edge, top to bottom
    z0 = RINGZ[j]; d = W(z0 + s/2) / 2
    RU[NR] = 0; RZ[NR++] = z0 + s;  RU[NR] = d; RZ[NR++] = z0 + s
    RU[NR] = d; RZ[NR++] = z0;      RU[NR] = 0; RZ[NR++] = z0
  }
}
# flip=0: rib upright, inner edge at x; flip=1: rotated 180 deg, inner edge at x
function ribPath(x, y0, flip,   k, d, px, py) {
  d = ""
  for (k = 0; k < NR; k++) {
    if (!flip) { px = x + RU[k]; py = y0 + H - RZ[k] } else { px = x - RU[k]; py = y0 + RZ[k] }
    d = d (k ? "L" : "M") f(px) "," f(py) " "
  }
  return "<path " STROKE " d=\"" d "Z\"/>\n"
}
function ringSvg(cx, cy, R, rmid, rhole, s,   k, hw, al, th, ux, uy, vx, vy, d, sx, sy, out) {
  hw = s/2; al = sqrt(R*R - hw*hw); d = ""
  for (k = 0; k < NRIB; k++) {
    th = 2*PI*k/NRIB + PI/NRIB
    ux = cos(th); uy = sin(th); vx = -uy; vy = ux
    if (k == 0) { sx = cx + al*ux - hw*vx; sy = cy + al*uy - hw*vy; d = "M" f(sx) "," f(sy) " " }
    else d = d "A" f(R) "," f(R) " 0 0 1 " f(cx + al*ux - hw*vx) "," f(cy + al*uy - hw*vy) " "
    d = d "L" f(cx + rmid*ux - hw*vx) "," f(cy + rmid*uy - hw*vy) " L" f(cx + rmid*ux + hw*vx) "," f(cy + rmid*uy + hw*vy) " L" f(cx + al*ux + hw*vx) "," f(cy + al*uy + hw*vy) " "
  }
  d = d "A" f(R) "," f(R) " 0 0 1 " f(sx) "," f(sy) " Z"
  out = "<path " STROKE " d=\"" d "\"/>\n"
  if (rhole > 0) out = out "<circle " STROKE " cx=\"" f(cx) "\" cy=\"" f(cy) "\" r=\"" f(rhole) "\"/>\n"
  return out
}
BEGIN {
  PI = atan2(0, -1)
  # ---------------- design parameters ----------------
  H = 10.0; RIN = 1.6; NRIB = 8; SHEET = 11.0; GAP = 0.12
  NRING = 3; split("0.6 5.0 9.2", t1, " "); split("0 1.25 1.25", t2, " ")
  for (i = 0; i < 3; i++) { RINGZ[i] = t1[i+1] + 0; RINGIN[i] = t2[i+1] + 0 }
  NP = split("0 1 3 5 7 8.5 10", a, " "); split("1.15 1.35 1.55 1.2 0.8 0.72 0.95", b, " ")
  for (i = 0; i < NP; i++) { PZ[i] = a[i+1] + 0; PW[i] = b[i+1] + 0 }
  for (i = 0; i < NP; i++) { lo = (i > 0 ? i-1 : 0); hi = (i < NP-1 ? i+1 : NP-1); MT[i] = (PW[hi]-PW[lo]) / (PZ[hi]-PZ[lo]) }
  NF = 4; split("0.100 0.108 0.116 0.124", fs, " ")
  STROKE = "stroke=\"#ff0000\" stroke-width=\"0.01\" fill=\"none\""

  # ---------------- rib nesting ----------------
  mp = 0; maxR = 0
  for (k = 0; k <= 400; k++) { z = H*k/400; mp = max(mp, W(z) + W(H - z)); maxR = max(maxR, RIN + W(z)) }
  P = mp + GAP; totalW = 4*P + 3*GAP; MARG = (SHEET - totalW) / 2
  printf "Rib pair %s in, rib block %s in, margin %s in\n", f(P), f(totalW), f(MARG)
  printf "Lamp %s in tall, max diameter %s in\n", f(H), f(2*maxR)
  if (MARG < 0.15) { print "RIBS DO NOT FIT"; exit 1 }

  for (fi = 1; fi <= NF; fi++) {
    s = fs[fi] + 0; dir = "fit" fi; system("mkdir -p " dir)
    ribPoints(s)
    body = ""; y0 = (SHEET - H) / 2
    for (p = 0; p < 4; p++) { x0 = MARG + p*(P + GAP); body = body ribPath(x0, y0, 0) ribPath(x0 + P, y0, 1) }
    save(dir "/1_ribs_x8.svg", SHEET, SHEET, body)
    for (i = 0; i < 3; i++) { w = W(RINGZ[i] + s/2); RR[i] = RIN + w; RM[i] = RIN + w/2 }
    e = 0.2; c0 = e + RR[0]; c1 = SHEET - e - RR[1]
    if (sqrt(2)*(c1 - c0) < RR[0] + RR[1] + 0.1) { print "RINGS OVERLAP"; exit 1 }
    save(dir "/2_base_disc_and_middle_ring.svg", SHEET, SHEET, ringSvg(c0, c0, RR[0], RM[0], RINGIN[0], s) ringSvg(c1, c1, RR[1], RM[1], RINGIN[1], s))
    sz = 2*RR[2] + 0.4
    save(dir "/3_top_ring.svg", sz, sz, ringSvg(sz/2, sz/2, RR[2], RM[2], RINGIN[2], s))
    printf "%s slot %s: base dia %s, middle dia %s, top dia %s\n", dir, f(s), f(2*RR[0]), f(2*RR[1]), f(2*RR[2])
  }

  # ---------------- fit test coupon ----------------
  cw = 5.0; ch = 1.3; ox = 0.2; oy = 0.2; dp = 0.6
  d = "M" f(ox) "," f(oy) " "
  for (fi = 1; fi <= NF; fi++) {
    s = fs[fi] + 0; sx = ox + fi*cw/5
    d = d "L" f(sx - s/2) "," f(oy) " L" f(sx - s/2) "," f(oy + dp) " L" f(sx + s/2) "," f(oy + dp) " L" f(sx + s/2) "," f(oy) " "
  }
  d = d "L" f(ox + cw) "," f(oy) " L" f(ox + cw) "," f(oy + ch) " L" f(ox) "," f(oy + ch) " Z"
  body = "<path " STROKE " d=\"" d "\"/>\n"
  for (fi = 1; fi <= NF; fi++) {
    sx = ox + fi*cw/5
    for (j = 0; j < fi; j++) body = body "<circle " STROKE " cx=\"" f(sx + (j - (fi-1)/2)*0.16) "\" cy=\"" f(oy + 0.95) "\" r=\"0.04\"/>\n"
  }
  body = body "<rect " STROKE " x=\"" f(ox) "\" y=\"" f(oy + ch + 0.2) "\" width=\"1.5\" height=\"0.8\"/>\n"
  save("0_CUT_FIRST_fit_test.svg", cw + 0.4, ch + 1.4, body)

  # ---------------- side-view preview (not for cutting) ----------------
  sc = 40; pw = 2*maxR*sc + 200; ph = H*sc + 60; cx = (2*maxR*sc + 80)/2; base = ph - 30
  L = ""; Rt = ""
  for (k = 0; k <= 200; k++) { z = H*k/200; r = (RIN + W(z))*sc; y = base - z*sc; L = L f(cx - r) "," f(y) " "; Rt = f(cx + r) "," f(y) " " Rt }
  pv = "<rect width=\"100%\" height=\"100%\" fill=\"white\"/>\n"
  pv = pv "<polygon points=\"" L Rt "\" fill=\"#e8c99b\" stroke=\"#8a5a2b\" stroke-width=\"2\"/>\n"
  pv = pv "<rect x=\"" f(cx - RIN*sc) "\" y=\"0\" width=\"" f(2*RIN*sc) "\" height=\"" f(base - 0.6*sc) "\" fill=\"#fff3a8\" opacity=\"0.7\"/>\n"
  split("base disc|middle ring|top ring", nm, "|")
  for (i = 0; i < 3; i++) {
    r = (RIN + W(RINGZ[i]))*sc; y = base - (RINGZ[i] + 0.12)*sc
    pv = pv "<rect x=\"" f(cx - r) "\" y=\"" f(y) "\" width=\"" f(2*r) "\" height=\"5\" fill=\"#8a5a2b\"/>\n"
    pv = pv "<text x=\"" f(cx + maxR*sc + 10) "\" y=\"" f(y + 5) "\" font-family=\"sans-serif\" font-size=\"13\">" nm[i+1] "</text>\n"
  }
  pv = pv "<rect x=\"" f(cx - 1.45*sc) "\" y=\"" f(base - 1.5*sc) "\" width=\"" f(2.9*sc) "\" height=\"" f(0.8*sc) "\" rx=\"6\" fill=\"#ffd84d\" stroke=\"#b08a00\"/>\n"
  pv = pv "<text x=\"" f(cx) "\" y=\"" f(base - 1.0*sc) "\" text-anchor=\"middle\" font-family=\"sans-serif\" font-size=\"12\">LED puck</text>\n"
  pv = pv "<line x1=\"0\" y1=\"" f(base) "\" x2=\"" f(pw) "\" y2=\"" f(base) "\" stroke=\"#555\"/>\n"
  printf "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"%s\" height=\"%s\" viewBox=\"0 0 %s %s\">\n%s</svg>\n", f(pw), f(ph), f(pw), f(ph), pv > "preview_side_view.svg"
  print "Done."
}
