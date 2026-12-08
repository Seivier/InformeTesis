#import "pendiente.typ": pendiente
#import "uml-gpolylla.typ": uml-arquitectura, uml-metricas, uml-modelo-datos

// Fuentes de implementación: rutas relativas a 3D-GPolylla/.
// La tabla de trazabilidad al final de este archivo conserva los localizadores
// sin introducir referencias bibliográficas ajenas al catálogo.

En este capítulo describiremos el algoritmo de cavidades implementado en
`3D-GPolylla`, desde su definición hasta su implementación, junto con las
métricas y la herramienta de visualización desarrolladas para inspeccionar sus
resultados. El algoritmo recorre la malla por vecinos de cara, al igual que
Polylla Face, pero reemplaza el criterio de unión: un tetraedro se incorpora a
una región cuando su circuncentro cae dentro de la circunsfera de la semilla y
su contacto con la región ya construida es un disco de una a tres caras
(@sec:ac-contacto). Los antecedentes de la familia Polylla tridimensional se revisan en
@sec:ea-poliedros, y la evaluación de la hipótesis de calidad y eficiencia se
presenta en el capítulo experimental.

= Idea y definiciones <sec:ac-definiciones>


Sea $M = (V, F, T)$ la malla de entrada tal como la representa el programa,
donde $V$ contiene las coordenadas de los vértices, $F$ las caras triangulares
y $T$ los tetraedros. Cada tetraedro almacena cuatro índices de vértice y cuatro
índices de cara, mientras que cada cara guarda tres índices de vértice y hasta
dos tetraedros incidentes, usando el valor `-1` para representar una incidencia
ausente. Estas son propiedades de la representación, la cual presupone una
entrada compatible con ellas.

Llamaremos *tetraedro candidato a semilla* a cualquier tetraedro de la entrada,
y *semilla efectiva* a un candidato que todavía no tiene propietario cuando le
llega su turno en la secuencia de procesamiento. Hacemos esta distinción debido
a que `seeds()` conserva la lista ordenada de todos los candidatos, aunque
algunos de ellos hayan sido absorbidos por otra región antes de poder iniciar
la suya.

Para un tetraedro no degenerado $t$, denotamos por $c_t$ y $r_t$ el centro y el
radio calculados por `circumsphere`. La circunsfera es la esfera que pasa por
sus cuatro vértices, y su radio se obtiene como la distancia entre el centro
calculado y el primer vértice; cabe aclarar que no se trata de la esfera
inscrita definida en la introducción. En la versión experimental, el centro se
obtiene resolviendo un sistema de orden tres referido al primer vértice: si
$d_i = p_i-p_0$, sus filas son $2d_i^T$ y el término independiente es
$norm(d_i)^2$. Antes de obtener el desplazamiento del centro, una factorización
LU con pivoteo completo verifica que el sistema sea invertible, y luego se
rechazan los tetraedros degenerados y las esferas con coordenadas o radio no
finitos. En particular, la prueba de invertibilidad de Eigen usa un umbral
relativo entre pivotes, por lo que puede rechazar tetraedros muy delgados cuyo
volumen no es nulo y que el lector sí aceptó. Es decir, este criterio es más
estricto que el del lector.

Para una semilla $s$, la condición operacional con la que se acepta un vecino
$t$ es

$ norm(c_t - c_s) <= r_s (1 + epsilon_r), quad epsilon_r = 10^(-10). $

Esta desigualdad reproduce `Cavity::isInside` en la versión experimental, donde
coordenadas, centros y radios usan `double` y `Vertex` hereda de
`Eigen::Vector3d`. Como la tolerancia es relativa al radio, el predicado no
incorpora una longitud absoluta que dependa de las unidades, lo que mejora su
comportamiento ante reescalamientos, aunque no lo convierte en un predicado
exacto.

Con esto, definimos la *cavidad construida* $C_s$ como el conjunto de
tetraedros que el recorrido de vecinos por cara alcanza desde $s$, que
satisfacen esa condición, que todavía no tienen propietario al momento de ser
visitados y que cumplen la condición de contacto de la @sec:ac-contacto. La
semilla se incorpora directamente y los dos tests se aplican solo a sus
vecinos. Conviene distinguir entonces la esfera de referencia de la
región discreta que finalmente se construye, ya que no se exige que los
vértices del vecino estén dentro de la esfera, ni que su circunsfera esté
contenida en ella, ni que el volumen del tetraedro completo quede dentro de la
bola.

La cavidad de Bowyer–Watson, en cambio, responde a otra consulta: reúne los
tetraedros cuyas circunsferas contienen un punto de inserción, para luego
sustituir esa región durante la actualización de la tetraedralización @tetgen.
En el procedimiento que estudiamos aquí se fija la esfera de una semilla y se
consultan los circuncentros de los vecinos, sin insertar ningún punto ni volver
a tetraedralizar la región. Los fundamentos de la primera construcción se
desarrollan en @sec:ea-delaunay, y cabe destacar que la coincidencia en el
nombre no transfiere sus garantías a esta segunda operación.

Finalmente, el *poliedro resultante* se representa mediante la unión de los
tetraedros de $C_s$, una lista de caras de frontera y una lista de vértices
únicos. Esta última se forma con todos los vértices de los tetraedros
incorporados, y no solo con los de las caras externas. Además, la frontera
sigue triangulada, ya que la construcción no fusiona triángulos coplanares en
caras poligonales mayores.

== Condición de contacto con la región <sec:ac-contacto>

La condición geométrica anterior no impide que una región se toque a sí misma.
Un tetraedro puede cumplirla y, aun así, unirse a la región por una sola arista
o por un solo vértice, o rodear una cavidad interior. En esos casos la
frontera de la celda deja de ser una superficie _manifold_ (_pinzamiento_ por
arista o por vértice), y el verificador de fronteras que exige el método de
elementos virtuales (V0) la rechaza. Por esta razón, el crecimiento exige además que
el tetraedro se una a la región como en un _shelling_: su intersección con ella
debe ser un disco formado por caras completas del tetraedro.

Sea $C$ el conjunto de tetraedros que ya pertenecen a la región de la semilla
y sea $t$ un candidato libre cuyo circuncentro satisface la condición
geométrica. Sea $S(t)$ el conjunto de caras de $t$ cuyo otro tetraedro
incidente pertenece a $C$. El candidato se acepta si se cumplen las tres
condiciones siguientes:

+ $1 <= |S(t)| <= 3$. Con $|S(t)| = 0$ no hay contacto por cara, y con
  $|S(t)| = 4$ el tetraedro cerraría una cavidad rodeada por la región.
+ Todo vértice de $t$ que ya es vértice de algún tetraedro de $C$ pertenece a
  una cara de $S(t)$.
+ Toda arista de $t$ cuyos dos extremos pertenecen a caras de $S(t)$, pero que
  no es arista de ninguna de ellas, no es arista de ningún tetraedro de $C$.

Las condiciones (2) y (3) dicen que la intersección de $t$ con la región no
contiene más vértices ni aristas que los de las caras de $S(t)$. Con una,
dos o tres caras de un mismo tetraedro, esa unión es un triángulo, dos
triángulos con una arista común o tres triángulos en torno a un vértice, es
decir, un disco. Un candidato rechazado queda libre y puede evaluarse de nuevo
si se lo alcanza por otra cara, porque el resultado depende de la región en ese
instante. Esta regla es local y no se presenta como una demostración de que
toda frontera final sea _manifold_; su respaldo es la prueba de casos mínimos y
la verificación V0 de la @sec:ac-legacy.

#pendiente[Figura: preparar, a partir de una malla pequeña elegida por el autor,
  una vista con la semilla, su circunsfera, los circuncentros aceptados y
  rechazados, y las caras de frontera. Mostrar un tetraedro cuyo circuncentro
  se acepte sin exigir que contenga todos sus vértices, y contrastarlo con la
  cavidad de Bowyer–Watson de @fig:ea-delaunay. No presentar esta figura como
  un resultado experimental.]

= El algoritmo <sec:ac-algoritmo>

El punto de entrada del algoritmo es `CavityAlgorithm::operator()`, que ejecuta
tres fases activas: el cálculo de circunsferas y el orden de las semillas, el
crecimiento de las regiones por caras y la reconstrucción de sus fronteras.
El crecimiento tiene dos modos, `Growth::Ball`, que es el predeterminado y
aplica la condición de contacto de la @sec:ac-contacto, y `Growth::Legacy`, que
conserva el comportamiento anterior para comparaciones pareadas
(@sec:ac-legacy).

== Circunsferas y orden de semillas

La primera fase, `labelCavities`, calcula una circunsfera por tetraedro, agrega su índice
a la lista de candidatos y ordena esa lista por radio creciente; además,
inicializa `owners` con `-1`. No hay ningún filtro previo por calidad, volumen
o posición espacial, por lo que todos los tetraedros participan como
candidatos.

Este orden induce una prioridad secuencial, ya que cuando un tetraedro ya
pertenece a una región anterior, `buildCavities` omite su candidatura. Debido a
esto, para especificar el resultado hay que fijar tanto la condición
geométrica como el orden de las semillas. El comparador de `std::sort` ordena
por radio y desempata por índice de tetraedro creciente, de modo que la
prioridad entre radios iguales queda fijada. Las variantes experimentales
permiten además usar radio decreciente con el mismo desempate, el orden de
índices y una permutación pseudoaleatoria con semilla registrada; sus efectos
se evalúan en el capítulo experimental.

En particular, la comparación E1 de @sec:ex-tablas, medida con el crecimiento
`Legacy` (@sec:ac-legacy), indica que el orden afecta tanto la reducción como el kernel en las familias aleatorias estudiadas: en
esas entradas, el radio creciente conserva más celdas y una mayor fracción
confirmada de kernel que el radio decreciente. Este resultado, acotado a esas
familias, respalda una elección operativa, pero no demuestra que el radio
creciente sea superior para cualquier malla.

== Crecimiento por caras

La segunda fase, `buildCavities`, comienza copiando al resultado los arreglos
de vértices, caras y tetraedros. Luego, para cada semilla efectiva crea tres
contenedores: un conjunto ordenado de vértices únicos, una lista de caras y una
lista de tetraedros. El recorrido, implementado en
`DepthFirstSearch::operator()`, funciona de la siguiente manera: primero asigna
el tetraedro visitado a la semilla y lo añade a la lista, luego incorpora sus
vértices al conjunto y, finalmente, examina sus cuatro caras.

Para cada cara, el recorrido mira el tetraedro del otro lado. Si no existe,
o si ya tiene propietario, no hace nada. Si está libre, se compara su
circuncentro con la esfera de la semilla inicial y, solo en el modo `Ball`,
`canAttach` comprueba la condición de contacto. Cuando ambas pruebas se
cumplen, el recorrido continúa por ese vecino mediante una pila explícita de
marcos; en caso contrario, el vecino queda libre. Esta pila conserva el orden de
exploración de la formulación recursiva, y la esfera usada no cambia a medida
que avanza el recorrido. El recorrido no acumula caras de frontera: estas se
obtienen de la pertenencia final (@sec:ac-frontera).

`canAttach` recibe el candidato, la semilla y el conjunto de vértices de la
región. Recorre las cuatro caras del candidato, cuenta las que tienen al otro
lado un tetraedro de la semilla y acumula, en máscaras de cuatro bits, los
vértices y las aristas cubiertos por esas caras. Rechaza si el conteo es cero o
cuatro. Luego rechaza cada vértice no cubierto que ya pertenezca al conjunto de
vértices de la región (condición 2). Para cada arista no cubierta con ambos
extremos cubiertos (condición 3) recorre la estrella del primer extremo, que
proviene del índice de la @sec:ac-indice, y rechaza si algún tetraedro de la
semilla incidente en él contiene también al otro extremo.

#figure(
  block(width: 100%, inset: 8pt, stroke: 0.5pt)[
    #set text(size: 9pt)
    ```text
    construir(M):
      para cada tetraedro t:
        esfera[t] = circumsphere(t, M)
        candidatos.agregar(t)
      ordenar candidatos por esfera[t].radio creciente
      dueño[t] = -1 para todo t
      si modo == Ball: construir índice de estrellas de vértice
      R.vértices, R.caras, R.tetraedros = copias de M
      para s en candidatos:
        si dueño[s] != -1: continuar
        U = conjunto vacío; C = []
        visitar(s, s, U, C)
        para t en C: R.tetraedros[t].poliedro = |R.celdas|
        R.celdas.agregar(Poliedro(U, [], C))
      reconstruir fronteras desde los propietarios finales
      devolver R
    ```
  ],
  caption: [Preparación y construcción secuencial, correspondientes a
    `labelCavities`, `buildCavities` y `CavityAlgorithm::operator()` en
    `src/cavity.cpp`.],
) <alg:ac-construccion>

#figure(
  block(width: 100%, inset: 8pt, stroke: 0.5pt)[
    #set text(size: 9pt)
    ```text
    visitar(t, s, U, C):
      dueño[t] = s; C.agregar(t)
      insertar en U los cuatro vértices de t
      para f en caras(t):
        u = tetraedro al otro lado de f
        si u == -1 o dueño[u] != -1: continuar
        si esfera[s].contiene(esfera[u].centro)
           y (modo == Legacy o puedeAdjuntar(u, s, U)):
          visitar(u, s, U, C)
    ```
  ],
  caption: [Formulación recursiva equivalente al recorrido que
    `src/cavity.cpp` implementa con una pila explícita. `puedeAdjuntar`
    corresponde a `DepthFirstSearch::canAttach`. Un vecino rechazado queda
    libre y la frontera se reconstruye al final.],
) <alg:ac-recorrido>

Hay que tener en cuenta que los identificadores de propietario tienen dos
significados distintos. En `owners`, el valor es el índice del tetraedro
semilla, mientras que en `Tetrahedron::polyhedron`, que se asigna una vez
completado el recorrido, es el índice de la celda en `result.cells`. Por esto,
no deben intercambiarse al consultar una región o al exportar resultados. Los
accesores de `CavityAlgorithm`, por su parte, permiten consultar las esferas,
los candidatos y los propietarios después de la ejecución.

== Reconstrucción de la frontera <sec:ac-frontera>

La condición geométrica depende solo del par formado por la semilla y el
vecino, pero la condición de contacto depende de la región en el momento de la
visita, de modo que un vecino rechazado desde una cara puede aceptarse después
desde otra. Por ello, el recorrido no registra caras de frontera: la
implementación las reconstruye después de asignar todos los propietarios,
considerando expuesta una cara si no tiene vecino o si sus tetraedros
incidentes pertenecen a celdas diferentes. Con esto, la frontera no depende de
la contabilidad del recorrido.

== Propiedades y costo

Suponiendo una conectividad válida y un cálculo geométrico bien definido,
podemos deducir algunas propiedades directamente del control de flujo. En
primer lugar, cada tetraedro adquiere propietario a lo sumo una vez, ya que el
recorrido solo entra en vecinos libres y los marca antes de explorar sus caras.
Sumado a esto, cada tetraedro obtiene propietario al menos una vez, porque
todos aparecen como candidatos y cualquiera que permanezca libre inicia su
propia región. De ambas observaciones se deduce que la construcción produce
una partición de los índices de tetraedros. Además, cada región es conexa por
caras, pues toda incorporación posterior a la semilla ocurre desde un vecino ya
incorporado. Cabe recalcar que estas son deducciones y no mediciones.

Sin embargo, la exclusividad y la conectividad por sí solas no demuestran
simplicidad topológica, convexidad ni existencia de kernel. El predicado no
consulta esas propiedades y la construcción no rechaza una región por carecer
de ellas; las métricas se calculan después, en otro módulo. Por lo tanto, la
lectura correcta de la hipótesis es que esas propiedades deben evaluarse, y no
que el crecimiento las garantice.

En cuanto al costo, para $N$ tetraedros, $F$ caras y $V$ vértices almacenados,
el cálculo de circunsferas efectúa una cantidad fija de operaciones matriciales
por tetraedro y la ordenación requiere $O(N log N)$ comparaciones. En el
recorrido, cada tetraedro se visita una vez y examina cuatro caras, y sus
cuatro inserciones en `std::set` tienen costo logarítmico en el tamaño del
conjunto. Con esto, suponiendo costo constante para las operaciones
geométricas de tamaño fijo y para los accesos por índice, se deduce una cota
superior $O(V + F + N log N)$ para la construcción y las copias de entrada, sin
incluir lectura, escritura ni estadísticas.

Bajo esas mismas condiciones, los contenedores auxiliares, la salida y las
copias requieren espacio $O(V + F + N)$. La pila explícita puede crecer con el
número de tetraedros de una región, pero utiliza memoria dinámica, lo que
evita depender de la pila de llamadas. Cabe destacar que estas cotas describen
la estructura del programa y no su escalabilidad observada.

En cuanto a la robustez numérica, la prueba de Kuhn cubre seis tetraedros
cosféricos, y el caso casi plano tiene altura $10^(-8)$. Además, se comprueba
que la pertenencia del caso pequeño se mantiene igual bajo escalas $10^(-3)$ y
$10^3$ y bajo traslación. No obstante, estos ensayos no eliminan la necesidad
de registrar los rechazos numéricos en las campañas grandes.

== Índice de estrellas de vértice <sec:ac-indice> 

La condición 3 de la @sec:ac-contacto necesita saber si un tetraedro de la
región contiene dos vértices dados. Para responderlo sin recorrer toda la malla,
el modo `Ball` construye antes del crecimiento una estructura comprimida de
estrellas de vértice: un arreglo `incident` con los cuatro índices de vértice de
cada tetraedro invertidos (el tetraedro se registra una vez por cada uno de sus
vértices) y un arreglo `offsets` de $V + 1$ posiciones que delimita la estrella
de cada vértice. Se construye con un conteo, una suma acumulada y un llenado
inverso, en tiempo $O(N + V)$. La estrella de un vértice, filtrada por el otro
extremo, entrega también el abanico de tetraedros de una arista. En 64 bits el
índice ocupa $16 N + 8 (V + 1)$ bytes (cuatro `int` por tetraedro y un
`size_t` por vértice, más el desplazamiento final), y se libera cuando termina
el crecimiento, de modo que no forma parte de la salida. El modo `Legacy` no lo
construye.

Cada candidato examina a lo sumo seis pares de vértices, y para cada uno recorre
una estrella. Si $d$ es el tamaño máximo de una estrella de vértice, una cota
gruesa del costo de una comprobación es $O(d)$, más el costo logarítmico de
consultar el conjunto de vértices de la región. Como cada tetraedro puede
evaluarse a lo sumo desde sus cuatro caras, el crecimiento pasa a costar
$O(N d + N log N)$ en el peor caso, y la construcción total $O(V + F + N d + N
log N)$. Estas cotas se deducen del control de flujo y no son mediciones: no se acota
$d$ de manera general y su efecto sobre el tiempo debe medirse. En
cuanto a la memoria, la construcción añade el índice transitorio al espacio
$O(V + F + N)$ descrito antes.

== Crecimiento `Legacy` y motivación <sec:ac-legacy>

El modo `Legacy` acepta un vecino libre con solo la condición geométrica. Se
conserva para reproducir la campaña principal y comparar ambos modos con las
mismas entradas: las 24 pertenencias `Legacy` de la verificación rápida tuvieron
los mismos hashes SHA-256 que en esa campaña. El cambio de modo predeterminado
nace de la validación para VEM (V0), que exige una frontera _manifold_ en cada
celda. Sobre 121 mallas sintéticas de la segunda campaña, 119 pasaron V0 con
`Ball`, frente a 8 con `Legacy`. Las dos mallas restantes con `Ball` no pasan
por un fallo ya registrado en la campaña principal, no por la frontera. Con
`Legacy`, el verificador detectó 4.713 celdas con arista no _manifold_ y 169
con vértice no _manifold_#footnote[Resultado de la etapa V0 de la segunda campaña
  (`c2/v0.json`, 2026-12-08). Detalle del diagnóstico en
  `docs/ejecucion-vem-20261207.md`.].

El cambio casi no altera la agregación. En una verificación rápida con las 12
entradas sintéticas archivadas de cada escala, la reducción pasó de 77,71 % a
77,69 % con 1.000 vértices objetivo y de 79,37 % a 79,34 % con 5.000, mientras
que la fracción de celdas con kernel confirmado subió de 99,09 % a 99,26 % y de
99,01 % a 99,18 %. Son 12 mallas por escala y no sustituyen la reevaluación
completa (@sec:ex-tablas). Las pruebas de `test/cavity_test.cpp` fijan el
comportamiento con dos subcomplejos extraídos de una malla Poisson sintética,
uno con pinzamiento por arista y otro por vértice, además de la cobertura exacta
de los tetraedros en los cuatro órdenes de semilla y el rechazo de un
tetraedro coplanar en ambos modos.

== Alcance: sin fase de reparación <sec:ac-reparacion>

Si bien existe una función `fixCavities`, su llamada está comentada en el
operador principal. En consecuencia, la salida descrita en las secciones anteriores no
incluye una fase activa de reparación ni de refinamiento: una celda formada por
un solo tetraedro permanece como tal, y durante las fases activas tampoco se
añaden vértices ni se subdividen tetraedros.

En líneas generales, el código inactivo intenta incorporar los tetraedros
aislados al vecino que minimice la distancia entre circuncentros dividida por
el radio del vecino. Para ello actualiza una lista de tetraedros y el
identificador de poliedro, pero en ese paso no reconstruye las listas de
vértices y caras. Luego genera una lista nueva de poliedros iterando sobre los
tetraedros y copiando sus celdas propietarias, sin deduplicar explícitamente
por poliedro. La propia función se declara provisional y enumera como tareas
por completar la validación, la identificación de frontera y los controles de
calidad. Debido a esto, no corresponde describirla como una reparación
terminada, ni suponer que basta con habilitar su llamada.

#pendiente[Reparación: decidir si conservar tetraedros aislados es admisible
  para el uso previsto. Si se requiere absorberlos, definir el criterio de
  aceptación, reconstruir la frontera y los vértices del agregado y mantener una
  correspondencia única entre tetraedro y poliedro. Probar la conservación de
  volumen con orientación controlada, la exclusividad de pertenencia y la
  ausencia de caras internas en la frontera, y evaluar el kernel antes y después
  de cada modificación.]

= Implementación <sec:ac-implementacion>

El proyecto define una biblioteca C++20, `GPolyllaLib`, accesible también
mediante el alias `GPolylla::gpolylla`, y CMake permite habilitar por separado
el ejecutable, las pruebas y el renderer. En esta sección describimos la
biblioteca en tres partes: el modelo de datos, la arquitectura de lectura,
transformación y escritura, y la verificación de las particiones. Los
diagramas de clases muestran solo los miembros públicos relevantes y los
atributos privados que sostienen el estado del algoritmo.

== Modelo de datos <sec:ac-estructura>

La representación pública de la malla emplea índices enteros y arreglos
dinámicos. `Mesh` agrupa vectores de vértices, caras y tetraedros, y `PolyMesh`
extiende esa clase con un vector de `Polyhedron`, el cual contiene a su vez
vectores con los índices de los vértices, caras y tetraedros que lo
constituyen. Por lo tanto, la malla de salida conserva la subdivisión
tetraédrica junto con la agrupación poliédrica; es decir, reducir el número de
celdas expuestas no implica eliminar del almacenamiento los tetraedros
originales.

#figure(
  uml-modelo-datos,
  caption: [Modelo de datos de `3D-GPolylla` (`include/gpolylla/polylla.h`).
    Las primitivas se referencian entre sí mediante índices enteros sobre los
    vectores de `Mesh`, y `PolyMesh` agrega las celdas poliédricas sin
    descartar los tetraedros.],
) <fig:ac-uml-datos>

La vecindad, por otro lado, se obtiene de manera indirecta: un tetraedro
referencia una cara, y esta contiene las dos incidencias que permiten escoger
el tetraedro del otro lado, sin que exista en `Tetrahedron` un arreglo
adicional de cuatro vecinos. Durante la lectura, `buildFaces` genera las caras
de cada tetraedro, elimina los duplicados con un conjunto de dispersión y luego
las ordena por sus índices de vértice ordenados. A continuación,
`buildConnectivity` usa un mapa de caras a posiciones locales para completar
ambas direcciones de incidencia. El archivo `neighbours.cpp` solo conserva
código comentado, por lo que no representa una segunda construcción activa.

Las representaciones alternativas, incluidas las orientadas a ejecución
paralela, se revisan en @sec:ea-estructuras.

== Arquitectura y flujo de datos <sec:ac-arquitectura>

Las clases abstractas `Reader`, `Algorithm` y `Writer` separan lectura,
transformación y escritura, y las realizaciones utilizadas en este trabajo son
`TetgenReader`, `CavityAlgorithm` y `VisFWriter`, como muestra
@fig:ac-uml-arquitectura. Con esto se dispone de un núcleo reutilizable por las
dos aplicaciones, aunque la interfaz pública mantiene geometría, conectividad y
comportamiento en un mismo encabezado. Además, `CavityAlgorithm` conserva las
esferas, los candidatos y los propietarios de la última ejecución, y expone el
orden de semillas y el modo de crecimiento (`Growth`) como parámetros públicos.

#figure(
  uml-arquitectura,
  caption: [Clases de lectura, transformación y escritura. `Cavity` es un tipo
    anidado de `CavityAlgorithm` que almacena la circunsfera de cada tetraedro,
    `SeedOrder` selecciona el orden de procesamiento de las semillas y `Growth`
    el modo de crecimiento (`Ball` por defecto o `Legacy`).],
) <fig:ac-uml-arquitectura>

Cabe destacar que esta jerarquía no generaliza todavía la familia Polylla:
`CavityAlgorithm` es la única realización de `Algorithm`, y tanto el orden por
radio como la condición de inclusión están escritos directamente en
`cavity.cpp`, en lugar de recibirse como estrategias intercambiables.

`TetgenReader` recibe las rutas a los archivos `.node` y `.ele`, lee las
coordenadas y las cuádruplas de vértices, y construye las caras y su
conectividad. Cabe aclarar que este lector no invoca al generador TetGen, ya
que el flujo procesa una malla ya disponible. Por su parte, `VisFWriter`
escribe el encabezado ASCII de malla de poliedros, las coordenadas, las caras
dirigidas y la pertenencia de caras a celdas, mientras que el bloque de
vecindad entre polígonos se escribe como cero. Estas interfaces no implementan
una lectura VisF ni una escritura TetGen.

El lector experimental, además, rechaza caras con más de dos incidencias y
remapea los identificadores externos de vértices a índices internos desde cero,
independientemente de que el archivo empiece en cero o en uno, sin insertar
elementos ficticios. También comprueba encabezados, referencias, truncamiento,
coordenadas no finitas, vértices repetidos, tetraedros duplicados y volumen
nulo, y acepta comentarios, atributos y marcadores declarados.

La orientación de las caras de salida se determina respecto del vértice opuesto
del tetraedro incidente: el escritor recorre los tetraedros de cada poliedro,
selecciona sus caras de frontera y revierte el orden de sus vértices cuando el
predicado de orientación lo indica. La exportación mantiene caras triangulares
y registra las incidencias dirigidas por celda, sin construir una
representación compacta de caras poligonales compartidas entre poliedros.

El ejecutable recibe las rutas de entrada y salida y admite las opciones
`--make-stats` y `--detail-stats`. Mide por separado la lectura, la ejecución
del algoritmo y la escritura mediante un reloj de alta resolución, con
duraciones en milisegundos, y calcula las estadísticas después de esas fases.
Debido a esto, la suma exportada como tiempo total no incluye el cálculo de
estadísticas ni la exportación detallada. La opción de detalle se procesa
dentro de la rama de generación de estadísticas y produce archivos OFF por
poliedro y `details.csv`.

El logger, en tanto, declara el nivel `INFO` y escribe en la salida estándar
con ese prefijo, sin configurar archivos de trazas ni medir memoria.

== Verificación de particiones

El módulo `partition` define un contrato de pertenencia independiente del
algoritmo: `fromMembership` reconstruye una `PolyMesh` a partir de un entero de
pertenencia por tetraedro, y `validatePartition` comprueba cobertura,
exclusividad, conectividad por caras y que la frontera de cada celda contenga
exactamente las caras sin vecino o compartidas con otra celda. Este contrato
permite verificar con el mismo código la salida de cavidades y la de las
variantes Face y Edge, que `tools/experiment.cpp` integra para el capítulo
experimental.

En cuanto a las pruebas, `test/cavity_test.cpp` contiene una prueba de
ejecución que comprueba que los contenedores del resultado no estén vacíos y
que se conserve la cantidad de vértices, además de una comparación con una
malla poliédrica de referencia y las pruebas de pinzamiento de la
@sec:ac-legacy. A esto se suman pruebas para la lectura TetGen
y la escritura VisF, y `test/partition_test.cpp` añade casos de cobertura,
exclusividad, conectividad, frontera, conservación de volumen, empates,
reescalamiento, traslación, un tetraedro casi plano y rechazo de
degeneraciones. Aun así, estos casos no constituyen una validación exhaustiva
de todas las geometrías posibles.

= Métricas implementadas y su interpretación <sec:ac-metricas>

El módulo `stat` construye un registro `PolyStat` por poliedro, el cual
almacena una envolvente convexa, un kernel opcional y tres razones escalares.
Estas medidas permiten instrumentar la pregunta sobre calidad, pero por sí
solas no establecen si una malla es admisible para un método numérico; las
condiciones de uso de las celdas se discuten en @sec:ea-calidad y
@sec:ea-numericos.


#figure(
  uml-metricas,
  caption: [Clases de métricas (`include/gpolylla/stat.h`) y funciones de
    verificación (`include/gpolylla/partition.h`). La envolvente convexa y el
    kernel se delegan a las dependencias QuickHull y polyhedron-kernel.],
) <fig:ac-uml-metricas>

== Área, volumen y envolvente convexa

El área de una cara triangular se calcula como la mitad de la norma del
producto cruzado de dos de sus lados, y `Polyhedron::area` suma esas áreas
sobre las caras de frontera. Para el volumen, `Tetrahedron::volume` divide por
seis el producto mixto de tres aristas que parten de un mismo vértice, y
`Polyhedron::volume` suma los valores absolutos de esos volúmenes sobre los
tetraedros constituyentes. De esta manera se evita que una mezcla de
orientaciones cancele volumen dentro de una partición. Tanto las coordenadas
como las acumulaciones usan doble precisión, y el signo del volumen de cada
tetraedro sigue disponible en `Tetrahedron::volume` como información de
orientación.

`Hull` entrega a QuickHull las coordenadas referenciadas por `poly.vertices` y
construye caras triangulares a partir de los índices devueltos, y sus métodos
de área y volumen operan sobre esa superficie. En particular, `generalVolume`
utiliza el primer vértice como referencia, suma los productos mixtos asociados
a las caras, toma el valor absoluto de la suma y divide por seis. Se trata,
por lo tanto, de una ruta de cálculo diferente a la suma tetraédrica usada para
el poliedro original.

Si bien la envolvente calculada sirve como información para estudiar la
convexidad, `PolyStat` no contiene un indicador booleano de poliedro convexo ni
calcula una razón entre el volumen del poliedro y el de su envolvente, por lo
que no se deben atribuir esas definiciones al campo `volumeRatio`.

== Kernel y razones de calidad

`Kernel` remapea los índices de vértice a una numeración local, orienta las
caras mediante `getDirectedFaces` y delega el cálculo a `PolyhedronKernel`,
triangulando en abanico las caras devueltas con más de tres vértices. Luego,
`empty()` comprueba si el vector de vértices obtenido está vacío, y
`computeStats` representa ese caso con `std::nullopt`. Es decir, la presencia
de kernel que registra el programa corresponde operacionalmente a la presencia
de vértices en la salida de esa dependencia.

Para un poliedro $P$, con envolvente $H(P)$ y kernel calculado $K(P)$, las tres
razones implementadas son:

$ q_e(P) = ell_min slash ell_max, quad
  q_v(P) = V(P) slash V(K(P)), quad
  q_a(P) = A(P) slash A(H(P)). $

Los extremos $ell_min$ y $ell_max$ se obtienen recorriendo las tres aristas de
cada triángulo de frontera, por lo que incluyen las aristas de la
triangulación de la superficie y no solo las de una eventual representación
con caras poligonales fusionadas. El campo `edgeRatio` almacena $q_e$ y
`surfaceRatio` almacena $q_a$. En el caso de `volumeRatio`, el programa asigna
cero si no hay kernel y usa $q_v$ en caso contrario, sin invertir la fracción,
de modo que el numerador es el volumen del poliedro.

Esta convención mezcla la ausencia de kernel con un valor numérico especial
dentro del mismo campo. Sumado a esto, las divisiones no comprueban
explícitamente que el volumen del kernel, el área de la envolvente o la
longitud máxima sean nulos, y el cálculo de volumen superficial devuelve cero
ante una colección vacía. Estas condiciones delimitan cómo deben interpretarse
las estadísticas de entradas degeneradas o de resultados incompletos.

En la campaña no se usa el cero sustituto ni el registro opcional como
criterio de clasificación. En su lugar, el evaluador común de @sec:ex-metricas
separa los cuatro estados de kernel, exporta la fracción kernel/celda y
conserva las razones indefinidas como tales. Este evaluador se validó con
geometrías analíticas y mallas publicadas, mientras que el visor mantiene las
convenciones históricas de `PolyStat`; actualizar esa interfaz es una tarea
distinta de verificar las métricas experimentales.

== Agregación y archivos de salida

El renderer cuenta los poliedros de un solo tetraedro y calcula el mínimo, el
máximo y el promedio del número de tetraedros por celda y de las tres razones.
También calcula la fracción de celdas cuyo registro contiene kernel y cuenta
los vértices usados por las caras de frontera. Estos cálculos están presentes
en el código, pero este capítulo no reporta valores obtenidos sobre mallas
concretas.

El ejecutable, en cambio, usa otra definición para `points coverage`: marca los
vértices incluidos en `poly.vertices` y divide su cantidad por el tamaño del
vector de vértices de entrada. Como la construcción incorpora los vértices de
todos los tetraedros asignados, esta medida no cuenta exclusivamente los
vértices de la superficie poliédrica, y tampoco corresponde a la razón de
reducción de tetraedros a poliedros; los conteos de ambas clases de celdas se
exportan por separado.

En `createStats` se corrigieron los separadores y la exportación de los
extremos de arista, y se retiró el campo vacío final del CSV detallado. Una
prueba de integración contrasta los encabezados, la cantidad de campos y los
valores conocidos del cubo. Aun así, la salida histórica conserva sus
definiciones de razones y su registro opcional de kernel, mientras que la
campaña usa otro exportador común de pertenencia y métricas, descrito en
@sec:ex-metricas, que separa los cuatro estados de kernel y los valores
indefinidos.

= Visualización y trabajo de integración <sec:ac-visualizacion>

El renderer combina OpenGL, GLFW e ImGui en una aplicación con un visor y
paneles de información y herramientas. Al seleccionar la opción Cavity, su
acción `Start` ejecuta `CavityAlgorithm`, recupera los propietarios, actualiza
los colores y calcula las estadísticas. Las opciones Face y Edge, en cambio,
están visibles pero muestran `Not implemented`, por lo que tener los controles
en pantalla no significa disponer de las tres variantes.

De la misma forma, las acciones para centrar la vista, mostrar vecinos o
circunsfera, aislar una celda y añadir un plano solo contienen comentarios, y
el panel de memoria muestra `N/A`. Es decir, esos controles no son
funcionalidades terminadas, y la visualización tampoco prueba que la
construcción se ejecute en GPU.

#pendiente[Integración y visualización: incorporar las tareas abiertas del
  README a una verificación funcional. Conectar cada acción del visor con una
  operación comprobable, añadir vistas de cavidad, envolvente y celdas aisladas,
  y revisar la cámara y la selección. Incorporar nuevas mallas de prueba y
  completar los adaptadores Face y Edge antes de ofrecer comparaciones entre
  variantes desde la interfaz.]

// Trazabilidad factual (fuentes relativas a la raíz del workspace):
// A01 Alcance e hipótesis: InformeTesis/main.typ:147-211, 240-248;
//     propuesta.pdf, secciones 4-8 (antecedente de planificación).
// A02 Interfaz y tipos: 3D-GPolylla/include/gpolylla/polylla.h:15-148.
// A03 Generalización proyectada (movida a trabajo futuro, conclusion.typ):
//     3D-GPolylla/README.md:11-21;
//     docs/superpowers/specs/2026-07-28-gpolylla-redesign-design.md:5-23.
// A04 Circunsfera y aceptación: 3D-GPolylla/src/cavity.cpp:9-45;
//     3D-GPolylla/src/utils.h:18-25; polylla.h:15-18,123-129.
// A05 Bowyer-Watson: literatura/texto/P070-si2015tetgen.txt:561-577.
// A06 Semillas y prioridad: 3D-GPolylla/src/cavity.cpp:104-144.
// A07 DFS, frontera, unicidad y conectividad: src/cavity.cpp:63-100,119-144.
// A08 Flujo activo y accesores: src/cavity.cpp:235-250; polylla.h:132-148.
// A09 Cotas deducidas: src/cavity.cpp:63-144 (no mediciones).
// A10 Reparación inactiva/provisional: src/cavity.cpp:147-205,241.
// A11 Pruebas existentes: test/cavity_test.cpp:11-31;
//     test/tetgen_test.cpp:11-20; test/visf_writer_test.cpp:31-109.
// A12 Lectura y conectividad: src/reader.cpp:15-162,186-195;
//     src/neighbours.cpp:1-44 (comentado).
// A13 Biblioteca/opciones/dependencias: CMakeLists.txt:1-29;
//     src/CMakeLists.txt:2-81; src/stat.cpp:4.
// A14 Exportación VisF: src/writer.cpp:14-119; utils.h:60-121.
// A15 CLI/tiempos: src/exe/main.cpp:247-342; OFF/detalle:130-250.
// A16 Logger: src/logger.h:1-10; src/logger.cpp:10-25.
// A17 Áreas y volumen firmado: src/mesh.cpp:172-216; utils.h:50-58.
// A18 Hull/área/volumen superficial: src/stat.cpp:17-75.
// A19 Kernel/ausencia: src/stat.cpp:77-149,165-179.
// A20 Razones y denominadores: src/stat.cpp:181-201; stat.h:36-43.
// A21 Agregados visor: src/renderer/main.cpp:1318-1368.
// A22 Cobertura y errores CSV: src/exe/main.cpp:27-125; detalle:194-241.
// A23 Visor/acciones pendientes: src/renderer/main.cpp:1557-1670;
//     README.md:11-21.
// A24 Contrato de pertenencia: include/gpolylla/partition.h;
//     src/partition.cpp:8-91; test/partition_test.cpp.
// A26 Crecimiento Ball/Legacy y verificación de contacto: src/cavity.cpp
//     (DepthFirstSearch::canAttach, índice de estrellas); polylla.h:128-133;
//     test/cavity_test.cpp (RejectsEdgePinch, RejectsVertexPinch); commit
//     fb09a95 del repositorio de experimentos VEM; cifras V0 y verificación
//     rápida: c2/v0.json y docs/ejecucion-vem-20261207.md.
// A25 Diagramas UML: capitulos/uml-gpolylla.typ desde polylla.h, stat.h y
//     partition.h. Paralelismo: movido a conclusion.typ (trabajo futuro).