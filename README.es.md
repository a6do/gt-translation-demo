# Demostración de Traducción de Gas Town

Una demostración en vivo de [Gas Town](https://github.com/gastownhall/gastown), un
sistema de orquestación multi-agente, ejecutado como una carga de trabajo de traducción.

Este README es el sujeto de la demostración. Diez agentes lo traducen a diez
idiomas simultáneamente, y un decimoprimer agente revisa una de esas
traducciones una vez que se termina. Si está leyendo una copia traducida de este
archivo, un agente nombrado en honor a un actor famoso lo escribió.

## Qué demuestra esto

Dos cosas, en una sola ejecución.

**Despliegue paralelo.** Diez trabajadores se envían simultáneamente, cada uno con su propio árbol de git
worktree, su propia rama y su propia sesión aislada. No se coordinan
entre sí. Sus resultados se recopilan a través de una cola de fusión que
serializa los pushes sin serializar el trabajo.

**Tareas dependientes.** La decimoprimera tarea no puede comenzar hasta que una tarea anterior específica
se haya completado. No está programada por un temporizador ni por un humano observando
el momento correcto. La dependencia se declara de antemano, y el programador retiene
la tarea hasta que el bloqueador se cierre por sí solo.

El segundo punto es el más difícil, y es la razón por la que existe la demostración.
Ejecutar muchos agentes en paralelo no es difícil. Hacer que un agente confiablemente espere
a otro, entre procesos separados que cada uno olvida todo cuando se
reinician, es donde la mayoría de los sistemas multi-agente se desmorona.

## El elenco

Cada trabajador es un polecat: un agente de Gas Town con una identidad persistente y una
sesión efímera. Cada polecat lleva el nombre de un actor conocido de su
idioma de destino.

| Idioma | Archivo de salida | Polecat |
|----------|-------------|---------|
| Chino Mandarín | `README.zh.md` | `polecat-jackie-chan` |
| Hindi | `README.hi.md` | `polecat-shah-rukh-khan` |
| Español | `README.es.md` | `polecat-penelope-cruz` |
| Francés | `README.fr.md` | `polecat-jean-reno` |
| Árabe | `README.ar.md` | `polecat-omar-sharif` |
| Bengali | `README.bn.md` | `polecat-soumitra-chatterjee` |
| Portugués | `README.pt.md` | `polecat-rodrigo-santoro` |
| Ruso | `README.ru.md` | `polecat-yul-brynner` |
| Urdú | `README.ur.md` | `polecat-fawad-khan` |
| Alemán | `README.de.md` | `polecat-bruno-ganz` |

El decimoprimer polecat es `polecat-reviewer`. Espera a que `polecat-bruno-ganz` termine,
luego verifica la traducción al alemán contra el original, corrige
cualquier cosa que esté mal y firma el archivo.

Los idiomas son los diez más hablados en el mundo, excluyendo el inglés,
que es la fuente. El alemán se incluye en lugar del indonesio para que el
paso de revisión caiga en un idioma que la mayoría de las audiencias de demostración pueden verificar por sí mismas.

## Cómo funciona

El trabajo se rastrea como beads, los registros de problemas que Gas Town usa como su plano de control.
Se crean once beads: diez traducciones y una revisión. El bead de revisión
declara una dependencia de bloqueado en el bead de alemán.

El programador de envío se ejecuta en modo diferido con un límite de concurrencia de diez. En
este modo filtra el trabajo pendiente a través de una verificación de preparación antes de enviar,
por lo que un bead con un bloqueador sin resolver nunca se entrega a un trabajador. El bead de revisión
se queda en la cola, visiblemente bloqueado, mientras que los diez traductores se ejecutan.

Cuando la traducción al alemán se fusiona, su bead se cierra. El bead de revisión se vuelve
listo en el siguiente pase de envío, y `polecat-reviewer` se genera para recogerlo.

Cada polecat se compromete bajo su propia identidad, por lo que el historial de git registra qué
agente produjo cuál archivo.

## Cómo ejecutarlo

La demostración se ejecuta en un pequeño host de Linux con Gas Town, Beads, Dolt, tmux y el
CLI de Claude Code ya instalado.

```bash
demo/configure-demo.sh    # rig, polecat names, scheduler
demo/create-beads.sh      # eleven beads and the dependency
demo/run-demo.sh          # dispatch the ten translators
demo/run-reviewer.sh      # dispatch the review task once German has landed.
```

Consulte [demo/RUNBOOK.md](demo/RUNBOOK.md) para la guía completa del operador, incluido
comprobaciones previas al vuelo, tamaño de memoria, pasos de verificación y cómo restablecer entre
ejecuciones.

Una ejecución completa tarda aproximadamente seis a diez minutos.

## Contenido del repositorio

| Ruta | Propósito |
|------|---------|
| `README.md` | Este archivo. La fuente de traducción. |
| `demo/actors.txt` | Conjunto de nombres de polecat, en orden de asignación. |
| `demo/languages.txt` | Idioma, nombre de archivo de salida y polecat para cada tarea. |
| `demo/configure-demo.sh` | Configuración de rig, conjunto de nombres, alias de tiempo de ejecución, configuración del programador. |
| `demo/create-beads.sh` | Crea los once beads y conecta la dependencia. |
| `demo/run-demo.sh` | Envía los diez traductores. |
| `demo/run-reviewer.sh` | Envía la tarea de revisión una vez que el alemán se haya colocado. |
| `demo/RUNBOOK.md` | Guía del operador para la ejecución en vivo. |
