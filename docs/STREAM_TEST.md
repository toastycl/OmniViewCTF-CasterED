# OmniViewCTF – Caster Edition 2.3 Test 7

Prueba basada en v2.2. El panel de torneo es opcional y empieza desactivado. El color del feed empieza activado. Créditos originales de Waylander / double_u, edición rX y Caster Edition de ToastyCL. Licencia CC BY-SA 4.0 incluida.

## Cambios de Test 7

La tabla roja y la azul identifican al jugador seguido con un puntero junto al nombre y un fondo ámbar en la fila. La selección usa la identidad del jugador y acompaña los cambios de cámara y orden de puntuación.

La tabla de mapas reserva el espacio que usan **Last cap** y el MVP del último minuto. Si sus áreas coinciden, la tabla sube y deja ocho píxeles libres. En ventanas estrechas, los dos textos también tienen en cuenta el tamaño real de la barra del espectador.

En General, **Show accuracy info** muestra la precisión del arma equipada junto a su munición. El porcentaje usa los disparos e impactos registrados por UTSAccu para ese jugador y arma durante el mapa. Un arma con disparos y cero impactos muestra `ACC 0%`. Sin disparos registrados, en cámara libre, en servidores sin el complemento o si los indicadores de estado ocupan el espacio disponible, el HUD omite el porcentaje.

### Instalación manual para probar accuracy

1. En el cliente del caster, cierra UT y copia `System/OmniViewCTF_CasterED.u` a `UnrealTournament/System/`. Conserva tu configuración personal.
2. En el servidor donde ya activaste UTSAccuBeta4_2, sube `OptionalServer/System/OVAccuracy.u` a `System/`. Si usas redirect, añade el paquete al redirect mediante tu procedimiento habitual.
3. En la sección existente `[Engine.GameEngine]` conserva las dos entradas de UTSAccu y añade una sola vez las dos de OVAccuracy. El bloque correspondiente a la precisión queda así.

```ini
ServerPackages=UTSAccuBeta4_2
ServerActors=UTSAccuBeta4_2.UTSDamageMut
ServerPackages=OVAccuracy
ServerActors=OVAccuracy.OVAccuracyRelay
```

4. Reinicia ese servidor. En el log busca `Spawning: OVAccuracy.OVAccuracyRelay`. Conecta el caster, inicia OmniView y activa **General → Show accuracy info**. Sigue a alguien que ya haya disparado y cambia de jugador o de arma.
5. Para retirar el complemento del servidor, quita las dos entradas de OVAccuracy y reinicia. La casilla de General permite ocultar el indicador en el caster en cualquier momento.

## Cambios de Test 6

El panel de mapas usa menos ancho y menos espacio vertical entre filas para ocupar menos pantalla durante la transmisión.

## Cambios de Test 5

General reserva 16 unidades de interfaz entre los controles y la barra vertical, según su posición real. Las filas tienen más espacio vertical y los botones de atajos quedan libres de etiquetas superpuestas. El estado de los controles se carga al abrir el menú y tras iniciar o detener el HUD. Se conserva el tamaño de la ventana y la presentación de las demás pestañas.

## Cambios de Test 4

La línea con los portadores del BELT y del AMP queda centrada entre la barra de espectador y los temporizadores. La separación se calcula con la altura del texto y la posición de las tarjetas a cada resolución. Se conservan las dimensiones habituales de la barra y las tarjetas. Probado en UT99 469 para Linux a 720p, 1080p y 1440p con un portador, ambos ítems, cámara libre y sin portadores.

## Cambios de Test 3

La ventana recupera los 250 × 572 de v2.2, con pestañas en dos filas. Stream Settings mantiene la guía junto a los campos. El HUD de la partida conserva sus dimensiones.

Apply o Enter dentro de un campo guarda los cambios. El mensaje bajo los botones indica si hay cambios pendientes, si se guardaron o qué campos corregir. Los mapas duplicados bloquean el guardado hasta corregirlos. Puedes guardar las preferencias con la lista vacía y añadir mapas después. Al reordenar, los resultados siguen el nombre del mapa. Si retiras un mapa con capturas o finalizado, pulsa Confirm edit después de revisar las filas indicadas. Las filas restantes conservan sus resultados. Una edición posterior cancela la confirmación pendiente. New series sigue requiriendo dos clics.

## Cambios de Test 2

Stream Settings incluye una guía fija debajo de los cinco campos de mapa. El panel utiliza el fondo carbón de Free Spect, los acentos y textos de equipo de las tablas y el dorado de la fila del jugador observado para identificar el mapa activo. Los nombres del feed usan los mismos colores de equipo y la acción se mantiene neutra. Posición y seguimiento de capturas se conservan.

## Cliente del caster

1. Cierra UT. Respalda OmniViewCTF_CasterED.u y tu OmniViewCTF_CasterED.ini. Reemplaza el .u en UnrealTournament/System/. En una instalación nueva copia también el .int incluido. Conserva tu .ini para mantener las preferencias. Para volver a v2.2 restaura tu respaldo con el juego cerrado.
2. Entra como espectador a CTF. Abre Mod → OmniViewCTF - Caster Edition. En General inicia el HUD con Start. En Stream Settings activa Show tournament series, escribe el título, los equipos y entre uno y cinco mapas únicos. Pulsa Apply. Para un BO3 deja vacíos los dos últimos campos.
3. Usa los nombres de archivo. Pace, CTF-Pace y CTF-Pace.unr identifican el mismo mapa, sin distinguir mayúsculas. Las variantes como Bleak-CE100 conservan su sufijo. Se admite jugar fuera del orden de la lista. Los equipos mantienen el mismo color durante toda la serie.
4. La cabecera cuenta mapas ganados. Las filas muestran capturas rojas y azules. El mapa actual lleva [LIVE], los pendientes muestran guiones. Al recibir el fin de partida y un marcador desigual se guarda el resultado. Un empate en overtime sigue sin sumar victoria. FINAL aparece cuando se completan todos los mapas configurados. Para un BO3 que termina 2–0, borra el tercer mapa pendiente y pulsa Apply para cerrarlo. El título es texto libre.
5. Si cambias de mapa sin recibir el cierre, [HOLD] conserva la última lectura y queda fuera del total. Si verificaste ese resultado, Review held permite revisarlo y confirmarlo con un segundo clic desde otro mapa. Reconectar al mismo mapa pendiente reanuda su lectura. El caster necesita estar conectado y tener el HUD activo para registrar el cierre. Los resultados se guardan en el .ini local. Tras reiniciar UT vuelve a iniciar el HUD. Durante una serie activa el HUD intenta reanudarse en los mapas listados al viajar como espectador.
6. Apply conserva resultados y permite cambiar título, equipos, mapas pendientes, lado o visibilidad. Panel on left mueve el panel a la izquierda y cede ese espacio a Player Cam cuando se activa. New series requiere dos clics, borra los resultados y aplica la lista. Al retirar un mapa finalizado o con capturas, Confirm edit confirma la pérdida de ese resultado. Desactivar el panel pausa el seguimiento.
7. Team colors in kill feed controla los colores de los nombres. La acción queda neutra. Las bajas estándar con información de ambos jugadores admiten ambos colores. Mensajes sin identidad de equipo o con formato propio pueden conservar su aspecto original.

## HS confirmado en un servidor de prueba

El cliente basta para los colores y el panel. Para distinguir HS de SNIPER en UT estándar se incluye OVHeadshots como complemento opcional. Respalda la configuración del servidor de pruebas. Copia OptionalServer/System/OVHeadshots.u a su System/, agrega ServerPackages=OVHeadshots bajo [Engine.GameEngine] y añade OVHeadshots.OVHeadshotRelay a la lista de mutadores de arranque, conservando los existentes. Si usas redirect, distribuye el mismo paquete por el mecanismo habitual. Reinicia el servidor de pruebas. Para revertir retira el mutador y la entrada de paquete, reinicia y luego elimina el archivo opcional.

El complemento reconoce el evento Decapitated y el mensaje estándar DeathMessagePlus. Solo etiqueta el mensaje que recibe el espectador. Los mods que sustituyen ese mensaje o cambian el tipo de daño requieren validación propia. Sin el complemento se mantiene el mensaje de arma habitual.

## Distribución

| Zona | Contenido |
|---|---|
| Arriba izquierda | Tabla roja, chat debajo y línea para escribir |
| Arriba centro | Capturas, reloj, banderas y portadores |
| Arriba derecha | Tabla azul y feed de bajas debajo |
| Centro | Avisos y paneles temporales Player Compare / MVP Focus |
| Lateral inferior izquierdo | Player Cam opcional |
| Abajo centro | Free Spect o Spectating, arma, munición, ACC opcional y estados. Temporizadores de ítems en la base |
| Lateral inferior derecho | Panel de serie configurable a ambos lados. Reserva espacio para Last cap / MVP. |

## Prueba sugerida

Juega tres mapas cortos como caster. Verifica una captura, el cierre por overtime, el cambio automático al segundo mapa, la conservación del primero y el total final. Alterna los lados, abre Player Cam y prueba bajas en ambos sentidos. Valida HS con el complemento en un servidor de pruebas. Para Test 7 se usó UT99 469 para Linux con un servidor dedicado y un caster en procesos separados. La prueba incluye contadores controlados y un caso con el daño y el efecto del Shock Rifle estándar. Queda pendiente validar el servidor dedicado con los mods de Unreal Arena, Windows y la resolución de transmisión.
