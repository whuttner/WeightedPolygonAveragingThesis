(* Reproducible Figures 3.3 and 3.4. Run via the adjacent notebook or Get.
   Exact fixed initial frame: R = H^-1 . (A/lambda1) . H.
   No projection overwrite and no normalization by Abs[lambda1]. *)
ClearAll[FourierVector, ReconstructFromFourier, CenterPolygon,
  AlignmentFrame, PairAlignedIterate, FirstHarmonicProjection,
  AssociatedEllipseCurve, RepresentativeInitialPolygon,
  IrregularInitialPolygon, DrawEllipseSequence];
figureDirectory = FileNameJoin[{DirectoryName[$InputFileName],
  "..", "..", "..", "figures"}];
If[!DirectoryQ[figureDirectory],
  Print["Missing thesis figures directory: ", figureDirectory]; Abort[]];
n = 24; alpha = 0.35;
CenterPolygon[p_List] := p - Mean[p];
FourierVector[p_List] := Module[{nn = Length[p]},
  Table[Sum[p[[j + 1]] Exp[-2 Pi I k j/nn], {j, 0, nn - 1}]/Sqrt[nn],
    {k, 0, nn - 1}]];
ReconstructFromFourier[c_List] := Module[{nn = Length[c]},
  Table[Sum[c[[k + 1]] Exp[2 Pi I k j/nn], {k, 0, nn - 1}]/Sqrt[nn],
    {j, 0, nn - 1}]];
AlignmentFrame[p_List] := Module[{c = FourierVector[p], aa, bb, xi, r},
  aa = Abs[c[[2]]]; bb = Abs[c[[-1]]];
  If[Min[aa, bb] < 10^-12 || Abs[aa - bb] < 10^-12, Abort[]];
  xi = Exp[I (Arg[c[[2]]] + Arg[c[[-1]]])/2];
  r = (aa + bb)/(aa - bb);
  {Function[z, With[{w = Conjugate[xi] z}, Re[w] + I r Im[w]]],
   Function[z, xi (Re[z] + I Im[z]/r)]}];
PairAlignedIterate[p_List, a_?NumericQ, m_Integer?NonNegative] :=
 Module[{h, hinv, c, lambda, nn = Length[p]},
  {h, hinv} = AlignmentFrame[p]; (* Construct once from initial p. *)
  c = FourierVector[h[CenterPolygon[p]]];
  lambda = Table[(1 - a) + a Exp[2 Pi I k/nn], {k, 0, nn - 1}];
  hinv[ReconstructFromFourier[(lambda/lambda[[2]])^m c]]];
FirstHarmonicProjection[p_List] := Module[{c = FourierVector[p], d},
  d = ConstantArray[0, Length[p]]; d[[2]] = c[[2]]; d[[-1]] = c[[-1]];
  ReconstructFromFourier[d]];
AssociatedEllipseCurve[p_List] := Module[{c = FourierVector[p], nn = Length[p]},
  Function[t, (c[[2]] Exp[I t] + c[[-1]] Exp[-I t])/Sqrt[nn]]];
RepresentativeInitialPolygon[nn_Integer] := Module[{c = ConstantArray[0, nn]},
  c[[2]] = 2.4 Exp[0.55 I]; c[[-1]] = 0.9 Exp[-1.05 I];
  c[[3]] = 0.55 Exp[1.2 I]; c[[4]] = 0.35 Exp[-0.75 I];
  c[[5]] = 0.2 Exp[0.95 I]; c[[-2]] = 0.15 Exp[-1.3 I];
  ReconstructFromFourier[c]];
IrregularInitialPolygon[nn_Integer] := Module[{c = ConstantArray[0, nn]},
  c[[2]] = 2.4 Exp[0.55 I]; c[[-1]] = 0.9 Exp[-1.05 I];
  Do[c[[k + 1]] = 1.4 (1 + 0.25 Cos[0.71 k]) Exp[I (0.37 k^2 + 0.19 k)],
    {k, 2, nn - 2}]; ReconstructFromFourier[c]];
DrawEllipseSequence[p_List, times_List, columns_Integer, filename_String] :=
 Module[{states, curve, oval, all, center, half, range, panels, h, hinv,
   direct, target, lambda1, t, z, figure},
  states = PairAlignedIterate[p, alpha, #] & /@ times;
  curve = AssociatedEllipseCurve[p];
  oval = curve /@ Subdivide[0, 2 Pi, 600];
  target = FirstHarmonicProjection[p];
  {h, hinv} = AlignmentFrame[p];
  lambda1 = (1 - alpha) + alpha Exp[2 Pi I/Length[p]];
  (* Independent step-by-step check with the SAME fixed h and hinv. *)
  direct = p;
  Do[If[MemberQ[times, t],
     z = PairAlignedIterate[p, alpha, t];
     If[Norm[direct - z] > 10^-9, Print["Iteration check failed"]; Abort[]]];
    z = h[direct]; direct = hinv[((1 - alpha) z + alpha RotateLeft[z])/lambda1],
    {t, 0, Max[times]}];
  z = h[target];
  If[Norm[hinv[((1 - alpha) z + alpha RotateLeft[z])/lambda1] - target] > 10^-10,
    Print["Fixed first-harmonic check failed"]; Abort[]];
  all = ReIm /@ Join[Flatten[states], oval];
  center = Mean /@ (MinMax /@ Transpose[all]);
  half = 0.57 Max[(Max[#] - Min[#] &) /@ Transpose[all]];
  range = ({# - half, # + half} &) /@ center;
  panels = MapThread[Function[{points, m}, Graphics[{
    Black, AbsoluteThickness[1], Line[Append[ReIm /@ points, ReIm[First[points]]]],
    PointSize[0.012], Point[ReIm /@ points],
    RGBColor[0.776, 0.157, 0.157], AbsoluteThickness[1.3], Line[ReIm /@ oval]},
    PlotRange -> range, Frame -> True, FrameTicks -> None, Axes -> False,
    AspectRatio -> 1, PlotLabel -> Style[Row[{"m = ", m}], 13, Bold],
    ImageSize -> 280]], {states, times}];
  figure = Labeled[GraphicsGrid[Partition[panels, columns], Spacings -> {0.3, 0.4}],
    Style["Black: polygon at the stated step     Red: predicted limiting ellipse", 11], Bottom];
  Export[FileNameJoin[{figureDirectory, filename}], figure, "PDF"]];
DrawEllipseSequence[RepresentativeInitialPolygon[n], {0, 10, 30, 80}, 2,
  "ellipse-limit-sequence.pdf"];
DrawEllipseSequence[IrregularInitialPolygon[n], {0, 10, 40, 240}, 2,
  "ellipse-limit-irregular-sequence.pdf"];
