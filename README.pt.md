# Demonstração de Tradução do Gas Town

Uma demonstração ao vivo do [Gas Town](https://github.com/gastownhall/gastown), um
sistema de orquestração multi-agente, executado como carga de trabalho de tradução.

Este README é o tema da demonstração. Dez agentes o traduzem para dez
idiomas simultaneamente, e um décimo primeiro agente revisa uma dessas
traduções após sua conclusão. Se você está lendo uma cópia traduzida deste
arquivo, um agente nomeado em homenagem a um ator famoso a escreveu.

## O que a demonstração prova

Duas coisas, em uma única execução.

**Paralelismo em leque.** Dez trabalhadores são despachados de uma vez, cada um com seu próprio
worktree de git, seu próprio branch e sua própria sessão isolada. Eles não coordenam
um com o outro. Seus resultados são coletados através de uma fila de merge que
serializa os pushes sem serializar o trabalho.

**Tarefas dependentes.** A décima primeira tarefa não pode começar até que uma tarefa anterior específica
tenha terminado. Não é agendada por um temporizador ou por um humano observando o
momento certo. A dependência é declarada antecipadamente, e o agendador mantém
a tarefa suspensa até que o bloqueador se feche por conta própria.

O segundo ponto é o mais difícil, e é a razão pela qual a demonstração existe.
Executar muitos agentes em paralelo não é difícil. Fazer um agente confiável esperar
por outro, entre processos separados que cada um esquece tudo quando reiniciam, é onde
a maioria dos sistemas multi-agente falham.

## O elenco

Cada trabalhador é um polecat: um agente do Gas Town com uma identidade persistente e uma
sessão efêmera. Cada polecat é nomeado em homenagem a um ator bem conhecido do seu
idioma de destino.

| Idioma | Arquivo de saída | Polecat |
|----------|-------------|---------|
| Chinês Mandarim | `README.zh.md` | `polecat-jackie-chan` |
| Hindi | `README.hi.md` | `polecat-shah-rukh-khan` |
| Espanhol | `README.es.md` | `polecat-penelope-cruz` |
| Francês | `README.fr.md` | `polecat-jean-reno` |
| Árabe | `README.ar.md` | `polecat-omar-sharif` |
| Bengali | `README.bn.md` | `polecat-soumitra-chatterjee` |
| Português | `README.pt.md` | `polecat-rodrigo-santoro` |
| Russo | `README.ru.md` | `polecat-yul-brynner` |
| Urdu | `README.ur.md` | `polecat-fawad-khan` |
| Alemão | `README.de.md` | `polecat-bruno-ganz` |

O décimo primeiro polecat é `polecat-reviewer`. Ele espera `polecat-bruno-ganz`
terminar, depois verifica a tradução em alemão contra este original, corrige
qualquer coisa errada e assina o arquivo.

Os idiomas são os dez mais amplamente falados no mundo, excluindo inglês,
que é a fonte. O alemão é incluído no lugar do indonésio para que a
etapa de revisão funcione em um idioma que a maioria do público de demonstração
pode verificar por conta própria.

## Como funciona

O trabalho é rastreado como beads, os registros de problemas que o Gas Town usa como seu plano de controle.
Onze beads são criados: dez traduções e uma revisão. O bead de revisão
declara uma dependência bloqueada no bead alemão.

O agendador de despacho é executado em modo adiado com um limite de concorrência de dez. Neste
modo, ele filtra o trabalho pendente através de uma verificação de prontidão antes de despachar,
então um bead com um bloqueador não resolvido nunca é entregue a um trabalhador. O bead
de revisão fica na fila, visivelmente bloqueado, enquanto os dez tradutores executam.

Quando a tradução em alemão mescla, seu bead se fecha. O bead de revisão fica
pronto na próxima passagem de despacho, e `polecat-reviewer` é gerado para apanhá-lo.

Cada polecat faz commit sob sua própria identidade, então o histórico de git registra qual
agente produziu qual arquivo.

## Executando

A demonstração é executada em um pequeno host Linux com Gas Town, Beads, Dolt, tmux e
Claude Code CLI já instalados.

```bash
demo/configure-demo.sh    # rig, polecat names, scheduler
demo/create-beads.sh      # eleven beads and the dependency
demo/run-demo.sh          # dispatch the ten translators
demo/run-reviewer.sh      # dispatch the dependent review task
```

Veja [demo/RUNBOOK.md](demo/RUNBOOK.md) para o guia completo do operador, incluindo
verificações prévias, dimensionamento de memória, etapas de verificação e como
redefinir entre execuções.

Uma execução completa leva aproximadamente seis a dez minutos.

## Conteúdo do repositório

| Caminho | Finalidade |
|------|---------|
| `README.md` | Este arquivo. A fonte da tradução. |
| `demo/actors.txt` | Pool de nomes de polecat, em ordem de alocação. |
| `demo/languages.txt` | Idioma, nome do arquivo de saída e polecat para cada tarefa. |
| `demo/configure-demo.sh` | Configuração de rig, pool de nomes, alias em tempo de execução, configuração de agendador. |
| `demo/create-beads.sh` | Cria os onze beads e conecta a dependência. |
| `demo/run-demo.sh` | Despacha os dez tradutores. |
| `demo/run-reviewer.sh` | Despacha a tarefa de revisão uma vez que o alemão tenha sido enviado. |
| `demo/RUNBOOK.md` | Guia do operador para a execução ao vivo. |
