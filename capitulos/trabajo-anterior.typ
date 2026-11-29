// Se incluye bajo #capitulo con heading(offset: 1).
// Las fuentes y sus líneas se registran junto a cada grupo de afirmaciones.
#import "pendiente.typ": pendiente

La propuesta de esta tesis se sitúa dentro de la familia Polylla, cuyo principio
consiste en construir celdas uniendo elementos de una malla simplicial
preexistente. En dos dimensiones, las regiones se definen a partir de aristas
terminales, mientras que en la extensión basada en caras se agrupan tetraedros
según una noción de cara terminal @polylla @salinasfernandez2025exploring. El
panorama de la @sec:ea-poliedros permite ubicar esta estrategia entre los
métodos indirectos; en este capítulo, en cambio, nos centraremos en su
mecanismo, es decir, en cómo se delimitan las regiones, cómo se extrae su
frontera y qué problemas resuelve la reparación. Con esto se busca distinguir
las propiedades que estos procedimientos efectivamente establecen de aquellas
que permanecen como preguntas de investigación para el algoritmo de cavidades.
// P001:184-234; P005:29-120.

= Polylla en dos dimensiones <sec:ta-polylla-2d>

== Caminos de propagación y regiones terminales <sec:ta-lepp>

Sea $cal(T)$ una triangulación y sea $ell(t)$ la arista seleccionada como la más
larga del triángulo $t$. El camino de propagación de la arista más larga
(_longest-edge propagation path_, Lepp) de un triángulo $t_0$ corresponde a una
sucesión de triángulos vecinos, donde cada paso cruza $ell(t_i)$ para llegar al
siguiente triángulo. En el caso interior, el camino termina al alcanzar dos
triángulos que comparten su arista más larga, la cual se denomina _arista
terminal_, y ambos triángulos se consideran terminales @polylla. Es decir, la
arista por la que se sale depende siempre del triángulo visitado en ese
momento, por lo que la propagación no avanza hacia un vecino cualquiera.
// P001:184-195.

La _región de arista terminal_ asociada a una arista $e$ reúne todos los
triángulos cuyos Lepp terminan en $e$. Usando notación de conjuntos, la
definición del artículo se puede expresar como
$ R_e = union_(t in cal(T): "terminal"("Lepp"(t)) = e) t. $
Como varios caminos pueden converger a la misma arista, su unión define una
sola región. Estas regiones cubren el dominio sin superponerse y están
delimitadas por aristas frontera; además, cuando su contorno incluye aristas
del borde del dominio, el artículo las distingue como regiones terminales de
borde @polylla.
// P001:213-234.

Para una arista interior compartida por $t_a$ y $t_b$, el etiquetado distingue
tres casos: la arista es terminal si ambos triángulos la seleccionan, es
frontera si ninguno lo hace y es interna si la selecciona exactamente uno de
ellos. Las aristas del borde del dominio, por su parte, se tratan como
frontera. En caso de existir longitudes iguales, el método escoge un orden
entre ellas para disponer de una única arista seleccionada por triángulo
@polylla. Conviene separar esta elección local de la construcción de la región,
ya que la primera proporciona las etiquetas y la segunda recupera los elementos
conectados por ellas.
Sin embargo, el artículo advierte un caso degenerado: con triángulos
equiláteros y ciertas selecciones entre aristas iguales puede aparecer una
región sin arista terminal, lo cual propone corregir seleccionando una misma
arista como la mayor en sus dos triángulos incidentes @polylla. Por lo tanto, el
desempate local no debe entenderse como una garantía suficiente para evitar
toda degeneración.
// P001:190-216,298-309,417-427.

== Etiquetado y construcción de polígonos <sec:ta-construccion-2d>

Polylla organiza el proceso en tres fases: etiquetado, recorrido y reparación.
El etiquetado funciona de la siguiente manera: primero almacena la arista más
larga de cada triángulo, luego recorre las aristas para marcar las fronteras y
reconocer las terminales y, finalmente, guarda una semilla por cada terminal,
que corresponde al triángulo incidente de menor índice en el caso de una
terminal interior y a su único triángulo en el caso de una terminal de borde.
Esta semilla permite iniciar la construcción del polígono correspondiente sin
necesidad de construir explícitamente todos los Lepp @polylla.
// P001:324-334,417-434.

Durante el recorrido se navega entre los triángulos de la región y se
almacenan las aristas frontera como una polilínea cerrada, con sus vértices en
orden antihorario @polylla. La @fig:pol del capítulo anterior ilustra la
convergencia de los caminos; en este punto, lo que interesa es su consecuencia
operativa, a saber, que el etiquetado permite extraer el contorno a partir de
una semilla. No obstante, la salida de esta fase todavía puede contener
polígonos no simples, por lo que por sí sola no es el resultado definitivo
@polylla.
// P001:328-334,430-434,502-514.

== Aristas barrera y reparación <sec:ta-reparacion-2d>

Una región puede contener en su interior aristas etiquetadas como frontera. El
artículo las denomina _aristas barrera_, ya que, aunque pertenecen al sistema
de fronteras, no forman parte del contorno exterior de la región, y su
presencia es la que origina polígonos no simples. Una _punta de barrera_, por
su parte, es un extremo de una arista barrera que no es compartido por otra
arista barrera o frontera @polylla. En consecuencia, «no simple» describe aquí
un problema específico de la representación y de la partición, y no debe
emplearse como sinónimo de «no convexo».
// P001:225-226,246-261.

La reparación divide estos polígonos aprovechando aristas ya existentes. Para
cada punta se ordenan las aristas internas incidentes dentro de la región y se
elige la central, o bien una de las dos cuando hay dos candidatas centrales. La
arista seleccionada se convierte en frontera y sus dos triángulos incidentes se
incorporan a una lista de nuevas semillas, a partir de las cuales se repite el
recorrido para construir los polígonos resultantes. Para evitar que varias
semillas reconstruyan el mismo polígono, se utiliza un arreglo de marcas
@polylla.
// P001:568-591.

El objetivo de esta operación es conservar los vértices iniciales. El artículo
descarta simplemente borrar las barreras, debido a que ello exigiría eliminar
sus extremos, los cuales considera relevantes para la entrada. Sumado a esto,
la selección de aristas centrales busca producir piezas de tamaño similar
@polylla. Por lo tanto, la reparación corresponde a una subdivisión de la
región inicial, y su finalidad no es imponer convexidad a todas las piezas.
// P001:553-579.

#pendiente[Figura: representar una región bidimensional con una arista barrera,
  su punta y la arista interna elegida para dividirla. Preparar un esquema propio
  basado en las figuras 4 y 11 de P001, con etiquetas en español y referencia al
  artículo; comprobar que se distingan frontera exterior y barrera interior.]

= GPolylla y la representación compacta <sec:ta-gpolylla>

La adaptación a GPU conserva las tres fases y utiliza una representación
indexada de la triangulación, compuesta por cuatro arreglos que almacenan las
coordenadas, los vértices de cada triángulo, los vecinos y un triángulo
incidente por vértice, siendo este último opcional y útil para acelerar la
reparación. Los polígonos de salida, en cambio, se almacenan en un arreglo que
contiene sus longitudes y secuencias de vértices, acompañado por otro con la
posición de inicio de cada polígono @gpolylla. Estos detalles complementan la
discusión general sobre paralelismo de la @sec:ea-paralelo.
// P002:95-146.

El etiquetado y el recorrido aprovechan la independencia de los elementos y de
las regiones, mientras que la reparación requiere repetir subdivisiones hasta
absorber las puntas de barrera en las fronteras. Para gestionar el
almacenamiento concurrente de los polígonos, el artículo emplea operaciones
atómicas @gpolylla. Es decir, la existencia de regiones independientes facilita
distribuir el trabajo, pero la reparación exige un tratamiento distinto al de
las fases iniciales.
// P002:78-85,149-174.

En sus pruebas, los autores comparan versiones secuencial, paralela y mixta con
triangulaciones de uno a ocho millones de puntos, donde la versión mixta
ejecuta el etiquetado y el recorrido en GPU y la reparación de forma
secuencial, y cada prueba se repite cinco veces. El etiquetado resulta ser la
fase de mayor tiempo y el recorrido la de menor tiempo, mientras que la
reparación paralela no presenta una ventaja significativa frente a la
secuencial en esos casos. Si bien los resultados muestran aceleración, los
autores indican que necesitan más experimentos antes de calcular el
_speedup_ @gpolylla. Debido a esto, este antecedente respalda la viabilidad del
paralelismo en dos dimensiones, pero no entrega un factor definitivo de mejora
que pueda transferirse a tres dimensiones.
// P002:441-475,504-514,537-546.

Una segunda línea de trabajo aborda la representación compacta. La versión de
Polylla basada en la estructura sucinta _pemb_ reduce la representación de la
conectividad a operaciones sobre tres vectores de bits estáticos. En
particular, el artículo utiliza siete de las diecisiete consultas disponibles
y deja como trabajo futuro explorar operaciones adicionales, como la inserción
de vértices y los cambios de aristas, además de plantear su uso futuro en GPU
@salinasfernandez2024generation. Cabe destacar que este antecedente es distinto
de GPolylla, ya que estudia otra representación, por lo que no debe
interpretarse como evidencia de que esa representación compacta ya se ejecute
en GPU.
// P004:862-878.

= Extensión tridimensional <sec:ta-polylla-3d>

== Alcance de Face y Edge <sec:ta-face-edge>

La distinción entre una extensión basada en aristas y otra basada en caras
requiere cautela respecto de las fuentes. Por un lado, P001 anuncia como
trabajo en desarrollo una extensión tridimensional mediante regiones de arista
terminal @polylla; por otro, el texto local de P003, correspondiente a su
versión v2, presenta un algoritmo de regiones de cara terminal
@salinasfernandez20233d. Por lo tanto, a continuación se desarrolla la variante
Face con el respaldo publicado de P005, sin extrapolar a Edge ni las
definiciones bidimensionales ni los pasos de Face.
// P001:1010-1014; P003:1-15,81-126.

#pendiente[Polylla 3D Edge: obtener el texto primario de la variante basada en
  regiones de arista terminal, comprobando si corresponde a la versión anterior
  de P003 o al trabajo de Magdalena Álvarez citado en la propuesta. Incorporar
  una copia local y verificar la definición de camino entre tetraedros, las
  reglas de pertenencia a una región, las fases de construcción y reparación y
  sus resultados. El P003 local v2 no permite reconstruir esos pasos con rigor.]

== Cara terminal y camino de propagación <sec:ta-lfpp>

En Face, un _criterio de unión_ ordena las caras de cada tetraedro y selecciona
una sola como la mayor, resolviendo los empates mediante la elección de una de
ellas. Cabe destacar que el significado de «mayor» depende del criterio
elegido. Una cara interior es _terminal_ cuando es la seleccionada por ambos
tetraedros incidentes, mientras que, si es la mayor de un tetraedro y pertenece
al borde, se denomina cara terminal de borde
@salinasfernandez2025exploring.
// P005:36-61.

El _camino de propagación de la cara mayor_ (_largest-face propagation path_,
Lfpp) parte de un tetraedro y pasa sucesivamente al vecino a través de la cara
mayor del tetraedro actual. Con esto, la región de cara terminal asociada a $f$
se define como la unión de los tetraedros cuyos caminos terminan en esa misma
cara:
$ R_f = union_(t in cal(T): "terminal"("Lfpp"(t)) = f) t. $
Esta expresión adapta a tres dimensiones la notación de la @sec:ta-lepp.
Además, P005 establece que las regiones de cara terminal no se superponen
@salinasfernandez2025exploring, por lo que la selección de una sola cara por
tetraedro forma parte de la definición del método y no es un mero detalle de
presentación.
// P005:62-70,97-102.

El etiquetado operativo considera frontera tanto a una cara que no es
seleccionada por ninguno de sus dos tetraedros incidentes como a toda cara del
borde del dominio, y las caras restantes permiten recorrer los tetraedros del
agregado. Al igual que en dos dimensiones, una cara marcada como frontera puede
quedar dentro de la región, en cuyo caso se denomina _cara barrera_. Una _punta
de barrera_ pasa a ser una arista incidente a una sola cara frontera, mientras
que las otras caras incidentes son internas @salinasfernandez2025exploring. Es
decir, al subir de dimensión las puntas pasan de ser vértices a ser aristas.
// P005:103-113,145-155.

== Etiquetado, recorrido y reparación de Face <sec:ta-pasos-face>

La primera fase calcula las caras seleccionadas por el criterio, identifica las
terminales y escoge un tetraedro semilla por región, además de construir un
vector de bits de caras frontera. Este vector, junto con un arreglo de
semillas, conforma la salida auxiliar que se emplea en las fases siguientes
@salinasfernandez2025exploring.
// P005:127-155.

La segunda fase realiza una búsqueda en profundidad desde cada semilla, la cual
avanza a través de las caras que no son frontera y registra las caras frontera
como parte de la representación del poliedro. P005 representa la salida como
una lista de poliedros, donde cada uno se describe mediante una lista de caras.
Si una cara aparece repetida en la lista de un poliedro, el método reconoce una
barrera y envía el elemento a reparación @salinasfernandez2025exploring.
// P005:121-125,160-172,188-193.

La tercera fase busca las aristas que son puntas de barrera y funciona de la
siguiente manera: primero, para cada arista candidata se cuenta cuántas caras
frontera son incidentes a ella, de modo que una sola incidencia identifica una
punta en la configuración considerada; luego se ordenan las caras internas
alrededor de esa arista, partiendo de la cara barrera, y se convierte la cara
interna central en una nueva frontera; finalmente, los dos tetraedros
incidentes a esa cara se guardan como semillas para volver a ejecutar el
recorrido. Un arreglo de uso evita reconstruir varias veces un mismo poliedro
@salinasfernandez2025exploring.
// P005:194-245.

Este procedimiento separa dos decisiones: la formación inicial de regiones por
propagación y su subdivisión para resolver barreras. En particular, durante la
reparación descrita, el criterio que seleccionó las caras no se sustituye por
una prueba del kernel. Es decir, la reparación de P005 se formula en términos
de incidencias, nuevas fronteras y recorridos, mientras que la utilidad de los
elementos para simulaciones permanece como trabajo futuro
@salinasfernandez2025exploring.
// P005:194-245,300-319. Interpretación del alcance del procedimiento.

#pendiente[Figura: construir un esquema de Face que muestre una cara terminal,
  los tetraedros de su región y una cara barrera; añadir una segunda vista con
  una punta y la nueva cara frontera elegida durante la reparación. Basar las
  incidencias en las definiciones y el procedimiento de P005, secciones 2 y 3.]

= Criterios de unión y resultados publicados <sec:ta-resultados>

== Criterios investigados <sec:ta-criterios>

P005 estudia dos métricas para seleccionar la cara mayor: el área de la cara y
el radio de su circunferencia inscrita, y en ambos casos se selecciona el
máximo entre las cuatro caras @salinasfernandez2025exploring. Cabe destacar que
el radio inscrito se calcula sobre una cara triangular y no corresponde al
radio de una esfera del tetraedro. Esta distinción es importante al introducir
la propuesta de cavidades, cuya definición en la introducción utiliza la
circunsfera del tetraedro semilla.
// P005:36-52. Última oración: alcance definido en main.typ.

Ambos criterios seleccionan una interfaz local de unión. Como interpretación
del procedimiento, cabe notar que escoger la cara mayor según una métrica no
implica optimizar directamente la forma de toda la región resultante, y los
propios autores concluyen que las estrategias de unión deberían incorporar
criterios de calidad del poliedro generado @salinasfernandez2025exploring.
// P005:300-315.

== Resultados bidimensionales y alcance de su transferencia <sec:ta-resultados-2d>

En P001 se estudian conjuntos de puntos aleatorios dentro de un cuadrado,
variando entre cien y un millón de puntos. Para entradas de más de diez mil
puntos, el artículo informa promedios de 6,5 triángulos por polígono y 8,5
vértices por polígono @polylla. Por otro lado, sus simulaciones preliminares
comparan mallas Polylla y de Voronoi, encontrando una precisión y un costo
computacional similares para la solución con VEM @polylla. Estos resultados
corresponden a las pruebas bidimensionales del artículo, por lo que no
resuelven la evaluación de los poliedros de Face.
// P001:775-787,1002-1007.

En conjunto, estos antecedentes motivan mantener separadas la construcción, la
reparación y la evaluación. Que la salida tenga menos elementos es una
propiedad distinta de su comportamiento numérico y, del mismo modo, que
GPolylla acelere algunas fases no establece la escalabilidad del algoritmo
tridimensional de esta tesis. Ambas comparaciones deberán realizarse bajo un
protocolo propio.

== Experimentos de Face <sec:ta-resultados-face>

P005 evalúa cuatro tipos de malla tetraédrica en un cubo, denominados Random,
Poisson, Grid y Quality, y para cada tipo considera tamaños de 500, 1.000,
5.000, 10.000 y 50.000 vértices. A grandes rasgos, el texto reporta una unión
de aproximadamente tres tetraedros por poliedro, una reducción del número de
elementos cercana al 70~% y una proporción próxima a un quinto de poliedros con
caras barrera @salinasfernandez2025exploring. Cabe destacar que se trata de
resultados preliminares sobre esas entradas y no de garantías del algoritmo
para cualquier dominio.
// P005:251-265.

La @tab:ta-face recoge los valores totales de la tabla publicada, con el fin
de no reemplazar la comparación por un único promedio redondeado. La fila de
barreras se conserva como una estadística del artículo y, como tal, no
representa una medición del kernel ni permite deducir cuántas celdas son
estrelladas.
// P005:283-294.

#figure(
  table(
    columns: (2fr, 1fr, 1fr),
    inset: 6pt,
    align: left,
    table.header([*Indicador*], [*Radio inscrito*], [*Área máxima*]),
    [Reducción de elementos], [67,4~%], [69,5~%],
    [Tetraedros por poliedro], [3,0], [3,0],
    [Poliedros con barreras], [21,0~%], [20,1~%],
  ),
  caption: [Valores totales reportados en la tabla 1 de
    @salinasfernandez2025exploring para los dos criterios de Face.],
) <tab:ta-face>

El artículo concluye que los resultados son casi independientes del criterio
escogido y propone mejorar la definición de región mediante estrategias que
consideren la calidad del agregado. Además, señala que las celdas están lejos
de ser convexas y que aún debe evaluarse su utilidad para simulaciones con VEM
@salinasfernandez2025exploring. Por lo tanto, el balance experimental ofrece
una referencia en cuanto a la reducción y la composición de las celdas, pero
deja abierta su adecuación numérica.
// P005:19-24,300-319.

= Limitaciones y motivación del algoritmo de cavidades <sec:ta-motivacion>

La distinción entre convexidad y estrellamiento hecha en la @sec:ea-calidad es
fundamental para interpretar estos resultados. En particular, P003 v2 destaca
la relevancia de que el kernel no sea vacío en las celdas destinadas al VEM
@salinasfernandez20233d.
#pendiente[Bibliografía de P003: la entrada `salinasfernandez20233d` describe
  la v1 (2023, dos autores), pero el contenido citado corresponde a la v2
  (arXiv:2310.03665v2, 2025, tres autores). Actualizar `literatura/papers.json`
  para identificar la versión consultada y regenerar `references.bib`.]
Sin embargo, los resultados de P005 revisados aquí cuantifican la reducción,
el tamaño de los agregados y las barreras, pero no presentan una medición del
porcentaje de poliedros con kernel vacío. Por lo tanto, que las celdas sean no
convexas no permite concluir que carezcan de kernel, y la frecuencia de caras
barrera tampoco sustituye esa medición.
// P003:63-74; P005:251-319. Distinción conceptual: sec:ea-calidad.

#pendiente[Diagnóstico de kernel en Polylla 3D: localizar el estudio primario al
  que alude la introducción cuando menciona ausencia de kernel. Verificar en
  él la variante evaluada, las entradas, el procedimiento de cálculo y los
  resultados exactos. Si no hay resultados publicados verificables, mantenerlo
  como pregunta abierta y diseñar, para ejecución posterior por el autor, una
  evaluación de Face y Edge que mida fracción de kernels no vacíos y razón
  entre volumen del kernel y volumen de la celda, distinguiendo las mallas
  antes y después de reparar barreras.]

El límite que se desprende de estos antecedentes es claro: la unión por una
cara seleccionada y la reparación de barreras no validan la calidad geométrica
o numérica del agregado completo. Esta lectura coincide con la necesidad,
explicitada en P005, de incorporar calidad y realizar simulaciones
@salinasfernandez2025exploring. Con todo, no se dispone aquí de evidencia para
afirmar que Face sea inutilizable, ni para atribuir a las cavidades una mejora
ya demostrada.
// P005:194-245,300-319. Síntesis del alcance de la evidencia.

En esta tesis se plantea cambiar la definición de la región candidata,
utilizando la circunsfera de un tetraedro semilla como referencia para las
cavidades. En el capítulo siguiente se deberá precisar la pertenencia a esas
regiones, la selección de semillas y la resolución de conflictos entre
candidatos. Cabe destacar que la motivación no es únicamente reducir
primitivas, sino investigar si otra regla de agrupación permite obtener celdas
cuya calidad pueda verificarse explícitamente. De acuerdo con las preguntas de
investigación de la introducción, la existencia de kernel, la reducción de
elementos, el tiempo y la memoria permanecen como dimensiones de evaluación. Se
trata, por lo tanto, de una propuesta que debe contrastarse, y no de un
resultado que pueda inferirse de los antecedentes de Polylla.

// Propuesta de esta tesis y dimensiones de evaluación: main.typ:143-147,156-167,175-190.
