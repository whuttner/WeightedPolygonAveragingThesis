(* ::Package:: *)

BeginPackage["PolygonAveragingThesis`"];

InitializeThesisProject::usage =
  "InitializeThesisProject[startDirectory] locates the PolygonAveragingThesis project root, defines the standard project directories, creates them when necessary, prints their paths, and returns an Association of the resolved directories.";

FindThesisProjectDirectory::usage =
  "FindThesisProjectDirectory[startDirectory] searches upward from startDirectory for a directory containing the expected thesis-project structure.";

EnsureDirectory::usage =
  "EnsureDirectory[path] creates path, including intermediate directories, when it does not already exist.";

projectDirectory::usage =
  "projectDirectory is the resolved root directory of the PolygonAveragingThesis project.";

dataDirectory::usage =
  "dataDirectory is the project data directory.";

figureDirectory::usage =
  "figureDirectory is the project figures directory.";

tablesDirectory::usage =
  "tablesDirectory is the project tables directory.";

packagesDirectory::usage =
  "packagesDirectory is the project packages directory.";

Begin["`Private`"];

InitializeThesisProject::notfound =
  "Could not locate the PolygonAveragingThesis project root by searching upward from `1`.";

InitializeThesisProject::badstart =
  "The supplied start directory `1` is not a valid directory.";

FindThesisProjectDirectory::badstart =
  "The supplied start directory `1` is not a valid directory.";

projectRootCandidateQ[path_String] :=
  Module[
    {
      name,
      hasDataDirectory,
      hasNotebookDirectory,
      hasPackagesDirectory
    },

    name =
      FileNameTake[
        ExpandFileName[path]
      ];

    hasDataDirectory =
      DirectoryQ[
        FileNameJoin[
          {
            path,
            "data"
          }
        ]
      ];

    hasNotebookDirectory =
      DirectoryQ[
        FileNameJoin[
          {
            path,
            "notebooks"
          }
        ]
      ];

    hasPackagesDirectory =
      DirectoryQ[
        FileNameJoin[
          {
            path,
            "packages"
          }
        ]
      ];

    name === "PolygonAveragingThesis" ||
    (
      hasDataDirectory &&
      (
        hasNotebookDirectory ||
        hasPackagesDirectory
      )
    )
  ];

FindThesisProjectDirectory[
  startDirectory_String
] :=
  Module[
    {
      start,
      candidates
    },

    start =
      ExpandFileName[
        startDirectory
      ];

    If[
      ! DirectoryQ[start],
      Message[
        FindThesisProjectDirectory::badstart,
        startDirectory
      ];
      Return[$Failed]
    ];

    candidates =
      NestWhileList[
        ParentDirectory,
        start,
        ParentDirectory[#] =!= # &
      ];

    SelectFirst[
      candidates,
      projectRootCandidateQ,
      $Failed
    ]
  ];

EnsureDirectory[
  path_String
] :=
  Module[
    {
      expandedPath
    },

    expandedPath =
      ExpandFileName[
        path
      ];

    If[
      ! DirectoryQ[expandedPath],
      CreateDirectory[
        expandedPath,
        CreateIntermediateDirectories -> True
      ]
    ];

    expandedPath
  ];

InitializeThesisProject[
  startDirectory_String
] :=
  Module[
    {
      resolvedProjectDirectory
    },

    If[
      ! DirectoryQ[
        ExpandFileName[startDirectory]
      ],
      Message[
        InitializeThesisProject::badstart,
        startDirectory
      ];
      Return[$Failed]
    ];

    resolvedProjectDirectory =
      FindThesisProjectDirectory[
        startDirectory
      ];

    If[
      resolvedProjectDirectory === $Failed,
      Message[
        InitializeThesisProject::notfound,
        startDirectory
      ];
      Return[$Failed]
    ];

    projectDirectory =
      resolvedProjectDirectory;

    dataDirectory =
      FileNameJoin[
        {
          projectDirectory,
          "data"
        }
      ];

    figureDirectory =
      FileNameJoin[
        {
          projectDirectory,
          "figures"
        }
      ];

    tablesDirectory =
      FileNameJoin[
        {
          projectDirectory,
          "tables"
        }
      ];

    packagesDirectory =
      FileNameJoin[
        {
          projectDirectory,
          "packages"
        }
      ];

    EnsureDirectory[dataDirectory];
    EnsureDirectory[figureDirectory];
    EnsureDirectory[tablesDirectory];
    EnsureDirectory[packagesDirectory];

    Print[
      "Project directory: ",
      projectDirectory
    ];

    Print[
      "Data directory: ",
      dataDirectory
    ];

    Print[
      "Figure directory: ",
      figureDirectory
    ];

    Print[
      "Tables directory: ",
      tablesDirectory
    ];

    <|
      "ProjectDirectory" -> projectDirectory,
      "DataDirectory" -> dataDirectory,
      "FigureDirectory" -> figureDirectory,
      "TablesDirectory" -> tablesDirectory,
      "PackagesDirectory" -> packagesDirectory
    |>
  ];

End[];

EndPackage[];
