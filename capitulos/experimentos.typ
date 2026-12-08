#import "pendiente.typ": pendiente

= Alcance y preguntas de evaluación <sec:ex-alcance>

En esta campaña evaluaremos distintas particiones de una misma malla tetraédrica,
todas sometidas al mismo contrato de pertenencia y al mismo evaluador geométrico.
A grandes rasgos, se distingue entre la corrección de la partición, su calidad,
la reducción que logra y el costo de obtenerla. Cabe destacar que un fallo nunca
se transforma en una celda unitaria para completar una salida inválida, y que una
métrica indefinida tampoco se sustituye por cero. Por otro lado, los resultados se
limitan a geometría y a ejecución secuencial, por lo que no sirven como validación
numérica de VEM ni como medición de aceleración paralela.

#figure(
  table(
    columns: (0.7fr, 2fr, 2fr), inset: 4pt,
    table.header([*Pregunta*], [*Experimento*], [*Observable*]),
    [1], [E0 y E1: corrección y semillas], [Partición, volumen, kernel, reducción y aislados],
    [2], [Evaluador común y E6], [Pertenencia, capacidades por componente y construcción aplanada],
    [3], [E2, E4 y E5], [Calidad sintética y real, fallos, tiempo y memoria],
    [4], [E8 condicionado], [Sin variante paralela validada; no se mide aceleración],
  ), caption: [Preguntas de investigación y alcance efectivo de la campaña.],
) <tab:ex-preguntas>

#pendiente[Todos los resultados de este capítulo (E1, E2, E4, E5 y E6) se
  obtuvieron con el crecimiento `Legacy` de las cavidades, descrito en la
  @sec:ac-legacy. La segunda campaña (C2) repite las etapas de Cavidades con el
  crecimiento `Ball`, predeterminado, y sigue en ejecución; la tercera (C3),
  con los comparadores de Álvarez y la reconstrucción del Algoritmo 4 de P005,
  no se ha iniciado. Los números de este capítulo no se reemplazan hasta
  cerrar esas campañas.]

Los criterios de aceptación se fijaron antes de las mediciones principales. En
particular, la partición debe cubrir cada tetraedro exactamente una vez, estar
formada por celdas conexas por caras y exponer, dentro de cada celda, únicamente
las caras de multiplicidad uno. Sumado a esto, se verifica que el volumen se
conserve con tolerancia relativa $10^(-9)$ y se registra cada rechazo junto con su
causa. Estas condiciones, sin embargo, no demuestran que toda frontera sea simple
ni que la partición sea admisible para un método numérico.

En cuanto a la hipótesis de calidad, se conservó el umbral propuesto, que exige
una ventaja de al menos cinco puntos porcentuales en la mediana de diferencias
pareadas de $f_K$, con un intervalo del 95 % enteramente positivo, en al menos
tres familias sintéticas y en la muestra real. La reducción, por su parte, se
contrasta frente a un margen de diez puntos porcentuales respecto de Face.
Ninguno de estos umbrales se ajustó al observar resultados desfavorables.

= Métricas y reglas de interpretación <sec:ex-metricas>

Para una malla de $N_T$ tetraedros particionada en $N_P$ celdas, la reducción se
define como $R=1-N_P/N_T$. Junto con ella se conservan la distribución de
tetraedros por celda y la fracción de celdas unitarias. Los identificadores de
entrada se remapean sin introducir posiciones ficticias, y todos los comparadores
entregan un entero por tetraedro, archivo a partir del cual se reconstruye la
misma representación y se aplican el mismo verificador y el mismo evaluador.

El evaluador común trabaja con coordenadas y acumulaciones en doble precisión, y
funciona de la siguiente manera: primero, orienta cada triángulo exterior mediante
el vértice opuesto de su tetraedro incidente; luego, calcula el volumen de una
celda como la suma de los valores absolutos de los volúmenes de sus tetraedros,
y, finalmente, obtiene el _kernel_ como la intersección de los semiespacios
exteriores, resolviendo un problema lineal de centro de Chebyshev y construyendo
la geometría mediante Qhull. Para esto, las coordenadas se trasladan al promedio
de los vértices y se normalizan por la diagonal de la caja de la celda. Cabe
destacar que un resultado vacío de la construcción geométrica, por sí solo, no
certifica que el kernel no exista.

En las celdas de un solo tetraedro que resultan numéricamente dudosas, la
orientación se comprueba con aritmética racional exacta sobre las coordenadas
binarias de entrada. Si los vértices no son coplanares, la convexidad demuestra
que el kernel es la propia celda y que la razón de volúmenes vale uno. En ese
caso se conservan sus cuatro caras, lo que evita que una fusión por tolerancia
colapse tetraedros muy delgados. Esta resolución analítica se aplica de manera
uniforme y queda registrada junto a los resultados primarios.

Con esto, el kernel de cada celda se exporta en alguno de los siguientes cuatro
estados:

- *Presente:* kernel tridimensional de volumen positivo, respaldado por
  verificaciones de factibilidad y de la razón de volumen.
- *Ausente confirmado:* los semiespacios son incompatibles, con un margen negativo
  que supera la tolerancia numérica adoptada.
- *Indeterminado:* el margen es cercano a cero, el kernel podría estar degenerado
  o la construcción geométrica no entrega confirmación suficiente.
- *Error:* el cálculo no produjo una métrica utilizable, y se conserva su causa.

Toda ausencia primaria se verifica, además, con una combinación dual no negativa
de los semiespacios, cuya cota mínima en la caja normalizada $[-1,1]^d$ debe ser
positiva y superar $10^(-8)$ una vez descontado el error de acumulación flotante.
De esta combinación se conservan los pesos, el residuo y el margen. Si una
ausencia no queda certificada, pasa a indeterminada en un registro derivado,
mientras que la salida primaria permanece intacta. Esta auditoría se aplica de
manera uniforme antes del análisis y no modifica los umbrales de las hipótesis.

El umbral de margen es $10^(-8)$ en coordenadas normalizadas. Si $N_+$ cuenta las
presencias confirmadas y $N_u$ reúne los indeterminados y los errores, la
fracción de kernel se informa mediante las cotas

$ f_K^- = N_+ / N_P, quad f_K^+ = (N_+ + N_u) / N_P. $

Estas cotas expresan incertidumbre numérica y no deben leerse como intervalos de
confianza estadísticos. Del mismo modo, al comparar el kernel entre dos variantes
se usa la cota conservadora $f_(K,C)^- - f_(K,B)^+$. Por último, los promedios y
cuantiles de métricas que solo están parcialmente definidas conservan su número
de observaciones válidas.

Además de la razón histórica inversa, que permanece indefinida cuando el kernel
tiene volumen nulo, se exporta $V(K)/V(P)$. También se calculan arista
mínima/máxima, área de celda/envolvente, los diámetros de caras y de celda, y los
números de caras y aristas. Estos conteos y razones se informan tanto sobre la
triangulación exterior como después de unir triángulos coplanares adyacentes y
retirar las subdivisiones colineales. Cuando la frontera fusionada presenta
agujeros o ramificaciones, sus métricas quedan sin valor, pero esto no altera el
estado del kernel tridimensional.

Las componentes $rho_1$, $rho_2$ y $rho_3$ siguen las ecuaciones (29)–(31) de
@sorgente2022polyhedral y se construyen a partir del volumen relativo del kernel,
las escalas geométricas y los conteos de frontera. El indicador global, por su
parte, sigue la ecuación (32) del mismo trabajo:

$ rho = sqrt(1/N_P sum_(P) rho_1(P)(rho_2(P)+rho_3(P))/2). $

Cuando existen contribuciones indefinidas, se informa una cota para la malla
completa, permitiendo que cada contribución faltante pertenezca a $[0,1]$. Los
resúmenes condicionados a las celdas resueltas se identifican por separado.
Finalmente, la razón de superficies se conserva como descriptor geométrico, sin
convertirla en un criterio suficiente de aptitud para VEM.

= Conjunto de entradas y comparadores <sec:ex-datos>

Para las pruebas de regresión se usan las ocho mallas legadas, `basic`,
`minimal`, `3D_100`, `socket`, `1000points`, `1000points07`, `mage` y `angel`,
sin atribuir a sus nombres una procedencia real. Las familias sintéticas, por
otro lado, reproducen el diseño general de @salinasfernandez2025exploring, usando
TetGen 1.6.0 como triangulador común en el cubo unitario y tamaños objetivo de
500, 1000, 5000, 10000 y 50000 vértices.

#figure(
  table(
    columns: (1fr, 2.4fr, 0.8fr), inset: 4pt,
    table.header([*Familia*], [*Construcción*], [*Mallas distintas*]),
    [Random], [Puntos uniformes y ocho esquinas; semillas 1–5], [25],
    [Poisson], [Muestreo Poisson-disk con radio calibrado; semillas 1–5], [25],
    [Grid], [Rejilla regular con $k=ceil(N^(1/3))$], [5],
    [Quality], [Refinamiento PLC del cubo; calidad 1.414 y volumen calibrado], [5],
  ), caption: [Conjunto sintético principal. Se conservan los tamaños efectivos de cada archivo.],
) <tab:ex-datos>

Cabe destacar que Grid y el refinamiento de Quality son deterministas bajo esta
receta, por lo que repetir cinco veces su parámetro nominal de semilla solo
produciría copias. Debido a esto se usan 60 mallas distintas, sin tratar esas
copias como observaciones independientes. E1, por su parte, compara los órdenes
por radio creciente, radio decreciente, índice y permutación con semilla, en los
tamaños objetivo 1000 y 10000.

Para E4 se parte del subconjunto de 1806 superficies de Thingi10K distribuido con
el estudio de kernel de @sorgente2022polyhedron. Antes de medir calidad se
sortearon 180 candidatos sin reemplazo, con semilla 1, y se añadieron los dos
modelos de referencia del plan. El filtro exige que cada modelo tenga una
componente, superficie cerrada, género cero y ninguna degeneración, y que su
archivo OFF distribuido pese menos de 1 MB. Además, se registra la licencia
individual de cada modelo y se comprueban las intersecciones con TetGen antes de
generar tetraedros. Esta ruta no repara superficies defectuosas.

De los 182 candidatos, 142 cumplieron el preprocesamiento. Con ellos se formaron
terciles según el número efectivo de tetraedros y se sortearon 20 modelos por
estrato, a los que se añadió una referencia no seleccionada previamente, para un
total de 61 modelos, de los cuales 60 integran las inferencias principales. Los
40 rechazos y sus causas permanecen en el manifiesto. En cuanto a los límites, el
preprocesamiento admite entre $10^4$ y $10^6$ tetraedros, solicitando calidad
1.414, con un máximo de 150000 puntos Steiner, 600 segundos y 2 GiB de espacio de
direcciones por candidato. Es importante notar que la selección describe este
subconjunto aceptado y no la totalidad de Thingi10K. Del mismo modo, la opción de
calidad solicitada al mallador no se interpreta como una certificación
independiente de la calidad de cada tetraedro, especialmente bajo el límite de
puntos Steiner.

#pendiente[C3 agregará como comparadores el código de Álvarez (seis criterios
  Face y un criterio Edge, con `.sort()` en la reparación) y la reconstrucción
  propia del Algoritmo 4 de P005 (@sec:ta-linaje). Su resultado se registra
  cuando termine la campaña; hasta entonces no se informan cifras.]

Los comparadores principales son Face, en sus variantes por área y por radio
inscrito geométrico, antes y después de reparar; Edge, como implementación de
referencia no publicada, y una agregación de pares inspirada en
@sorgente2022polyhedral. Face se parametrizó fuera del _checkout_ de referencia y
se portó a C++. En esta versión, su puntuación máxima se normaliza y se redondea
a $10^(-12)$ antes de desempatar por índice canónico de cara, lo que evita que
diferencias de redondeo entre lenguajes resuelvan de forma distinta los empates
de Grid.

La expresión histórica de Face para el radio inscrito utiliza lados al cuadrado
en la fórmula de Herón. Por esto, la comparación principal emplea el radio
geométrico y declara explícitamente esta corrección, en lugar de identificarlo
silenciosamente con aquella expresión. La regresión contiene 128 comparaciones
entre C++ y Python, de las cuales 101 corresponden a particiones idénticas y 27 a
rechazos coincidentes de reparación, sin discrepancias entre particiones
aceptadas. Los fallos de reparación, por su parte, permanecen como resultados de
la campaña.

= Protocolo reproducible <sec:ex-protocolo>

La plataforma efectiva es Ubuntu/WSL sobre Windows, en lugar del Mac previsto
inicialmente. El manifiesto conserva la CPU y la memoria expuestas a WSL, el
sistema, el compilador, las opciones Release, las revisiones de dependencias, las
fuentes congeladas y los SHA-256 de binarios, entradas y pertenencias. En
particular, las revisiones de QuickHull y polyhedron-kernel se fijaron por
commit, el código de referencia `3D-Polylla` se conservó sin modificaciones y
TetGen se compiló desde una copia externa.

La etapa E0 comprende once pruebas C++ y trece pruebas Python, que abarcan
geometría, CSV, análisis estadístico, certificados duales y la preservación de
los datos primarios durante la auditoría, e incluyen el cubo, un dominio en L con
kernel conocido y un dominio en U sin kernel. Sumado a esto, la validación sobre
el nivel más grueso del conjunto publicado de @sorgente2022polyhedral reconstruyó
sus 175 tetraedros y 140 agregados, con volumen total uno y presencia de kernel
en todas esas celdas. Se verificó también la componente de conteo $rho_3=1$ en
los tetraedros. Cabe destacar que esto verifica la importación y los casos
geométricos del conjunto, pero no reproduce una simulación VEM. Una validación
adicional de 48 casos mantuvo la partición canónica bajo las cuatro familias,
cuatro órdenes, tres escalas y traslación. Tanto las pruebas como el piloto
preceden a las inferencias, aunque no sustituyen los controles de cada corrida.

Cada pareja de malla y variante se ejecuta dos veces en procesos independientes,
y antes de evaluar calidad se comprueba que ambas ejecuciones conserven la misma
partición canónica. El evaluador es común a todas las variantes. Para esta etapa
se permiten cuatro trabajadores de calidad, con un límite de 1800 segundos por
tarea y 3 GiB de espacio de direcciones por proceso, y, debido a esta
concurrencia, esos tiempos no se usan como evidencia de eficiencia del núcleo.

E5, en cambio, se ejecuta de forma secuencial y solo después de terminar las
etapas de calidad. Por cada entrada y variante se realiza un calentamiento
seguido de diez procesos medidos, rotando el orden de las variantes y dejando dos
minutos de reposo entre bloques. La lectura, la construcción con validación, la
comprobación adicional y la escritura de pertenencia se registran por separado.
El máximo residente lo mide GNU time en KiB, y se convierte a MiB al presentar los
resultados. El presupuesto por proceso es de 30 minutos, con un límite de espacio
de direcciones equivalente al 75 % de la memoria de WSL, límite que no debe
confundirse con el RSS observado. Por último, no se controlan la temperatura ni
las cargas del sistema anfitrión ajenas a la campaña.

Para los tamaños núcleo de E5 se mide, además, una ejecución independiente del
evaluador, separando la lectura, las estadísticas acumuladas por celda y la
agregación/exportación. Ese proceso Python no se suma a un tiempo nativo como si
se tratara de una misma ejecución. En cuanto a tiempos, solo se comparan los de
C++ entre Cavidades y Face, mientras que Edge, implementado en Python, participa
únicamente en calidad.

Una ejecución del núcleo experimental tiene la forma siguiente, desde
`3D-GPolylla/` y con el directorio de salida creado previamente:

```sh
build/src/exe/GPolyllaExperiment \
  entrada.node entrada.ele cavity-ascending salida/cavity 1
build/src/exe/GPolyllaExperiment \
  entrada.node entrada.ele face-incircle-repair salida/face 1
```

Cada ejecución exporta la pertenencia, los tiempos y los logs. E6, por su parte,
construye efectivamente listas aplanadas y compara sus capacidades con las de las
listas actuales, manteniendo idénticos los arreglos comunes, mientras que un
inventario separado distingue la entrada, la copia común de salida y los
auxiliares retenidos. El tiempo de la muestra aplanada incluye reservar, llenar y
liberar los contenedores, por lo que no debe leerse como una comparación de
velocidad. Del mismo modo, estos conteos no incluyen los metadatos del asignador
ni representan el pico del proceso, el cual se conserva mediante el RSS.

La unidad de análisis estadístico es la malla. En detalle, se usan diferencias
pareadas y 10000 remuestreos _bootstrap_ con una semilla fija para obtener
intervalos del 95 % de la mediana. La prueba de Wilcoxon, por su parte, usa las
parejas sin estados de kernel indeterminados o erróneos, con corrección de Holm
sobre las cuatro familias y la muestra real por comparador. También se informa la
cobertura de parejas, de modo que un resultado sobre un subconjunto aceptado no se
convierta en evidencia de toda la población prevista. En la muestra real, el
remuestreo conserva los estratos. En Random y Poisson se añade un análisis de
sensibilidad por grupos de semilla entre tamaños, debido a que reutilizar la misma
semilla puede correlacionar generaciones de distinta densidad. El contraste
principal por malla sigue el plan, y la sensibilidad no modifica sus umbrales,
aunque sí limita la interpretación de los valores p nominales. Cabe recordar que
Grid y Quality son familias deterministas con cinco tamaños observados, y no cinco
réplicas aleatorias por tamaño. Finalmente, las razones de tiempos se obtienen a
partir de las medianas por entrada y variante, y los fallos nunca se incorporan
como tiempos o calidades nulos.

= Resultados y contraste <sec:ex-tablas>

== Alcance de estos resultados frente al crecimiento de cavidades <sec:ex-alcance-legacy>

Las cifras de Cavidades de esta sección provienen de C1, que usó el crecimiento
`Legacy`. Ese modo no impide que una celda se toque a sí misma por una arista o
un vértice, y el verificador de fronteras de C1 no lo detectaba. La etapa V0
de C2 lo mostró: sobre 121 mallas, 8 pasan con `Legacy` y 119 con `Ball`
(@sec:ac-legacy). En una verificación rápida de 12 mallas por escala, la
reducción y el kernel casi no cambian (77,71 % frente a 77,69 % y 99,09 %
frente a 99,26 % con 1.000 vértices; 79,37 % frente a 79,34 % y 99,01 % frente
a 99,18 % con 5.000), pero eso no sustituye la reevaluación completa.

Quedan por superar, cuando C2 termine, las filas de Cavidades de las
@tab:ex-calidad a @tab:ex-calidad-real, los contrastes de E1 (órdenes de
semilla), H3a, H3b y H3c, la muestra real de E4, las mediciones de Cavidades de
E5 (@tab:ex-recursos, @tab:ex-limites) y las capacidades de E6
(@tab:ex-memoria). No cambian por esta razón las filas de Face, Edge y Pares, ni
la descripción de los comparadores. Los valores medidos con `Legacy` conservan
validez como resultado de ese modo, pero no deben leerse como el de la versión
predeterminada actual.

#pendiente[Insertar aquí los resultados de C2 (Cavidades con `Ball`: E1, E2,
  E4, E5, E6 y V0) y de C3 (comparadores de Álvarez y Algoritmo 4) cuando
  existan los archivos `COMPLETADO.json` correspondientes. Revisar entonces
  H3a, H3b y H3c y el resumen. No copiar valores parciales.]

#[
  #set par(justify: false)
  #show figure.where(kind: image): set figure(placement: top)
  #include "resultados-campana.typ"
]

== Corrección, cobertura y fallos

Entre E1/E2, que procesaron 492 tareas, y E4, que procesó otras 427, las 919
combinaciones previstas recibieron un resultado o un fallo con su causa. Tras la
auditoría, 662 salidas quedaron completas, cuatro conservaron errores parciales de
métrica y 253 fallaron. Estas últimas se descomponen en 200 particiones
incompletas, 51 particiones no conexas y dos rechazos de Cavidades debidos a un
sistema de circunsfera declarado singular. Cabe destacar que un fallo no cuenta
como una observación geométrica válida.

Cavidades completó las 60 mallas sintéticas principales y las 72 ejecuciones
adicionales de órdenes. En la muestra real aceptó 58 de los 60 modelos
estratificados, además de la referencia suplementaria, y rechazó los modelos 37274
y 314440 porque la factorización de la circunsfera declaró singular un tetraedro.
Este rechazo no proviene del lector, ya que el mismo binario leyó ambas mallas y
produjo con ellas las particiones Face. Se trata, más bien, de tetraedros muy
delgados, con volumen no nulo, que el umbral relativo de pivote de la
factorización descarta. Por otro lado, Face sin reparación produjo particiones en
los 60 modelos estratificados, lo que no elimina la necesidad de verificar sus
métricas. Las reparaciones de Face, en cambio, tuvieron baja cobertura, con 3/60 y
4/60 salidas reales válidas según el criterio, mientras que Edge produjo 14/60.
Debido a esto, sus comparaciones no se generalizan desde ese subconjunto al
conjunto previsto.

La auditoría confirmó las 178596 ausencias primarias mediante certificados duales
y resolvió analíticamente 41 tetraedros delgados, sin degradar ninguna ausencia
por falta de certificado. Permanecen, sin embargo, 38 celdas con error de métrica
en cuatro particiones Face de los modelos 106559 y 37274, celdas que las cotas de
kernel incluyen junto con los estados indeterminados. El verificador comprueba los
hashes, las pertenencias, la cobertura de tareas y la consistencia entre los CSV
detallados y los JSON, aunque esto no convierte los errores restantes en una
certificación geométrica completa.

== Órdenes de semillas

E1 compara cada orden con el radio creciente sobre diez entradas Random, diez
Poisson, dos Grid y dos Quality. En Random, el radio decreciente aumenta la
reducción en una mediana de 10.67 puntos porcentuales, pero su diferencia de
fracción de kernel queda acotada por medianas de −6.69 y −4.26 puntos. En Poisson
ocurre algo similar, con un aumento de reducción de 10.66 puntos y medianas de las
cotas de diferencia de kernel de −2.11 y −0.51 puntos. El orden por índice y la
permutación también aumentan la reducción en esas familias, a costa de un menor
kernel confirmado. Grid, en cambio, conserva ambas magnitudes para todos los
órdenes.

Estos resultados apoyan el radio creciente como un compromiso operativo para
priorizar el kernel en las entradas aleatorias evaluadas, aunque no prueban que el
orden sea óptimo ni que una cavidad sea siempre estrellada. Además, los
resultados por malla permiten distinguir el efecto de las semillas del de un
cambio de algoritmo.

== Calidad y reducción frente a comparadores

En Random, Poisson, Grid y Quality, las medianas de reducción de Cavidades son
80.18 %, 78.06 %, 83.33 % y 77.21 %, respectivamente, y las medianas de las cotas
de kernel son 98.58–99.43 %, 99.16–99.73 %, 100–100 % y 99.60–99.90 %. En los 58
modelos reales aceptados, la reducción mediana es 76.54 % y las medianas de las
cotas de kernel son 99.52–99.93 %. Cabe aclarar que las medianas de las dos cotas
no forman un intervalo de confianza de un parámetro poblacional.

La hipótesis H3a exige una ventaja mediana conservadora de cinco puntos
porcentuales, con intervalo positivo, en tres de cuatro familias y en los datos
reales. Frente a Face por área, las ventajas conservadoras en las cuatro familias
son 4.93, 1.42, 0 y 0.37 puntos, por lo que ninguna alcanza los cinco. Frente a
Face por radio, Random alcanza 5.08 puntos, con IC95 % de 4.68–6.56, mientras que
Poisson, Grid y Quality quedan en 1.99, 0 y 0.55 puntos. Por lo tanto, H3a no
queda respaldada con el umbral fijado, aun cuando varias de las diferencias son
positivas.

En las 58 parejas reales disponibles, la ventaja conservadora es de 1.93 puntos
frente a Face área, con IC95 % de 0.98–2.79, y de 1.76 puntos frente a Face radio,
con IC95 % de 1.04–2.91. Ninguna cumple el efecto exigido y, además, faltan dos
parejas respecto del diseño. Los intervalos _bootstrap_ describen las parejas
observadas, condicionados al preprocesamiento y a la aceptación de ambos
procedimientos. Por otro lado, la sensibilidad agrupada por semilla no revierte el
signo de las ventajas en Random y Poisson. El contraste de Wilcoxon queda sin
estimar cuando ninguna pareja tiene su kernel completamente resuelto, y ese valor
ausente no se interpreta como una aceptación de igualdad.

El compromiso aparece en la reducción. Frente a Face área, Cavidades pierde
medianas de 7.19 puntos en Random, 4.73 en Poisson y 2.39 en Quality, y gana 33.33
en Grid, mientras que frente a Face radio las diferencias son −4.66, −2.34, +33.33
y −1.41 puntos. Las medianas satisfacen el margen descriptivo de −10 puntos de
H3b; sin embargo, frente a Face área solo el 76 % y el 92 % de las mallas Random y
Poisson cumplen ese margen de forma individual, por lo que no se afirma una no
inferioridad uniforme. En las parejas reales, las diferencias medianas son −4.02 y
−2.64 puntos, con un cumplimiento individual del margen del 70.69 % y el 81.03 %.

Edge y Pares alcanzan kernel confirmado en todas las celdas de sus salidas
válidas, aunque con menor reducción que Cavidades, salvo el empate de Edge en
Grid. Pares, en particular, reduce aproximadamente un 20 % por construcción y no
persigue el mismo nivel de agregación. En líneas generales, estos resultados
muestran que una fracción alta de kernel no basta para elegir una estrategia si no
se consideran también la reducción, la cobertura y el costo.

== Recursos y representación

E5 produjo 700 mediciones, organizadas en 70 grupos de diez. La pertenencia fue
estable dentro de cada grupo y coincidió con la obtenida en calidad en las 34
comparaciones que compartieron una partición de referencia. @tab:ex-recursos
muestra los mayores tamaños del conjunto núcleo por variante, conservando por
separado la lectura, el algoritmo con validación, la comprobación adicional y la
escritura.

La ventaja temporal de H3c depende de la familia. En Quality, el primer tamaño con
un intervalo de la razón Cavidades/Face completamente bajo uno fue de un millón de
vértices objetivo para Face radio y de dos millones para Face área. A cuatro
millones objetivo, Cavidades tomó 67.11 s de algoritmo, frente a 71.24 s y
72.34 s de Face, con razones de 0.942 (IC95 % 0.936–0.952) y 0.928
(IC95 % 0.922–0.937). En Random, en cambio, las razones no mostraron ventaja de
Cavidades frente a Face sin reparación, y en su mayor entrada Cavidades tomó
64.95 s frente a 39.77 s y 39.98 s, con razones de 1.633 y 1.625. Por último, las
reparaciones exitosas de entradas pequeñas fueron más lentas, y los rechazos
limitaron su cobertura a tamaños bajos.

A cuatro millones objetivo, la lectura dominó el tiempo nativo total; por
ejemplo, Cavidades leyó la entrada Random en 461.69 s de una mediana total de
554.05 s. Las 34 mediciones independientes del evaluador permiten separar ese
costo del de las estadísticas. En Random de 50000 vértices, las estadísticas por
celda de Cavidades sumaron 112.62 s en la ejecución Python instrumentada.

#figure(
  table(
    columns: (0.9fr, 1fr, 1fr, 1.7fr), inset: 4pt,
    table.header([*Familia*], [*Vértices efectivos*], [*Tetraedros*], [*Límite al intentar 8 millones objetivo*]),
    [Random], [4000000], [27021939], [Fallo de asignación en los tres calentamientos nativos],
    [Quality], [3984891], [24249602], [Generación y calibración superaron 1800 s],
  ), caption: [Mayor tamaño con diez repeticiones por algoritmo principal y primer límite de escala bajo el presupuesto de E5.],
) <tab:ex-limites>

Para esos tamaños, Cavidades alcanzó un RSS máximo de 10.55 GiB en Random y
9.35 GiB en Quality. Al intentar el tamaño siguiente, Random de ocho millones
produjo una malla con 54063945 tetraedros, pero el recolector original de
metadatos agotó la memoria al leer entero el archivo de elementos. Para sortear
esto se recuperaron los encabezados y hashes por flujo y se usó la malla generada;
sin embargo, en los calentamientos posteriores los tres binarios reportaron
`std::bad_alloc` bajo el límite de espacio de direcciones. En Quality, el límite
se alcanzó antes de disponer de una entrada calibrada. Ambos casos corresponden a
límites operacionales del entorno y de la receta de campaña.

En E6, aplanar las listas por celda redujo su capacidad entre un 30.9 % y un
51.3 % según la familia. Al incluir la entrada, la copia común y los auxiliares,
la reducción del inventario retenido fue de entre 3.4 % y 8.0 % (@tab:ex-memoria).
La reserva, el llenado y la liberación de los contenedores adicionales tomaron
entre 1.01 y 1.67 ms por caso, medición que aísla el costo de construir el
contenedor. El ahorro en el total retenido, en cambio, se calcula sustituyendo las
capacidades de las listas, por lo que un _backend_ que use solo esa representación
requiere su propia medición de RSS.

Durante E5, el sistema de archivos de WSL pasó a modo de solo lectura mientras se
generaba la entrada Random de dos millones de vértices objetivo. Se conservaron
las 290 repeticiones terminadas y, tras recuperar la escritura, se retomaron las
tareas pendientes. Este incidente de infraestructura no se cuenta como un fallo de
Cavidades ni de Face y queda registrado en el manifiesto; aun así, el estado del
sistema anfitrión limita la interpretación de diferencias temporales pequeñas.


= Extensiones y límites del alcance

#figure(
  table(
    columns: (0.6fr, 1.2fr, 2.6fr), inset: 4pt,
    table.header([*ID*], [*Extensión*], [*Estado y consecuencia*]),
    [E3], [Voronoi], [Extensión opcional excluida del núcleo; no se presenta como comparador medido],
    [E7], [VEM], [Sin solver validado al cierre de E2; no se afirma convergencia ni aptitud numérica. La evaluación de VEM está planificada con las mallas de C2 y C3 y no tiene resultados en este documento],
    [E8], [Paralelismo], [Sin implementación paralela validada; no se calcula aceleración],
  ), caption: [Extensiones excluidas conforme a las condiciones del plan.],
) <tab:ex-paralelo>

Los datos geométricos no verifican por sí solos la convergencia de VEM. Además, la
selección real excluye los modelos que no superaron el preprocesamiento, y la
reparación de Face puede excluir otras parejas, condiciones que en conjunto
limitan la generalización. Finalmente, los manifiestos y registros detallados
permiten distinguir entre una hipótesis no respaldada, un cálculo indeterminado y
una ejecución fallida.
