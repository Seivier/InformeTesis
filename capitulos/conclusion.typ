= Síntesis y alcance de la contribución <sec:co-sintesis>

Este trabajo define e implementa una construcción secuencial por cavidades,
distinta tanto de las regiones terminales como de las cavidades de inserción de
Delaunay. Su definición operacional combina una prioridad de semillas con la
aceptación de circuncentros respecto de una esfera fija y una verificación
de que el contacto con la región sea un disco de una a tres caras
(@sec:ac-contacto). La implementación añade desempates, doble precisión, un recorrido iterativo y una verificación
defensiva de fronteras. El contrato de pertenencia permite
comparar las variantes con un mismo verificador y evaluador, sin exigir que
compartan su estructura interna.

La campaña de la @sec:ex-alcance, que usó el crecimiento original, procesa 919 combinaciones previstas,
conservando las salidas, los fallos y sus causas, auditando las ausencias de
kernel y separando la incertidumbre numérica de la variación entre mallas. En
cuanto a la hipótesis, la mejora mínima de kernel no queda respaldada con el
umbral fijado. Esos números se medirán de nuevo con el crecimiento corregido
(@sec:ex-alcance-legacy). La contribución empírica consiste, entonces, en
caracterizar el compromiso entre kernel, reducción, cobertura y recursos de
esta estrategia.

= Respuestas a las preguntas de investigación <sec:co-preguntas>

*Pregunta 1: construcción, semillas y refinamiento.* El control de propiedad y
el recorrido por caras producen cobertura exclusiva y conectividad en las
salidas aceptadas, cuyas fronteras comprueba el verificador de C1. Ese verificador no detectaba
celdas que se tocan a sí mismas por una arista o un vértice; la validación para
VEM sí lo hizo y motivó la verificación de contacto (@sec:ac-legacy), con la
que 119 de 121 mallas pasan frente a 8 con el crecimiento original. E1 (medido
con este último) confirma que el orden importa: frente a radio creciente, el radio
decreciente aumenta la reducción mediana en unos 10.7 puntos en Random y
Poisson, pero disminuye el kernel confirmado, mientras que Grid no distingue
esos órdenes en las entradas estudiadas. Cabe destacar que la reparación de
Cavidades sigue inactiva y que estas comprobaciones no prueban la simplicidad
de toda frontera ni la existencia de kernel no vacío para cualquier cavidad.

*Pregunta 2: representación y unificación.* Un entero de pertenencia por
tetraedro basta para reconstruir y evaluar todas las variantes experimentales.
Face y Edge se integran mediante herramientas y adaptadores, lo cual es
distinto de incorporar todos los algoritmos a la interfaz pública de la
biblioteca. En cuanto a la memoria, E6 construye contenedores aplanados y mide
sus capacidades, separando la entrada, la copia común de salida y los
auxiliares retenidos. La capacidad de las listas por celda disminuye entre
30.9 % y 51.3 % en los cuatro casos; sin embargo, al contabilizar toda la
capacidad retenida, el ahorro estimado baja a 3.4–8.0 %, debido a que se
conserva la subdivisión tetraédrica junto con sus estructuras comunes. Medir el
máximo residente de un _backend_ aplanado completo queda como extensión.

*Pregunta 3: viabilidad, kernel, reducción y límites.* Las cifras siguientes
corresponden al crecimiento original (C1) y quedan sujetas a reevaluación.
Cavidades completa las
60 mallas sintéticas principales y 58 de los 60 modelos reales estratificados,
y en estos últimos alcanza una reducción mediana de 76.54 % y medianas de las
cotas de kernel de 99.52–99.93 %. Su cobertura se ve limitada por los dos
rechazos de tetraedros muy delgados en el cálculo de la circunsfera. Face sin
reparación, en cambio, cubre los 60, mientras que las variantes reparadas y
Edge tienen menor cobertura, por lo que no permiten extender sus comparaciones
a todas las entradas previstas.

Frente a Face área, la ventaja conservadora mediana de kernel es de 4.93 puntos
en Random, 1.42 en Poisson, cero en Grid y 0.37 en Quality. Frente a Face radio,
solo Random supera los cinco puntos, y la muestra real tampoco alcanza ese
umbral, por lo que H3a no se confirma. En cuanto a la reducción, las
diferencias medianas satisfacen el margen descriptivo de diez puntos frente a
Face, aunque con excepciones a nivel individual. Pares y las salidas válidas de
Edge conservan más kernel a costa de una menor agregación. La calidad geométrica por sí sola no demuestra aptitud para VEM,
ya que no se midieron el error de solución, la convergencia ni el
condicionamiento.

En E5 se completan 700 mediciones nativas, en las que ambas familias alcanzan
cuatro millones de vértices objetivo. Al intentar ocho millones, Random agota
el presupuesto de asignación de los tres núcleos y Quality alcanza el límite de
tiempo de generación. En cuanto a H3c, esta se cumple en los tamaños altos de
Quality frente a Face sin reparación, mientras que en Random es Face el que
conserva una ventaja temporal.

*Pregunta 4: paralelización.* Se identifica trabajo local en circunsferas y en
los conteos para la salida aplanada, junto con competencia por la propiedad
durante el crecimiento. El diseño por rondas esbozado en @sec:co-paralelo
requiere definir si busca una equivalencia exacta o una partición alternativa
válida, además de demostrar progreso e implementar un arbitraje. Mientras no
exista una variante validada, no se informa aceleración.

= Trabajo futuro y balance de la hipótesis <sec:co-futuro>

La prioridad es ampliar la robustez numérica sin ocultar los errores
observados. Primero corresponde cerrar C2 y C3 y actualizar los resultados de
Cavidades con el crecimiento corregido, junto con los comparadores de Álvarez y
la reconstrucción del Algoritmo 4. Para ello, se deben resolver las celdas muy delgadas no
tetraédricas, sustituir la prueba de invertibilidad de la circunsfera por un
criterio coherente con el del lector y validar una reparación que preserve la
cobertura y la conectividad. Luego, corresponde repetir las comparaciones con
una mayor cobertura, manteniendo visibles las modificaciones del algoritmo y
del criterio geométrico de Face.

Por otro lado, la evaluación numérica requiere un _solver_ validado y problemas
con solución de referencia, mientras que el diseño paralelo requiere un
contrato de corrección y mediciones bajo condiciones comunes. Finalmente, la
evidencia respalda el compromiso geométrico observado para la estrategia
secuencial en las entradas estudiadas.

== Generalización de la familia Polylla <sec:co-generalizacion>

La familia Polylla tridimensional puede caracterizarse mediante dos ejes: la
forma en que se unen las primitivas y el criterio que decide cuáles unir. En
cavidades, por ejemplo, la malla se recorre por vecinos de cara, como en Face,
pero la decisión se toma comparando circuncentros con la circunsfera de una
semilla. Sin embargo, la biblioteca actual no permite combinar libremente
ambos ejes: `CavityAlgorithm` es la única realización de `Algorithm`, el orden
y el predicado están escritos en `cavity.cpp`, y Face y Edge se integran
mediante adaptadores experimentales. Una extensión natural consiste en
convertir ambos ejes en estrategias intercambiables y definir el contrato
común, con sus precondiciones y salidas, que deben cumplir Face, Edge y
Cavity. El borrador de rediseño de `docs/superpowers/specs/`, que trata la
representación, la construcción de poliedros y la medición como capacidades
permanentes, es por ahora solo una especificación.

== Versión paralela <sec:co-paralelo>

Esta sección esboza un diseño para el objetivo específico 5 y la cuarta
pregunta de investigación; no se trata de una implementación disponible. El
esquema se apoya en la separación entre cálculos locales, crecimiento con
conflictos y construcción de salida revisada en @sec:ea-paralelo, sin
trasladar a este algoritmo las garantías de las cavidades de inserción de
Delaunay, ya que aquí la operación asigna tetraedros existentes.

El cálculo de circunsferas es local: cada tarea lee los cuatro vértices de un
tetraedro y escribe su centro y radio en una posición propia. La ordenación
produce luego prioridades globales con el mismo desempate por índice que ya
usa la referencia secuencial. El crecimiento, en cambio, podría reemplazar la
pila explícita por una lista de trabajo de pares `(semilla, tetraedro)`, en la
que cada ronda examina las caras vecinas y genera propuestas de incorporación
con el predicado ya definido. Como varias propuestas pueden coincidir en un
mismo tetraedro, la escritura ordinaria de `owners` no resuelve la
competencia; habría que separar la producción de candidaturas de su
aceptación y arbitrar las coincidentes mediante prioridades.

La prioridad por sí sola, sin embargo, no demuestra equivalencia con el
recorrido secuencial, ya que un tetraedro reclamado puede ser el acceso que
otra región necesita para alcanzar vecinos posteriores. Un diseño que permita
reemplazar propietarios tendría que retirar las expansiones dependientes, y
uno que solo acepte propietarios definitivos tendría que demostrar que su
selección no contradice las prioridades pendientes. Un primer paso sería
procesar por lotes regiones que no compartan candidatos, posponiendo las que
entren en conflicto; la equivalencia, la terminación y el costo de descubrir
esos lotes quedan por establecer.

Para la salida, se pueden contar por región los tetraedros y caras aceptados,
calcular desplazamientos con sumas prefijas y llenar arreglos aplanados, y
deduplicar los vértices ordenando pares `(región, vértice)` en lugar de
mantener un `std::set` por región. Los índices y las incidencias fijas de la
representación actual son una base para separar la topología inmutable de las
asignaciones, pero los vectores por poliedro, el conjunto ordenado y las
escrituras secuenciales en `owners` requieren adaptación. La validación
debería comenzar por la exclusividad y la reproducibilidad en memoria
compartida, al variar el número de hilos, antes de abordar transferencias y
granularidad en GPU, y distinguir el tiempo del núcleo del tiempo de extremo a
extremo.
