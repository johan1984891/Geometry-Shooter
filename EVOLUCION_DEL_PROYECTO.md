# Evolución del Proyecto: De "DOOM 2D" a "Geometric Tactical Shooter"

Este documento detalla el proceso arquitectónico y conceptual por el cual el proyecto original evolucionó de ser un clon básico inspirado en "DOOM" en 2D, para converger en un **Shooter Táctico Geométrico** con mecánicas avanzadas de sigilo, puzzles y laberintos, todo construido desde cero utilizando puramente Flutter y Dart (CustomPaint y el ciclo de pintado por Ticker), sin usar motores como Flame o Unity.

---

## 1. Cambio de Identidad Visual (De Sprites a Geometría Abstracta)
Inicialmente, un "DOOM 2D" implica el uso de texturas pixel-art pesadas y recursos gráficos externos para renderizar paredes, sangre y monstruos. 

**El Cambio:**
Decidimos adoptar un estilo **Minimalista/Geométrico Procedural**. Todo en el juego se dibuja matemáticamente usando la clase `Canvas` de Flutter en el archivo `sprite_painter.dart`.
*   **Jugador (Tú):** Pasó a ser un Círculo con un chaleco antibalas táctico, placa amarilla, casco oscuro y un cañón direccional, asemejándose a un oficial SWAT/Rescate.
*   **Enemigos:** Se eliminaron los alienígenas o zombies y se crearon clases de "Criminales" abstractos por figuras:
    *   🟠 **Círculos (Thugs):** Enemigos cuerpo a cuerpo, ágiles y rápidos simulando encapuchados.
    *   🔺 **Triángulos (Snipers):** Enemigos de largo alcance con la habilidad de disparar balas a distancia, con la ilusión visual de tener una mirilla láser o rifle largo.
    *   🔲 **Cuadrados (Tanks):** Enemigos masivos recubiertos con armadura que resisten escopetazos y fungen como la fuerza bruta del mapa.
*   Esto mejoró radicalmente el rendimiento de Flutter a los 60 FPS fijos, ya que no hay que cargar texturas png pesadas.

---

## 2. Renovación del Motor de Control y Renderizado
**Antes:**
Los controles solían ser rudimentarios (botones fijos en pantalla o un joystick estático en una esquina fija) y toda la luz del mapa estaba iluminada.

**El Cambio:**
*   **Joystick Dinámico Flotante:** Se construyó un control táctil (`touch_controls.dart`) imperceptible. El jugador toca en *cualquier* parte de la mitad izquierda de la pantalla y el Joystick se instancia dinámicamente justo debajo de su dedo pulgar, resultando en un control súper ergonómico.
*   **Fog of War y Campo de Visión (FOV):** Se diseñó el sistema `VisibilitySystem`. En lugar de ver todo el mapa de arriba a abajo, la pantalla es una oscuridad infinita. Se hace un "Raycasting" matemático solo hacia donde el jugador apunta (con una apertura de unos 120° grados) a lo largo de x bloques de distancia. El mapa se revela y guarda memoria de pasillos explorados, pero los enemigos desaparecen instantáneamente si se ocultan en la oscuridad de tu espalda. Esto cambió el género del juego sumando un factor de terror y tensión pura.

---

## 3. Inteligencia Artificial (IA) Mejorada
**Antes:**
Los enemigos se quedaban quietos esperando que chocaras o caminaban rebotando como si fueran objetos tontos de Pong.

**El Cambio (`enemy.dart`):**
Agregamos Máquinas de Estados Finitos (FSM) a la mente de los enemigos:
*   Tienen los estados: Patrullaje (`patrolling`), Investigando (`investigating`), Persiguiendo (`chasing`), Atacando (`attacking`) y Muriendo (`dying`).
*   **Línea de Visión (Line of Sight):** Los enemigos ahora "miran". Tienen un rango perimetral (incluso de 150 grados de visión). Si te paras frente a ellos, su raycast confirma que no hay paredes en medio y se lanzan hacia ti (`chasing`).
*   **Audición y Memoria:** Si les disparas por la espalda y les logras hacer daño desde la niebla (o te escuchan), recordarán la última posición conocida `_lastKnownX` y correrán a "investigar" buscarte. Si te pierden de vista entre las paredes, se quedan merodeando tu última posición antes de eventualmente volver a patrullar.

---

## 4. Evolución de los Escenarios y Puzzles
**Antes:**
Generación arcaica y un parseador de niveles problemático que apilaba bloques inaccesibles o empalmaba dobles caracteres sin sentido que rompían la estructura de datos.

**El Cambio (`levels.dart` / `game_engine.dart`):**
*   **Modelado de Malla de Caracteres limpia:** Se creó un parseador visual absoluto de 40x30 celdas, en donde `1 carácter = 1 baldosa exacta`. Letras como `'W'` son Pared, `'.'` son pasillos libres y `'r'`/`'g'`/`'b'` son llaves.
*   **Múltiples Llaves:** Entraron al juego las Puertas Coloradas (`R` Roja, `B` Azul, `G` Verde). Al recoger su respectiva llave de acceso, la lógica verifica tu inventario y "desintegra" el bloqueo mágico para permitirte continuar, forzando un diseño no lineal ("Metroidvania") en donde atraviesas el mapa y regresas.
*   **El Motor Complejo de Palancas (`switch_system.dart`):**
    *   **Palancas Temporizadas:** Pulsar un botón te abre la única puerta mágica, pero tienes 8 segundos para cruzar medio laberinto antes de que se vuelva a cerrar frente a tu cara.
    *   **Palancas de Secuencia de Seguridad:** Diseñamos bóvedas que obligan al jugador a buscar Pistas; si pulsas los botones en el orden 3-1-2 y la contraseña era 1-2-3, te reiniciará el puzzle en la oscuridad forzándote a intentarlo de nuevo.
    *   **Botones Trampa:** Como toque de sadismo de diseño, algunos botones atractivos ahora fungen como cebos. Al empujarlos, hacen `spawn` (materializan) Monstruos súper pesados (como `SquareEnemies` o `TriangleEnemies`) a espaldas tuyas incitando emboscadas que tú mismo originaste.

---

## 5. Dinámicas Tácticas de Rescate y Arsenal
**Antes:**
El único propósito era correr hacia el final evadiendo todo o matando con una sola arma básica constante de un disparo y matar al monstruo final.

**El Cambio:**
*   **Gestor de Rescates (Hostages):** Se implementó a los Civiles Rehenes (`V` o `H`). Tú controlas al escuadrón, por ende no puedes simplemente salirte del nivel de inmediato, la compuerta final (`X`) se cerrará herméticamente y tu HUD te lo indicará. Necesitas buscar hasta el rincón más oscuro para encontrar a cada rehén en los diferentes laberintos de puertas rojas/azules. 
*   Para aliviar esta carga de castigo, cada vez que rescatas a alguien, recibes masivos puntos de bonificación, **Curación automática de +50HP** para no depender de botiquines, y **+20 balas instantáneas directas a tu cargador** de arma equipada.
*   **Múltiple Armamento (`weapon.dart`):** Una pistola por defecto con balas infinitas para contingencias; un PickUp Shotgun (Escopeta `M`) mortal que dispara 5 perdigones a la vez devastando a corta distancia; y un Fusil de Plasma (`m`) para quemar a distancia, con manejo de balas y enfriamiento/cadencia para cada una. Funciones visualizadas al fondo de la pantalla con botones y colores de trazadoras diferentes (amarillo, naranja brillante o azules).

---

### Resumen Breve
El proyecto desechó sus raíces rústicas dependientes para volverse un motor gráfico auto-contenido y muy potente con `Canvas` calculando sombras, trigonometría para intercepciones de miradas, estados cognitivos para bots de persecución letales y rompecabezas laberínticos dignos de una campaña narrativa. 
