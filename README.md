# Geometric Tactical Shooter (Anteriormente DOOM 2D)

Un intenso shooter táctico bidimensional construido puramente con Flutter y Dart. Sin motores gráficos externos: todo es trigonometría, Canvas y un robusto ciclo de juego (Game Loop).

## 🎮 Game Loop (Ciclo de Juego)

El corazón de este juego no depende de librerías como Flame. Implementa un **Game Loop personalizado** anclado a un `Ticker` de Flutter.
El flujo principal (ubicado en `GameEngine`) funciona así:

1. **`Tick` (Tiempo)**: El `Ticker` en `main.dart` dispara una actualización a 60 FPS (o los Hz de la pantalla). Mide el tiempo `DeltaTime` (dt) transcurrido desde el último ciclo para independizar la velocidad de la física de los cuadros por segundo.
2. **Entradas (Input Processing)**: Se leen los gestos del usuario desde el Joystick Virtual (en `TouchControls`) y botones de disparo. El `Player` actualiza su ángulo de rotación, el Vector de Movimiento (x, y) y el gatillo.
3. **Actualización de Entidades (Update)**: 
   - El motor mueve al jugador y valida colisiones rígidas (`AABB` o cajas delimitadoras) contra la matriz del mapa.
   - Itera todos los proyectiles en el aire, actualizando sus coordenadas usando fórmulas trigonométricas (`x += cos(angle) * speed * dt`).
   - Todos los enemigos procesan su Máquina de Estados Finitos (`FSM`). Validan línea de visión con Raycasts matemáticos e intentan perseguir, investigar o atacar iterativamente.
   - El sistema de `Switches` evalúa secuencias computadas para las palancas.
4. **Visibilidad y Fog of War (`VisibilitySystem`)**: El motor calcula un raycast de 150 grados de amplitud desde el jugador. Actualiza un `HashSet` con las casillas reveladas en este único "tick".
5. **Renderizado (`SpritePainter`)**: Se emite el comando `setState()` a la vista principal. Flutter manda a llamar el `CustomPaint` y repinta capa por capa (Pisos, Paredes, Niebla, Enemigos, Balas y HUD) encima del Canvas gráfico del sistema.

Este patrón de actualización/renderizado constante mantiene a las estructuras de datos separadas de la vista fluida, garantizando una emulación perfecta de un motor físico en 2D.

## 📥 Instalación

Asegúrate de tener instalado el SDK de Flutter en tu entorno. Luego, abre tu terminal en este directorio y ejecuta los comandos:

```bash
# Obtener todas las dependencias del ecosistema Dart/Flutter
flutter pub get

# Ejecutar el modo debug para Chrome (ideal para simulaciones)
flutter run -d chrome

# O compilar en Windows nativo
flutter run -d windows
```

## 📸 Capturas de Pantalla

> *(Colocar aquí las imágenes tomadas del juego en acción. Ejemplo de un pasillo oscuro siendo interceptado por enemigos geométricos y el display de llaves RGB).*

![Gameplay General](./capturas/screen1.png)
![El Sistema de Palancas](./capturas/screen2.png)
*(Reemplazar las rutas con fotos reales del juego funcionando).*

## 📦 Ejecutable (APK / Entregables)

Puedes encontrar el archivo pre-compilado en la carpeta `entregable_build/` de este repositorio o generarlo por tu cuenta usando:
```bash
flutter build apk --release
```
