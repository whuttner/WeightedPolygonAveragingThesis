(* ::Package:: *)

(* HighReplicationVerification.wl
   Downstream OLS/WLS comparison, curvilinear-fit verification, and final
   protection of the predicates, shared by
     notebooks/simulations/high-replication/pilot-k16.nb
     notebooks/simulations/high-replication/production-k4096.nb
   Evaluate after the main Monte Carlo results have been computed.  Loaded
   into the Global` context by Get; the code is unchanged from the cells it
   replaces. *)

(* OLS/WLS comparison and downstream verification *)
aMsrcOLSVals = Lookup[results, "aMsrcOLS"];
aMsrcWLSVals = Lookup[results, "aMsrcWLS"];
aMscOLSVals = Lookup[results, "aMscOLS"];
aMscWLSVals = Lookup[results, "aMscWLS"];

srcPercentDifferences = Lookup[results, "SRCPercentDifference"];
scPercentDifferences = Lookup[results, "SCPercentDifference"];

scaledAMsrcOLSVals = aMsrcOLSVals alphaVals (1 - alphaVals);
scaledAMsrcWLSVals = aMsrcWLSVals alphaVals (1 - alphaVals);
scaledAMscOLSVals = aMscOLSVals alphaVals (1 - alphaVals);
scaledAMscWLSVals = aMscWLSVals alphaVals (1 - alphaVals);

xyMsrcOLS = Transpose[{invGapVals, aMsrcOLSVals}];
xyMsrcWLS = Transpose[{invGapVals, aMsrcWLSVals}];
xyMscOLS = Transpose[{invGapVals, aMscOLSVals}];
xyMscWLS = Transpose[{invGapVals, aMscWLSVals}];

linFitMsrcOLS = LinearModelFit[xyMsrcOLS, x, x];
linFitMsrcWLS = LinearModelFit[xyMsrcWLS, x, x];
linFitMscOLS = LinearModelFit[xyMscOLS, x, x];
linFitMscWLS = LinearModelFit[xyMscWLS, x, x];

olsWlsDifferenceSummary = <|
  "SRCMaxAbsPercentDifference" -> Max[Abs[srcPercentDifferences]],
  "SRCMeanAbsPercentDifference" -> Mean[Abs[srcPercentDifferences]],
  "SCMaxAbsPercentDifference" -> Max[Abs[scPercentDifferences]],
  "SCMeanAbsPercentDifference" -> Mean[Abs[scPercentDifferences]]
|>;

Print[""];
Print["=== OLS/WLS quadratic-coefficient comparison (fit n = 16..24) ==="];
Print @ Grid[
  Prepend[
    Table[
      {
        alphaVals[[i]],
        aMsrcOLSVals[[i]],
        aMsrcWLSVals[[i]],
        srcPercentDifferences[[i]],
        aMscOLSVals[[i]],
        aMscWLSVals[[i]],
        scPercentDifferences[[i]]
      },
      {i, Length[alphaVals]}
    ],
    {"alpha", "SRC OLS", "SRC WLS", "SRC % diff.", "SC OLS", "SC WLS", "SC % diff."}
  ],
  Frame -> All
];

Print[""];
Print["=== OLS/WLS difference summary (%) ==="];
Print[olsWlsDifferenceSummary];

Print[""];
Print["=== Inverse-gap scaling comparison ==="];
Print @ Grid[
  {
    {"Series", "Best-fit model", "R^2"},
    {"SRC OLS", Normal[linFitMsrcOLS], linFitMsrcOLS["RSquared"]},
    {"SRC WLS", Normal[linFitMsrcWLS], linFitMsrcWLS["RSquared"]},
    {"SC OLS", Normal[linFitMscOLS], linFitMscOLS["RSquared"]},
    {"SC WLS", Normal[linFitMscWLS], linFitMscWLS["RSquared"]}
  },
  Frame -> All
];

olsWlsDownstreamVerification = <|
  "FitNs" -> Range[16, 24],
  "AlphaCount" -> Length[alphaVals],
  "SRCOLSCount" -> Length[aMsrcOLSVals],
  "SRCWLSCount" -> Length[aMsrcWLSVals],
  "SCOLSCount" -> Length[aMscOLSVals],
  "SCWLSCount" -> Length[aMscWLSVals],
  "AllCoefficientArraysNumeric" ->
    And[
      AllTrue[aMsrcOLSVals, NumericQ],
      AllTrue[aMsrcWLSVals, NumericQ],
      AllTrue[aMscOLSVals, NumericQ],
      AllTrue[aMscWLSVals, NumericQ]
    ],
  "AllScaledArraysNumeric" ->
    And[
      AllTrue[scaledAMsrcOLSVals, NumericQ],
      AllTrue[scaledAMsrcWLSVals, NumericQ],
      AllTrue[scaledAMscOLSVals, NumericQ],
      AllTrue[scaledAMscWLSVals, NumericQ]
    ],
  "AllScalingFitsAvailable" ->
    And[
      linFitMsrcOLS =!= $Failed,
      linFitMsrcWLS =!= $Failed,
      linFitMscOLS =!= $Failed,
      linFitMscWLS =!= $Failed
    ]
|>;

Print[""];
Print["=== Integrated OLS/WLS downstream verification ==="];
Print[olsWlsDownstreamVerification];

(* Curvilinear verification and final protection *)
curvilinearVerification = <|
  "ResultCount" -> Length[results],
  "AllSRCFitsAvailable" ->
    AllTrue[results, Function[result, AssociationQ[result] && result["FitMsrc"] =!= $Failed]],
  "AllSCFitsAvailable" ->
    AllTrue[results, Function[result, AssociationQ[result] && result["FitMsc"] =!= $Failed]],
  "AllSRCFitsMatchStoredOLS" ->
    AllTrue[results, Function[result, AssociationQ[result] && TrueQ[result["SRCMatchesStoredOLS"]]]],
  "AllSCFitsMatchStoredOLS" ->
    AllTrue[results, Function[result, AssociationQ[result] && TrueQ[result["SCMatchesStoredOLS"]]]]
|>;

Print[""];
Print["=== Curvilinear diagnostic verification ==="];
Print[curvilinearVerification];

Protect[StrictlyRadiallyConvexQ];

If[
  ListQ[results] && AssociationQ[curvilinearVerification],
  Print[
    "Curvilinear quadratic fit plots were generated during the main per-alpha computation."
  ];
  Print[curvilinearVerification],
  Print[
    "Curvilinear diagnostic verification is unavailable: evaluate the main Monte Carlo and regression input first."
  ]
];
