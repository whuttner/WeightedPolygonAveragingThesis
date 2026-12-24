(* ::Package:: *)

(* HighReplicationCommon.wl
   Seeding, polygon-geometry utilities, and the strengthened,
   orientation-neutral convexity predicates shared by
     notebooks/simulations/high-replication/pilot-k16.nb
     notebooks/simulations/high-replication/production-k4096.nb
   Loaded into the Global` context by Get from each notebook; the code is
   unchanged from the cells it replaces. *)

(* Seeding and geometry utilities *)
SeedIt[seed_] :=
  BlockRandom @ Quiet[
    SeedRandom[Mod[Hash[seed], 2^31 - 1, 1]],
    {SeedRandom::seed}
  ];

Options[RandomHalfNormalPolygon] = {EnforceSigma1 -> True};

RandomHalfNormalPolygon[
  n_Integer?Positive,
  seed_ : Automatic,
  opts : OptionsPattern[]
] :=
  Module[{r, theta, s, enforce = TrueQ @ OptionValue[EnforceSigma1]},
    If[
      seed === Automatic,
      r = RandomVariate[HalfNormalDistribution[1.], n];
      theta = RandomReal[{0., 2. Pi}, n],
      s = Mod[Hash[seed], 2^31 - 1, 1];
      BlockRandom[
        Quiet[SeedRandom[s], {SeedRandom::seed}];
        r = RandomVariate[HalfNormalDistribution[1.], n];
        theta = RandomReal[{0., 2. Pi}, n]
      ]
    ];

    If[
      enforce && n >= 2,
      With[{sigmaHat = Sqrt[Mean[r^2]]},
        If[sigmaHat > 0., r = r/sigmaHat]
      ]
    ];

    r Exp[I theta]
  ];

AAlphaStep[alpha_?NumericQ, v_List] :=
  (1 - alpha) v + alpha RotateLeft[v];

ClosePolygon[v_List] :=
  If[Length[v] >= 2 && Last[v] === First[v], v, Append[v, First[v]]];

CenterPolygon[v_List] := v - Mean[v];

toXY[z_] := {Re[z], Im[z]};

Iterate[alpha_?NumericQ, p_List, m_Integer?NonNegative] :=
  Nest[AAlphaStep[alpha, #] &, p, m];

(* Canonical strengthened, orientation-neutral convexity predicates. *)

If[MemberQ[Attributes[StrictlyRadiallyConvexQ], Protected],
  Unprotect[StrictlyRadiallyConvexQ]
];
If[MemberQ[Attributes[StrictlyConvexQ], Protected],
  Unprotect[StrictlyConvexQ]
];

ClearAll[StrictlyRadiallyConvexQ, StrictlyConvexQ];

StrictlyRadiallyConvexQ[p_List] :=
  Module[
    {
      n = Length[p],
      relTol = 1.*^-12,
      angleTol = 1.*^-12,
      windingTol = 1.*^-10,
      q, scale, theta, dCCW, dCW, sep
    },

    If[n < 3, Return[False]];

    q = N[p - Mean[p], MachinePrecision];
    scale = Max[Abs[q]];

    If[! NumericQ[scale] || scale == 0., Return[False]];
    If[Min[Abs[q]] <= relTol scale, Return[False]];

    theta = Arg[q];
    dCCW = Mod[RotateLeft[theta] - theta, 2 Pi];
    dCW = Mod[theta - RotateLeft[theta], 2 Pi];

    sep = Min[Min[#, 2 Pi - #] & /@ dCCW];
    If[sep <= angleTol, Return[False]];

    (Abs[Total[dCCW] - 2 Pi] <= windingTol) ||
    (Abs[Total[dCW] - 2 Pi] <= windingTol)
  ];

StrictlyConvexQ[pts_List] :=
  Module[
    {
      n = Length[pts],
      relTol = 1.*^-12,
      angleTol = 1.*^-12,
      windingTol = 1.*^-10,
      edges, scale, turns, positiveQ, negativeQ, target
    },

    If[n < 3, Return[False]];

    edges = N[RotateLeft[pts] - pts, MachinePrecision];
    scale = Max[Abs[edges]];

    If[! NumericQ[scale] || scale == 0., Return[False]];
    If[Min[Abs[edges]] <= relTol scale, Return[False]];

    turns = Arg[RotateLeft[edges]/edges];

    If[Min[Abs[turns]] <= angleTol, Return[False]];
    If[Min[Pi - Abs[turns]] <= angleTol, Return[False]];

    positiveQ = Min[turns] > angleTol;
    negativeQ = Max[turns] < -angleTol;

    If[! (positiveQ || negativeQ), Return[False]];

    target = If[positiveQ, 2 Pi, -2 Pi];
    Abs[Total[turns] - target] <= windingTol
  ];
