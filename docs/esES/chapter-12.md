# 8. Solución de problemas

NO PANEL
Check Enabled, visibilidad y cerradura de posición. Use la posición de Reset. Mis asignaciones necesitan un encuentro reconocido y misiones personales elegibles. Use Test 5/10/25 para comprobar la pantalla.

NO GUERRA / NO SOLO
Chequee DBM-Core, versiones de addon coincidentes, real raid/instanceX/encounter context, leader authority, current policy synchronization, exclusions, spell knowledge, preparedness and target evidence. Gray y no están listos. La pantalla personal no envía solicitudes.

UNKNOWN TARGET
Los receptores dinámicos aparecen cuando el encuentro suministra evidencia identificativa. Hasta entonces la pantalla dice que Target aún no se conoce y permanece gris. Un receptor identificado o cambiado por primera vez durante el combate permanece visualmente hasta que se prepare después del combate; utilice su barra de acción mientras tanto. El viejo receptor no puede ser lanzado a través de esa fila.

LOW FPS
Buena media FPS todavía puede ocultar puestos cortos de Lua/UI. MRC extiende el trabajo de panel de fondo a través de garrapatas; las llamadas límite y los recuentos mantienen sus actualizaciones rápidas. Combate instantáneas copiar sólo campos de asignación transmitidos; la evidencia completa permanece en las tareas originales. Repita los informes defensivos apagados se fusionan en un nuevo informe por ranura. /mrc perf comienza una medición local opcional. Ejecutarlo de nuevo después de 30-60 segundos de combate de asalto para detener e imprimir cuenta, tiempo total y máximo inclusivo Lua para marcos, eventos de combate, mensajes addon y paneles. Un >=5ms cuenta marcas más largas MRC manejador. La brecha de marco muestra el intervalo completo del marco del cliente (incluidos otros addons/rendering), separadamente del tiempo MRC Lua; la cumbre de cola muestra el atraso MRC. Estos contadores no identifican latencia del servidor/network. No permite la elaboración de scripts globales, enviar mensajes de redada o guardar datos. Se apaga después de iniciar sesión/reload. Compare el mismo encuentro/view con configuración cerrada y reporte la salida si se mantiene el stutter.

Diagnósticos / registro de tiradas es para investigar las tiradas reales. No es necesario crear o distribuir el plan ordinario de redada. Exportarlo con el error, jefe, tamaño de la redada y pasos de reproducción.
