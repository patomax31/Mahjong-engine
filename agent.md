Pasted text #1
## **3. Orden de implementación recomendado**

1. **Sistema de fichas y manos**

Crear las 136 fichas, repartirlas y permitir robar y descartar.
2. **HandEvaluator**

Resolver el problema algorítmico de detectar manos ganadoras y esperas.
3. **YakuEvaluator**

Incorporar todos los yakus de la imagen y sus condiciones.
4. **Scoring**

Implementar Fu, Han, Ron, Tsumo y Yakuman.
5. **Multijugador y UI**

Integrar la lógica con Roblox y desarrollar la experiencia visual.

Implementé la fase 1:

MahjongEngine.lua genera las 136 fichas, baraja y reparte; East empieza con 14 y los demás con 13. Mantiene una pared muerta de 14 fichas, una indicadora Dora inicial, turnos y acciones validadas para robar y descartar. Las instantáneas del estado no permiten modificar la partida.
main.lua inicia una partida de ejemplo y muestra el descarte inicial de East.
MahjongEngine.spec.lua comprueba el reparto, los turnos, las acciones inválidas y el agotamiento de la pared.
Verificación: ./luau main.lua, ./luau tests/MahjongEngine.spec.lua y ./luau-analyze main.lua src/MahjongEngine.lua tests/MahjongEngine.spec.lua pasaron.

La evaluación de manos, las llamadas (Chi/Pon/Kan), la UI y el multijugador siguen fuera de esta fase.

## Juego por terminal

`src/TileDefinitions.lua` centraliza los 34 tipos, sus símbolos Unicode y la sucesión del dora; `src/TileUtils.lua` implementa sus propiedades, comparaciones y ordenamiento. Las manos se mantienen ordenadas por tipo y las fichas dora se muestran entre asteriscos. `src/TileBack.lua` reserva el símbolo Unicode del reverso, sin añadirlo a la pared. Para jugar en el REPL, inicia `luau` desde la carpeta del proyecto y usa `require("./main").showHands()`, `require("./main").draw()` y `require("./main").discard(n)`.
