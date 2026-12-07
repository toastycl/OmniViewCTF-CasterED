OmniView CasterED - Prueba del timer de UAAmplifier (servidor)

1. Copia System/OVAmpTimer.u a UnrealTournament/System/ en el servidor
   que ya tiene UAAmplifier.
2. En el INI que carga ese servidor, bajo [Engine.GameEngine], agrega:
   ServerActors=OVAmpTimer.OVAmpTimerActor
3. Reinicia el proceso del servidor. Conserva la configuracion de UAAmplifier.
   Este complemento solo corre en el servidor y no requiere ServerPackages.

Prueba en CTF-Ahunuii-LE102 con Show AMP activado. Desde el caster, observa
AMP UP antes de la recogida. Sigue a otro jugador lejos del pedestal.
Comprueba que la cuenta siga visible hasta que vuelva a mostrar AMP UP.
Para desactivar el parche, quita la linea ServerActors y reinicia el servidor.

El complemento mantiene replicado el pickup de mapa UAAmplifierPickup.
El mutator original sigue controlando la recogida y el respawn.
