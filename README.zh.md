# Gas Town 翻译演示

[Gas Town](https://github.com/gastownhall/gastown) 是一个多代理协调系统，本项目将其作为翻译工作负载的实时演示。

此 README 是演示的主题。十个代理同时将其翻译成十种语言，第十一个代理在其中一项翻译完成后检查它。如果你正在阅读此文件的翻译版本，那么编写它的代理以一位著名演员的名字命名。

## 演示的目的

两项目的，一次运行完成。

**并行扇出。** 十个工作者同时被调度，每个都有自己的 git 工作树、自己的分支和隔离的会话。他们彼此不协调。他们的结果通过合并队列收集，该队列序列化推送而不序列化工作。

**依赖任务。** 第十一个任务必须等到特定的前一个任务完成才能开始。它不由计时器或等待正确时刻的人类安排。依赖关系是预先声明的，调度程序会一直持有该任务，直到阻止者自行关闭。

第二点更难实现，也是演示存在的原因。并行运行许多代理并不困难。使一个代理跨越各自在重新启动时都会忘记一切的单独进程可靠地等待另一个代理，这是大多数多代理系统崩溃的地方。

## 演员阵容

每个工作者都是一只草鼠（polecat）：一个具有持久身份和临时会话的 Gas Town 代理。每只草鼠都以其目标语言中的一位著名演员的名字命名。

| 语言 | 输出文件 | 草鼠 |
|----------|-------------|---------|
| 汉语 | `README.zh.md` | `polecat-jackie-chan` |
| 印地语 | `README.hi.md` | `polecat-shah-rukh-khan` |
| 西班牙语 | `README.es.md` | `polecat-penelope-cruz` |
| 法语 | `README.fr.md` | `polecat-jean-reno` |
| 阿拉伯语 | `README.ar.md` | `polecat-omar-sharif` |
| 孟加拉语 | `README.bn.md` | `polecat-soumitra-chatterjee` |
| 葡萄牙语 | `README.pt.md` | `polecat-rodrigo-santoro` |
| 俄语 | `README.ru.md` | `polecat-yul-brynner` |
| 乌尔都语 | `README.ur.md` | `polecat-fawad-khan` |
| 德语 | `README.de.md` | `polecat-bruno-ganz` |

第十一只草鼠是 `polecat-reviewer`。它等待 `polecat-bruno-ganz` 完成，然后检查德语翻译与原文，纠正任何错误，并签署文件。

十种语言是世界上使用最广泛的，不包括英语（源语言）。选择德语代替印度尼西亚语，以便评查步骤使用演示观众中大多数人可以自己检查的语言。

## 工作原理

工作被追踪为珠子，这是 Gas Town 用作控制平面的问题记录。创建了十一个珠子：十个翻译和一个评查。评查珠子声明对德语珠子有被阻止的依赖。

调度程序在延迟模式下运行，并发上限为十。在此模式下，它在调度前通过就绪检查过滤待处理工作，因此具有未解决阻止者的珠子永远不会交给工作者。评查珠子在队列中保持可见的阻止状态，而十个翻译者运行。

德语翻译合并时，其珠子关闭。在下次调度通过时，评查珠子变为就绪，`polecat-reviewer` 被生成以选择它。

每只草鼠在自己的身份下提交，因此 git 历史记录了哪个代理产生了哪个文件。

## 运行方式

演示在一个装有 Gas Town、Beads、Dolt、tmux 和已安装的 Claude Code CLI 的小型 Linux 主机上运行。

```bash
demo/configure-demo.sh    # rig、草鼠名称、调度程序
demo/create-beads.sh      # 十一个珠子和依赖关系
demo/run-demo.sh          # 调度十个翻译者
demo/run-reviewer.sh      # 调度依赖评查任务
```

参见 [demo/RUNBOOK.md](demo/RUNBOOK.md) 获得完整的操作者指南，包括飞行前检查、内存大小、验证步骤以及如何在运行之间重置。

完整运行大约需要六到十分钟。

## 仓库内容

| 路径 | 用途 |
|------|---------|
| `README.md` | 本文件。翻译源。 |
| `demo/actors.txt` | 草鼠名称池，按分配顺序。 |
| `demo/languages.txt` | 每个任务的语言、输出文件名和草鼠。 |
| `demo/configure-demo.sh` | Rig 设置、名称池、运行时别名、调度程序配置。 |
| `demo/create-beads.sh` | 创建十一个珠子并连接依赖关系。 |
| `demo/run-demo.sh` | 调度十个翻译者。 |
| `demo/run-reviewer.sh` | 一旦德语已着陆，调度评查任务。 |
| `demo/RUNBOOK.md` | 实时运行的操作者指南。 |
