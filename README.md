# Em Tramitação

Alfa jogável em português para Windows x64. O jogo cobre os quatro atos de [GDD.md](docs/GDD.md) numa campanha condensada. O documento original e as quatro artes de referência foram preservados.

## Jogar

Abra `build/Em Tramitacao.exe`. Para transportar o jogo, use `build/Em-Tramitacao-Windows.zip`. O arquivo inclui o jogo, as licenças do Godot e o [guia de controles](LEIA-ME.txt). A pasta de distribuição é gerada localmente e ignorada pelo Git.

A primeira tarefa é conversar com Vera. O marcador dourado indica a interação principal. Abra o mapa para trocar de setor, inclusive no primeiro dia. A agenda mostra o objetivo, o inventário, as pistas e o histórico. Algumas decisões na mesa alteram diálogos e ambientes. O registro automático anterior à última decisão permite conferir outros desfechos.

## Editar e testar

Abra [game/project.godot](game/project.godot) no Godot **4.7.2 Standard** e pressione F5. As fontes do sistema têm alternativas para plataformas sem Georgia ou Segoe UI. Os assets de execução estão sob `game/`. O Git LFS está configurado para o áudio e os originais.

A partir da raiz, no PowerShell, indique o caminho do executável de console.

```powershell
$godot = (Get-Command godot).Source
.\tools\check.ps1 -Godot $godot
```

Se Godot estiver fora do PATH, atribua o caminho de `Godot_v4.7.2-stable_win64_console.exe` à variável. A rotina isola APPDATA em build, importa o projeto, roda a suíte de campanha e exige uma inicialização limpa. O teste interage com os sistemas internos e verifica a acessibilidade dos objetivos em uma grade navegável. Os encontros são resolvidos com coordenadas controladas pelo teste. Cronometragem humana, colisões durante movimento contínuo, resposta dos controles e qualidade de áudio requerem sessões de jogo.

Para gerar as capturas locais, execute no PowerShell com saída gráfica disponível.

```powershell
New-Item -ItemType Directory -Force build
& $godot --path game --script res://tests/preview.gd -- --qa
```

Para empacotar o jogo, coloque o modelo oficial Windows x86_64 de lançamento do Godot 4.7.2 em `build/windows_release_x86_64.exe`. A primeira linha pode ser omitida quando o modelo já estiver presente.

```powershell
python tools/template.py
.\tools\check.ps1 -Godot $godot -ExportWindows
```

O utilitário usa Python, curl e intervalos HTTP para extrair o modelo a partir da distribuição oficial. O áudio original já está incluído. A reprodução da síntese com `python tools/audio.py` exige NumPy.

## Estrutura da campanha

- `game/main.gd` coordena entradas, modos da interface, viagens e objetivos. `ui/paper.gd` desenha menus, formulários e diálogos.
- `core/session.gd` guarda o estado, os vínculos e os dois registros locais com backup. O campo de versão atual é 1. Dias começam em 1 e etapas em 0.
- `narrative/story.gd` liga os objetivos a ambientes, personagens e sequências. Ao reordenar etapas, revise os identificadores de escolhas e os efeitos de avanço correspondentes.
- `narrative/documents.json` contém 45 processos. A última dupla de dígitos indica a ordem do documento no dia. As regras de 0 a 4 representam regular, sem assinatura, cópia, data futura e decisão discricionária.
- `world/rooms.gd` tem pontos de interação, colisão, recortes e posição de câmera. A percepção usa um shader de tela sob a interface.
- `systems/` reúne atividades, triagem e encontros. `audio/director.gd` conduz as transições das trilhas e a mixagem.
- A arte da Copa e do Protocolo vem do projeto. As demais ilustrações foram geradas para esta versão. Os personagens, ícones de itens e salas compartilham atlas. As poses de Alex em pixel art ficam como referência visual.

## Estado de produção

A campanha tem 12 dias, 14 locais, 10 decisões de diálogo, quatro finais, cinco competições e três sonhos com três estudos cada. O roteiro é condensado. A meta de 6–8 horas e os 30–40 minutos do primeiro dia ainda não foram atingidos por validação de duração. Os NPCs têm animações e rotinas simples. A arte das salas é majoritariamente achatada com oclusão parcial por recortes. Ainda faltam movimentos exclusivos, maior variedade de encontros, exploração entre salas e mais cenas de reação às escolhas.

Antes de publicar, testar a campanha com jogadores novos, verificar controle físico, acessibilidade, desempenho a 1080p, consistência dos retratos e continuidade de todas as variantes. A versão local é uma build de teste sem assinatura digital.
