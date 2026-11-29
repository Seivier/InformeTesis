= Síntesis y alcance de la contribución <sec:co-sintesis>

Este trabajo define e implementa una construcción secuencial por cavidades,
distinta tanto de las regiones terminales como de las cavidades de inserción de
Delaunay. Su definición operacional combina una prioridad de semillas con la
aceptación de circuncentros respecto de una esfera fija, y la implementación
añade desempates, doble precisión, un recorrido iterativo y una verificación
defensiva de fronteras. El contrato de pertenencia permite
comparar las variantes con un mismo verificador y evaluador, sin exigir que
compartan su estructura interna.

La campaña de la @sec:ex-alcance procesa 919 combinaciones previstas,
conservando las salidas, los fallos y sus causas, auditando las ausencias de
kernel y separando la incertidumbre numérica de la variación entre mallas. En
cuanto a la hipótesis, la mejora mínima de kernel no queda respaldada con el
umbral fijado. La contribución empírica consiste, entonces, en
caracterizar el compromiso entre kernel, reducción, cobertura y recursos de
esta estrategia.

= Respuestas a las preguntas de investigación <sec:co-preguntas>

*Pregunta 1: construcción, semillas y refinamiento.* El control de propiedad y
el recorrido por caras producen cobertura exclusiva y conectividad en las
salidas aceptadas, cuyas fronteras comprueba el verificador. E1 confirma que el orden importa: frente a radio creciente, el radio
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

*Pregunta 3: viabilidad, kernel, reducción y límites.* Cavidades completa las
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
durante el crecimiento. El diseño por rondas de la @sec:ac-paralelo requiere
definir si busca una equivalencia exacta o una partición alternativa válida,
además de demostrar progreso e implementar un arbitraje. Mientras no exista una
variante validada, no se informa aceleración.

= Trabajo futuro y balance de la hipótesis <sec:co-futuro>

La prioridad es ampliar la robustez numérica sin ocultar los errores
observados. Para ello, se deben resolver las celdas muy delgadas no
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
