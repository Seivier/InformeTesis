// Diagramas de clases UML de 3D-GPolylla (mastermind sobre CeTZ).
// Fuente: 3D-GPolylla/include/gpolylla/{polylla,stat,partition}.h.
#import "@preview/mastermind:0.3.0": (
  class, composition, dependency, draw-uml-diagram, inheritance, theme,
)

#let uml-theme = theme(
  inset: 4pt,
  body-fill: white,
  header-fill: luma(230),
  header-text-fill: black,
  body-text-fill: black,
  visibility-fill: black,
  stroke: 0.5pt + black,
  line-color: black,
  line-thickness: 0.5pt,
  mark-size: 0.6pt,
)

#let uml(classes, relationships) = {
  set text(size: 7.5pt)
  draw-uml-diagram(classes, relationships, theme: uml-theme)
}

// Modelo de datos: Mesh/PolyMesh y sus primitivas indexadas.
#let uml-modelo-datos = uml(
  (
    class("Eigen::Vector3d", center: (-5.2, 2.2), type: "externa"),
    class("Vertex", center: (-5.2, -1)),
    class(
      "Mesh",
      center: (0, 0),
      attributes: (
        "+ vertices: vector<Vertex>",
        "+ faces: vector<Face>",
        "+ tetras: vector<Tetrahedron>",
      ),
    ),
    class(
      "PolyMesh",
      center: (0, -5),
      attributes: ("+ cells: vector<Polyhedron>",),
    ),
    class(
      "Face",
      center: (5.4, 2.4),
      attributes: ("+ vertices: array<int, 3>", "+ tetras: array<int, 2>"),
      methods: ("+ area(Mesh): double",),
    ),
    class(
      "Tetrahedron",
      center: (5.4, -1.8),
      attributes: (
        "+ vertices: array<int, 4>",
        "+ faces: array<int, 4>",
        "+ polyhedron: int",
      ),
      methods: ("+ volume(Mesh): double", "+ area(Mesh): double"),
    ),
    class(
      "Polyhedron",
      center: (5.4, -6.4),
      attributes: (
        "+ vertices: vector<int>",
        "+ faces: vector<int>",
        "+ cells: vector<int>",
      ),
      methods: ("+ volume(PolyMesh): double", "+ area(PolyMesh): double"),
    ),
  ),
  (
    inheritance("Vertex", "Eigen::Vector3d"),
    inheritance("PolyMesh", "Mesh"),
    composition("Mesh", "Vertex"),
    composition("Mesh", "Face", from-side: "east", to-side: "west"),
    composition("Mesh", "Tetrahedron", from-side: "east", to-side: "west"),
    composition("PolyMesh", "Polyhedron", from-side: "east", to-side: "west"),
  ),
)

// Flujo lectura -> algoritmo -> escritura.
#let uml-arquitectura = uml(
  (
    class("Reader", center: (-5.4, 0), type: "abstract", methods: (
      "+ readMesh(): Mesh",
    )),
    class("Algorithm", center: (0, 0), type: "abstract", methods: (
      "+ operator()(Mesh): PolyMesh",
    )),
    class("Writer", center: (5.4, 0), type: "abstract", methods: (
      "+ writeMesh(PolyMesh)",
    )),
    class("TetgenReader", center: (-5.4, -4), attributes: (
      "+ nodeFile: string",
      "+ eleFile: string",
    )),
    class(
      "CavityAlgorithm",
      center: (0, -5),
      attributes: (
        "+ growth: Growth",
        "+ seedOrder: SeedOrder",
        "+ randomSeed: unsigned",
        "- cavities_: vector<Cavity>",
        "- owners_: vector<int>",
        "- seeds_: vector<int>",
      ),
      methods: (
        "+ operator()(Mesh): PolyMesh",
        "+ cavities(): vector<Cavity>",
        "+ owners(): vector<int>",
        "+ seeds(): vector<int>",
      ),
    ),
    class("VisFWriter", center: (5.4, -4), attributes: ("+ outputFile: string",)),
    class(
      "Cavity",
      center: (-3.5, -10),
      attributes: ("+ radius: double", "+ center: Vertex", "+ tetra: int"),
      methods: ("+ isInside(Vertex): bool",),
    ),
    class(
      "Growth",
      center: (1.2, -10.5),
      type: "enum",
      attributes: ("+ Ball", "+ Legacy"),
    ),
    class(
      "SeedOrder",
      center: (5.4, -10),
      type: "enum",
      attributes: (
        "+ Ascending",
        "+ Descending",
        "+ Index",
        "+ Random",
      ),
    ),
  ),
  (
    inheritance("TetgenReader", "Reader"),
    inheritance("CavityAlgorithm", "Algorithm"),
    inheritance("VisFWriter", "Writer"),
    composition("CavityAlgorithm", "Cavity", from-side: "south", to-side: "north"),
    dependency("CavityAlgorithm", "Growth", from-side: "south", to-side: "north"),
    dependency("CavityAlgorithm", "SeedOrder", from-side: "south", to-side: "north"),
  ),
)

// Métricas por poliedro y verificación de particiones.
#let uml-metricas = uml(
  (
    class(
      "PolyStat",
      center: (0, 0),
      attributes: (
        "+ edgeRatio: double",
        "+ volumeRatio: double",
        "+ surfaceRatio: double",
        "+ kernel: optional<Kernel>",
        "+ hull: Hull",
      ),
    ),
    class(
      "Hull",
      center: (-3, -4.6),
      attributes: ("- faces: vector<Face>", "- vertices: vector<Vertex>"),
      methods: ("+ area(): double", "+ volume(): double"),
    ),
    class(
      "Kernel",
      center: (3, -4.6),
      attributes: ("- faces: vector<Face>", "- vertices: vector<Vertex>"),
      methods: ("+ area(): double", "+ volume(): double", "+ empty(): bool"),
    ),
    class("QuickHull", center: (-3, -7.8), type: "externa"),
    class("PolyhedronKernel", center: (3, -7.8), type: "externa"),
    class(
      "stat",
      center: (-4.9, 0),
      type: "funciones",
      methods: ("+ computeStats(PolyMesh)",),
    ),
    class(
      "partition",
      center: (4.9, 0),
      type: "funciones",
      methods: (
        "+ fromMembership(Mesh, membership)",
        "+ validatePartition(PolyMesh)",
      ),
    ),
  ),
  (
    composition("PolyStat", "Hull", from-side: "south", to-side: "north"),
    composition("PolyStat", "Kernel", from-side: "south", to-side: "north"),
    dependency("Hull", "QuickHull"),
    dependency("Kernel", "PolyhedronKernel"),
    dependency("stat", "PolyStat"),
  ),
)
