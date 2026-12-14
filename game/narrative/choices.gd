extends RefCounted
# Options are a label, an enduring flag and a response. The effects are committed at the end of the exchange.
const MOMENTS={
"1.1":["Vera espera pela primeira pergunta.",["Mostrar o bilhete","avisei","Alex|Alguém deixou isso na gaveta.\nVera|Que letra bonita. Eu costumava ter uma letra assim.\nAlex|A samambaia se inclina na direção dela. Vera desvia os olhos."],["Dobrar e guardar no bolso","guardei","Alex|Não é nada. Só um recibo.\nAlex|A samambaia seca se curva na minha direção. Vou ter que tomar cuidado com o que digo perto dela."]],
"1.4":["Cida deixa uma colher entre nós.",["Perguntar pelo gosto do café","sal","Alex|Tem alguma coisa diferente nesse café.\nCida|Uma pitada de sal. Mania de família. Pelo amor de Deus, não espalha. A turma do orçamento corta o açúcar."],["Ficar em silêncio","silencio","Alex|A colher gira, cada vez mais devagar. Deixo que pare sozinha.\nCida|Você é a primeira pessoa que consegue ficar quieta aqui sem olhar o relógio."]],
"2.1":["Jurandir abre espaço no banco.",["Ficar até o próximo ônibus","banco","Jurandir|Na minha idade, quem senta ao lado da gente costuma estar vendendo um plano funerário.\nAlex|Eu só tenho essa pasta.\nJurandir|Ótimo. Põe ela no meio. Fica parecendo que a gente está em reunião."],["Perguntar como reconhecer Rosa","laco","Jurandir|A filha de todo mundo usava laço azul naquela escola. A minha botava o dela no pulso, feito relógio.\nAlex|Um relógio. Vou lembrar disso."]],
"3.2":["Na mão de Jurandir, a peça ainda balança.",["Deixar o seis duplo com ele","peca","Alex|Fecho os dedos dele sobre a peça. Uma batida curta, outra longa. Doze pontos.\nJurandir|Atendimento por ordem de chegada."],["Levar a peça para Osvaldo","osvaldo","Alex|O regulamento prevê a devolução de material extraviado. Não diz nada sobre as pessoas.\nAlex|Escrevo o nome de Osvaldo no verso de um envelope."]],
"4.2":["O cursor pisca ao lado do nome de Téo.",["Ler o parecer de efetivação","parecer","Téo|“Deferido, com efeitos a partir do próximo dia útil.”\nAlex|Parabéns!\nTéo|O sistema só considera útil o dia em que alguma coisa muda."],["Tirar uma cópia para ele","copia","Téo|Nunca tive uma via minha. Olha o tamanho da assinatura da Vera.\nAlex|Por que está dobrando tão pequeno?\nTéo|Cabe na carteira. Pra mostrar pra minha mãe."]],
"5.3":["Cida estende a mão, depois recua.",["Guardar o envelope na pasta","envelope","Alex|Quando quiser abrir, eu trago.\nCida|Você pode esquecer. Escreve na mão.\nAlex|Já escrevi uma vez. Agora escrevo no papel."],["Deixar ao lado da garrafa","garrafa","Cida|Se eu pedir pra jogar fora, finge que não ouviu.\nAlex|Como?\nCida|Isso. Desse jeitinho."]],
"7.2":["Há espaço para mais uma linha na ficha.",["Escrever o nome dos amigos","nomes","Alex|Cida, da Copa. Téo, da TI. Escrevo sem apertar a caneta. O carbono ainda marca mais seis fichas."],["Escrever sobre o sonho","promessa","Alex|Se for mesmo meu primeiro dia, ainda dá tempo de começar alguma coisa. Não quero que a mesa seja a única prova de que eu estive aqui."]],
"8.2":["O recado termina. A fita continua girando.",["Escutar o silêncio","fundo","Alex|No fundo da gravação, dois apitos e o vento na janela.\nTéo|É a máquina de costura. Ela fazia etiquetas pra papelaria."],["Virar a fita","ladob","Voz|Teodoro, a moça da papelaria falou que…\nTéo|Eu achava que esse lado estava em branco. Como é que pode? Eu nunca virei a fita."]],
"10.1":["A segunda xícara está esfriando.",["Dizer o nome de Lúcia","lucia","Alex|Lúcia.\nCida|Fazia anos que ninguém me ajudava a dizer esse nome.\nAlex|Lúcia.\nCida|Lúcia."],["Puxar uma cadeira","cadeira","Alex|Puxo uma cadeira para perto da janela. Cida se senta e desamarra o avental.\nCida|Me conta uma coisa de amanhã. Qualquer uma. Só pra eu saber que ele vem."]],
"11.2":["Vera tenta devolver a chave.",["Perguntar o que ela queria ser","verasonho","Vera|Maquinista. Que bobagem, né? Eu queria levar as pessoas de um lugar para o outro.\nAlex|A senhora ainda pode. Comece saindo desta sala comigo."],["Pedir que fique para a votação","veravoto","Vera|A chefia se abstém.\nAlex|A chefia, sim. E a Vera?\nVera|A Vera… gostaria de ter direito à palavra."]]
}

const LEAVES=[
["Osvaldo","O cheiro da primeira vela apagada.","Fiz cinquenta e três anos uma vez só. Tinha um bolo de fubá. E choveu. Que alívio lembrar que choveu."],
["Marli","Uma voz pedindo para ligar quando chegasse.","Era meu pai. Hoje eu vou deixar o telefone tocar até o fim. Só pra ouvir a campainha da casa dele mais uma vez."],
["Cida","Um vestido azul pingando no varal.","Minha irmã dizia que roupa no varal era bandeira de casa habitada. Hoje vou estender os panos de prato lá fora."],
["Téo","Uma bicicleta vermelha sem rodinhas.","Minha mãe corria atrás, segurando o selim. Na curva, olhei pra trás. Ela já tinha soltado fazia uma rua inteira."],
["Jurandir","Uma casa feita de pedras de dominó.","A Rosa punha a pedra maior embaixo. Pra casa não cair quando o vento entrasse pela janela."],
["Vera","Um bilhete de trem sem destino.","Eu gostava de subir no trem antes de escolher onde descer. Uma vez fui até o fim da linha. Tinha um pé de manga."]
]

static func resolve(script:String,s) -> String:
	if s.flag("sal"): script=script.replace("A Lúcia fazia café com um pouquinho de sal.","Lembra do sal no café? Foi a Lúcia quem me ensinou.")
	if s.flag("avisei"): script=script.replace("Terceira gaveta. Antes que eu melhore.","Lembra do bilhete que me mostrou? Terceira gaveta. Antes que eu melhore.")
	if s.flag("garrafa"): script=script.replace("Eu trouxe o envelope.","Peguei o envelope ao lado da garrafa.")
	if s.flag("laco"): script=script.replace("Rosa. Seis duplo. Uma casa de dominó.","Rosa. Um laço azul no pulso, feito relógio.")
	if s.flag("peca"): script=script.replace("Aperto a peça até os doze pontos ficarem na pele.","Ainda sinto na palma os doze pontos da peça que deixei com ele.")
	if s.flag("osvaldo"): script=script.replace("Ele fecha a mão sobre a peça.","Ele fecha a mão vazia.")
	if s.flag("copia"): script=script.replace("O ônibus sai às cinco e dez.","Leva o papel da carteira com você. O ônibus sai às cinco e dez.")
	if s.flag("silencio"): script=script.replace("Aprendeu.","Eu sabia. Você sempre espera a colher parar.")
	if s.flag("verasonho"): script=script.replace("Eu detesto esse relógio.","Quero ver o trem das seis passar.")
	return script
